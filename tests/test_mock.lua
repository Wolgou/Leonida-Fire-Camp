-- Lua 5.3+ / texlua mock harness. It executes the actual mod source.
-- No game, DLL, network, or original game assets are involved.
local source = arg[1] or "scripts/leonida_campfire.luau"
local function scenario(options)
    options = options or {}
    local m = {key=nil, logs={}, calls={}, objects={}, pending={}, next=0,
        px=0, py=0, pz=10, fx=false, asset=false, ticks=0, deletes=0}
    local function h(n) return string.rep(string.char(n),16) end
    local natives = {}
    local function define(n, sig, f) natives[n]={sig,f} end
    local function yes() return true end
    local function no() return false end
    local function noop() end
    define("PLAYER::PLAYER_PED_ID","->h",function() return h(1) end)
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
        m.objects[b.handle]=nil; m.deletes=m.deletes+1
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
        storage={get=function(k) return options.bindings and options.bindings[k] end},
        log=function(s) m.logs[#m.logs+1]=s end,
        on_tick=function(f) m.tick=f end, on_unload=function(f) m.unload=f end,
        joaat=function(s) return 3000000000 end, mm3_64=function(s) return s end,
        input={just_pressed=function(k) return m.key==k end},
        native={available=yes, handle_valid=function(s) return type(s)=="string" and #s==16 end,
            resolve=function(n) if not options.incompatible and natives[n] then return "0x1234" end end,
            call=function(n,s,...)
                local d=assert(natives[n],n); assert(d[1]==s,n.." signature "..s)
                m.calls[#m.calls+1]=n; return d[2](...)
            end}
    }
    assert(loadfile(source,"t",env))()
    function m:run(n,k)
        for i=1,n do self.key=(i==1 and k or nil); self.tick(0.25); self.ticks=self.ticks+1 end
        self.key=nil
        for _,s in ipairs(self.logs) do assert(not s:find("Erreur native"),s) end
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
local names={}; for n in pairs(tests) do names[#names+1]=n end; table.sort(names)
for _,n in ipairs(names) do tests[n](); print("PASS "..n) end
print(("PASS %d/%d"):format(#names,#names))
