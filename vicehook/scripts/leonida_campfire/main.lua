-- ViceHook native Lua 5.4 alternative (NOT ViceLuau).
local C = {
    createKey="F7", removeKey="F8", distance=3.0, cleanupDistance=70,
    pit="prop_am_firepit_01a", logs="prop_am_firewood_pile_01a",
    asset="ent_core_amb", effect="ent_amb_fire_campfire",
    effectHeight=0.45, effectScale=1.0, lightRange=7.0, lightIntensity=3.0
}
local camp, errorShown
local N=vh.native
local function say(s) vh.log("[Campfire] "..s) end
local keys={}
for n=1,12 do keys[#keys+1]="F"..n end
for n=65,90 do keys[#keys+1]=string.char(n) end
for n=0,9 do keys[#keys+1]="NUMPAD"..n end
local settings=vh.settings and vh.settings({
    {key="createKey",label="Installer le camp",default="F7",options=keys},
    {key="removeKey",label="Retirer le camp",default="F8",options=keys}
}) or C
local function bindings()
    if settings.createKey==settings.removeKey then return "F7","F8" end
    return settings.createKey,settings.removeKey
end
local function v(x,y,z) return {x=x,y=y,z=z} end
local function dist(a,b) return math.sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2) end
local function now() return N("MISC::GET_GAME_TIMER") end
local function signed(n) return n >= 2147483648 and n-4294967296 or n end
local function ground(p)
    N("STREAMING::REQUEST_COLLISION_AT_COORD",p)
    if not N("ENTITY::HAS_COLLISION_LOADED_AROUND_POSITION",p) then return nil end
    local z,n=vh.buffer(8),vh.buffer(32)
    if not N("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD",v(p.x,p.y,p.z+1.5),z,n) then return nil end
    local gz,nz=z:f32(0),n:f32(8)
    if gz~=gz or nz~=nz or math.abs(gz-p.z)>2 or nz<0.85 then return nil end
    return v(p.x,p.y,gz)
end
local function clear()
    if not camp then return end
    local c=camp
    if c.fx then
        N("GRAPHICS::STOP_PARTICLE_FX_LOOPED",c.fx,false) -- typed SDK's second cell is ignored on 1.0.2.1
        c.fx=nil
    end
    for i=#c.objects,1,-1 do
        vh.delete_entity(c.objects[i])
        table.remove(c.objects,i)
    end
    if c.requested then N("STREAMING::REMOVE_NAMED_PTFX_ASSET",c.asset); c.requested=false end
    camp=nil; say("Camp nettoye.")
end
local function begin()
    if camp then return end
    local h=N("PLAYER::PLAYER_PED_ID")
    if not h or not N("ENTITY::DOES_ENTITY_EXIST",h) then return end
    if N("PED::IS_PED_IN_ANY_VEHICLE",h,false,false,false) or N("PED::IS_PED_DEAD_OR_DYING",h,true)
        or N("ENTITY::IS_ENTITY_IN_WATER",h) then say("Choisir un endroit sec, a pied."); return end
    local pit,logs=vh.find_model(C.pit),vh.find_model(C.logs)
    if not pit or not logs then say("Modele absent du catalogue."); return end
    camp={phase="ground",started=now(),objects={},models={pit,logs},asset=vh.joaat(C.asset),
        p=N("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS",h,v(0,C.distance,0)),
        l=N("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS",h,v(0.9,C.distance,0))}
    say("Recherche d'un sol stable...")
end
local function step()
    local createKey,removeKey=bindings()
    if vh.key_pressed(removeKey) then clear(); return end
    if vh.key_pressed(createKey) and not camp then begin() end
    if not camp then return end
    local c=camp
    local h=N("PLAYER::PLAYER_PED_ID")
    if not h or not N("ENTITY::DOES_ENTITY_EXIST",h) or N("PED::IS_PED_DEAD_OR_DYING",h,true)
        or dist(N("ENTITY::GET_ENTITY_COORDS",h,true),c.p)>C.cleanupDistance then clear(); return end
    if c.phase=="ground" then
        local p,l=ground(c.p),ground(c.l)
        if p and l and math.abs(p.z-l.z)<0.65 then
            c.p,c.l=p,l; c.requested=true
            N("STREAMING::REQUEST_NAMED_PTFX_ASSET",c.asset)
            c.phase,c.started="asset",now()
        elseif now()-c.started>2500 then clear() end
    elseif c.phase=="asset" then
        if not N("STREAMING::HAS_NAMED_PTFX_ASSET_LOADED",c.asset) then
            if now()-c.started>8000 then clear() end
            return
        end
        -- vh.spawn_object waits for the exact object, returning an entity or nil.
        for i,p in ipairs({c.p,c.l}) do
            local e=vh.spawn_object(c.models[i],v(p.x,p.y,p.z+0.15),0.0)
            if not e then clear(); return end
            c.objects[#c.objects+1]=e
            N("ENTITY::SET_ENTITY_AS_MISSION_ENTITY",e,true,true)
            if not N("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY",e,false)
                or N("ENTITY::IS_ENTITY_IN_WATER",e) then clear(); return end
            N("ENTITY::FREEZE_ENTITY_POSITION",e,true)
        end
        N("GRAPHICS::USE_PARTICLE_FX_ASSET",signed(c.asset))
        -- ViceHook's name for VISE GRAPHICS::_START_PTFX_LOOPED_AT_COORD is
        -- _UNNAMED::VI_START_PTFX_LOOPED_AT_COORD. Use the audited hash directly.
        local fx=N(0x98DF1D7AC33CD18C,signed(vh.joaat(C.effect)),
            v(c.p.x,c.p.y,c.p.z+C.effectHeight),v(0,0,0),C.effectScale,false,false,false,false,0)
        if not fx or fx==0 or fx==-1 then clear(); return end
        c.fx,c.phase,c.started=fx,"active",now()
        say("Feu allume. "..removeKey.." pour eteindre.")
    elseif c.phase=="active" then
        if not N("GRAPHICS::DOES_PARTICLE_FX_LOOPED_EXIST",c.fx) then clear(); return end
        for _,e in ipairs(c.objects) do if not N("ENTITY::DOES_ENTITY_EXIST",e) then clear(); return end end
        local t=(now()-c.started)/1000
        local flicker=0.9+0.08*math.sin(t*13)+0.04*math.sin(t*29)
        N("GRAPHICS::DRAW_LIGHT_WITH_RANGE",v(c.p.x,c.p.y,c.p.z+C.effectHeight),
            255,124,49,C.lightRange,C.lightIntensity*flicker)
    end
end
vh.on_frame(function()
    local ok,err=pcall(step)
    if not ok then
        if not errorShown then say("Erreur : "..tostring(err)); errorShown=true end
        local cleaned=pcall(clear)
        if not cleaned then say("Nettoyage incomplet : reessayer F8.") end
    else errorShown=false end
end)
vh.on_unload(function() pcall(clear) end)
say("v0.2.0 charge | touches configurables | solo")
