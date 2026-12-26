-- ViceHook native Lua 5.4 alternative (NOT ViceLuau).
local C = {
    distance=3.0, cleanupDistance=70,
    pit="prop_am_firepit_01a", logs="prop_am_firewood_pile_01a",
    asset="ent_core_amb", effect="ent_amb_fire_campfire",
    effectHeight=0.45, effectScale=1.0, lightRange=7.0, lightIntensity=3.0
}
local camp, errorShown
local N=vh.native
local function say(s) vh.log("[Campfire] "..s) end
local pressed=vh.key_pressed
local function recoveryHeld()
    return vh.key_down and vh.key_down("0x11") and vh.key_down("0x10")
end
local function readSaved()
    if not vh.store then return nil end
    local ok,s=pcall(function()
        local value=vh.store.get("bindings")
        if type(value)=="table" then return value end
        return vh.store.get("settings")
    end)
    if ok then return s end
end
local function saveBindings(value)
    if not vh.store then return false end
    vh.store.set("bindings",value)
    return true
end
-- Standalone keyboard-driven menu. Both editions embed the same controller.
-- F9 is the default; Ctrl+Shift+F9 is a fixed recovery shortcut.
local keys, allowed = {}, {}
local function add(k) keys[#keys+1]=k; allowed[k]=true end
for n=1,24 do add("F"..n) end
for n=65,90 do add(string.char(n)) end
for n=0,9 do add(tostring(n)); add("NUMPAD"..n) end
for _,k in ipairs({"PAGEUP","PAGEDOWN","HOME","END"}) do add(k) end
local function readBindings(saved)
    saved=type(saved)=="table" and saved or {}
    local used={}
    local function pick(value,default)
        if allowed[value] and not used[value] then used[value]=true; return value end
        if not used[default] then used[default]=true; return default end
        for _,k in ipairs({"PAGEUP","PAGEDOWN","F7","F8","F9"}) do
            if not used[k] then used[k]=true; return k end
        end
    end
    -- Preserve old create/remove choices when migrating from 0.2.
    local a=pick(saved.createKey,"F7")
    local b=pick(saved.removeKey,"F8")
    local c=pick(saved.menuKey,"F9")
    return {createKey=a,removeKey=b,menuKey=c}
end
local B=readBindings(readSaved())
local menu={open=false,row=1,capture=nil,message=""}
local fields={[3]="menuKey",[4]="createKey",[5]="removeKey"}
local function commitBindings()
    local ok,result=pcall(saveBindings,{createKey=B.createKey,removeKey=B.removeKey,menuKey=B.menuKey})
    menu.message=ok and result~=false and "Touches sauvegardees." or "Sauvegarde impossible : session uniquement."
end
local function setOpen(open)
    menu.open=open
    menu.capture=nil
    menu.message=""
    if open then menu.row=1 end
end
local function selectKey(k)
    for _,field in ipairs({"menuKey","createKey","removeKey"}) do
        if field~=menu.capture and B[field]==k then
            menu.message="Touche deja utilisee. Choisir une autre."
            return
        end
    end
    B[menu.capture]=k
    menu.capture=nil
    commitBindings()
end
-- Returns a game action, if any. Input is sampled only on the game tick.
-- Never stop camp lifecycle processing merely because the menu is open.
local function menuInput()
    if recoveryHeld() and pressed("F9") then
        setOpen(true)
        menu.message="Acces de secours."
        return nil
    end
    if not menu.open then
        if pressed(B.menuKey) then setOpen(true)
        elseif pressed(B.removeKey) then return "remove"
        elseif pressed(B.createKey) then return "create" end
        return nil
    end
    if menu.capture then
        if pressed("ESCAPE") then menu.capture=nil; menu.message="Modification annulee."; return nil end
        for _,k in ipairs(keys) do
            if pressed(k) then selectKey(k); return nil end
        end
        return nil
    end
    if pressed(B.menuKey) or pressed("ESCAPE") then setOpen(false); return nil end
    if pressed("UP") then menu.row=(menu.row+5)%7+1
    elseif pressed("DOWN") then menu.row=menu.row%7+1
    elseif pressed("ENTER") then
        if menu.row==1 then setOpen(false); return "create"
        elseif menu.row==2 then setOpen(false); return "remove"
        elseif fields[menu.row] then menu.capture=fields[menu.row]; menu.message=""
        elseif menu.row==6 then B=readBindings(nil); commitBindings()
        elseif menu.row==7 then setOpen(false) end
    end
    return nil
end
local function menuRows()
    return {
        "Installer le feu",
        "Retirer le feu",
        "Ouvrir / fermer    ["..B.menuKey.."]",
        "Installer (raccourci)    ["..B.createKey.."]",
        "Retirer (raccourci)    ["..B.removeKey.."]",
        "Reinitialiser les touches",
        "Fermer le menu",
    }
end
local function menuHint()
    if menu.capture then return "Appuyer sur une touche | Echap : annuler" end
    return "Fleches : naviguer | Entree : choisir | Echap : fermer"
end
local menuSupported=vh.draw and vh.draw.rect and vh.draw.text
local function hud()
    if not menu.open or not menuSupported then return end
    if vh.block_input then vh.block_input("keyboard") end
    local width,height=0.36,0.44
    local x,y=(1-width)/2,(1-height)/2
    local rowH=0.043
    vh.draw.rect(x,y,width,height,0x0E1418F5)
    vh.draw.rect(x,y,width,0.004,0xFA8038FF)
    vh.draw.text("LEONIDA CAMPFIRE",x+0.016,y+0.012,0.026,0xFFAF59FF)
    vh.draw.text(camp and ("Camp : "..camp.phase) or "Camp : inactif",x+0.016,y+0.046,0.018,0xC2D3DBFF)
    for i,label in ipairs(menuRows()) do
        local ry=y+0.076+(i-1)*rowH
        if menu.row==i then vh.draw.rect(x+0.008,ry,width-0.016,rowH-0.003,0x42291AFF) end
        vh.draw.text((menu.row==i and "> " or "  ")..label,x+0.016,ry+0.008,0.02,0xFFFFFFFF)
    end
    vh.draw.text(menuHint(),x+0.016,y+height-0.055,0.015,0xD9E1E5FF)
    vh.draw.text(menu.message~="" and menu.message or "Secours : Ctrl + Maj + F9",x+0.016,y+height-0.028,0.015,0xFFAF59FF)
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
    local action
    if menuSupported then
        action=menuInput()
        hud()
    else
        if pressed(B.removeKey) then action="remove" elseif pressed(B.createKey) then action="create" end
    end
    if action=="remove" then clear(); return end
    if action=="create" and not camp then begin() end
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
        say("Feu allume. "..B.removeKey.." pour eteindre.")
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
        if not cleaned then say("Nettoyage incomplet : reessayer "..B.removeKey..".") end
    else errorShown=false end
end)
vh.on_unload(function() pcall(clear) end)
say("v0.3.0 charge | menu "..B.menuKey.." | "..B.createKey.." installer | "..B.removeKey.." retirer | solo")
if not menuSupported then say("HUD indisponible : raccourcis directs uniquement.") end
