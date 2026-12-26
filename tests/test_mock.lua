-- Lua 5.3+ / texlua mock harness. It executes the actual mod source.
-- No game, DLL, network, or original game assets are involved.
local source = arg[1] or "scripts/leonida_campfire.luau"
local function scenario(options)
    options = options or {}
    local m = {saved=options.saved or {}, draws={}, mods=false, key=nil, logs={}, calls={}, objects={}, pending={}, next=0,
        px=0, py=0, pz=10, fx=false, asset=false, ticks=0, deletes=0}
    local function h(n) return string.rep(string.char(n),16) end
    local natives = {}
    local function define(n, sig, f) natives[n]={sig,f} end
    local function yes() return true end
    local function no() return false end
    m.clock=22; m.advances=0; m.scenarios={}; m.guestSpawns=0; m.padConnected=options.pad or false
    local function noop() end
    define("PLAYER::PLAYER_PED_ID","->h",function() return h(1) end)
    define("CLOCK::ADD_TO_CLOCK_TIME","i32,i32,i32->",function(hours,minutes,seconds)
        assert(minutes==0 and seconds==0); m.advances=m.advances+1; m.clock=(m.clock+hours)%24
    end)
    define("CAMERA::IS_SCREEN_FADED_IN","->b",function() return not m.faded end)
    define("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b",function() return m.cutscene==true end)
    define("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",function(e,hash,ms)
        assert(hash==0xCCB80502 or hash==0x74A70E3A); assert(ms>0)
        if not options.animFail then m.scenarios[e]=hash end
        m.animStarts=(m.animStarts or 0)+1
    end)
    define("PED::IS_PED_USING_SCENARIO_HASH","h,u32->b",function(e,hash) return m.scenarios[e]==hash end)
    define("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",function(e) return m.scenarios[e]~=nil end)
    define("TASK::CLEAR_PED_TASKS","h,b->",function(e) assert(e==h(1) and m.scenarios[e]==0xCCB80502); m.scenarios[e]=nil; m.animStops=(m.animStops or 0)+1 end)
    define("ENTITY::GET_ENTITY_MODEL","h->u64",function() return "player_jason" end)
    define("STREAMING::IS_MODEL_A_PED","u64->b",function(model) return model=="player_lucia" or model=="player_jason" end)
    define("PED::IS_PED_A_PLAYER","h->b",function(e) return e==h(1) or options.protectedGuest==true end)
    define("PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","h->h",function() return nil end)
    define("VISE::_CREATE_PED_TRACKED","u64,v3,f32->u32",function(model,x,y,z,hdg)
        assert(model=="player_lucia"); m.next=m.next+1; m.guestSpawns=m.guestSpawns+1
        m.pending[m.next]={left=options.guestDelay or 1,handle=h(m.next+1)}
        return m.next
    end)
    define("ENTITY::DOES_ENTITY_EXIST","h->b",function(e) return e==h(1) or m.objects[e]~=nil end)
    define("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",function() return options.vehicle or false end)
    define("PED::IS_PED_DEAD_OR_DYING","h,b->b",no)
    define("ENTITY::IS_ENTITY_IN_WATER","h->b",no)
    define("ENTITY::GET_ENTITY_COORDS","h,b->v3",function() return m.px,m.py,m.pz end)
    define("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS","h,v3->v3",function(_,x,y,z) return m.px+x,m.py+y,m.pz+z end)
    define("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",function() return not options.missingModel end)
    define("STREAMING::REQUEST_COLLISION_AT_COORD","v3->",noop)
    define("ENTITY::HAS_COLLISION_LOADED_AROUND_POSITION","v3->b",yes)
    define("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD","v3,buf,buf->b",
        function(x,y,z,out,normal) out[0]=10; normal[8]=options.slope and 0.1 or 1; return not options.noGround end)
    define("STREAMING::REQUEST_NAMED_PTFX_ASSET","u32->",function() m.asset=true end)
    define("STREAMING::HAS_NAMED_PTFX_ASSET_LOADED","u32->b",function() return not options.noAsset end)
    define("STREAMING::REMOVE_NAMED_PTFX_ASSET","u32->",function() m.asset=false end)
    define("VISE::_CREATE_OBJECT_TRACKED","u64,v3,b->u32",function(model,x,y,z,dyn)
        if options.refuseSpawn then return 0 end
        m.next=m.next+1; m.pending[m.next]={left=options.delay or 1,handle=h(m.next+1)}; return m.next
    end)
    define("VISE::_CREATE_RESULT","u32->i32,h",function(id)
        local p=assert(m.pending[id]); if p.left>0 then p.left=p.left-1; return 1,nil end
        if options.failSecond and id==2 then return 3,nil end
        m.objects[p.handle]=true; return 2,p.handle
    end)
    define("VISE::_CREATE_RELEASE","u32->",function(id) m.pending[id]=nil end)
    define("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",noop)
    define("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY","h,b->b",yes)
    define("ENTITY::FREEZE_ENTITY_POSITION","h,b->",noop)
    define("ENTITY::DELETE_ENTITY","buf->",function(b)
        assert(b.handle~=h(1),"attempt to delete player"); assert(m.objects[b.handle],"unknown entity")
        m.objects[b.handle]=nil; m.scenarios[b.handle]=nil; m.deletes=m.deletes+1
    end)
    define("GRAPHICS::USE_PARTICLE_FX_ASSET","i32->",noop)
    define("GRAPHICS::_START_PTFX_LOOPED_AT_COORD","i32,v3,v3,f32,b,b,b,b,i32->i32",function()
        if options.noFx then return 0 end; m.fx=true; return 91
    end)
    define("GRAPHICS::DOES_PARTICLE_FX_LOOPED_EXIST","i32->b",function() return m.fx end)
    define("GRAPHICS::STOP_PARTICLE_FX_LOOPED","i32->",function(id) assert(id==91); m.fx=false end)
    define("GRAPHICS::DRAW_LIGHT_WITH_RANGE","v3,i32,i32,i32,f32,f32->",function() assert(m.fx); m.light=(m.light or 0)+1 end)
    local env=setmetatable({}, {__index=_G})
    env.buffer={create=function(n) return {} end, readf32=function(b,i) return b[i] end,
        fromstring=function(s) return {handle=s} end}
    env.vise={
        storage={get=function(k) return m.saved[k] or (options.bindings and options.bindings[k]) end,
                 set=function(k,v) if options.saveFail then return false end; m.saved[k]=v; return true end},
        ui=not options.noHud and {available=yes, on_hud=function(f) m.hud=f end, viewport_size=function() return 1920,1080 end,
            draw_rect=noop, draw_text=function(x,y,t) m.draws[#m.draws+1]=t end} or nil,
        log=function(s) m.logs[#m.logs+1]=s end,
        on_tick=function(f) m.tick=f end, on_unload=function(f) m.unload=f end,
        joaat=function(s) return 3000000000 end, mm3_64=function(s) return s end,
        input={just_pressed=function(k) return m.key==k end,is_down=function(k) return m.mods and (k=="CTRL" or k=="SHIFT") end,
            pad_connected=function() return m.padConnected end,pad_is_down=function(k) return m.lb and k=="LB" end,
            pad_just_pressed=function(k) return m.padKey==k end},
        native={available=yes, handle_valid=function(s) return type(s)=="string" and #s==16 end,
            resolve=function(n) if not options.incompatible and natives[n] then return "0x1234" end end,
            call=function(n,s,...)
                local d=assert(natives[n],n); assert(d[1]==s,n.." signature "..s)
                m.calls[#m.calls+1]=n; return d[2](...)
            end}
    }
    if options.viseMenu then
        m.command=options.previousCommand
        env.vise.menu={
            sync=function(json) m.published=json; m.syncs=(m.syncs or 0)+1; return not options.syncFail end,
            poll_cmd=function() return m.command end
        }
        env.require=function(name) assert(name=="menu_bridge"); return assert(realMenuBridge)(env) end
    end
    assert(loadfile(source,"t",env))()
    function m:click(id,kind,value,seq,session,page)
        self.seq=(seq or ((self.seq or 0)+1))
        self.command=string.format('{"session":"%s","seq":%d,"menu_id":"%s","item_id":"%s","type":"%s","value":%s}',session or "s1",self.seq,page or "leonida_campfire",id,kind or "action",value and "true" or "false")
        self:run(1)
    end
    function m:run(n,k)
        for i=1,n do self.key=(i==1 and k or nil); self.tick(0.25); self.draws={}; if self.hud then self.hud() end; self.ticks=self.ticks+1 end
        self.key=nil
        for _,s in ipairs(self.logs) do assert(not s:find("Erreur native"),s) end
    end
    function m:pad(k,lb)
        self.padKey=k; self.lb=lb; self:run(1); self.padKey=nil; self.lb=false
    end
    function m:empty() assert(next(self.objects)==nil and next(self.pending)==nil and not self.fx and not self.asset,"not empty") end
    return m
end
local tests={}
tests["create / F8 / duplicate F7"]=function()
    local m=scenario(); m:run(30,"F7"); assert(m.fx and m.light and m.next==2); m:run(5,"F7"); assert(m.next==2)
    m:run(5,"F8"); m:empty(); assert(m.deletes==2)
end
tests["distance cleanup"]=function() local m=scenario(); m:run(30,"F7"); m.px=100; m:run(5); m:empty() end
tests["cancel pending"]=function() local m=scenario({delay=5}); m:run(3,"F7"); assert(next(m.pending)); m:run(20,"F8"); m:empty(); assert(m.deletes==1) end
tests["reload active"]=function() local m=scenario(); m:run(30,"F7"); m.unload("reload"); m:empty() end
tests["vehicle refusal"]=function() local m=scenario({vehicle=true}); m:run(30,"F7"); m:empty(); assert(m.next==0) end
tests["bad slope"]=function() local m=scenario({slope=true}); m:run(20,"F7"); m:empty(); assert(m.next==0) end
tests["missing ground"]=function() local m=scenario({noGround=true}); m:run(20,"F7"); m:empty(); assert(m.next==0) end
tests["missing asset timeout"]=function() local m=scenario({noAsset=true}); m:run(45,"F7"); m:empty(); assert(m.next==0) end
tests["missing model"]=function() local m=scenario({missingModel=true}); m:run(10,"F7"); m:empty() end
tests["second spawn failure rollback"]=function() local m=scenario({failSecond=true}); m:run(30,"F7"); m:empty(); assert(m.deletes==1) end
tests["spawn refusal"]=function() local m=scenario({refuseSpawn=true}); m:run(30,"F7"); m:empty() end
tests["effect failure rollback"]=function() local m=scenario({noFx=true}); m:run(30,"F7"); m:empty(); assert(m.deletes==2) end
tests["incompatible loader"]=function() local m=scenario({incompatible=true}); m:run(30,"F7"); m:empty(); assert(m.next==0) end
tests["timeout followed by late completion"]=function() local m=scenario({delay=60}); m:run(100,"F7"); m:empty(); assert(m.deletes==1) end
tests["custom bindings"]=function() local m=scenario({bindings={createKey="F9",removeKey="F10"}}); m:run(30,"F7"); assert(m.next==0); m:run(30,"F9"); assert(m.fx); m:run(5,"F10"); m:empty() end
local function has(m,t) for _,v in ipairs(m.draws) do if v:find(t,1,true) then return true end end return false end
local function selectRow(m,n)
    for i=2,n do m:run(1,"DOWN") end
    m:run(1,"ENTER")
end
tests["standalone menu actions"]=function()
    local m=scenario(); m:run(1,"F9"); assert(has(m,"LEONIDA CAMPFIRE"))
    m:run(1,"F7"); assert(m.next==0 and has(m,"LEONIDA CAMPFIRE"))
    m:run(30,"ENTER"); assert(m.fx and #m.draws==0)
    m:run(1,"F9"); selectRow(m,2); m:run(10); m:empty()
end
tests["menu rebind and reload"]=function()
    local m=scenario(); m:run(1,"F9"); selectRow(m,3); assert(has(m,"Appuyer"))
    m:run(1,"F7"); assert(has(m,"deja utilisee") and not m.saved.bindings)
    m:run(1,"PAGEUP"); assert(m.saved.bindings.menuKey=="PAGEUP"); m:run(1,"PAGEUP"); assert(#m.draws==0)
    local n=scenario({saved=m.saved}); n:run(1,"F9"); assert(#n.draws==0)
    n:run(1,"PAGEUP"); assert(has(n,"LEONIDA CAMPFIRE"))
end
tests["capture cancel, recovery and reset"]=function()
    local m=scenario({saved={bindings={createKey="F7",removeKey="F8",menuKey="PAGEUP"}}})
    m.mods=true; m:run(1,"F9"); m.mods=false; assert(has(m,"Acces de secours"))
    selectRow(m,3); m:run(1,"ESCAPE"); assert(has(m,"annulee") and m.saved.bindings.menuKey=="PAGEUP")
    for j=1,3 do m:run(1,"DOWN") end
    m:run(1,"ENTER"); assert(m.saved.bindings.menuKey=="F9")
    m:run(1,"ESCAPE"); assert(#m.draws==0)
end
tests["automatic cleanup while menu open"]=function()
    local m=scenario(); m:run(30,"F7"); assert(m.fx); m:run(1,"F9"); m.px=100; m:run(5); m:empty(); assert(has(m,"LEONIDA CAMPFIRE"))
end
tests["HUD unavailable direct keys"]=function()
    local m=scenario({noHud=true}); m:run(30,"F7"); assert(m.fx); m:run(5,"F8"); m:empty()
end
tests["create and remove key rebinding"]=function()
    local m=scenario(); m:run(1,"F9"); selectRow(m,4); m:run(1,"K"); assert(m.saved.bindings.createKey=="K")
    m:run(1,"DOWN"); m:run(1,"ENTER"); m:run(1,"L"); assert(m.saved.bindings.removeKey=="L")
    m:run(1,"ESCAPE"); m:run(30,"F7"); assert(m.next==0); m:run(30,"K"); assert(m.fx); m:run(5,"L"); m:empty()
end
tests["failed persistence reported"]=function()
    local m=scenario({saveFail=true}); m:run(1,"F9"); selectRow(m,3); m:run(1,"PAGEUP"); assert(has(m,"Sauvegarde impossible")); m:run(1,"PAGEUP"); assert(#m.draws==0)
end
tests["invalid saved bindings repaired"]=function()
    local m=scenario({saved={bindings={createKey="F9",removeKey="F9",menuKey="UNKNOWN"}}})
    m:run(30,"F9"); assert(m.fx); m:run(1,"PAGEUP"); assert(has(m,"LEONIDA CAMPFIRE")); m:run(1,"ESCAPE"); m:run(5,"F8"); m:empty()
end
tests["standalone sleep"]=function()
    local m=scenario(); m:run(30,"F7"); m.py=1
    m:run(1,"F9"); selectRow(m,7); m:run(12)
    assert(m.advances==1 and m.clock==4 and m.fx)
end
if realMenuBridge then
    tests["VISE menu register and actions"]=function()
        local m=scenario({viseMenu=true})
        assert(m.published:find('"id":"leonida_campfire"',1,true) and m.published:find('"id":"sleep_8"',1,true))
        m:click("create"); m:run(30); assert(m.fx)
        m:click("remove"); m:run(5); m:empty()
    end
    tests["VISE sleep all durations and duplicate polling"]=function()
        for _,h in ipairs({1,3,6,8}) do
            local m=scenario({viseMenu=true}); m:click("create"); m:run(30); m.py=1
            m:click("sleep_"..h); m:run(10)
            assert(m.advances==1 and m.clock==(22+h)%24 and m.fx)
            m:click("sleep_"..h,"action",false,m.seq); m:run(10); assert(m.advances==1)
        end
    end
    tests["VISE sleep restrictions and cancel"]=function()
        local m=scenario({viseMenu=true}); m:click("sleep_6"); m:run(6); assert(m.advances==0)
        m:click("create"); m:run(30); m.py=10
        m:click("sleep_6"); m:run(6); assert(m.advances==0)
        m.py=1; m.cutscene=true; m:click("sleep_6"); m:run(6); assert(m.advances==0)
        m.cutscene=false; m:click("sleep_6"); m:run(1,"ESCAPE"); m:run(6); assert(m.advances==0)
        m:click("sleep_6"); m.cutscene=true; m:run(6); assert(m.advances==0)
    end
    tests["VISE toggles persistence and reset"]=function()
        local m=scenario({viseMenu=true}); m:click("hotkeys","toggle",false)
        m:run(30,"F7"); assert(m.next==0 and m.saved.bindings.hotkeys==false)
        local n=scenario({viseMenu=true,saved=m.saved}); n:run(30,"F7"); assert(n.next==0)
        n:click("create"); n:run(30); assert(n.fx)
        n:click("remove"); n:run(5); n:empty()
        n:click("reset"); n:run(30,"F7"); assert(n.fx and n.saved.bindings.hotkeys)
    end
    tests["VISE ignores stale and foreign command"]=function()
        local raw='{"session":"s1","seq":99,"menu_id":"leonida_campfire","item_id":"create","type":"action","value":false}'
        local m=scenario({viseMenu=true,previousCommand=raw}); m:run(30); assert(m.next==0)
        m:click("create","action",false,100,"s1","other_mod"); m:run(30); assert(m.next==0)
        m:click("create","action",false,1,"s2"); m:run(30); assert(m.fx)
    end
    tests["VISE sync failure falls back"]=function()
        local m=scenario({viseMenu=true,syncFail=true,saved={bindings={hotkeys=false}}})
        m:run(30,"F7"); assert(m.fx)
    end
    tests["VISE menu works without HUD"]=function()
        local m=scenario({viseMenu=true,noHud=true})
        m:click("create"); m:run(30); m.py=1; m:click("sleep_3"); m:run(10)
        assert(m.advances==1 and m.fx); m:click("remove"); m:run(5); m:empty()
    end
end
tests["controller contextual interaction"]=function()
    local m=scenario({pad=true}); m:pad("DPAD_DOWN",true); assert(#m.draws==0)
    m:run(30,"F7"); m.py=1; m:run(1); assert(has(m,"LB / L1 + Bas"))
    m:pad("DPAD_DOWN",true); assert(has(m,"Inviter Lucia"))
    m:pad("DPAD_RIGHT"); m:pad("A"); m:run(10)
    assert(m.advances==1 and m.clock==6 and m.animStarts==1 and m.animStops==1)
    m:pad("DPAD_DOWN",true); m.py=12; m:run(1); assert(not has(m,"Inviter Lucia"))
end
tests["animation refusal prevents clock change"]=function()
    local m=scenario({animFail=true}); m:run(30,"F7"); m.py=1
    m:run(1,"F9"); selectRow(m,7); m:run(20); assert(m.advances==0 and m.animStarts==1)
end
tests["controller cancels sleep"]=function()
    local m=scenario({pad=true}); m:run(30,"F7"); m.py=1; m:pad("DPAD_DOWN",true); m:pad("A")
    m:pad("B"); m:run(20); assert(m.advances==0 and m.animStops==1)
end
if realMenuBridge then
    tests["temporary guest invite and dismiss"]=function()
        local m=scenario({viseMenu=true}); m:click("create"); m:run(30); m.py=1
        m:click("invite_jason"); m:run(10); assert(m.guestSpawns==0)
        m:click("invite_lucia"); m:run(10); assert(m.guestSpawns==1 and m.fx and m.animStarts==1)
        m:click("invite_lucia"); m:run(5); assert(m.guestSpawns==1)
        m:click("dismiss"); m:run(5); assert(m.deletes==1 and m.fx)
        m:click("remove"); m:run(10); m:empty()
    end
    tests["late guest cleanup on removal"]=function()
        local m=scenario({viseMenu=true,guestDelay=8}); m:click("create"); m:run(30); m.py=1
        m:click("invite_lucia"); m:click("remove"); m:run(30); m:empty(); assert(m.deletes==3)
    end
    tests["protected guest never deleted"]=function()
        local m=scenario({viseMenu=true,protectedGuest=true}); m:click("create"); m:run(30); m.py=1
        m:click("invite_lucia"); m:run(8); assert(m.guestSpawns==1 and not m.animStarts)
        m:click("remove"); m:run(8); assert(m.deletes==2) -- protected candidate untouched
    end
end
local names={}; for n in pairs(tests) do names[#names+1]=n end; table.sort(names)
for _,n in ipairs(names) do tests[n](); print("PASS "..n) end
print(("PASS %d/%d"):format(#names,#names))
