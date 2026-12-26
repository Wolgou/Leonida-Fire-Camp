-- Leonida Campfire 0.6.0 | VISE Luau | GTA VI 1.0.2.1 offline
-- Source only. See README_FR.md before installing.
local CFG = {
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
local rest = nil
local padMenu={open=false,row=1}
local nearCamp=false
local guest=nil
local SLEEP_HASH=0xCCB80502 -- lying_ground_facedown_sleep, VISE scenario catalogue
local SIT_HASH=0x74A70E3A -- sit_ground
local guestModels={lucia="player_lucia",jason="player_jason"}
local function padPressed(k)
    return vise.input.pad_just_pressed and vise.input.pad_just_pressed(k)
end
local function padHeld(k)
    return vise.input.pad_is_down and vise.input.pad_is_down(k)
end
local sleepHours = {1,3,6,8}
local sleepIndex = 3
local pendingMenuAction = nil
local warned = false
local function log(msg) vise.log("[Campfire] " .. msg) end
local pressed=vise.input.just_pressed
local function recoveryHeld()
    return vise.input.is_down and vise.input.is_down("CTRL") and vise.input.is_down("SHIFT")
end
local function readSaved()
    if not vise.storage then return nil end
    local ok,s=pcall(function()
        local value=vise.storage.get("bindings")
        if type(value)=="table" then return value end
        return {createKey=vise.storage.get("createKey"),removeKey=vise.storage.get("removeKey")}
    end)
    if ok then return s end
end
local function saveBindings(value)
    if not vise.storage then return false end
    return vise.storage.set("bindings",value)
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
    return {createKey=a,removeKey=b,menuKey=c,hotkeys=saved.hotkeys~=false}
end
local B=readBindings(readSaved())
local menu={open=false,row=1,capture=nil,message=""}
local fields={[3]="menuKey",[4]="createKey",[5]="removeKey"}
local function commitBindings()
    local ok,result=pcall(saveBindings,{createKey=B.createKey,removeKey=B.removeKey,menuKey=B.menuKey,hotkeys=B.hotkeys})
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
        if not B.hotkeys then return nil end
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
    if pressed("UP") then menu.row=(menu.row+6)%8+1
    elseif pressed("DOWN") then menu.row=menu.row%8+1
    elseif menu.row==7 and pressed("LEFT") then sleepIndex=(sleepIndex+2)%4+1
    elseif menu.row==7 and pressed("RIGHT") then sleepIndex=sleepIndex%4+1
    elseif pressed("ENTER") then
        if menu.row==1 then setOpen(false); return "create"
        elseif menu.row==2 then setOpen(false); return "remove"
        elseif fields[menu.row] then menu.capture=fields[menu.row]; menu.message=""
        elseif menu.row==6 then B=readBindings(nil); commitBindings()
        elseif menu.row==7 then setOpen(false); return "sleep:"..sleepHours[sleepIndex]
        elseif menu.row==8 then setOpen(false) end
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
        "Dormir "..sleepHours[sleepIndex].." h  < >",
        "Fermer le menu",
    }
end
local function menuHint()
    if menu.capture then return "Appuyer sur une touche | Echap : annuler" end
    return "Fleches : naviguer | Entree : choisir | Echap : fermer"
end
-- Render on the always-on HUD layer; no VISE trainer/overlay menu is required.
local function padRows()
    return {"Dormir "..sleepHours[sleepIndex].." h  < >","Inviter Lucia (invite temporaire)",
        "Inviter Jason (invite temporaire)","Renvoyer l'invite","Retirer le feu","Fermer"}
end
local function hud()
    if not menu.open and not rest and not nearCamp then return end
    local w,h=vise.ui.viewport_size()
    if not w or not h or w<1 or h<1 then return end
    if rest then
        local alpha=rest.phase=="out" and math.min(1,rest.elapsed/0.5) or 0
        if rest.phase=="in" then alpha=1-math.min(1,rest.elapsed/0.5) end
        if alpha>0 then vise.ui.draw_rect(0,0,w,h,0,0,0,alpha) end
        if alpha>0.5 then vise.ui.draw_text(w/2-70,h/2,"Repos au camp...",1,1,1,1)
        elseif rest.phase=="anim" then vise.ui.draw_text(w*0.36,h*0.89,"Repos : B / Cercle pour annuler",1,1,1,1) end
        return
    end
    if not menu.open then
        if not padMenu.open then
            if vise.input.pad_connected and vise.input.pad_connected() then
                vise.ui.draw_rect(w*0.29,h*0.86,w*0.42,36,0.055,0.075,0.09,0.9)
                vise.ui.draw_text(w*0.30,h*0.87,"Feu de camp : LB / L1 + Bas",1,0.78,0.48,1)
            end
            return
        end
        local rows=padRows()
        local x,y,wid,hei=w*0.27,h*0.25,w*0.46,math.min(355,h*0.55)
        vise.ui.draw_rect(x,y,wid,hei,0.055,0.075,0.09,0.97)
        vise.ui.draw_text(x+14,y+12,"LEONIDA CAMPFIRE",1,0.68,0.35,1)
        local rh=(hei-72)/#rows
        for i,label in ipairs(rows) do
            local ry=y+38+(i-1)*rh
            if i==padMenu.row then vise.ui.draw_rect(x+6,ry,wid-12,rh-2,0.26,0.16,0.10,1) end
            vise.ui.draw_text(x+14,ry+5,label,1,1,1,1)
        end
        vise.ui.draw_text(x+14,y+hei-26,"A / Croix : choisir | B / Cercle : fermer",0.85,0.88,0.9,1)
        return
    end
    local width=math.min(560,w*0.92)
    local height=math.min(430,h*0.9)
    local x,y=(w-width)/2,(h-height)/2
    local pad=math.min(18,width*0.035)
    local rowH=(height-110)/8
    if rowH<16 then return end
    local function rect(a,b,c,d,r,g,bl,alpha) vise.ui.draw_rect(a,b,c,d,r,g,bl,alpha) end
    local function text(a,b,s,r,g,bl) vise.ui.draw_text(a,b,s,r,g,bl,1) end
    rect(x,y,width,height,0.055,0.075,0.09,0.96)
    rect(x,y,width,4,0.98,0.50,0.22,1)
    text(x+pad,y+14,"LEONIDA CAMPFIRE",1,0.68,0.35)
    text(x+pad,y+36,camp and ("Camp : "..camp.phase) or "Camp : inactif",0.76,0.83,0.86)
    for i,label in ipairs(menuRows()) do
        local ry=y+58+(i-1)*rowH
        if menu.row==i then rect(x+pad/2,ry,width-pad,rowH-3,0.26,0.16,0.10,1) end
        text(x+pad,ry+math.max(2,(rowH-16)/2),(menu.row==i and "> " or "  ")..label,1,1,1)
    end
    text(x+pad,y+height-44,menuHint(),0.85,0.88,0.9)
    text(x+pad,y+height-23,menu.message~="" and menu.message or "Secours : Ctrl + Maj + F9",1,0.68,0.35)
end
local menuSupported=vise.ui and vise.ui.on_hud and vise.ui.viewport_size and vise.ui.draw_rect and vise.ui.draw_text
if menuSupported then vise.ui.on_hud(hud) end
-- Official VISE menu extension. No direct file writes, no external dependency
-- other than the menu_bridge module already shipped with VISE.
local bridge, page
local syncElapsed=0
local function initNativeMenu()
    if not vise.menu or not vise.menu.sync or not vise.menu.poll_cmd then return false end
    local helper=require("menu_bridge")
    bridge=helper.new()
    page=bridge:add_menu("leonida_campfire", "Leonida Campfire", "Feu de camp et repos en mode histoire.")
    local function action(id,label,description,command)
        page:add_action(id,label,description,function() pendingMenuAction=command end)
    end
    action("create","Installer le feu","Creer le foyer et les buches devant le joueur.","create")
    action("remove","Retirer le feu","Supprimer uniquement le camp de ce mod.","remove")
    for _,hours in ipairs(sleepHours) do
        action("sleep_"..hours,"Dormir "..hours.." h","A moins de 3 m du camp actif, a pied et au sec.","sleep:"..hours)
    end
    action("invite_lucia","Inviter Lucia (temporaire)","Cree une representation temporaire, sans modifier le personnage de l'histoire.","invite:lucia")
    action("invite_jason","Inviter Jason (temporaire)","Cree une representation temporaire, sans modifier le personnage de l'histoire.","invite:jason")
    action("dismiss","Renvoyer l'invite","Retire uniquement le PNJ cree par ce mod.","dismiss")
    page:add_toggle("hotkeys","Raccourcis clavier","Desactiver pour eviter les conflits. Ctrl+Maj+F9 reste disponible.",B.hotkeys,function(on)
        B.hotkeys=on
        commitBindings()
        if not on then setOpen(false) end
    end)
    action("standalone","Configurer les touches / menu independant","Fermer VISE ensuite pour voir le menu HUD.","standalone")
    action("reset","Reinitialiser les touches","Remettre F9/F7/F8 et activer les raccourcis.","reset")
    return bridge:sync(true)
end
local function nativeMenuTick(dt)
    if not bridge or not page then return end
    bridge:poll()
    page:set_toggle("hotkeys",B.hotkeys)
    page:set_label("standalone","Menu independant / touches ["..B.menuKey.."]")
    syncElapsed=syncElapsed+math.min(math.max(dt,0),1)
    if bridge:is_dirty() and syncElapsed>=0.25 then
        syncElapsed=0
        bridge:sync(false)
    end
end
local nativeMenuOk,nativeMenuResult=pcall(initNativeMenu)
if nativeMenuOk and nativeMenuResult then
    log("Menu VISE enregistre : Extensions & Custom Menus > Leonida Campfire")
else
    bridge,page=nil,nil
    -- Avoid locking the user out when the VISE extension is absent.
    B.hotkeys=true
    log("Menu VISE indisponible : menu independant et raccourcis actifs.")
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
local stopRest
local function requestCleanup(reason)
    if stopRest then stopRest() else rest=nil end
    nearCamp=false; padMenu.open=false
    if guest then guest.dismiss=true end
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
local function guestTick(dt)
    local g=guest
    if not g then return true end
    g.elapsed=g.elapsed+math.min(math.max(dt,0),1)
    if g.req then
        local status,h=vise.native.call("VISE::_CREATE_RESULT","u32->i32,h",g.req)
        if status==1 then
            if g.elapsed>CFG.spawnTimeout then g.dismiss=true end
            return false
        end
        vise.native.call("VISE::_CREATE_RELEASE","u32->",g.req)
        g.req=nil
        if status~=2 or not valid(h) then guest=nil; log("Invitation refusee."); return true end
        g.handle=h; g.elapsed=0
        -- Never mutate or delete a playable/persistent story actor even if the host returns one.
        if not exists(h) or h==player() or vise.native.call("PED::IS_PED_A_PLAYER","h->b",h)
            or valid(vise.native.call("PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","h->h",h)) then
            guest=nil; log("Invitation abandonnee : acteur non garanti temporaire."); return true
        end
        if not g.dismiss and not unsuitable(h) then
            vise.native.call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",h,SIT_HASH,120000,true,0,-1.0,false)
            g.sitting=true
            log("Invite temporaire installe : "..g.name)
        else g.dismiss=true end
    end
    if g.handle then
        if not exists(g.handle) then guest=nil; return true end
        if g.handle==player() or vise.native.call("PED::IS_PED_A_PLAYER","h->b",g.handle)
            or valid(vise.native.call("PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","h->h",g.handle)) then
            guest=nil; log("Invite devenu personnage protege : aucune suppression."); return true
        end
        if g.dismiss or unsuitable(g.handle) or g.elapsed>120 then
            deleteOwned(g.handle)
            if not exists(g.handle) then guest=nil; return true end
            return false
        end
    end
    return guest==nil
end
local function clean(c)
    stopVisual(c)
    local guestDone=true
    if guest then guest.dismiss=true; guestDone=guestTick(0) end
    -- If the player cancels while a spawn is pending, wait for the exact handle.
    local done = poll(c)
    for i = #c.entities,1,-1 do
        deleteOwned(c.entities[i])
        table.remove(c.entities,i)
    end
    if not done or not guestDone then return end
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
local function canInteract()
    if not camp or camp.phase~="active" then return false end
    if not vise.native.resolve("CAMERA::IS_SCREEN_FADED_IN") or not vise.native.resolve("ANIMSCENE::_IS_CUTSCENE_PLAYING") then return false end
    local h=player()
    if not h or h~=camp.owner or unsuitable(h) then return false end
    local x,y,z=vise.native.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    return absDistance(x,y,z,camp.x,camp.y,camp.z)<=3
        and vise.native.call("CAMERA::IS_SCREEN_FADED_IN","->b")
        and not vise.native.call("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")
end
local function canRest()
    return canInteract() and vise.native.resolve("CLOCK::ADD_TO_CLOCK_TIME")
end
local function scenarioIs(h,hash)
    return exists(h) and vise.native.call("PED::IS_PED_USING_SCENARIO_HASH","h,u32->b",h,hash)
end
stopRest=function()
    local r=rest
    rest=nil
    if not r or not r.actor or not vise.native.available() then return end
    -- Clear only our exact scenario, and never during a cutscene or on another player.
    pcall(function()
        if player()==r.actor and not unsuitable(r.actor)
            and not vise.native.call("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")
            and scenarioIs(r.actor,SLEEP_HASH) then
            vise.native.call("TASK::CLEAR_PED_TASKS","h,b->",r.actor,false)
        end
    end)
end
local function beginRest(hours)
    if rest then return end
    if not canRest() then log("Repos refuse : camp actif a moins de 3 m, a pied, hors cinematique et natives compatibles."); return end
    for _,native in ipairs({"TASK::TASK_START_SCENARIO_IN_PLACE_HASH","PED::IS_PED_USING_SCENARIO_HASH","PED::IS_PED_USING_ANY_SCENARIO","TASK::CLEAR_PED_TASKS"}) do
        if not vise.native.resolve(native) then log("Animation de repos indisponible."); return end
    end
    local h=player()
    if vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,false) then log("Terminer l'animation actuelle avant le repos."); return end
    -- Finite scenario means the game can recover even if the host unloads.
    rest={phase="anim",elapsed=0,hours=hours,actor=h,observed=0}
    vise.native.call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",h,SLEEP_HASH,6500,true,0,-1.0,false)
    setOpen(false); padMenu.open=false
end
local function restTick(dt)
    if not rest then return end
    if rest.phase~="in" and (pressed("ESCAPE") or padPressed("B")) then
        stopRest(); log("Repos annule."); return
    end
    local delta=math.min(math.max(dt,0),0.25)
    rest.elapsed=rest.elapsed+delta
    if rest.phase=="in" then if rest.elapsed>=0.5 then rest=nil end; return end
    if not canRest() then stopRest(); log("Repos annule : heure non modifiee."); return end
    local playing=scenarioIs(rest.actor,SLEEP_HASH)
    if rest.phase=="anim" then
        if playing then rest.observed=rest.observed+delta else rest.observed=0 end
        if rest.observed>=1 then rest.phase,rest.elapsed="out",0
        elseif rest.elapsed>=3 then stopRest(); log("Animation refusee : heure non modifiee.") end
        return
    end
    if not playing then stopRest(); log("Animation interrompue : heure non modifiee."); return end
    if rest.elapsed>=0.5 then
        local hours=rest.hours
        vise.native.call("CLOCK::ADD_TO_CLOCK_TIME","i32,i32,i32->",hours,0,0)
        stopRest()
        rest={phase="in",elapsed=0}
        log("Repos termine : "..hours.." h.")
    end
end
local function invite(name)
    if guest or rest or not guestModels[name] or not canInteract() then log("Invitation indisponible : un seul invite, camp proche et actif."); return end
    for _,native in ipairs({"VISE::_CREATE_PED_TRACKED","STREAMING::IS_MODEL_A_PED","PED::IS_PED_A_PLAYER",
        "PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","TASK::TASK_START_SCENARIO_IN_PLACE_HASH","ENTITY::GET_ENTITY_MODEL"}) do
        if not vise.native.resolve(native) then log("Invitation : natives indisponibles."); return end
    end
    local model=vise.mm3_64(guestModels[name])
    local h=player()
    local own=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
    if type(own)~="string" or type(model)~="string" or own:lower()==model:lower() then log("Invitation : choisir l'autre personnage."); return end
    if not vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",model)
        or not vise.native.call("STREAMING::IS_MODEL_A_PED","u64->b",model) then
        log("Modele de l'invite non disponible : aucun changement de personnage."); return
    end
    -- Opposite side of the fire from player, no forced story-character spawn.
    local px,py,pz=vise.native.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    local dx,dy=camp.x-px,camp.y-py
    local length=math.sqrt(dx*dx+dy*dy)
    if length<0.7 then log("Reculez du feu avant d'inviter."); return end
    local x,y=camp.x+dx/length*2.0,camp.y+dy/length*2.0
    local z=ground(x,y,camp.z)
    if not z then log("Sol invite non disponible."); return end
    local req=vise.native.call("VISE::_CREATE_PED_TRACKED","u64,v3,f32->u32",model,x,y,z+0.1,0.0)
    if not req or req==0 then log("Invitation refusee par VISE."); return end
    guest={req=req,name=name,elapsed=0}
end
local function padInput()
    if not nearCamp or not vise.input.pad_connected or not vise.input.pad_connected() then padMenu.open=false; return nil end
    if not menuSupported or (vise.ui.available and not vise.ui.available()) then padMenu.open=false; return nil end
    if not padMenu.open then
        if padHeld("LB") and padPressed("DPAD_DOWN") then padMenu.open=true; padMenu.row=1; setOpen(false) end
        return nil
    end
    if padPressed("B") then padMenu.open=false; return nil end
    if padPressed("DPAD_UP") then padMenu.row=(padMenu.row+4)%6+1
    elseif padPressed("DPAD_DOWN") then padMenu.row=padMenu.row%6+1
    elseif padMenu.row==1 and padPressed("DPAD_LEFT") then sleepIndex=(sleepIndex+2)%4+1
    elseif padMenu.row==1 and padPressed("DPAD_RIGHT") then sleepIndex=sleepIndex%4+1
    elseif padPressed("A") then
        padMenu.open=false
        return ({"sleep:"..sleepHours[sleepIndex],"invite:lucia","invite:jason","dismiss","remove","close"})[padMenu.row]
    end
end
local function step(dt)
    local ok,err=pcall(nativeMenuTick,dt)
    if not ok then
        bridge,page=nil,nil
        B.hotkeys=true
        log("Menu VISE indisponible : "..tostring(err))
    end
    local action=pendingMenuAction
    pendingMenuAction=nil
    if not vise.native.available() then nearCamp=false; padMenu.open=false; stopRest(); return end
    nearCamp=canInteract()
    if not action and not rest then
        action=padInput()
    end
    if not action and not rest and not padMenu.open then
        if menuSupported and (not vise.ui.available or vise.ui.available()) then action=menuInput()
        else
            if menu.open then setOpen(false) end
            if B.hotkeys then
                if pressed(B.removeKey) then action="remove" elseif pressed(B.createKey) then action="create" end
            end
        end
    end
    if action=="standalone" then
        if menuSupported then setOpen(true) else log("HUD indisponible.") end
    elseif action=="reset" then B=readBindings(nil); commitBindings() end
    if action=="remove" then requestCleanup("retrait")
    elseif action=="create" and not camp then begin()
    elseif action=="dismiss" and guest then guest.dismiss=true
    elseif action=="invite:lucia" then invite("lucia")
    elseif action=="invite:jason" then invite("jason")
    elseif action and not rest then
        local hours=tonumber(action:match("^sleep:(%d+)$"))
        if hours==1 or hours==3 or hours==6 or hours==8 then beginRest(hours) end
    end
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
        log("Feu allume. "..B.removeKey.." pour eteindre.")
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
        restTick(dt)
        if guest then guestTick(dt) end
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
        log("Arret hote : nettoyage natif non garanti. Utiliser "..B.removeKey.." avant de quitter.")
        return
    end
    stopRest()
    local c = camp
    local ok, err = pcall(clean,c)
    if guest and guest.req then
        pcall(function() vise.native.call("VISE::_CREATE_RELEASE","u32->",guest.req) end)
        log("Invitation encore en attente au rechargement : un invite peut subsister.")
    end
    if c.req then
        -- No more ticks after unload; pending requests have no cancellation primitive.
        pcall(function() vise.native.call("VISE::_CREATE_RELEASE", "u32->", c.req) end)
        log("Creation encore en attente au rechargement : un objet peut subsister.")
    end
    if not ok then log("Nettoyage incomplet : " .. tostring(err)) end
end)
log("v0.6.0 charge | menu "..B.menuKey.." | "..B.createKey.." installer | "..B.removeKey.." retirer | solo")
if not menuSupported then log("HUD indisponible : raccourcis directs uniquement.") end
