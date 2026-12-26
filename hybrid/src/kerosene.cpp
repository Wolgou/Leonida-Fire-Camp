// Reuse the ViceHook game adapter without its standalone entry or keyboard handler.
#define LC_KEROSENE
#include "../../native/src/plugin.cpp"
#include <kerosene_addon.h>
#include <cstdio>
KEROSENE_ADDON_MANIFEST("wolgou.leonida.campfire","Leonida Campfire","0.15.0",0);
namespace {
struct Session {
    HookGame game;
    lc::Campfire fire{game};
    bool busy=false;
    int command=-1;
    void clear() noexcept {try{fire.cleanup();}catch(...){}}
};
std::shared_ptr<Session> current;
const KeroseneApiV1* host=nullptr;
int actions[]={0,1,2,3,4,5,6};
const char* labels[]={"Installer le feu","Retirer le feu","Dormir 1 h","Dormir 3 h","Dormir 6 h","Dormir 8 h","Annuler le repos"};
void KEROSENE_CALL selectAction(void* arg){
    if(current)current->command=*static_cast<int*>(arg);
}
void step(Session& s,int cmd){
    lc::Input in{};
    auto& c=s.fire;
    lc::Action a=lc::Action::None;
    if(cmd==1){c.cleanup();return;}
    if(cmd==6)in.press[lc::Escape]=true;
    if(c.rest==lc::Rest::None){
        if(cmd==0)a=lc::Action::Create;
        if(cmd>=2&&cmd<=5){c.hourIndex=cmd-2;a=lc::Action::Sleep;}
    }
    auto now=GetTickCount64();
    c.tick(in,now,a);
    if(c.rest!=lc::Rest::None)api.rect(0,0,1,1,static_cast<uint32_t>(255*c.darkness(now)));
}
void KEROSENE_CALL spawnJob(void*){
    auto s=current;
    if(!s||!s->busy)return;
    try{if(s->command!=1)step(*s,-1);}catch(...){s->command=1;}
    s->busy=false;
    if(current!=s)s->clear();
}
void KEROSENE_CALL update(void*,double){
    auto s=current;
    if(!s||s->busy)return;
    try{
        int cmd=s->command;s->command=-1;
        if(s->fire.phase==lc::Phase::Spawn&&cmd!=1){
            s->busy=true;
            if(host->post_job(host->context,"Leonida Campfire",spawnJob,nullptr)!=KEROSENE_OK){
                s->busy=false;s->command=1;
                host->notify(host->context,"Creation indisponible, camp annule.");
            }
        }else step(*s,cmd);
    }catch(...){s->command=1;}
}
}
static void teardown(){
    auto s=current;current.reset();host=nullptr;
    if(s&&!s->busy)s->clear();
}
extern "C" {
KEROSENE_EXPORT int32_t KEROSENE_CALL kerosene_addon_info(KeroseneAddonInfoV1* out){
    if(!out)return KEROSENE_BAD_ARG;
    out->abi_major=KEROSENE_ADDON_ABI_MAJOR;out->abi_minor=0;
    std::snprintf(out->id,sizeof out->id,"wolgou.leonida.campfire");
    std::snprintf(out->name,sizeof out->name,"Leonida Campfire");
    std::snprintf(out->version,sizeof out->version,"0.15.0");
    return KEROSENE_OK;
}
KEROSENE_EXPORT int32_t KEROSENE_CALL kerosene_addon_init(const KeroseneApiV1* a){
    if(!a||a->abi_major!=KEROSENE_ADDON_ABI_MAJOR)return KEROSENE_UNSUPPORTED_ABI;
    hook=GetModuleHandleW(L"ViceHook.dll");
    if(!hook||!api.resolve()||api.version()!=1794606036u||current)return KEROSENE_ERROR;
    try{
        auto s=std::make_shared<Session>();
        auto page=a->menu_create(a->context,"Leonida Campfire");
        if(!page)return KEROSENE_ERROR;
        for(int& i:actions)
            if(!a->add_action(a->context,page,labels[i],i>=2&&i<=5?"A pied a moins de 3 m, avec fondu.":"Mode histoire",selectAction,&i))
                return KEROSENE_ERROR;
        if(a->register_tick(a->context,update,nullptr)!=KEROSENE_OK)return KEROSENE_ERROR;
        static bool registered=false;
        if(!registered){
            HMODULE self{};
            if(GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                                  reinterpret_cast<LPCWSTR>(&actions),&self)){
                api.unloadReg(self,teardown);registered=true;
            }
        }
        host=a;current=s;return KEROSENE_OK;
    }catch(...){return KEROSENE_ERROR;}
}
KEROSENE_EXPORT void KEROSENE_CALL kerosene_addon_shutdown(){
    teardown();
}
}
