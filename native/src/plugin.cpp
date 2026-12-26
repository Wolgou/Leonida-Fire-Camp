// Standalone ViceHook plugin, Windows x64. No Lua or Kerosene API required.
// Public ViceHook ABI references: SDK main.h, types.h, nativecaller.h (MIT).
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include "campfire.hpp"
#include <cstring>
#include <cwchar>
#include <stdexcept>
#include <type_traits>
#include <memory>

namespace {
HMODULE hook=nullptr;
#ifndef LC_KEROSENE
HMODULE module=nullptr;
#endif
using Handler=void(*)(DWORD,WORD,BYTE,BOOL,BOOL,BOOL,BOOL);
template<class T> T lookup(const char* name){return reinterpret_cast<T>(GetProcAddress(hook,name));}
struct Api {
    void(*reg)(HMODULE,void(*)())=nullptr;
    void(*unreg)(HMODULE)=nullptr;
    void(*wait)(DWORD)=nullptr;
    void(*init)(std::uint64_t)=nullptr;
    void(*push)(std::uint64_t)=nullptr;
    std::uint64_t*(*call)()=nullptr;
    BOOL(*exists)(std::uint64_t)=nullptr;
    BOOL(*spawn)(std::uint64_t,lc::Vec,lc::Entity*)=nullptr;
    void(*keyReg)(Handler)=nullptr;
    void(*keyUnreg)(Handler)=nullptr;
    void(*unloadReg)(HMODULE,void(*)())=nullptr;
    void(*rect)(float,float,float,float,std::uint32_t)=nullptr;
    void(*text)(const char*,float,float,float,std::uint32_t,int)=nullptr;
    void(*block)(std::uint32_t)=nullptr;
    void(*log)(const char*)=nullptr;
    void(*notify)(const char*)=nullptr;
    std::uint32_t(*version)()=nullptr;
    int(*feature)(const char*)=nullptr;
    BOOL(*down)(int)=nullptr;
    bool resolve(){
#define GET(field,name) field=lookup<decltype(field)>(name)
        GET(wait,"scriptWait");GET(init,"nativeInit");GET(push,"nativePush64");GET(call,"nativeCall");
        GET(exists,"nativeExists");GET(spawn,"spawnObject");GET(keyReg,"keyboardHandlerRegister");
        GET(keyUnreg,"keyboardHandlerUnregister");GET(unloadReg,"unloadHandlerRegister");
        GET(rect,"drawRect");GET(text,"drawText");GET(block,"blockGameInput");GET(log,"logLine");
        GET(notify,"showNotification");GET(version,"getGameVersion");GET(feature,"getHookFeature");GET(down,"keyIsDown");
#undef GET
        return wait&&init&&push&&call&&exists&&spawn&&keyReg&&keyUnreg&&unloadReg&&rect&&text&&block&&version;
    }
} api;
template<class T> void push(const T& value){
    static_assert(sizeof(T)<=16&&std::is_trivially_copyable_v<T>);
    std::uint64_t cells[2]{};
    std::memcpy(cells,&value,sizeof value);
    api.push(cells[0]);
    if constexpr(sizeof(T)>8)api.push(cells[1]);
}
template<class R,class...A> R call(std::uint64_t id,A... args){
    api.init(id);(push(args),...);
    auto raw=api.call();
    if constexpr(!std::is_void_v<R>){
        if(!raw)throw std::runtime_error("native result unavailable");
        if constexpr(std::is_same_v<R,bool>)return (raw[0]&0xff)!=0;
        else {R out{};std::memcpy(&out,raw,sizeof out);return out;}
    }
}
constexpr std::uint32_t joaat(const char* s){
    std::uint32_t h=0;
    for(;*s;++s){char c=*s;if(c>='A'&&c<='Z')c=char(c+32);h+=std::uint8_t(c);h+=h<<10;h^=h>>6;}
    h+=h<<3;h^=h>>11;h+=h<<15;return h;
}
constexpr auto asset=joaat("ent_core_amb"),effect=joaat("ent_amb_fire_campfire");
// Audited 1.0.2.1 identifiers, checked before any camp creation.
constexpr std::uint64_t PLAYER=0x6471F11FF69D8A77ull,EXISTS=0xD1F0E9882BD42914ull,
    VEHICLE=0xE2DA35F466854298ull,DEAD=0x7736AFC7CCE82124ull,WATER=0x53BB98DC221A3EDAull,
    COORDS=0x6C660BB25792A0F9ull,OFFSET=0x4F1ED7B7E7660CD7ull,COLLISION=0x9D5FCC36F5C8DF0Eull,
    COLLISION_LOADED=0xEC63BA54940423B9ull,GROUND=0x9CE61954D5D63565ull,REQUEST=0x43F2B1700D4DCAC4ull,
    LOADED=0x6EC70A299A448D0Dull,RELEASE=0x61E37E5D0DF7997Dull,MISSION=0xF7D1A79123E63D77ull,
    PLACE=0x6188D2D66A786EC4ull,FREEZE=0x294E68AB82610485ull,DELETE_OWNED=0x42E65B68B32C7387ull,
    USE=0x3DCB22ED5EF24F80ull,START=0x98DF1D7AC33CD18Cull,FX_EXISTS=0x9E1770D5622A500Aull,
    STOP=0xF774ECC4DD68F0C5ull,LIGHT=0xF206D80B2D261FB3ull,
    ADVANCE=0x88FE2CC95483DAE3ull,FADED_IN=0x0430B50DC8065BD9ull,CUTSCENE=0x5729033625EDA6F2ull;
constexpr std::uint64_t required[]={PLAYER,EXISTS,VEHICLE,DEAD,WATER,COORDS,OFFSET,COLLISION,COLLISION_LOADED,GROUND,
    REQUEST,LOADED,RELEASE,MISSION,PLACE,FREEZE,DELETE_OWNED,USE,START,FX_EXISTS,STOP,LIGHT};
std::wstring iniPath(){
    // Hook folder (stable even if this ASI is loaded from a temporary copy).
    std::wstring path(32768,L'\0');DWORD n=GetModuleFileNameW(hook,path.data(),DWORD(path.size()));
    if(!n||n>=path.size())return {};
    path.resize(n);auto slash=path.find_last_of(L"\\/");
    if(slash==std::wstring::npos)return {};
    return path.substr(0,slash+1)+L"LeonidaCampfire.ini";
}
class HookGame final:public lc::Game {
    std::wstring ini=iniPath();
    bool checked=false;
public:
    lc::Bindings load(){
        lc::Bindings b;
        if(ini.empty())return b;
        wchar_t value[128]{};
        GetPrivateProfileStringW(L"Controls",L"Bindings",L"120,118,119",value,128,ini.c_str());
        int menu=0,create=0,remove=0;wchar_t tail=0;
        if(std::swscanf(value,L"%d,%d,%d %lc",&menu,&create,&remove,&tail)==3){
            lc::Bindings saved{menu,create,remove};if(saved.valid())return saved;
        }
        return b;
    }
    bool save(lc::Bindings b)override{
        if(ini.empty()||!b.valid())return false;
        wchar_t value[64]{};
        if(std::swprintf(value,64,L"%d,%d,%d",b.menu,b.create,b.remove)<0)return false;
        return WritePrivateProfileStringW(L"Controls",L"Bindings",value,ini.c_str())!=FALSE;
    }
    bool ready()override{
        if(api.version()!=1794606036u)return false;
        if(!checked){
            for(auto id:required)if(!api.exists(id))return false;
            if(api.feature&&api.feature("spawnObject")==0)return false;
            checked=true;
        }
        return true;
    }
    lc::Entity player()override{return call<lc::Entity>(PLAYER);}
    bool exists(lc::Entity e)override{return e.valid()&&call<bool>(EXISTS,e);}
    bool alive(lc::Entity e)override{return exists(e)&&!call<bool>(DEAD,e,true);}
    bool suitable(lc::Entity e)override{return alive(e)&&!call<bool>(VEHICLE,e,false,false,false)&&!call<bool>(WATER,e);}
    lc::Vec coords(lc::Entity e)override{return call<lc::Vec>(COORDS,e,true);}
    lc::Vec offset(lc::Entity e,float x,float y)override{return call<lc::Vec>(OFFSET,e,lc::Vec{x,y,0,0});}
    bool ground(lc::Vec p,lc::Vec& out)override{
        call<void>(COLLISION,p);
        if(!call<bool>(COLLISION_LOADED,p))return false;
        alignas(16) float z=0;alignas(16) lc::Vec normal{};
        auto q=p;q.z+=1.5f;
        if(!call<bool>(GROUND,q,&z,&normal)||!std::isfinite(z)||!std::isfinite(normal.z)||std::fabs(z-p.z)>2.0f||normal.z<0.85f)return false;
        p.z=z;out=p;return true;
    }
    void requestAsset()override{call<void>(REQUEST,asset);}
    bool assetLoaded()override{return call<bool>(LOADED,asset);}
    void releaseAsset()override{call<void>(RELEASE,asset);}
    bool spawn(std::uint64_t model,lc::Vec p,lc::Entity& e)override{return api.spawn(model,p,&e)!=FALSE;}
    bool place(lc::Entity e)override{
        if(!exists(e))return false;
        call<void>(MISSION,e,true,true);
        if(!call<bool>(PLACE,e,false)||call<bool>(WATER,e))return false;
        call<void>(FREEZE,e,true);return true;
    }
    bool erase(lc::Entity e)override{
        if(!exists(e))return true;
        call<void>(MISSION,e,true,true);
        alignas(16) lc::Entity ref=e;call<void>(DELETE_OWNED,&ref);
        return !exists(e);
    }
    int startFx(lc::Vec p)override{
        call<void>(USE,asset);
        return call<int>(START,effect,p,lc::Vec{},1.0f,false,false,false,false,0);
    }
    bool fxExists(int id)override{return call<bool>(FX_EXISTS,id);}
    void stopFx(int id)override{call<void>(STOP,id);} // ABI audit: extra legacy cell ignored.
    void light(lc::Vec p,float a)override{call<void>(LIGHT,p,255,124,49,7.0f,a);}
    bool restAllowed()override{
        // Fail closed if clock/fade/cutscene probes are unavailable; never force game state.
        return api.exists(ADVANCE)&&api.exists(FADED_IN)&&api.exists(CUTSCENE)
            &&call<bool>(FADED_IN)&&!call<bool>(CUTSCENE);
    }
    bool advanceHours(int n)override{
        if(n!=1&&n!=3&&n!=6&&n!=8)return false;
        if(!restAllowed())return false;
        call<void>(ADVANCE,n,0,0);return true;
    }
    void message(const std::string& str)override{
        auto line="[Leonida Campfire] "+str;
        if(api.log)api.log(line.c_str());
        if(api.notify)api.notify(line.c_str());
    }
};
#ifdef LC_KEROSENE
}
#else
std::unique_ptr<HookGame> game;
std::unique_ptr<lc::Campfire> camp;
lc::Input pending;
std::array<bool,256> held{};
bool keyRegistered=false;
void onKey(DWORD k,WORD,BYTE,BOOL,BOOL,BOOL wasDown,BOOL up){
    if(k>=256)return;
    held[k]=!up;
    if(!up&&!wasDown)pending.press[k]=true;
}
bool down(int k){return api.down?api.down(k)!=FALSE:held[std::size_t(k)];}
void drawMenu(){
    if(!camp->menu)return;
    constexpr float x=0.32f,y=0.255f,w=0.36f,h=0.49f,rh=0.043f;
    api.rect(x,y,w,h,0x0E1418F5);api.rect(x,y,w,0.004f,0xFA8038FF);
    api.text("LEONIDA CAMPFIRE",x+0.016f,y+0.012f,0.026f,0xFFAF59FF,0);
    api.text(camp->status(),x+0.016f,y+0.046f,0.018f,0xC2D3DBFF,0);
    auto rows=camp->rows();
    for(std::size_t i=0;i<rows.size();++i){
        float ry=y+0.076f+float(i)*rh;
        if(camp->row==int(i))api.rect(x+0.008f,ry,w-0.016f,rh-0.003f,0x42291AFF);
        auto label=(camp->row==int(i)?"> ":"  ")+rows[i];
        api.text(label.c_str(),x+0.016f,ry+0.008f,0.020f,0xFFFFFFFF,0);
    }
    api.text(camp->capture>=0?"Appuyer sur une touche | Echap : annuler":"Fleches : naviguer | Entree : choisir | Echap : fermer",x+0.016f,y+h-0.055f,0.015f,0xD9E1E5FF,0);
    api.text(camp->notice.empty()?"Secours : Ctrl + Maj + F9":camp->notice.c_str(),x+0.016f,y+h-0.028f,0.015f,0xFFAF59FF,0);
}
void cleanupBeforeReload(){
    if(camp){try{camp->cleanup();}catch(...){if(api.log)api.log("[Leonida Campfire] nettoyage incomplet");}camp.reset();}
    game.reset();
    if(keyRegistered){api.keyUnreg(onKey);keyRegistered=false;}
}
void scriptMain(){
    if(!api.resolve()){
        if(api.log)api.log("[Leonida Campfire] exports ViceHook manquants; mod inactif");
        return;
    }
    game=std::make_unique<HookGame>();
    camp=std::make_unique<lc::Campfire>(*game,game->load());
    api.unloadReg(module,cleanupBeforeReload);
    api.keyReg(onKey);keyRegistered=true;
    game->message("v0.4.0 ASI | menu "+lc::keyName(camp->bind.menu)+" | solo");
    for(;;){
        try {
            lc::Input in=pending;pending={};
            in.recovery=in.has(lc::F9)&&(down(VK_CONTROL)||down(VK_LCONTROL)||down(VK_RCONTROL))&&(down(VK_SHIFT)||down(VK_LSHIFT)||down(VK_RSHIFT));
            auto now=GetTickCount64();
            if(camp->menu||camp->rest!=lc::Rest::None)api.block(1);
            camp->tick(in,now);
            if(camp->menu||camp->rest!=lc::Rest::None)api.block(1);
            drawMenu();
            if(camp->rest!=lc::Rest::None){
                auto alpha=std::uint32_t(std::clamp(camp->darkness(now),0.0f,1.0f)*255);
                api.rect(0,0,1,1,alpha);
                if(alpha>128)api.text("Repos au camp...",0.5f,0.48f,0.027f,0xFFFFFFFF,1);
            }
        }catch(const std::exception& e){game->message(e.what());try{camp->cleanup();}catch(...){}}
        api.wait(0);
    }
}
}
BOOL WINAPI DllMain(HMODULE h,DWORD reason,LPVOID reserved){
    if(reason==DLL_PROCESS_ATTACH){
        module=h;hook=GetModuleHandleW(L"ViceHook.dll");
        if(!hook)return TRUE;
        api.reg=lookup<decltype(api.reg)>("scriptRegister");
        api.unreg=lookup<decltype(api.unreg)>("scriptUnregister");
        if(api.reg&&api.unreg)api.reg(module,scriptMain);
    }else if(reason==DLL_PROCESS_DETACH&&!reserved){
        // Native cleanup runs in unloadHandlerRegister on the game thread, not under loader lock.
        if(keyRegistered&&api.keyUnreg){api.keyUnreg(onKey);keyRegistered=false;}
        if(api.unreg)api.unreg(module);
    }
    return TRUE;
}

#endif
