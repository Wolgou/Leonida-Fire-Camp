-- Leonida Campfire 0.7.0 | VISE Luau | GTA VI 1.0.2.1 offline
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
local nearCamp=false
local guest=nil
local SLEEP_HASH=0xCCB80502 -- lying_ground_facedown_sleep, VISE scenario catalogue
local SIT_HASH=0x74A70E3A -- sit_ground
-- Actual 64-bit model keys, not protagonist PERSCHAR identities.
-- Kerosene research: player_story000_00 (Lucia) / _01 (Jason).
local guestModels={
    lucia={name="player_story000_00",key="0x6B13B6B43F959856",character=0xD058819F}, -- vise-validate: model-hash
    jason={name="player_story000_01",key="0xFBF1DAE41545B75D",character=0x072B3FF4}, -- vise-validate: model-hash
}
-- Raw VISE GameUI bridge; the title itself polls INPUT_CONTEXT_A/X/Y/B.
local context={id=nil,generation=nil,stage="prompt",wait=0,age=0,closing=false,lastError=nil}
local closeContext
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
    return {createKey=a,removeKey=b,menuKey=c,hotkeys=saved.hotkeys~=false,tent=saved.tent==true,gameUI=saved.gameUI~=false}
end
local B=readBindings(readSaved())
local menu={open=false,row=1,capture=nil,message=""}
local fields={[3]="menuKey",[4]="createKey",[5]="removeKey"}
local function commitBindings()
    local ok,result=pcall(saveBindings,{createKey=B.createKey,removeKey=B.removeKey,menuKey=B.menuKey,hotkeys=B.hotkeys,tent=B.tent,gameUI=B.gameUI})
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
local function hud()
    if not menu.open and not rest then return end
    local w,h=vise.ui.viewport_size()
    if not w or not h or w<1 or h<1 then return end
    if rest then
        local alpha=rest.phase=="out" and math.min(1,rest.elapsed/0.5) or 0
        if rest.phase=="in" then alpha=1-math.min(1,rest.elapsed/0.5) end
        if alpha>0 then vise.ui.draw_rect(0,0,w,h,0,0,0,alpha) end
        if alpha>0.5 then vise.ui.draw_text(w/2-70,h/2,"Repos au camp...",1,1,1,1)
        elseif rest.phase=="anim" then vise.ui.draw_text(w*0.36,h*0.89,"Repos : annuler via interaction / Echap",1,1,1,1) end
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
    page:add_toggle("tent","Petite tente au prochain camp","Activer avant de poser le feu. Prevoir du terrain libre a gauche.",B.tent,function(on)
        B.tent=on
        commitBindings()
    end)
    action("remember","Memoriser ma tenue","Une invitation, cette session. Changer ensuite de personnage.","remember")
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
    page:add_toggle("gameui","Interaction native pres du feu","Controle par le jeu, sans raccourci manette.",B.gameUI,function(on)
        B.gameUI=on
        commitBindings()
    end)
    action("diagnostic","Diagnostic : GameUI et invitations","Ecrit les capacites et les modeles dans vise.log.","diagnostic")
    action("reset","Reinitialiser les touches","Remettre F9/F7/F8 et activer les raccourcis.","reset")
    return bridge:sync(true)
end
local function nativeMenuTick(dt)
    if not bridge or not page then return end
    bridge:poll()
    page:set_toggle("hotkeys",B.hotkeys)
    page:set_toggle("tent",B.tent)
    page:set_toggle("gameui",B.gameUI)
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
    nearCamp=false
    if closeContext then closeContext("nettoyage") end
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
local function protectedActor(h)
    if h==player() or vise.native.call("PED::IS_PED_A_PLAYER","h->b",h) then return true end
    local partner=vise.native.call("PLAYER::_GET_PARTNER_PED","->h")
    if valid(partner) and h==partner then return true end
    local record=vise.native.call("PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","h->h",h)
    return valid(record) and vise.native.call("PERSCHAR::_IS_PERSISTENT_CHARACTER_VALID","h->b",record)
end
-- Only collections allocated here are released. A remembered outfit is single-use.
local remembered={}
local function releaseLook(c)
    if c~=nil then
        local ok=pcall(vise.native.call,"MISC::_RELEASE_OUTFIT_COLLECTION","i32->",c)
        if not ok then log("LOOK: liberation impossible.") end
    end
end
local function copyLook(h,model)
    if not exists(h) then return nil end
    local actual=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
    if type(actual)~="string" or actual:upper()~=model:upper() then return nil end
    for _,n in ipairs({"MISC::_REQUEST_OUTFIT_COLLECTION","MISC::_RELEASE_OUTFIT_COLLECTION",
        "MISC::_COPY_PED_OUTFIT_TO_COLLECTION","VISE::_LOAD_OUTFIT_COLLECTION",
        "MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION","MISC::_HAS_OUTFIT_REQUEST_LOADED",
        "INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED"}) do
        if not vise.native.resolve(n) then log("LOOK: API absente "..n); return nil end
    end
    local c=vise.native.call("MISC::_REQUEST_OUTFIT_COLLECTION","->i32")
    if type(c)~="number" or c==-1 then return nil end
    local ok,copied=pcall(vise.native.call,"MISC::_COPY_PED_OUTFIT_TO_COLLECTION","h,i32->b",h,c)
    if ok and copied then return c end
    releaseLook(c)
end
local function rememberLook()
    local h=player()
    if not h then return end
    for name,m in pairs(guestModels) do
        local c=copyLook(h,m.key)
        if c then
            releaseLook(remembered[name])
            remembered[name]=c
            log("LOOK: tenue memorisee pour "..name)
            if page then page:set_label("remember","Tenue memorisee ("..name..") / memoriser a nouveau") end
            return
        end
    end
    log("LOOK: copie impossible.")
end
local function clearLook(g)
    releaseLook(g.look)
    g.look=nil
    g.lookReq=nil
end
local function startLook(g)
    g.look=remembered[g.name]
    remembered[g.name]=nil
    if g.look then
        if page then page:set_label("remember","Memoriser ma tenue") end
    else
        local src=vise.native.call("PLAYER::_GET_PARTNER_PED","->h")
        if src~=g.handle and src~=player() then g.look=copyLook(src,g.model) end
    end
    if not g.look or not vise.native.call("VISE::_LOAD_OUTFIT_COLLECTION","i32->b",g.look) then
        clearLook(g)
        log("LOOK: tenue par defaut. Memoriser la tenue avant de changer de personnage.")
    end
end
local function pollLook(g)
    if g.elapsed>=5 then log("LOOK: delai depasse."); return true end
    g.lookReq=g.lookReq or vise.native.call("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION","i32->h",g.look)
    if not vise.native.call("MISC::_HAS_OUTFIT_REQUEST_LOADED","h->b",g.lookReq) then return false end
    local actual=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",g.handle)
    if type(actual)~="string" or actual:upper()~=g.model:upper() then return true end
    local applied=vise.native.call("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED","h,h,b->b",g.handle,g.lookReq,false)
    log("LOOK: application "..g.name.."="..tostring(applied))
    return true
end
local function guestTick(dt)
    local g=guest
    if not g then return true end
    g.elapsed=g.elapsed+math.min(math.max(dt,0),1)
    if g.req then
        local status,h=vise.native.call("VISE::_CREATE_RESULT","u32->i32,h",g.req)
        if status==1 then
            if g.elapsed>CFG.spawnTimeout and not g.dismiss then g.dismiss=true; log("INVITE_TIMEOUT: requete "..g.req.." ; attente du handle pour nettoyage.") end
            return false
        end
        vise.native.call("VISE::_CREATE_RELEASE","u32->",g.req)
        g.req=nil
        if status~=2 or not valid(h) then guest=nil; log("INVITE_RESULT: etat="..tostring(status).." handle valide="..tostring(valid(h))); return true end
        g.handle=h; g.elapsed=0
        -- Never mutate or delete a playable/persistent story actor even if the host returns one.
        if not exists(h) or protectedActor(h) then
            guest=nil; log("INVITE_PROTECTED: acteur non garanti temporaire ; aucune modification."); return true
        end
        local returnedModel=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        if type(returnedModel)~="string" or returnedModel:upper()~=g.model:upper() then
            guest=nil; log("INVITE_MODEL_MISMATCH: attendu="..g.model.." obtenu="..tostring(returnedModel).."; acteur laisse intact.")
            return true
        end
        if not g.dismiss and not unsuitable(h) then
            if not pcall(startLook,g) then clearLook(g); log("LOOK: copie refusee.") end
            -- Async spawned peds can remain invisible unless explicitly shown.
            vise.native.call("ENTITY::SET_ENTITY_VISIBLE","h,b->",h,true)
            vise.native.call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",h,255,false)
            vise.native.call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",h,SIT_HASH,120000,true,0,-1.0,false)
            g.sitting=true
            log("INVITE_READY: "..g.name.." modele="..g.model.." ; scenario assis demande.")
        else g.dismiss=true end
    end
    if g.handle then
        if not exists(g.handle) then clearLook(g); guest=nil; return true end
        if protectedActor(g.handle) then
            clearLook(g); guest=nil; log("Invite devenu personnage protege : aucune suppression."); return true
        end
        if g.dismiss or unsuitable(g.handle) or g.elapsed>120 then
            clearLook(g)
            local actual=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",g.handle)
            if type(actual)~="string" or actual:upper()~=g.model:upper() then
                guest=nil; log("INVITE_MODEL_MISMATCH: suppression annulee.")
                return true
            end
            deleteOwned(g.handle)
            if not exists(g.handle) then clearLook(g); guest=nil; return true end
            return false
        elseif g.look then
            local ok,done=pcall(pollLook,g)
            if not ok then log("LOOK: erreur "..tostring(done)) end
            if not ok or done then clearLook(g) end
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
    if B.tent then
        local tent=vise.mm3_64("prop_am_camping_tent_s_01a")
        if vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",tent) then
            camp.tx,camp.ty,camp.tz=vise.native.call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS","h,v3->v3",h,-3.5,CFG.distance,0)
            camp.models[3]=tent
        else log("TENT: modele indisponible, feu seul.") end
    end
    log("Recherche d'un sol stable...")
end
local function canInteract()
    if not camp or camp.phase~="active" then return false end
    if not vise.native.resolve("CAMERA::IS_SCREEN_FADED_IN") or not vise.native.resolve("ANIMSCENE::_IS_CUTSCENE_PLAYING") then return false end
    if vise.gameui and type(vise.gameui.mission_flag)=="function" then
        local ok,mission=pcall(vise.gameui.mission_flag)
        if ok and mission==true then return false end
    end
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
    rest={phase="anim",elapsed=0,hours=hours,actor=h,observed=0,started=false}
    vise.native.call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",h,SLEEP_HASH,15000,true,0,-1.0,false)
    setOpen(false)
end
local function restTick(dt)
    if not rest then return end
    if rest.phase~="in" and pressed("ESCAPE") then
        stopRest(); log("Repos annule."); return
    end
    local delta=math.min(math.max(dt,0),0.25)
    rest.elapsed=rest.elapsed+delta
    if rest.phase=="in" then if rest.elapsed>=0.5 then rest=nil end; return end
    if not canRest() then stopRest(); log("Repos annule : heure non modifiee."); return end
    local playing=scenarioIs(rest.actor,SLEEP_HASH)
    if rest.phase=="anim" then
        if playing then
            if not rest.started then rest.started=true; log("SLEEP: scenario detecte, attente de 5 s avant fondu.")
            else rest.observed=rest.observed+delta end
        elseif rest.started then stopRest(); log("SLEEP: interruption avant fondu.") return end
        if rest.observed>=5 then rest.phase,rest.elapsed="out",0
        elseif rest.elapsed>=10 then stopRest(); log("Animation refusee : heure non modifiee.") end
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
local function currentLead()
    if not vise.native.resolve("PLAYER::_GET_PLAYER_CHARACTER_HASH") or not vise.native.resolve("PLAYER::GET_PLAYER_INDEX") then return nil end
    local idx=vise.native.call("PLAYER::GET_PLAYER_INDEX","->i32")
    if type(idx)~="number" or idx<0 then return nil end
    local hash=vise.native.call("PLAYER::_GET_PLAYER_CHARACTER_HASH","i32->u32",idx)
    for name,model in pairs(guestModels) do if hash==model.character then return name end end
    return nil
end
local inviteNatives={"VISE::_CREATE_PED_TRACKED","VISE::_CREATE_RESULT","VISE::_CREATE_RELEASE",
    "STREAMING::IS_MODEL_IN_CDIMAGE","STREAMING::IS_MODEL_A_PED","PED::IS_PED_A_PLAYER",
    "PLAYER::_GET_PARTNER_PED","PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","PERSCHAR::_IS_PERSISTENT_CHARACTER_VALID",
    "TASK::TASK_START_SCENARIO_IN_PLACE_HASH","ENTITY::GET_ENTITY_MODEL","ENTITY::SET_ENTITY_VISIBLE","ENTITY::SET_ENTITY_ALPHA"}
local function invite(name)
    if guest then log("INVITE_BUSY: renvoyer l'invite actuel."); return end
    if rest or not guestModels[name] or not canInteract() then log("INVITE_CONTEXT: camp actif, a moins de 3 m, a pied, hors cinematique/mission."); return end
    for _,native in ipairs(inviteNatives) do
        if not vise.native.resolve(native) then log("INVITE_API_MISSING: "..native); return end
    end
    local model=guestModels[name].key
    local h=player()
    local own=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
    local lead=currentLead()
    log("INVITE_CHECK: nom="..name.." model="..model.." lead="..tostring(lead).." joueur="..tostring(own))
    if lead==name or (type(own)=="string" and own:upper()==model:upper()) then
        log("INVITE_SELF: choisir l'autre personnage."); return
    end
    if not lead and type(own)~="string" then log("INVITE_ID_UNKNOWN: identite du joueur non verifiable."); return end
    local present=vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",model)
    local isPed=vise.native.call("STREAMING::IS_MODEL_A_PED","u64->b",model)
    log("INVITE_MODEL: cdimage="..tostring(present).." ped="..tostring(isPed))
    if not present or not isPed then log("INVITE_MODEL_UNAVAILABLE: "..model); return end
    local px,py,pz=vise.native.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    local dx,dy=camp.x-px,camp.y-py
    local length=math.sqrt(dx*dx+dy*dy)
    if length<0.7 then log("INVITE_POSITION: reculez du feu."); return end
    local x,y=camp.x+dx/length*2.0,camp.y+dy/length*2.0
    local z=ground(x,y,camp.z)
    if not z then log("INVITE_GROUND: sol non disponible."); return end
    local req=vise.native.call("VISE::_CREATE_PED_TRACKED","u64,v3,f32->u32",model,x,y,z+0.1,0.0)
    log("INVITE_REQUEST: "..tostring(req))
    if not req or req==0 then log("INVITE_REFUSED: demande VISE refusee, verifier version/chargeur et vise.log."); return end
    guest={req=req,name=name,model=model,elapsed=0}
end

-- GameUI groups are native title prompts. A positive slot (1-based)
-- consumes the group. 0 means no selection; false/nil with a reason is an error.
-- No keyboard/mouse/manette backend is needed for contextual interaction.
local function uiAvailable()
    local ui=vise.gameui
    if not ui or type(ui.group)~="function" or type(ui.group_poll)~="function" or type(ui.group_close)~="function" then return nil,"API group absente" end
    if type(ui.available)=="function" then
        local ok,available=pcall(ui.available)
        if not ok or not available then return nil,"bridge indisponible" end
    end
    return ui
end
local function currentGeneration(ui)
    if not ui or type(ui.generation)~="function" then return nil end
    local ok,g=pcall(ui.generation)
    return ok and g or nil
end
local function uiError(reason)
    reason=tostring(reason or "sans detail")
    if context.lastError~=reason then log("GAMEUI: "..reason.." ; menu VISE Extensions reste disponible."); context.lastError=reason end
    context.wait=1
end
closeContext=function(reason)
    context.stage="prompt"
    if not context.id then return end
    local raw=vise.gameui
    local gen=currentGeneration(raw)
    if gen~=nil and context.generation~=nil and gen~=context.generation then
        context.id=nil; context.closing=false; return
    end
    local ui=uiAvailable()
    if not ui then context.closing=true; return end
    local ok,closed,why=pcall(ui.group_close,context.id)
    if ok and (closed==true or why=="not_found") then
        context.id=nil; context.closing=false
    else
        context.closing=true
        uiError("fermeture differee ("..tostring(why or closed)..")")
    end
end
local function groupSpec(stage)
    if stage=="root" then
        return {"Dormir",guest and "Renvoyer l'invite" or "Inviter", "Retirer le feu","Fermer"},
            {"show:sleep",guest and "dismiss" or "show:invite","remove","close"}
    elseif stage=="sleep" then
        return {"1 heure","3 heures","6 ou 8 heures","Retour"},{"sleep:1","sleep:3","show:sleep_long","show:root"}
    elseif stage=="sleep_long" then
        return {"6 heures","8 heures","Durees courtes","Retour"},{"sleep:6","sleep:8","show:sleep","show:root"}
    elseif stage=="invite" then
        return {"Inviter Lucia","Inviter Jason","Fermer","Retour"},{"invite:lucia","invite:jason","close","show:root"}
    elseif stage=="cancel" then
        return {"Annuler le repos"},{"cancel_rest"}
    end
    return {"Interagir avec le feu"},{"show:root"}
end
local function contextTick(dt,allowed)
    local ui,why=uiAvailable()
    local gen=currentGeneration(vise.gameui)
    if context.id and gen~=nil and context.generation~=nil and gen~=context.generation then
        context.id=nil; context.closing=false; context.stage="prompt"
        log("GAMEUI: nouveau bridge, anciens identifiants abandonnes.")
    end
    context.wait=math.max(0,context.wait-math.min(math.max(dt,0),1))
    if context.closing then
        if context.wait==0 then closeContext("retry") end
        return nil
    end
    if not allowed or not B.gameUI or menu.open then closeContext("hors contexte"); return nil end
    local desired=rest and (rest.phase~="in" and "cancel" or nil) or context.stage
    if rest and rest.phase=="in" then closeContext("reveil"); return nil end
    if not ui then
        if context.id then closeContext("bridge indisponible") end
        if context.wait==0 then uiError(why) end
        return nil
    end
    if rest and desired=="cancel" and context.stage~="cancel" then
        closeContext("repos")
        context.stage="cancel"
        context.wait=math.max(context.wait,0.4)
    elseif not rest and context.stage=="cancel" then
        closeContext("repos termine")
        context.wait=math.max(context.wait,0.4)
    end
    if context.closing then return nil end
    if context.wait>0 then return nil end
    if context.id then
        local ok,slot,err=pcall(ui.group_poll,context.id)
        if ok and type(slot)=="number" and slot==0 then
            context.age=context.age+math.min(math.max(dt,0),1)
            if context.age>25 then closeContext("expiration"); context.wait=0.25 end
            return nil
        end
        if ok and type(slot)=="number" and slot>=1 and slot<=#context.actions and slot==math.floor(slot) then
            local action=context.actions[slot]
            context.id=nil; context.closing=false; context.stage="prompt"
            context.wait=0.35
            if action:sub(1,5)=="show:" then context.stage=action:sub(6); return nil end
            if action=="close" then context.wait=1.5; return nil end
            return action
        end
        if ok and err=="not_found" then
            context.id=nil; context.stage="prompt"; context.wait=0.5
        else
            closeContext("erreur poll")
            uiError("poll: "..tostring(err or slot))
        end
        return nil
    end
    local labels,actions=groupSpec(context.stage)
    local ok,id,err=pcall(ui.group,"",labels)
    if not ok or type(id)~="number" or id<=0 or id~=math.floor(id) then
        uiError("group: "..tostring(err or id)); return nil
    end
    if context.lastError then log("GAMEUI: interaction retablie.") end
    context.lastError=nil
    context.id=id; context.generation=gen; context.actions=actions; context.age=0
    if not context.logged then log("GAMEUI: interactions natives actives (groupe "..id..")."); context.logged=true end
    return nil
end
local function diagnostics()
    local ui,why=uiAvailable()
    local status="indisponible"
    if vise.gameui and type(vise.gameui.status)=="function" then
        local ok,v=pcall(vise.gameui.status); if ok then status=tostring(v) end
    end
    log("DIAG: v0.7.0 gameui="..tostring(ui~=nil).." status="..status.." raison="..tostring(why).." generation="..tostring(currentGeneration(vise.gameui)))
    if not vise.native.available() then log("DIAG: natives indisponibles."); return end
    for _,n in ipairs(inviteNatives) do log("DIAG: "..n.."="..tostring(vise.native.resolve(n)~=nil)) end
    log("DIAG: personnage="..tostring(currentLead()).." camp="..tostring(camp and camp.phase).." proximite="..tostring(nearCamp).." interaction="..tostring(B.gameUI))
    if vise.gameui and type(vise.gameui.mission_flag)=="function" then
        local ok,flag=pcall(vise.gameui.mission_flag); log("DIAG: mission_flag="..tostring(ok and flag))
    end
    for name,m in pairs(guestModels) do
        local ok,ped=pcall(vise.native.call,"STREAMING::IS_MODEL_A_PED","u64->b",m.key)
        log("DIAG: "..name.." "..m.name.." "..m.key.." ped="..tostring(ok and ped))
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
    if not vise.native.available() then nearCamp=false; closeContext("natives indisponibles"); stopRest(); return end
    nearCamp=canInteract()
    if not action and not rest then
        if menuSupported and (not vise.ui.available or vise.ui.available()) then action=menuInput()
        else
            if menu.open then setOpen(false) end
            if B.hotkeys then
                if pressed(B.removeKey) then action="remove" elseif pressed(B.createKey) then action="create" end
            end
        end
    end
    if action then closeContext("menu externe") else action=contextTick(dt,nearCamp) end
    if action=="remember" then local ok,err=pcall(rememberLook); if not ok then log("LOOK: "..tostring(err)) end
    elseif action=="diagnostic" then diagnostics()
    elseif action=="cancel_rest" then stopRest(); log("Repos annule via GameUI.")
    elseif action=="standalone" then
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
            if c.models[3] then
                local tz=ground(c.tx,c.ty,c.tz)
                if not tz or math.abs(tz-gz)>0.65 then
                    if c.elapsed<CFG.groundTimeout then return end
                    c.models[3]=nil
                    log("TENT: sol inadapte, feu seul.")
                else c.tz=tz end
            end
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
            if c.index==3 then x,y,z=c.tx,c.ty,c.tz end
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
    if reason~="shutdown" then
        pcall(closeContext,"unload")
        for _,c in pairs(remembered) do releaseLook(c) end
        if guest then clearLook(guest) end
    end
    if context.id then log("GAMEUI: fermeture non confirmee au dechargement.") end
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
log("v0.7.0 charge | menu "..B.menuKey.." | "..B.createKey.." installer | "..B.removeKey.." retirer | solo")
if not menuSupported then log("HUD independant indisponible ; GameUI natif reste possible.") end
