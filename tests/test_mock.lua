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
    m.clock=22; m.advances=0; m.scenarios={}; m.guestSpawns=0; m.models={}; m.guestModel=nil; m.visible={}; m.groups={}; m.gen=1; m.groupNext=0; m.closed=0; m.polls=0
    local lucia="0x6B13B6B43F959856"; local jason="0xFBF1DAE41545B75D"
    m.playerModel=options.playerLucia and lucia or jason
    if options.live then m.models[h(8)]=options.wrong and jason or lucia end
    m.collections=0; m.applied=0
    define("MISC::_REQUEST_OUTFIT_COLLECTION","->i32",function() m.collections=m.collections+1; return 42 end)
    define("MISC::_RELEASE_OUTFIT_COLLECTION","i32->",function(c) assert(c==42); m.collections=m.collections-1 end)
    define("MISC::_COPY_PED_OUTFIT_TO_COLLECTION","h,i32->b",function(e,c) m.copied=e; return not options.copyFail end)
    define("VISE::_LOAD_OUTFIT_COLLECTION","i32->b",yes)
    define("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION","i32->h",function() return h(9) end)
    define("MISC::_HAS_OUTFIT_REQUEST_LOADED","h->b",function() return not options.stall end)
    define("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED","h,h,b->b",function(e,r,b)
        assert(e==h(4) and r==h(9) and b==false); m.applied=m.applied+1; return true
    end)
    m.cash=options.cash or 500; m.charges=0
    define("VISE::_ADD_CASH","u32,i64->i64",function(w,delta)
        assert(w==0x96F2DE61)
        if delta<0 then
            if options.debitFail then return -1 end
            m.charges=m.charges+1
        end
        m.cash=math.max(0,m.cash+delta)
        return m.cash
    end)
    define("HUD::_SET_NEW_WAYPOINT_AT_COORD","f32,f32,f32,i32->",function(x,y,z,flags) m.gps={x,y,z,flags} end)
    if options.radio then
        local function check(e)
            assert(e==m.box and m.objects[e],"wrong radio entity")
        end
        define("AUDIO::GET_NUM_UNLOCKED_RADIO_STATIONS","->i32",function() return options.emptyRadio and 0 or 5 end)
        define("AUDIO::GET_RADIO_STATION_NAME","i32->u32",function(i) return ({0,99,0x077E9145,99,121})[i+1] end)
        define("AUDIO::_TURN_ENTITY_RADIO_ON","h,b->b",function(e)
            check(e); m.playing=not options.noEmitter; return m.playing
        end)
        define("AUDIO::_TURN_ENTITY_RADIO_OFF","h,b->b",function(e) check(e); m.playing=false; return true end)
        define("AUDIO::_CHANGE_ENTITY_RADIO_STATION","h,u32,b,b->b",function(e,id,a,b)
            check(e); assert(a and not b and m.playing); m.station=id; return not options.tuneFail
        end)
        define("AUDIO::_GET_ENTITY_RADIO_IS_ON","h,b->b",function(e) check(e); return m.playing end)
        define("AUDIO::_GET_ENTITY_RADIO_STATION","h->u32",function(e) check(e); return options.mismatch and 0 or m.station end)
        define("AUDIO::_SET_ENTITY_RADIO_VOLUME","h,f32,b->b",function(e,v) check(e); m.volume=v; return true end)
    end
    local function noop() end
    define("PLAYER::PLAYER_PED_ID","->h",function() return h(1) end)
    if options.showTime then
        define("CLOCK::GET_CLOCK_HOURS","->i32",function() return m.clock end)
        define("CLOCK::GET_CLOCK_MINUTES","->i32",function() return 35 end)
    end
    define("CLOCK::ADD_TO_CLOCK_TIME","i32,i32,i32->",function(hours,minutes,seconds)
        assert(minutes==0 and seconds==0); m.advances=m.advances+1; m.clock=(m.clock+hours)%24
    end)
    if options.head then
        define("PED::GET_PED_BONE_COORDS","h,i32,v3->v3",function(e,id)
            assert(e==h(1) and id==0x5226);return -3.2,2.95,options.head
        end)
    end
    m.stamina=options.stamina or 50
    define("PED::_GET_PED_STAMINA","h->f32",function(e) assert(e==h(1));return m.stamina end)
    define("PED::_GET_PED_MAX_STAMINA","h->f32",function(e) assert(e==h(1));return 100 end)
    define("PED::CHANGE_PED_STAMINA","h,f32->b",function(e,n)
        assert(e==h(1) and n>0 and n<=100-m.stamina)
        if options.refuseFood then return false end
        m.stamina=m.stamina+n; return true
    end)
    define("CAMERA::IS_SCREEN_FADED_IN","->b",function() return not m.faded end)
    define("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b",function() return m.cutscene==true end)
    define("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",function(e,x,y,z)
        assert(m.objects[e] and e~=h(1)); m.pillowY=y;m.lift=z-10; m.moves=(m.moves or 0)+1
    end)
    define("ENTITY::SET_ENTITY_HEADING","h,f32->",function(e,yaw)
        assert(m.objects[e] and yaw>=0 and yaw<2*math.pi); m.yaw=yaw
    end)
    define("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",function(e,on,keep,flag)
        assert(m.objects[e] and keep and not flag); m.solid=on; m.collisions=m.collisions or {}; m.collisions[m.models[e]]=on
    end)
    define("TASK::TASK_START_SCENARIO_AT_POSITION","h,u32,v3,f32,i32,b,b,u32,f32,b->",
        function(e,hash,x,y,z,yaw,ms,sit,tp,cond,p7,p8)
            assert(e==h(1) and sit and type(tp)=="boolean" and cond==0 and p7==-1 and not p8 and ms>0)
            m.pose={tp=tp,x=x,y=y,z=z,yaw=yaw,hash=hash}
            if not options.animFail and not (options.rejectPillow and hash==0xCFA764BC) and not (options.noChair and (hash==0xCE2530B4 or (options.noChair==true and hash==0x2B70AE24))) then m.scenarios[e]=hash end
            m.animStarts=(m.animStarts or 0)+1
        end)
    define("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",function(e,hash,ms)
        assert(hash==0xA399EA23 or hash==0xCCB80502 or hash==0x74A70E3A or hash==0xC244946D or hash==0x9074D356 or hash==0xCC094284); assert(ms>0)
        if not options.animFail and not (options.noChair and (hash==0xCE2530B4 or (options.noChair==true and hash==0x2B70AE24))) then m.scenarios[e]=hash end
        m.animStarts=(m.animStarts or 0)+1
    end)
    define("PED::IS_PED_USING_SCENARIO_HASH","h,u32->b",function(e,hash) return m.scenarios[e]==hash end)
    define("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",function(e) return m.scenarios[e]~=nil end)
    define("TASK::CLEAR_PED_TASKS","h,b->",function(e) assert(m.scenarios[e] and (e==h(1) or (m.models[e] and e~=h(8) and not options.protectedGuest))); m.scenarios[e]=nil; m.animStops=(m.animStops or 0)+1 end)
    define("ENTITY::GET_ENTITY_MODEL","h->u64",function(e) return e==h(1) and m.playerModel or m.models[e] end)
    define("PLAYER::GET_PLAYER_INDEX","->i32",function() return 0 end)
    define("PLAYER::_GET_PLAYER_CHARACTER_HASH","i32->u32",function() return options.playerLucia and 0xD058819F or 0x072B3FF4 end)
    define("PLAYER::_GET_PARTNER_PED","->h",function() return options.partnerGuest and h(4) or options.live and h(8) or nil end)
    define("PERSCHAR::_IS_PERSISTENT_CHARACTER_VALID","h->b",function(e) return options.persistentGuest==true end)
    define("ENTITY::SET_ENTITY_VISIBLE","h,b->",function(e,v) assert(e~=h(1) and m.objects[e] and v==true); m.visible[e]=v end)
    define("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",function(e,a,b) assert(e~=h(1) and m.objects[e] and a==255 and b==false) end)
    define("STREAMING::IS_MODEL_A_PED","u64->b",function(model) return not options.missingGuestModel and (model==lucia or model==jason) end)
    define("PED::IS_PED_A_PLAYER","h->b",function(e) return e==h(1) or options.protectedGuest==true end)
    define("PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","h->h",function() return (options.invalidRecord or options.persistentGuest) and h(99) or nil end)
    define("VISE::_CREATE_PED_TRACKED","u64,v3,f32->u32",function(model,x,y,z,hdg)
        assert(model==(options.playerLucia and jason or lucia),"wrong guest model")
        m.heading=hdg
        if options.refuseGuest then return 0 end
        m.next=m.next+1; m.guestSpawns=m.guestSpawns+1; m.guestModel=model
        m.pending[m.next]={left=options.guestDelay or 1,handle=h(m.next+1),model=model}
        return m.next
    end)
    define("ENTITY::DOES_ENTITY_EXIST","h->b",function(e) return e==h(1) or (options.live and e==h(8)) or m.objects[e]~=nil end)
    define("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",function() return options.vehicle or false end)
    define("PED::IS_PED_DEAD_OR_DYING","h,b->b",no)
    define("ENTITY::IS_ENTITY_IN_WATER","h->b",no)
    define("ENTITY::GET_ENTITY_COORDS","h,b->v3",function() return m.px,m.py,m.pz end)
    define("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS","h,v3->v3",function(_,x,y,z) if options.rotate then return m.px-y,m.py+x,m.pz+z end; return m.px+x,m.py+y,m.pz+z end)
    define("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",function() return not options.missingModel end)
    define("STREAMING::REQUEST_COLLISION_AT_COORD","v3->",noop)
    define("ENTITY::HAS_COLLISION_LOADED_AROUND_POSITION","v3->b",yes)
    define("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD","v3,buf,buf->b",
        function(x,y,z,out,normal) out[0]=10; normal[8]=options.slope and 0.1 or 1; return not options.noGround end)
    define("STREAMING::REQUEST_NAMED_PTFX_ASSET","u32->",function() m.asset=true end)
    define("STREAMING::HAS_NAMED_PTFX_ASSET_LOADED","u32->b",function() return not options.noAsset end)
    define("STREAMING::REMOVE_NAMED_PTFX_ASSET","u32->",function() m.asset=false end)
    define("VISE::_CREATE_OBJECT_TRACKED","u64,v3,b->u32",function(model,x,y,z,dyn)
        assert(not model:find("camping_tent"),"tent removed")
        if model=="prop_am_chair_camping_01a" then m.chair={x=x,y=y} end
        if options.rejectMat and model=="prop_am_mat_bamboo_01a" then return 0 end
        if options.rejectBed and model=="mint_yogamat_unrolled_01a" then return 0 end
        if model=="prop_am_excon_boombox_01a" or model=="prop_am_radio_01a" then
            m.boxModel=model
            if options.rejectBox then return 0 end
            m.box=h(m.next+2); m.rx=x; m.ry=y
        end
        if options.refuseSpawn then return 0 end
        m.next=m.next+1; m.pending[m.next]={left=options.delay or 1,handle=h(m.next+1),model=model}; return m.next
    end)
    define("VISE::_CREATE_RESULT","u32->i32,h",function(id)
        local p=assert(m.pending[id]); if p.left>0 then p.left=p.left-1; return 1,nil end
        if options.failSecond and id==2 then return 3,nil end
        m.objects[p.handle]=true; m.models[p.handle]=p.model; return 2,p.handle
    end)
    define("VISE::_CREATE_RELEASE","u32->",function(id) m.pending[id]=nil end)
    define("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",noop)
    define("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY","h,b->b",yes)
    define("ENTITY::FREEZE_ENTITY_POSITION","h,b->",noop)
    define("ENTITY::DELETE_ENTITY","buf->",function(b)
        if b.handle==m.box then assert(not m.playing,"deleted playing radio") end
        assert(b.handle~=h(1),"attempt to delete player"); assert(m.objects[b.handle],"unknown entity")
        m.objects[b.handle]=nil; m.scenarios[b.handle]=nil; m.models[b.handle]=nil; m.visible[b.handle]=nil; m.deletes=m.deletes+1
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
    m.events={};m.listeners={}
    env.vise={
        events=options.camera and {on=function(name,cb) m.listeners[name]=cb end,emit=function(name,v)
            assert(name=="leonida.camp.camera.v1")
            table.insert(m.events,v)
        end} or nil,
        storage={get=function(k) return m.saved[k] or (options.bindings and options.bindings[k]) end,
                 set=function(k,v) if options.saveFail or (options.failCommit and k=="campgear1" and v.wood==1 and not v.pending) then return false end; m.saved[k]=v; return true end},
        ui=not options.noHud and {available=yes, on_hud=function(f) m.hud=f end, viewport_size=function() return 1920,1080 end,
            draw_rect=noop, draw_text=function(x,y,t) m.draws[#m.draws+1]=t end} or nil,
        log=function(s) m.logs[#m.logs+1]=s end,
        on_tick=function(f) m.tick=f end, on_unload=function(f) m.unload=f end,
        joaat=function(s) return 3000000000 end, mm3_64=function(s) return s end,
        input={just_pressed=function(k) return m.key==k end,is_down=function(k) return m.mods and (k=="CTRL" or k=="SHIFT") end,
            pad_is_down=function(k) return k=="LS" and m.held end,
            pad_just_pressed=function(k) return m.key=="PAD_"..k end},
        native={available=yes, handle_valid=function(s) return type(s)=="string" and #s==16 end,
            resolve=function(n) if not options.incompatible and n~=options.missingNative and natives[n] then return "0x1234" end end,
            call=function(n,s,...)
                local d=assert(natives[n],n); assert(d[1]==s,n.." signature "..s)
                m.calls[#m.calls+1]=n; return d[2](...)
            end}
    }
    if options.gameUI then
        env.vise.gameui={
            available=function() return not m.uiUnavailable end,
            generation=function() return m.gen end,
            status=function() return "groups=prompts" end,
            mission_flag=function() return m.mission==true end,
            group=function(heading,choices)
                m.groupHeading=heading
                if m.failGroup then return false,"not_supported" end
                assert(type(heading)=="string" and #choices>=1 and #choices<=4)
                assert(next(m.groups)==nil,"overlapping native group")
                m.groupNext=m.groupNext+1; m.groups[m.groupNext]=choices; m.activeGroup=m.groupNext
                return m.groupNext
            end,
            group_poll=function(id)
                m.polls=m.polls+1
                if not m.groups[id] then return false,"not_found" end
                if m.pollFail then return false,"unavailable" end
                local slot=m.selection
                if slot then
                    m.selection=nil; m.groups[id]=nil; m.activeGroup=nil
                    return slot
                end
                return 0
            end,
            group_close=function(id)
                if m.closeFail then m.closeFail=false; return false,"unavailable" end
                if not m.groups[id] then return false,"not_found" end
                m.groups[id]=nil; m.activeGroup=nil; m.selection=nil; m.closed=m.closed+1
                return true
            end,
        }
    end
    env.vise.menu={sync=function() m.published=true end,poll_cmd=function() error("unexpected VISE menu") end}
    if options.wheel then
        local kit={}
        function kit.wheel(labels,cb)
            m.labels=labels
            return {open=function() m.opened=true; m.pick=cb end,close=function() m.opened=false end}
        end
        function kit.is_open() return m.opened end
        function kit.tick() if m.choice then m.pick(m.choice); m.choice=nil; m.opened=false end end
        env.require=function(n) assert(n=="ui_kit"); return kit end
    end
    local optionsPage=assert(loadfile(source,"t",env))()
    function m:click(id,kind,value)
        if id=="create" or id=="remove" then self:run(1,id=="create" and "F7" or "F8");return end
        local item=assert(optionsPage.byId[id])
        item.run(value);self:run(1)
    end
    function m:run(n,k)
        for i=1,n do self.key=(i==1 and k or nil); self.tick(0.25); self.draws={}; if self.hud then self.hud() end; self.ticks=self.ticks+1 end
        self.key=nil
        for _,s in ipairs(self.logs) do assert(not s:find("Erreur native"),s) end
    end
    function m:expectGroup(label)
        for i=1,12 do
            local choices=self.activeGroup and self.groups[self.activeGroup]
            if choices and choices[1]==label then return end
            self:run(1)
        end
        error("native group missing: "..label)
    end
    function m:choose(slot)
        local choices=assert(self.activeGroup and self.groups[self.activeGroup],"no native group")
        assert(choices[slot],"unknown native slot"); self.selection=slot; self:run(1)
    end
    function m:hasLog(word)
        for _,s in ipairs(self.logs) do if s:find(word,1,true) then return true end end
        return false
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
    m:run(1,"F9"); selectRow(m,7); m:run(28)
    assert(m.advances==1 and m.clock==4 and m.fx)
end
tests["old LS up and bare left cannot deploy"]=function()
    local m=scenario({noHud=true})
    m.held=true;m:run(35,"PAD_DPAD_UP");assert(m.next==0 and not m.fx)
    m.held=false;m:run(35,"PAD_DPAD_LEFT");assert(m.next==0 and not m.fx)
    m.held=true;m:run(35,"PAD_DPAD_LEFT");assert(m.fx)
    m:run(6,"PAD_DPAD_DOWN");m:empty()
end
tests["pad direct shortcuts and independent options"]=function()
    local m=scenario({saved={bindings={hotkeys=false}}})
    m:run(3,"PAD_DPAD_LEFT");assert(m.next==0)
    m.held=true;m:run(32,"PAD_DPAD_LEFT");assert(m.fx and not m.published)
    m:run(6,"PAD_DPAD_DOWN");m:empty()
    m:run(1,"PAD_DPAD_RIGHT");m.held=false
    m:run(1,"PAD_DPAD_UP");m:run(1,"PAD_A");m:run(1,"PAD_A")
    assert(m.saved.bindings.radio==false)
    m:run(1,"PAD_B");m:run(1,"PAD_B");m:run(35,"F7");assert(m.fx)
end
tests["all twelve hours and wrap around"]=function()
    for hours=1,12 do
        local m=scenario({gameUI=true});m:run(30,"F7");m.py=1;m:expectGroup("Interagir avec le feu")
        m:choose(1);m:expectGroup("Dormir");m:choose(1);m:expectGroup("Dormir 6 h")
        local h=6
        repeat
            m:choose(2);h=h%12+1;m:expectGroup("Dormir "..h.." h")
        until h==hours
        m:choose(1);m:run(30);assert(m.clock==(22+hours)%24 and m.advances==1)
    end
end
tests["native interaction without controller API or HUD"]=function()
    local m=scenario({gameUI=true,noHud=true}); m:run(2); assert(not m.activeGroup)
    m:run(30,"F7"); m.py=1; m:expectGroup("Interagir avec le feu")
    m:choose(1); m:expectGroup("Dormir"); m:choose(1); m:expectGroup("Dormir 6 h")
    m:choose(2);m:expectGroup("Dormir 7 h");m:choose(2);m:expectGroup("Dormir 8 h");m:choose(1); m:run(28)
    assert(m.advances==1 and m.clock==6 and m.animStarts==1 and m.animStops==1)
    m:expectGroup("Interagir avec le feu"); m.py=12; m:run(2); assert(not m.activeGroup)
end
tests["native duration back neither sleeps nor removes"]=function()
    local m=scenario({gameUI=true}); m:run(30,"F7"); m.py=1; m:expectGroup("Interagir avec le feu")
    m:choose(1); m:expectGroup("Dormir"); m:choose(1); m:expectGroup("Dormir 6 h")
    m:choose(4); m:expectGroup("Dormir"); assert(m.advances==0 and m.fx)
    m:choose(1); m:expectGroup("Dormir 6 h"); m:choose(1); m:run(28)
    assert(m.advances==1 and m.clock==4)
end
tests["native group cleanup and retry"]=function()
    local m=scenario({gameUI=true}); m:run(30,"F7"); m.py=1; m:expectGroup("Interagir avec le feu")
    local before=m.polls; m.closeFail=true; m.py=10; m.selection=1; m:run(8)
    assert(not m.activeGroup and m.polls==before and m.closed==1)
    m.py=1; m:expectGroup("Interagir avec le feu"); m.unload("reload"); assert(not m.activeGroup); m:empty()
end
tests["native bridge generation change and mission guard"]=function()
    local m=scenario({gameUI=true}); m:run(30,"F7"); m.py=1; m:expectGroup("Interagir avec le feu")
    m.groups={}; m.activeGroup=nil; m.gen=2; m.groupNext=0; m:run(2)
    assert(m.activeGroup and m.closed==0)
    m.mission=true; m:run(2); assert(not m.activeGroup)
    m.mission=false; m:expectGroup("Interagir avec le feu")
end
tests["native group error fallback and recovery"]=function()
    local m=scenario({gameUI=true}); m.failGroup=true; m:run(30,"F7"); m.py=1; m:run(8)
    assert(not m.activeGroup and m:hasLog("GAMEUI: group: not_supported"))
    m.failGroup=false; m:expectGroup("Interagir avec le feu")
    m.pollFail=true; m:run(1); assert(not m.activeGroup); m.pollFail=false; m:expectGroup("Interagir avec le feu")
end
tests["native interaction removes camp"]=function()
    local m=scenario({gameUI=true}); m:run(30,"F7"); m.py=1; m:expectGroup("Interagir avec le feu")
    m:choose(1); m:expectGroup("Dormir"); m:choose(3); m:run(5); m:empty(); assert(not m.activeGroup)
end
tests["animation refusal prevents clock change"]=function()
    local m=scenario({animFail=true}); m:run(30,"F7"); m.py=1
    m:run(1,"F9"); selectRow(m,7); m:run(20); assert(m.advances==0 and m.animStarts==1)
end
tests["native interaction cancels sleep"]=function()
    local m=scenario({gameUI=true}); m:run(30,"F7"); m.py=1; m:expectGroup("Interagir avec le feu")
    m:choose(1); m:expectGroup("Dormir"); m:choose(1); m:expectGroup("Dormir 6 h"); m:choose(1)
    m:expectGroup("Annuler le repos"); m:choose(1); m:run(10)
    assert(m.advances==0 and m.animStops==1)
end
tests["native interaction invites correct Lucia model"]=function()
    local m=scenario({gameUI=true,invalidRecord=true}); m:run(30,"F7"); m.py=1; m:expectGroup("Interagir avec le feu")
    m:choose(1); m:expectGroup("Dormir"); m:choose(2); m:expectGroup("Inviter Lucia"); m:choose(1); m:run(10)
    assert(m.guestModel=="0x6B13B6B43F959856" and m.guestSpawns==1 and m.visible[string.rep(string.char(4),16)])
    m:expectGroup("Interagir avec le feu"); m:choose(1); m:expectGroup("Dormir"); m:choose(2); m:expectGroup("On se pose ?"); m:choose(3); m:run(5)
    assert(m.deletes==1 and m.fx)
end
tests["native interaction invites correct Jason model"]=function()
    local m=scenario({gameUI=true,playerLucia=true}); m:run(30,"F7"); m.py=1; m:expectGroup("Interagir avec le feu")
    m:choose(1); m:expectGroup("Dormir"); m:choose(2); m:expectGroup("Inviter Lucia"); m:choose(2); m:run(10)
    assert(m.guestModel=="0xFBF1DAE41545B75D" and m.guestSpawns==1)
end
if extended then
    tests["VISE native interaction toggle and diagnostics"]=function()
        local m=scenario({viseMenu=true,gameUI=true}); m:click("create"); m:run(30); m.py=1; m:expectGroup("Interagir avec le feu")
        m:click("gameui","toggle",false); m:run(5); assert(not m.activeGroup and m.saved.bindings.gameUI==false)
        m:click("diagnostic"); assert(m:hasLog("DIAG: v0.18.0") and m:hasLog("0x6B13B6B43F959856"))
        m:click("gameui","toggle",true); m:expectGroup("Interagir avec le feu")
    end
    tests["guest model unavailable and spawn refusal diagnostic"]=function()
        for _,opt in ipairs({{missingGuestModel=true},{refuseGuest=true},{missingNative="VISE::_CREATE_PED_TRACKED"}}) do
            opt.viseMenu=true; local m=scenario(opt); m:click("create"); m:run(30); m.py=1; m:click("invite_lucia"); m:run(5)
            assert(m.guestSpawns==0 and m.fx)
            assert(m:hasLog("INVITE_MODEL_UNAVAILABLE") or m:hasLog("INVITE_REFUSED") or m:hasLog("INVITE_API_MISSING"))
        end
    end
    tests["actual partner and persistent actors never mutated"]=function()
        for _,opt in ipairs({{partnerGuest=true},{persistentGuest=true}}) do
            opt.viseMenu=true; local m=scenario(opt); m:click("create"); m:run(30); m.py=1; m:click("invite_lucia"); m:run(8)
            assert(m:hasLog("INVITE_PROTECTED") and not m.animStarts and not next(m.visible))
            m:click("remove"); m:run(5); assert(m.deletes==2)
        end
    end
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
tests["retired tents grant sleeping bag without debit"]=function()
    for _,k in ipairs({"small","large"}) do
        local m=scenario({saved={bindings={tent=true},campgear1={[k]=1,["equip_"..k]=true}}})
        m:run(35,"F7"); assert(m.fx and m.next==4 and m.charges==0)
        m:run(5,"F8"); m:empty()
    end
end
tests["no skip during entry or after interruption"]=function()
    local m=scenario(); m:run(30,"F7"); m.py=1; m:run(1,"F9"); selectRow(m,7)
    m:run(18); assert(m.advances==0 and m.animStarts==1)
    m.scenarios={}; m:run(30); assert(m.advances==0)
end
if extended then
    tests["chair settings persist"]=function()
        local m=scenario({viseMenu=true}); m:click("flip","toggle",true); m:click("raised","toggle",true)
        assert(m.saved.bindings.flip and m.saved.bindings.raised)
    end
    tests["remember then switch lead"]=function()
        local o={viseMenu=true,playerLucia=true}; local m=scenario(o); m:click("remember")
        assert(m.collections==1); o.playerLucia=false; m.playerModel="0xFBF1DAE41545B75D"
        m:click("create"); m:run(30); m.py=1; m:click("invite_lucia"); m:run(10)
        assert(m.applied==1 and m.collections==0 and m.copied==string.rep(string.char(1),16))
    end
    tests["remember unload without camp"]=function()
        local m=scenario({viseMenu=true}); m:click("remember"); assert(m.collections==1)
        m.unload("reload"); assert(m.collections==0)
    end
    tests["live outfit success and fallbacks"]=function()
        for _,o in ipairs({{success=true},{wrong=true},{stall=true},{copyFail=true},{missingNative="VISE::_LOAD_OUTFIT_COLLECTION"}}) do
            o.live=true; o.viseMenu=true; local m=scenario(o); m:click("create"); m:run(30); m.py=1
            m:click("invite_lucia"); m:run(30); assert(m.collections==0 and m.applied==(o.success and 1 or 0) and m.fx)
            if o.success then assert(m.copied==string.rep(string.char(8),16)) end
            m:click("remove"); m:run(5); m:empty()
        end
    end
    tests["dismiss while loading outfit"]=function()
        local m=scenario({viseMenu=true,live=true,stall=true}); m:click("create"); m:run(30); m.py=1
        m:click("invite_lucia"); m:run(5); assert(m.collections==1); m:click("dismiss"); m:run(5)
        assert(m.collections==0 and m.applied==0)
    end
end
local function visit(o)
    o=o or {}; o.gameUI=true
    local m=scenario(o)
    m.px,m.py,m.pz=-2143.3,-5533,5.9
    m:expectGroup("Rayon camping")
    return m
end
local function selectItem(m,i)
    m:choose(1); m:run(4)
    for j=1,math.floor((i-1)/2) do m:choose(3); m:run(4) end
    m:choose((i-1)%2+1)
    if i==8 then m:expectGroup("Voir prix"); m:choose(1) end
    m:expectGroup("Annuler")
end
tests["ingredients from shop and kit excludes groceries"]=function()
    local m=visit();m:choose(2);m:expectGroup("3 legumes $6");m:choose(1);m:expectGroup("Annuler");m:choose(2)
    assert(m.saved.campgear1.veg==3 and m.cash==494)
    local n=visit({saved=m.saved});selectItem(n,10);n:choose(2)
    assert(n.saved.campgear1.fish==2 and n.saved.campgear1.veg==3 and n.cash==490)
    local k=visit();selectItem(k,8);k:choose(2);assert(not k.saved.campgear1.veg and not k.saved.campgear1.fish)
end
local function kitchen(o)
    o=o or {};o.gameUI=true;o.saved=o.saved or {campgear1={veg=3,fish=2}}
    local m=scenario(o);m:run(35,"F7");m.py=2;m:expectGroup("Interagir avec le feu")
    m:choose(2);m:expectGroup("Legumes grilles (2 legumes)")
    return m
end
tests["two recipes persist and restore stamina once"]=function()
    for i,k in ipairs({"grilled","papillote"}) do
        local m=kitchen();m:choose(i);m:expectGroup("Annuler la cuisson");assert(m.saved.campgear1.veg==3)
        m:run(21);local d=m.saved.campgear1;assert(d[k]==1 and d.veg==i and d.fish==3-i)
        local n=kitchen({saved=m.saved});n:choose(3);n:run(4);n:choose(i);n:expectGroup("Annuler le repas")
        n:run(25);assert(n.saved.campgear1[k]==0 and n.stamina==50+15*i and n.animStops==1 and n.advances==0)
    end
end
tests["cooking cancelled by distance mission or user"]=function()
    for i=1,3 do
        local m=kitchen();m:choose(2);m:expectGroup("Annuler la cuisson")
        if i==1 then m:choose(1) elseif i==2 then m.px=10 else m.mission=true end
        m:run(30);assert(m.saved.campgear1.veg==3 and not m.saved.campgear1.papillote)
    end
end
tests["cooking needs ingredients and durable storage"]=function()
    for _,o in ipairs({{saveFail=true},{saved={campgear1={veg=1}}},{saved={campgear1={veg=2,pending="wood"}}}}) do
        local m=kitchen(o);m:choose(1);m:run(25);assert(not m.saved.campgear1.grilled and m.advances==0)
    end
end
tests["no lost portion when eating fails or is interrupted"]=function()
    for _,o in ipairs({{refuseFood=true},{stamina=100},{missingNative="PED::CHANGE_PED_STAMINA"},{animFail=true},{cancel=true},{saveFail=true}}) do
        o.saved={campgear1={grilled=1}};local m=kitchen(o);m:choose(3);m:run(4);m:choose(1)
        if o.cancel then m:run(1,"ESCAPE") end
        m:run(30);assert(m.saved.campgear1.grilled==1 and m.stamina==(o.stamina or 50))
    end
end
tests["meal caps stamina at maximum"]=function()
    local m=kitchen({stamina=98,saved={campgear1={grilled=1}}})
    m:choose(3);m:run(4);m:choose(1);m:run(25);assert(m.stamina==100 and m.saved.campgear1.grilled==0)
end
tests["store cancel and exit before payment"]=function()
    local m=visit(); selectItem(m,1); m:choose(1); m:expectGroup("Bois $8")
    m:choose(1); m:expectGroup("Annuler"); m.px=0; m.selection=2; m:run(5)
    assert(not m.activeGroup and m.charges==0)
end
tests["store purchase persists and cannot double debit"]=function()
    local m=visit(); selectItem(m,1); m:choose(2); m:run(10)
    assert(m.charges==1 and m.cash==492 and m.saved.campgear1.wood==1)
    local n=visit({saved=m.saved}); selectItem(n,2); n:choose(2)
    assert(n.saved.campgear1.wood==1 and n.saved.campgear1.matches==10 and n.cash==497)
end
tests["store refuses without funds API or storage"]=function()
    for _,o in ipairs({{cash=7},{missingNative="VISE::_ADD_CASH"},{saveFail=true},{debitFail=true},{saved={campgear1={pending="wood"}}}}) do
        local m=visit(o); selectItem(m,1); m:choose(2); m:run(5)
        assert(m.charges==0 and not (m.saved.campgear1 and m.saved.campgear1.wood))
    end
end
tests["store refunds failed write"]=function()
    local m=visit({failCommit=true}); selectItem(m,1); m:choose(2)
    assert(m.charges==1 and m.cash==500 and not m.saved.campgear1.wood and m:hasLog("rembourse"))
end
tests["store kit places and removes all gear"]=function()
    local m=visit(); selectItem(m,8); m:choose(2)
    local d=m.saved.campgear1
    assert(m.cash==351 and d.bag==1 and not d.large and not d.small and d.kit==1)
    local n=scenario({saved=m.saved}); n:run(45,"F7"); assert(n.next==7 and n.fx)
    n:run(5,"F8"); n:empty(); assert(n.deletes==7)
end
tests["store permanent duplicate refused"]=function()
    local m=visit(); selectItem(m,3); m:choose(2); m:expectGroup("Continuer")
    m:choose(1); m:run(4); m:choose(3); m:expectGroup("Briquet (acquis)")
    m:choose(1); m:run(4); assert(m.charges==1 and m.cash==488)
end
tests["real mode fuel consumed only after ignition"]=function()
    local function stock() return {campgear1={real=true,wood=1,matches=10}} end
    local n=scenario({saved=stock(),failSecond=true}); n:run(35,"F7")
    assert(n.saved.campgear1.wood==1 and n.saved.campgear1.matches==10)
    local m=scenario({saved=stock()}); m:run(30,"F7")
    assert(m.fx and m.saved.campgear1.wood==0 and m.saved.campgear1.matches==9)
    m.py=1; m:run(1,"F9"); selectRow(m,7); m:run(30); assert(m.advances==0)
    m:run(1,"ESCAPE"); m:run(5,"F8"); m:run(30,"F7"); assert(not m.fx)
end
tests["real mode lighter and sleeping bag"]=function()
    local m=scenario({saved={campgear1={real=true,wood=1,matches=5,lighter=1,bag=1}}})
    m:run(30,"F7"); assert(m.fx and m.saved.campgear1.matches==5)
    m.py=1; m:run(1,"F9"); selectRow(m,7); m:run(30); assert(m.advances==1)
end
if extended then
    tests["shop GPS and realism toggle"]=function()
        local m=visit({viseMenu=true}); m:click("shopgps"); assert(m.gps[1]==-2143.3 and m.gps[4]==0)
        m:click("real","toggle",true); assert(m.saved.campgear1.real)
    end
end
tests["store mission lock and two other shops"]=function()
    for _,pos in ipairs({{-5566.5,-1448.4,41.3},{-3150.6,6956.7,139.8}}) do
        local m=scenario({gameUI=true}); m.px,m.py,m.pz=pos[1],pos[2],pos[3]
        m:expectGroup("Rayon camping"); selectItem(m,1); m.mission=true; m.selection=2; m:run(3)
        assert(not m.activeGroup and m.charges==0)
    end
end
tests["store rejects missing model and exact change works"]=function()
    local m=visit({missingModel=true}); selectItem(m,5); m:choose(2); assert(m.charges==0)
    local n=visit({cash=8}); selectItem(n,1); n:choose(2); assert(n.cash==0 and n.saved.campgear1.wood==1)
end
local function bedCamp()
    local m=scenario({gameUI=true,saved={campgear1={bag=1}}})
    m:run(35,"F7"); assert(m.next==4 and m.fx)
    m.px,m.py=-3.20,3.65; m:expectGroup("Utiliser le couchage")
    m:choose(1); m:expectGroup("Se reposer")
    return m
end
tests["bed pause and phone keep clock"]=function()
    for i,hash in ipairs({0xC244946D,0x9074D356}) do
        local m=bedCamp(); m:choose(i); m:expectGroup("Se relever")
        assert(m.scenarios[string.rep(string.char(1),16)]==hash)
        m:run(35); m:choose(1); m:run(5); assert(m.advances==0 and m.animStops==1)
        m:run(5,"F8"); m:empty(); assert(m.deletes==4)
    end
end
tests["lying switches to sleep before clock"]=function()
    local m=bedCamp(); m:choose(1); m:expectGroup("Se relever")
    assert(m.collisions.mint_yogamat_unrolled_01a and not m.solid and math.abs(m.yaw-math.pi/2)<0.001)
    m:choose(2); m:expectGroup("Dormir 6 h"); m:choose(3); m:expectGroup("Dormir 5 h")
    m:choose(1); m:run(12); assert(m.advances==0)
    m:run(16); assert(m.advances==1 and m.animStarts==2 and m.animStops==2 and m.pose.hash==0xCFA764BC)
end
tests["alternative sleep after pillow refusal"]=function()
    local m=scenario({gameUI=true,rejectPillow=true,saved={campgear1={bag=1}}})
    m:run(35,"F7"); m.px,m.py=-3.2,3.65; m:expectGroup("Utiliser le couchage")
    m:choose(1); m:expectGroup("Se reposer"); m:choose(3); m:expectGroup("Dormir 6 h"); m:choose(1)
    m:run(26); assert(m.pose.hash==0xCCB80502 and m.advances==0)
    m:run(24); assert(m.advances==1 and m.animStarts==2)
end
tests["lying interrupted during choice"]=function()
    local m=bedCamp(); m:choose(1); m:expectGroup("Se relever")
    m:choose(2); m:expectGroup("Dormir 6 h"); m.scenarios={}; m:choose(1)
    m:run(32); assert(m.advances==0); m:expectGroup("Utiliser le couchage")
end
tests["no pause shortcut and VISE restore"]=function()
    local m=scenario({camera=true})
    assert(not m.listeners["leonida.camp.menu.v1"]);m:run(35,"F7")
    assert(m.fx);m.listeners["vise.mods.restore_all"]();m:run(5);m:empty()
end
tests["camera lifecycle and opt out"]=function()
    for _,enabled in ipairs({true,false}) do
        local m=scenario({camera=true,gameUI=true,saved={bindings={cinema=enabled},campgear1={bag=1}}})
        m:run(35,"F7"); m.px,m.py=-3.2,3.65; m:expectGroup("Utiliser le couchage")
        m:choose(1); m:expectGroup("Se reposer"); assert(#m.events==0)
        m:choose(2); m:run(8)
        if enabled then assert(type(m.events[1])=="string" and m.events[2]=="phone" and m.events[3]==true) end
        m:run(1,"ESCAPE"); m:run(5)
        if enabled then assert(m.events[#m.events]==false) else assert(#m.events==0) end
    end
end
tests["phone from mat then sleep with midnight preview"]=function()
    local m=scenario({camera=true,showTime=true,gameUI=true,saved={campgear1={bag=1}}})
    m:run(35,"F7");m.px,m.py=-3.2,3.65;m:expectGroup("Utiliser le couchage")
    m:choose(1);m:expectGroup("Se reposer");m:choose(1);m:expectGroup("Se relever")
    m:choose(3);m:expectGroup("Se relever");assert(m.pose.hash==0x9074D356 and m.pose.tp)
    m:choose(2);m:expectGroup("Dormir 6 h (~04:35)");m:choose(1);m:run(12)
    assert(m.pose.hash==0xCFA764BC and m.advances==0)
    m:run(20);assert(m.clock==4 and m.advances==1 and m.events[#m.events]==false)
    local seen={}
    for _,v in ipairs(m.events) do seen[v]=true end
    assert(seen.lounge and seen.phone and seen.sleep)
end
tests["put phone away without sleeping"]=function()
    local m=bedCamp();m:choose(2);m:expectGroup("Se relever");m:choose(3);m:expectGroup("Se relever")
    assert(m.pose.hash==0xC244946D and m.advances==0);m:choose(1);m:run(3)
    assert(m.advances==0 and m.animStops==2)
end
tests["phone sleep stops if a foreign action takes over"]=function()
    local m=bedCamp();m:choose(2);m:expectGroup("Se relever");m:choose(2);m:expectGroup("Dormir 6 h")
    m:choose(1);m:run(3)
    local actor=string.rep(string.char(1),16)
    m.scenarios[actor]=1234;m:run(35)
    assert(m.advances==0 and m.scenarios[actor]==1234 and m.animStops==1)
end
tests["bed timed sleep"]=function()
    local m=bedCamp(); m:choose(3); m:expectGroup("Dormir 6 h"); m:choose(1); m:run(28)
    assert(m.pose.hash==0xCFA764BC and not m.pose.tp)
    assert(m.advances==1 and m.clock==4)
end
tests["bed proximity cancels stale command"]=function()
    local m=bedCamp(); m.px,m.py=0,2; m.selection=2; m:run(2)
    assert(not m.animStarts); m:expectGroup("Interagir avec le feu")
end
tests["bed interrupted automatically"]=function()
    local m=bedCamp(); m:choose(2); m:run(5); m.cutscene=true; m:run(2)
    assert(m.advances==0 and not m.activeGroup and not m.animStops)
end
tests["social sit talk drink and stop"]=function()
    for i=1,2 do
        local m=scenario({gameUI=true,playerLucia=true}); m:run(30,"F7"); m.py=1
        m:expectGroup("Interagir avec le feu"); m:choose(1); m:expectGroup("Dormir"); m:choose(2)
        m:expectGroup("Inviter Lucia"); m:choose(2); m:run(10); assert(m.heading==180)
        m:expectGroup("Interagir avec le feu"); m:choose(1); m:expectGroup("Dormir"); m:choose(2)
        m:expectGroup("On se pose ?"); m:choose(i); m:expectGroup("Se relever")
        m:choose(2); m:expectGroup("On reste encore ?"); m:choose(1); m:expectGroup("Continuer")
        m:choose(3); m:run(5); assert(m.advances==0 and m.scenarios[string.rep(string.char(4),16)]==0x74A70E3A)
        m:run(5,"F8"); m:empty()
    end
end
tests["bed rejection leaves working camp"]=function()
    local m=scenario({gameUI=true,rejectBed=true,rejectMat=true,saved={campgear1={bag=1}}})
    m:run(35,"F7"); assert(m.fx and m.next==2); m.px,m.py=0,2
    m:expectGroup("Interagir avec le feu"); m:run(5,"F8"); m:empty()
end
tests["bed cleanup during phone"]=function()
    local m=bedCamp(); m:choose(2); m:expectGroup("Se relever")
    m.px=80; m:run(5); m:empty(); assert(m.advances==0 and m.animStops==1)
end
local function chairCamp(rotated,flip,noChair)
    local m=scenario({gameUI=true,rotate=rotated,noChair=noChair,saved={bindings={flip=flip,raised=flip},campgear1={chair=1,equip_chair=true}}})
    m:run(35,"F7"); m.px,m.py=m.chair.x,m.chair.y
    m:expectGroup("S'asseoir face au feu"); m:choose(1); m:expectGroup("Se relever")
    return m
end
tests["chair centered and faces fire for two headings"]=function()
    for _,rot in ipairs({true,false}) do
        local m=chairCamp(rot,false,false)
        assert(m.chair.x==(rot and -1.45 or 0) and m.chair.y==(rot and 0 or 1.45))
        assert(not m.pose.tp and m.solid and math.abs((rot and -m.pose.x or m.pose.y)-1.70)<0.001)
        assert(m.pose.hash==0xCE2530B4 and math.abs(m.pose.z-10.44)<0.001 and math.abs(m.yaw-m.pose.yaw-math.pi)<0.001)
        assert(math.abs(m.pose.yaw-(rot and math.pi/2 or 0))<0.001)
        m:choose(1); m:run(3); assert(m.animStops==1 and m.advances==0)
    end
end
tests["chair flip leaves actor facing fire"]=function()
    local m=chairCamp(false,true,false)
    assert(math.abs(m.yaw)<0.001 and m.pose.yaw==0 and math.abs(m.pose.z-10.50)<0.001)
end
tests["seat refusal tries ground in front of chair"]=function()
    local m=chairCamp(false,false,true); m:run(27)
    assert(m.pose.hash==0x74A70E3A and m.pose.yaw==0 and math.abs(m.pose.y-2.1)<0.01)
    m:choose(1); m:run(3); assert(m.animStops==1)
end
tests["bed alternate mat after rejection"]=function()
    local m=scenario({gameUI=true,rejectBed=true,saved={campgear1={bag=1}}})
    m:run(35,"F7"); assert(m.fx and m.next==4); m.px,m.py=-3.20,3.65
    m:expectGroup("Utiliser le couchage"); m:run(5,"F8"); m:empty()
end
tests["bed refuses silent skip without scenario or API"]=function()
    for _,o in ipairs({{animFail=true},{missingNative="TASK::TASK_START_SCENARIO_AT_POSITION"}}) do
        o.gameUI=true; o.saved={campgear1={bag=1}}; local m=scenario(o)
        m:run(35,"F7"); m.px,m.py=-3.20,3.65; m:expectGroup("Utiliser le couchage")
        m:choose(1); m:expectGroup("Se reposer"); m:choose(3); m:expectGroup("Dormir 6 h"); m:choose(1)
        m:run(54); assert(m.advances==0 and m.clock==22)
        if o.animFail then assert(m.animStarts==2 and m.pose.hash==0xCCB80502) end
    end
end
tests["fallback cancellation and range"]=function()
    for _,cancel in ipairs({true,false}) do
        local m=bedCamp(); m:choose(4); m:expectGroup("Utiliser le couchage"); m:choose(2)
        m:expectGroup("Dormir 6 h"); m:choose(1)
        if cancel then m:expectGroup("Annuler le repos"); m:choose(1) else m.px=12 end
        m:run(20); assert(m.advances==0 and not m.animStarts)
    end
end
tests["bed phone and sleep anchor despite player height"]=function()
    local m=scenario({gameUI=true,saved={campgear1={bag=1}}}); m:run(35,"F7")
    m.px,m.py,m.pz=-3,3.6,11.1; m:expectGroup("Utiliser le couchage")
    m:choose(1); m:expectGroup("Se reposer"); m:choose(2); m:run(3)
    assert(m.pose.hash==0x9074D356 and m.pose.x==-3.20 and math.abs(m.pose.y-3.65)<0.001)
end
local function boombox(o)
    o=o or {}; o.radio=true; o.gameUI=true
    local m=scenario(o); m:run(35,"F7"); assert(m.fx and m.box and not m.playing)
    m.px,m.py=m.rx,m.ry
    m:expectGroup("Boombox"); m:choose(1); m:expectGroup("Allumer")
    return m
end
tests["boombox controller power station loop volume stop"]=function()
    local m=boombox(); m:choose(1); m:run(9)
    assert(m.playing and m.station==99 and m.volume==0.5 and m:hasLog("Station 1/2"))
    m:choose(3); m:run(5); assert(m.station==121)
    m:choose(2); m:run(5); assert(m.station==99)
    m:choose(4); m:expectGroup("Changer le volume"); m:choose(1); m:run(5); assert(m.volume==0.75)
    m:choose(2); m:expectGroup("Eteindre"); m:choose(1); assert(not m.playing)
    m:run(5,"F8"); m:empty()
end
tests["boombox removal distance and reload stop audio"]=function()
    for i=1,3 do
        local m=boombox(); m:choose(1); assert(m.playing)
        if i==1 then m:run(6,"F8") elseif i==2 then m.px=78; m:run(5) else m.unload("reload") end
        assert(not m.playing); m:empty()
    end
end
tests["boombox audio refusals leave fire intact"]=function()
    for _,o in ipairs({{emptyRadio=true},{noEmitter=true},{tuneFail=true}}) do
        local m=boombox(o); m:choose(1); m:run(9); assert(m.fx and not m.playing and m:hasLog("RADIO:"))
    end
end
tests["boombox unconfirmed playback and missing volume"]=function()
    local m=boombox({mismatch=true,missingNative="AUDIO::_SET_ENTITY_RADIO_VOLUME"}); m:choose(1); m:run(9)
    assert(m.playing and m:hasLog("Audio non confirme")); m:run(5,"F8"); m:empty()
end
tests["boombox failed spawn preserves bed"]=function()
    local m=scenario({radio=true,rejectBox=true,gameUI=true,saved={campgear1={bag=1}}})
    m:run(40,"F7"); assert(m.fx and m.next==4); m.px,m.py=-3.20,3.65; m:expectGroup("Utiliser le couchage")
end
if extended then
    tests["boombox VISE controls and toggle"]=function()
        local m=scenario({radio=true,viseMenu=true}); m:run(35,"F7"); m.py=1
        m:click("radioPower"); assert(m.playing); m:click("radioNext"); assert(m.station==121)
        m:click("radioEnabled","toggle",false); assert(m.saved.bindings.radio==false)
        m:run(5,"F8"); m:empty(); m:run(35,"F7"); assert(m.next==5 and m.fx)
    end
end
tests["cook beside chair while standing"]=function()
    local m=scenario({radio=true,gameUI=true,saved={campgear1={veg=2,chair=1,equip_chair=true}}})
    m:run(40,"F7");m.py=1.25;m:expectGroup("S'asseoir face au feu");m:choose(3)
    m:expectGroup("Legumes grilles (2 legumes)");m:choose(1);m:run(24)
    assert(m.saved.campgear1.grilled==1 and not m.playing);m:run(6,"F8");m:empty()
end
tests["chair only offers stand even with a radio"]=function()
    local m=scenario({radio=true,gameUI=true,saved={campgear1={chair=1,equip_chair=true}}})
    m:run(40,"F7"); m.py=1.25; m:expectGroup("S'asseoir face au feu"); m:choose(1)
    m:expectGroup("Se relever");assert(#m.groups[m.activeGroup]==1 and not m.playing)
    m:choose(1);m:run(4);assert(m.animStops==1);m:run(5,"F8");m:empty()
end
tests["chair alternate lean pose"]=function()
    local m=chairCamp(false,false,"first"); m:run(14)
    assert(m.pose.tp and m.pose.hash==0x2B70AE24 and m.animStarts==2)
    m:choose(1); m:run(3); assert(m.animStops==1)
end
tests["lower pillow and saved setting"]=function()
    local m=scenario({saved={campgear1={bag=1}}})
    m:run(1,"F9");m:run(1,"UP");m:run(1,"ENTER");m:run(1,"DOWN");m:run(1,"DOWN");m:run(1,"ENTER")
    m:run(1,"ESCAPE");m:run(1,"ESCAPE");m:run(36,"F7")
    assert(m.saved.bindings.lowPillow and math.abs(m.lift+0.07)<0.001)
end
tests["fit pillow only for plausible head positions"]=function()
    for _,z in ipairs({10.24,11.8}) do
        local m=scenario({head=z,gameUI=true,saved={campgear1={bag=1}}})
        m:run(35,"F7");m.px,m.py=-3.2,3.65;m:expectGroup("Utiliser le couchage")
        m:choose(1);m:expectGroup("Se reposer");m:choose(1);m:run(16)
        if z<11 then assert(m.moves==3 and math.abs(m.pillowY-2.89)<0.001) else assert(m.moves==2) end
    end
end
tests["bed and blanket move together with sleep pose"]=function()
    for _,high in ipairs({true,false}) do
        local m=scenario({gameUI=true,saved={bindings={highMat=high},campgear1={bag=1}}})
        m:run(36,"F7"); assert(m.moves==2 and math.abs(m.lift+0.13-(high and 0.22 or 0.1))<0.001)
        m.px,m.py=-3.20,3.65; m:expectGroup("Utiliser le couchage"); m:choose(1); m:expectGroup("Se reposer")
        m:choose(1); assert(math.abs(m.pose.z-10.025-m.lift-0.13)<0.001)
    end
end
tests["wheel selects station and closes on departure"]=function()
    local m=scenario({gameUI=true,radio=true,wheel=true})
    m:run(35,"F7"); assert(m.boxModel=="prop_am_radio_01a"); m.px,m.py=m.rx,m.ry
    m:expectGroup("Boombox"); m:choose(2); assert(m.opened and m.labels[2]=="Station 2")
    m.choice=2; m:run(1); assert(not m.opened and m.station==121)
    m:run(6,"F8"); m:empty()
    local n=scenario({gameUI=true,radio=true,wheel=true,saved={bindings={oldBox=true}}})
    n:run(35,"F7"); assert(n.boxModel=="prop_am_excon_boombox_01a")
    n.px,n.py=n.rx,n.ry; n:expectGroup("Boombox"); n:choose(2); n.px=14; n:run(2); assert(not n.opened and not n.playing)
end
tests["wheel missing falls back to native groups"]=function()
    local m=scenario({gameUI=true,radio=true,noHud=true})
    m:run(35,"F7"); m.px,m.py=m.rx,m.ry; m:expectGroup("Boombox"); m:choose(2)
    m:expectGroup("Allumer"); m:choose(1); assert(m.playing)
end
local names={}; for n in pairs(tests) do names[#names+1]=n end; table.sort(names)
for _,n in ipairs(names) do tests[n](); print("PASS "..n) end
print(("PASS %d/%d"):format(#names,#names))
