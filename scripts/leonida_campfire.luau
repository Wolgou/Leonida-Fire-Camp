-- Leonida Campfire 0.1.0 | VISE Luau | GTA VI 1.0.2.1 offline
-- Source only. See README_FR.md before installing.
local CFG = {
    createKey = "F7", removeKey = "F8",
    distance = 3.0, cleanupDistance = 70.0,
    groundTimeout = 2.5, assetTimeout = 8.0, spawnTimeout = 12.0,
    maxSlope = 0.85, maxGroundDelta = 2.0,
    pit = "prop_am_firepit_01a",
    logs = "prop_am_firewood_pile_01a",
    asset = "ent_core_amb", effect = "ent_amb_fire_campfire",
    effectScale = 1.0, effectHeight = 0.45,
    lightRange = 7.0, lightIntensity = 3.0,
}

local camp = nil
local warned = false
local function log(msg) vise.log("[Campfire] " .. msg) end
-- Keyboard settings persisted by VISE; menu uses a list of supported keys.
local keys = {"F7","F8"}
for n=1,12 do if n~=7 and n~=8 then table.insert(keys,"F"..n) end end
for n=65,90 do table.insert(keys,string.char(n)) end
for n=0,9 do table.insert(keys,"NUMPAD"..n) end
local function allowed(k) for _,v in ipairs(keys) do if v==k then return true end end return false end
if vise.storage then
    local a,b=vise.storage.get("createKey"),vise.storage.get("removeKey")
    if allowed(a) and allowed(b) and a~=b then CFG.createKey,CFG.removeKey=a,b end
end
local function nextKey(k,other)
    local idx=1
    for i,v in ipairs(keys) do if v==k then idx=i end end
    repeat idx=idx%#keys+1 until keys[idx]~=other
    return keys[idx]
end
if vise.ui and vise.ui.on_menu then
    vise.ui.on_menu(function()
        local changed=false
        if vise.ui.button("Installer : "..CFG.createKey.." (suivante)") then
            CFG.createKey=nextKey(CFG.createKey,CFG.removeKey); changed=true
        end
        if vise.ui.button("Retirer : "..CFG.removeKey.." (suivante)") then
            CFG.removeKey=nextKey(CFG.removeKey,CFG.createKey); changed=true
        end
        if vise.ui.button("Touches par defaut (F7/F8)") then
            CFG.createKey,CFG.removeKey="F7","F8"; changed=true
        end
        if changed and vise.storage then
            vise.storage.set("createKey",CFG.createKey)
            vise.storage.set("removeKey",CFG.removeKey)
        end
    end)
end
local function valid(h) return h ~= nil and vise.native.handle_valid(h) end
local function exists(h)
    return valid(h) and vise.native.call("ENTITY::DOES_ENTITY_EXIST", "h->b", h)
end
local function signed32(n)
    if n >= 2147483648 then return n - 4294967296 end
    return n
end
local function absDistance(x,y,z, a,b,c)
    return math.sqrt((x-a)^2 + (y-b)^2 + (z-c)^2)
end
local function player()
    local h = vise.native.call("PLAYER::PLAYER_PED_ID", "->h")
    if not exists(h) then return nil end
    return h
end
local function unsuitable(h)
    return vise.native.call("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", h, false,false,false)
        or vise.native.call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h, true)
        or vise.native.call("ENTITY::IS_ENTITY_IN_WATER", "h->b", h)
end
local function ground(x,y,z)
    vise.native.call("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", x,y,z)
    if not vise.native.call("ENTITY::HAS_COLLISION_LOADED_AROUND_POSITION", "v3->b", x,y,z) then return nil end
    local outZ, normal = buffer.create(4), buffer.create(16)
    if not vise.native.call("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b",
        x,y,z+1.5, outZ,normal) then return nil end
    local gz, nz = buffer.readf32(outZ,0), buffer.readf32(normal,8)
    if gz ~= gz or nz ~= nz or math.abs(gz-z) > CFG.maxGroundDelta or nz < CFG.maxSlope then return nil end
    return gz
end
local function deleteOwned(h)
    if exists(h) then
        vise.native.call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h,true,true)
        vise.native.call("ENTITY::DELETE_ENTITY", "buf->", buffer.fromstring(h))
    end
end
local function stopVisual(c)
    if c.fx then
        vise.native.call("GRAPHICS::STOP_PARTICLE_FX_LOOPED", "i32->", c.fx)
        c.fx = nil
    end
end
local function requestCleanup(reason)
    if not camp then return end
    if camp.phase ~= "cleanup" then
        camp.phase = "cleanup"
        log("Extinction : " .. reason)
    end
end
-- Each request ID belongs to this mod, never search/delete nearby world props.
local function poll(c)
    if not c.req then return true end
    local status, h = vise.native.call("VISE::_CREATE_RESULT", "u32->i32,h", c.req)
    if status == 1 then return false end
    if status == 2 and valid(h) then
        c.entities[#c.entities+1] = h
    end
    vise.native.call("VISE::_CREATE_RELEASE", "u32->", c.req)
    c.req = nil
    return true, status == 2 and valid(h)
end
local function clean(c)
    stopVisual(c)
    -- If the player cancels while a spawn is pending, wait for the exact handle.
    local done = poll(c)
    for i = #c.entities,1,-1 do
        deleteOwned(c.entities[i])
        table.remove(c.entities,i)
    end
    if not done then return end
    if c.assetRequested then
        vise.native.call("STREAMING::REMOVE_NAMED_PTFX_ASSET", "u32->", c.asset)
        c.assetRequested = false
    end
    camp = nil
    log("Camp nettoye.")
end
local function begin()
    if camp then return end
    -- Tracked creation is a VISE extension. Fail closed on incompatible loaders.
    if not vise.native.resolve("VISE::_CREATE_OBJECT_TRACKED")
        or not vise.native.resolve("VISE::_CREATE_RESULT")
        or not vise.native.resolve("VISE::_CREATE_RELEASE")
        or not vise.native.resolve("GRAPHICS::_START_PTFX_LOOPED_AT_COORD") then
        log("API de creation suivie/PTFX indisponible : VISE compatible requis.")
        return
    end
    local h = player()
    if not h or unsuitable(h) then log("Choisir un endroit sec, a pied."); return end
    local x,y,z = vise.native.call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", h,0,CFG.distance,0)
    local lx,ly,lz = vise.native.call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", h,0.9,CFG.distance,0)
    local pit, logs = vise.mm3_64(CFG.pit), vise.mm3_64(CFG.logs)
    if not vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE", "u64->b", pit)
        or not vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE", "u64->b", logs) then
        log("Modele absent du jeu (voir configuration)."); return
    end
    camp = {phase="ground", elapsed=0, x=x,y=y,z=z,lx=lx,ly=ly,lz=lz,
        models={pit,logs}, entities={}, index=1, asset=vise.joaat(CFG.asset), owner=h}
    log("Recherche d'un sol stable...")
end
local function step(dt)
    if not vise.native.available() then return end
    if vise.input.just_pressed(CFG.removeKey) then requestCleanup(CFG.removeKey)
    elseif vise.input.just_pressed(CFG.createKey) and not camp then begin() end
    local c = camp
    if not c then return end
    if c.phase == "cleanup" then clean(c); return end
    c.elapsed = c.elapsed + math.min(math.max(dt,0),1)
    local h = player()
    if not h or h ~= c.owner then requestCleanup("joueur change"); return end
    local px,py,pz = vise.native.call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h,true)
    if absDistance(px,py,pz,c.x,c.y,c.z) > CFG.cleanupDistance
        or vise.native.call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h,true) then
        requestCleanup("distance ou joueur mort"); return
    end
    if c.phase == "ground" then
        local gz = ground(c.x,c.y,c.z)
        local lz = ground(c.lx,c.ly,c.lz)
        if gz and lz and math.abs(gz-lz) < 0.65 then
            c.z,c.lz = gz,lz
            c.assetRequested = true
            vise.native.call("STREAMING::REQUEST_NAMED_PTFX_ASSET", "u32->", c.asset)
            c.phase,c.elapsed = "asset",0
        elseif c.elapsed > CFG.groundTimeout then requestCleanup("sol non trouve ou pente") end
    elseif c.phase == "asset" then
        if vise.native.call("STREAMING::HAS_NAMED_PTFX_ASSET_LOADED", "u32->b", c.asset) then
            c.phase,c.elapsed = "spawn",0
        elseif c.elapsed > CFG.assetTimeout then requestCleanup("dictionnaire PTFX non charge") end
    elseif c.phase == "spawn" then
        if not c.req then
            local x,y,z = c.x,c.y,c.z
            if c.index == 2 then x,y,z = c.lx,c.ly,c.lz end
            local req = vise.native.call("VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32",
                c.models[c.index], x,y,z+0.15,false)
            if not req or req == 0 then requestCleanup("creation refusee"); return end
            c.req,c.elapsed = req,0
        else
            local done, success = poll(c)
            if not done then
                if c.elapsed > CFG.spawnTimeout then requestCleanup("creation trop lente") end
                return
            end
            if not success then requestCleanup("creation echouee"); return end
            local ent = c.entities[#c.entities]
            if not exists(ent) then requestCleanup("objet disparu"); return end
            vise.native.call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", ent,true,true)
            if not vise.native.call("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY", "h,b->b", ent,false)
                or vise.native.call("ENTITY::IS_ENTITY_IN_WATER", "h->b", ent) then
                requestCleanup("placement refuse ou dans l'eau"); return
            end
            vise.native.call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ent,true)
            c.index = c.index + 1
            if c.index > #c.models then c.phase,c.elapsed = "ignite",0 end
        end
    elseif c.phase == "ignite" then
        vise.native.call("GRAPHICS::USE_PARTICLE_FX_ASSET", "i32->", signed32(c.asset))
        local fx = vise.native.call("GRAPHICS::_START_PTFX_LOOPED_AT_COORD",
            "i32,v3,v3,f32,b,b,b,b,i32->i32", signed32(vise.joaat(CFG.effect)),
            c.x,c.y,c.z+CFG.effectHeight,0,0,0,CFG.effectScale,false,false,false,false,0)
        if not fx or fx == 0 or fx == -1 then requestCleanup("PTFX refuse"); return end
        c.fx,c.phase,c.elapsed = fx,"active",0
        log("Feu allume. "..CFG.removeKey.." pour eteindre.")
    elseif c.phase == "active" then
        for _, ent in ipairs(c.entities) do
            if not exists(ent) then requestCleanup("objet disparu"); return end
        end
        if not vise.native.call("GRAPHICS::DOES_PARTICLE_FX_LOOPED_EXIST", "i32->b", c.fx) then
            requestCleanup("effet disparu"); return
        end
        local flicker = 0.9 + 0.08*math.sin(c.elapsed*13) + 0.04*math.sin(c.elapsed*29)
        vise.native.call("GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->",
            c.x,c.y,c.z+CFG.effectHeight,255,124,49,CFG.lightRange,CFG.lightIntensity*flicker)
    end
end
vise.on_tick(function(dt)
    local ok, err = pcall(step, dt)
    if not ok then
        if not warned then log("Erreur native : " .. tostring(err)); warned = true end
        requestCleanup("erreur native")
    else
        warned = false
    end
end)
vise.on_unload(function(reason)
    if not camp then return end
    if reason == "shutdown" or not vise.native.available() then
        log("Arret hote : nettoyage natif non garanti. Utiliser F8 avant de quitter.")
        return
    end
    local c = camp
    local ok, err = pcall(clean,c)
    if c.req then
        -- No more ticks after unload; pending requests have no cancellation primitive.
        pcall(function() vise.native.call("VISE::_CREATE_RELEASE", "u32->", c.req) end)
        log("Creation encore en attente au rechargement : un objet peut subsister.")
    end
    if not ok then log("Nettoyage incomplet : " .. tostring(err)) end
end)
log("v0.2.0 charge | "..CFG.createKey.." installer | "..CFG.removeKey.." retirer | solo")
