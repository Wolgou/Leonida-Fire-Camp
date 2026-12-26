-- Lua 5.3+ mock of the ViceHook Lua interface.
local source=arg[1] or "vicehook/scripts/leonida_campfire/main.lua"
local function new(opt)
    opt=opt or {}; local m={saved=opt.saved or {}, draws={}, mods=false,t=0,objects={},count=0,fx=false,asset=false,logs={},px=0}
    local function yes() return true end
    local function no() return false end
    local function noop() end
    local n={
        ["PLAYER::PLAYER_PED_ID"]=function() return "player" end,
        ["ENTITY::DOES_ENTITY_EXIST"]=function(h) return h=="player" or m.objects[h]~=nil end,
        ["PED::IS_PED_IN_ANY_VEHICLE"]=function() return opt.car or false end,
        ["PED::IS_PED_DEAD_OR_DYING"]=no,["ENTITY::IS_ENTITY_IN_WATER"]=no,
        ["MISC::GET_GAME_TIMER"]=function() return m.t end,
        ["ENTITY::GET_ENTITY_COORDS"]=function() return {x=m.px,y=0,z=10} end,
        ["ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS"]=function(_,p) return {x=p.x,y=p.y,z=10+p.z} end,
        ["STREAMING::REQUEST_COLLISION_AT_COORD"]=noop,["ENTITY::HAS_COLLISION_LOADED_AROUND_POSITION"]=yes,
        ["MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD"]=function() return not opt.ground end,
        ["STREAMING::REQUEST_NAMED_PTFX_ASSET"]=function() m.asset=true end,
        ["STREAMING::HAS_NAMED_PTFX_ASSET_LOADED"]=function() return not opt.asset end,
        ["STREAMING::REMOVE_NAMED_PTFX_ASSET"]=function() m.asset=false end,
        ["ENTITY::SET_ENTITY_AS_MISSION_ENTITY"]=noop,["ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY"]=yes,
        ["ENTITY::FREEZE_ENTITY_POSITION"]=noop,["GRAPHICS::USE_PARTICLE_FX_ASSET"]=noop,
        [0x98DF1D7AC33CD18C]=function(...) assert(select("#",...)==9); if opt.fx then return 0 end; m.fx=true; return 3 end,
        ["GRAPHICS::DOES_PARTICLE_FX_LOOPED_EXIST"]=function() return m.fx end,
        ["GRAPHICS::STOP_PARTICLE_FX_LOOPED"]=function(id) assert(id==3); m.fx=false end,
        ["GRAPHICS::DRAW_LIGHT_WITH_RANGE"]=function() assert(m.fx); m.light=true end,
    }
    local env=setmetatable({},{__index=_G})
    env.vh={
        store={get=function(k) return m.saved[k] or (k=="settings" and opt.bindings or nil) end,
               set=function(k,v) if opt.saveFail then error("disk") end; m.saved[k]=v end},
        draw=not opt.noHud and {rect=noop,text=function(t) m.draws[#m.draws+1]=t end} or nil,
        block_input=function(k) assert(k=="keyboard"); m.blocked=true end,
        key_down=function(k) return m.mods and (k=="0x11" or k=="0x10") end,
        native=function(name,...) return assert(n[name],tostring(name))(...) end,
        log=function(s) m.logs[#m.logs+1]=s end,
        key_pressed=function(k) return m.key==k end,
        on_frame=function(f) m.frame=f end,on_unload=function(f) m.unload=f end,
        joaat=function() return 3000000000 end,
        buffer=function(size) return {f32=function(_,i) return i==0 and 10 or 1 end} end,
        find_model=function(s) return not opt.model and s or nil end,
        spawn_object=function()
            m.count=m.count+1
            if opt.spawn and m.count==2 then return nil end
            local e="prop"..m.count; m.objects[e]=true; return e
        end,
        delete_entity=function(e) assert(m.objects[e]); m.objects[e]=nil; return true end
    }
    assert(loadfile(source,"t",env))()
    function m:run(k,nframes)
        for i=1,nframes do self.t=self.t+250; self.key=i==1 and k or nil; self.draws={}; self.blocked=false; self.frame() end
        self.key=nil
        for _,s in ipairs(self.logs) do assert(not s:find("Erreur :"),s) end
    end
    function m:empty() assert(next(self.objects)==nil and not self.fx and not self.asset) end
    return m
end
local m=new(); m:run("F7",10); assert(m.fx and m.light and m.count==2); m:run("F7",10); assert(m.count==2); m:run("F8",2); m:empty(); print("PASS create duplicate F7 and F8")
m=new(); m:run("F7",10); m.px=100; m:run(nil,2); m:empty(); print("PASS distance")
m=new(); m:run("F7",10); m.unload(); m:empty(); print("PASS unload")
for _,k in ipairs({"car","ground","asset","fx","model","spawn"}) do
    m=new({[k]=true}); m:run("F7",50); m:empty(); print("PASS failure "..k)
end
m=new({bindings={createKey="F9",removeKey="F10"}}); m:run("F7",10); assert(m.count==0); m:run("F9",10); assert(m.fx); m:run("F10",2); m:empty(); print("PASS custom bindings")
local function has(m,t) for _,v in ipairs(m.draws) do if v:find(t,1,true) then return true end end return false end
local function selectRow(m,n)
    for i=2,n do m:run("DOWN",1) end
    m:run("ENTER",1)
end
m=new(); m:run("F9",1); assert(has(m,"LEONIDA CAMPFIRE") and m.blocked)
m:run("F7",1); assert(m.count==0 and has(m,"LEONIDA CAMPFIRE"))
m:run("ENTER",10); assert(m.fx and #m.draws==0)
m:run("F9",1); selectRow(m,2); m:empty(); print("PASS standalone menu actions")
m=new(); m:run("F9",1); selectRow(m,3); assert(has(m,"Appuyer"))
m:run("F7",1); assert(has(m,"deja utilisee") and not m.saved.bindings)
m:run("PAGEUP",1); assert(m.saved.bindings.menuKey=="PAGEUP"); m:run("PAGEUP",1); assert(#m.draws==0)
local saved=m.saved; m=new({saved=saved}); m:run("F9",1); assert(#m.draws==0)
m:run("PAGEUP",1); assert(has(m,"LEONIDA CAMPFIRE")); print("PASS menu rebind and reload")
m=new({saved={bindings={createKey="F7",removeKey="F8",menuKey="PAGEUP"}}})
m.mods=true; m:run("F9",1); m.mods=false; assert(has(m,"Acces de secours"))
selectRow(m,3); m:run("ESCAPE",1); assert(has(m,"annulee") and m.saved.bindings.menuKey=="PAGEUP")
for j=1,3 do m:run("DOWN",1) end
m:run("ENTER",1); assert(m.saved.bindings.menuKey=="F9")
m:run("ESCAPE",1); assert(#m.draws==0); print("PASS capture cancel, recovery and reset")
m=new(); m:run("F7",10); assert(m.fx); m:run("F9",1); m.px=100; m:run(nil,2); m:empty(); assert(has(m,"LEONIDA CAMPFIRE")); print("PASS automatic cleanup while menu open")
m=new({noHud=true}); m:run("F7",10); assert(m.fx); m:run("F8",2); m:empty(); print("PASS HUD unavailable direct keys")
m=new(); m:run("F9",1); selectRow(m,4); m:run("K",1); assert(m.saved.bindings.createKey=="K")
m:run("DOWN",1); m:run("ENTER",1); m:run("L",1); assert(m.saved.bindings.removeKey=="L")
m:run("ESCAPE",1); m:run("F7",10); assert(m.count==0); m:run("K",10); assert(m.fx); m:run("L",2); m:empty(); print("PASS create and remove key rebinding")
m=new({saveFail=true}); m:run("F9",1); selectRow(m,3); m:run("PAGEUP",1); assert(has(m,"Sauvegarde impossible")); m:run("PAGEUP",1); assert(#m.draws==0); print("PASS failed persistence reported")
m=new({saved={bindings={createKey="F9",removeKey="F9",menuKey="UNKNOWN"}}}); m:run("F9",10); assert(m.fx)
m:run("PAGEUP",1); assert(has(m,"LEONIDA CAMPFIRE")); m:run("ESCAPE",1); m:run("F8",2); m:empty(); print("PASS invalid saved bindings repaired")
print("PASS 18/18")
