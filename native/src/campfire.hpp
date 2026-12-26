#pragma once
#include <array>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>
#include <vector>

namespace lc {
using Key=int;
constexpr Key F7=0x76,F8=0x77,F9=0x78, Up=0x26,Down=0x28,Left=0x25,Right=0x27,Enter=0x0d,Escape=0x1b;
inline bool allowed(Key k) {return (k>=0x70&&k<=0x87)||(k>=0x41&&k<=0x5a)||(k>=0x30&&k<=0x39)||(k>=0x60&&k<=0x69)||k==0x21||k==0x22||k==0x23||k==0x24;}
inline std::string keyName(Key k) {
    if(k>=0x70&&k<=0x87)return "F"+std::to_string(k-0x70+1);
    if(k>=0x60&&k<=0x69)return "NUMPAD"+std::to_string(k-0x60);
    if((k>=0x41&&k<=0x5a)||(k>=0x30&&k<=0x39))return std::string(1,char(k));
    switch(k){case 0x21:return "PAGE UP";case 0x22:return "PAGE DOWN";case 0x23:return "END";case 0x24:return "HOME";default:return "?";}
}
struct Bindings {
    Key menu=F9,create=F7,remove=F8;
    bool valid()const{return allowed(menu)&&allowed(create)&&allowed(remove)&&menu!=create&&menu!=remove&&create!=remove;}
};
struct Input {std::array<bool,256> press{};bool recovery=false;bool has(Key k)const{return k>=0&&k<256&&press[std::size_t(k)];}};
struct Entity {std::uint64_t a=0,b=0;bool valid()const{return a||b;}bool operator==(const Entity&)const=default;};
struct Vec {float x=0,y=0,z=0,w=0;};
static_assert(sizeof(Entity)==16&&sizeof(Vec)==16);
inline bool finite(Vec v){return std::isfinite(v.x)&&std::isfinite(v.y)&&std::isfinite(v.z);}
inline float distance(Vec a,Vec b){return std::hypot(a.x-b.x,a.y-b.y,a.z-b.z);}
enum class Phase {Idle,Ground,Asset,Spawn,Active};
enum class Rest {None,FadeOut,FadeIn};
enum class Action {None,Create,Remove,Sleep};

struct Game {
    virtual ~Game()=default;
    virtual bool ready()=0;
    virtual Entity player()=0;
    virtual bool exists(Entity)=0;
    virtual bool suitable(Entity)=0;
    virtual bool alive(Entity)=0;
    virtual Vec coords(Entity)=0;
    virtual Vec offset(Entity,float,float)=0;
    virtual bool ground(Vec,Vec&)=0;
    virtual void requestAsset()=0;
    virtual bool assetLoaded()=0;
    virtual void releaseAsset()=0;
    virtual bool spawn(std::uint64_t,Vec,Entity&)=0;
    virtual bool place(Entity)=0;
    virtual bool erase(Entity)=0;
    virtual int startFx(Vec)=0;
    virtual bool fxExists(int)=0;
    virtual void stopFx(int)=0;
    virtual void light(Vec,float)=0;
    virtual bool restAllowed()=0;
    virtual bool advanceHours(int)=0;
    virtual bool save(Bindings)=0;
    virtual void message(const std::string&)=0;
};
class Campfire {
public:
    explicit Campfire(Game& game,Bindings saved={}):bind(saved.valid()?saved:Bindings{}),g(game){}
    Bindings bind;
    bool menu=false;
    int row=0,capture=-1,hourIndex=2;
    std::string notice;
    Phase phase=Phase::Idle;
    Rest rest=Rest::None;
    int hours()const{return std::array<int,4>{1,3,6,8}[std::size_t(hourIndex)];}
    float darkness(std::uint64_t now)const {
        if(rest==Rest::None)return 0;
        float t=std::min(1.0f,float(now-restSince)/500.0f);
        return rest==Rest::FadeOut?t:1-t;
    }
    std::vector<std::string> rows()const {
        return {"Installer le feu","Retirer le feu","Dormir "+std::to_string(hours())+" h  < >",
            "Ouvrir / fermer    ["+keyName(bind.menu)+"]",
            "Installer (raccourci)    ["+keyName(bind.create)+"]",
            "Retirer (raccourci)    ["+keyName(bind.remove)+"]",
            "Reinitialiser les touches","Fermer"};
    }
    const char* status()const {
        switch(phase){case Phase::Idle:return "Camp : inactif";case Phase::Ground:return "Camp : recherche du sol";
        case Phase::Asset:return "Camp : chargement";case Phase::Spawn:return "Camp : installation";case Phase::Active:return "Camp : allume";}
        return "";
    }
    void tick(const Input& input,std::uint64_t now,Action command=Action::None) {
        if(rest==Rest::FadeOut && input.has(Escape)){
            const auto elapsed=std::min<std::uint64_t>(500,now-restSince);
            rest=Rest::FadeIn;restSince=now>=500-elapsed?now-(500-elapsed):0;
            g.message("Repos annule.");
        }
        if(rest==Rest::None){
            switch(command==Action::None?handle(input):command){
                case Action::Create:begin(now);break;
                case Action::Remove:cleanup();if(!objectCount)g.message("Camp nettoye.");break;
                case Action::Sleep:beginRest(now);break;
                default:break;
            }
        }
        if(phase==Phase::Idle){if(rest!=Rest::None)rest=Rest::None;return;}
        if(!g.ready()||!g.exists(owner)||g.player()!=owner||!g.alive(owner)||
           !finite(g.coords(owner))||distance(g.coords(owner),pit)>70.0f){cleanup();return;}
        switch(phase){
        case Phase::Ground:{
            Vec p,l;
            if(g.ground(pit,p)&&g.ground(logs,l)&&std::fabs(p.z-l.z)<0.65f){
                pit=p;logs=l;asset=true;g.requestAsset();phase=Phase::Asset;since=now;
            }else if(now-since>2500)fail("Sol non trouve ou pente trop forte.");
            break;
        }
        case Phase::Asset:
            if(g.assetLoaded()){phase=Phase::Spawn;since=now;}
            else if(now-since>8000)fail("Dictionnaire PTFX non charge.");
            break;
        case Phase::Spawn:{
            Vec p=objectCount==0?pit:logs;p.z+=0.15f;Entity e{};
            const bool made=g.spawn(objectCount==0?0x646A358B3DDA9471ull:0x1DDB3A7468127EE6ull,p,e);
            if(e.valid())objects[objectCount++]=e;
            if(!made||!e.valid()||!g.place(e)){fail("Creation ou placement refuse.");break;}
            if(objectCount==2){
                Vec v=pit;v.z+=0.45f;
                fx=g.startFx(v);
                if(fx==0||fx==-1){fx=0;fail("Effet de feu refuse.");break;}
                phase=Phase::Active;since=now;g.message("Feu allume. "+keyName(bind.remove)+" pour retirer.");
            }
            break;
        }
        case Phase::Active:{
            if(!g.fxExists(fx)||!g.exists(objects[0])||!g.exists(objects[1])){fail("Effet ou objet disparu.");break;}
            Vec p=pit;p.z+=0.45f;float t=float(now-since)*0.001f;
            g.light(p,3.0f*(0.9f+0.08f*std::sin(t*13)+0.04f*std::sin(t*29)));
            if(rest==Rest::FadeOut&&now-restSince>=500){
                if(!canRest()||!g.advanceHours(hours()))g.message("Repos annule : heure non modifiee.");
                else g.message("Repos termine : "+std::to_string(hours())+" h.");
                rest=Rest::FadeIn;restSince=now;
            }else if(rest==Rest::FadeIn&&now-restSince>=500)rest=Rest::None;
            break;
        }
        default:break;
        }
    }
    void cleanup() {
        rest=Rest::None;
        if(fx){g.stopFx(fx);fx=0;}
        // Keep handles that still exist so a refused delete may be retried.
        for(int i=objectCount-1;i>=0;--i){
            if(!g.exists(objects[i])||g.erase(objects[i])){
                for(int j=i;j<objectCount-1;++j)objects[j]=objects[j+1];
                objects[--objectCount]={};
            }
        }
        if(asset){g.releaseAsset();asset=false;}
        phase=Phase::Idle;
        if(objectCount)g.message("Nettoyage incomplet : reessayer Retirer.");
    }
private:
    Game& g;
    Entity owner{};
    Vec pit{},logs{};
    std::array<Entity,2> objects{};
    int objectCount=0,fx=0;
    bool asset=false;
    std::uint64_t since=0,restSince=0;
    void fail(const char* reason){g.message(reason);cleanup();}
    bool canRest(){return phase==Phase::Active&&g.exists(owner)&&g.player()==owner&&g.suitable(owner)&&g.restAllowed()&&finite(g.coords(owner))&&distance(g.coords(owner),pit)<=3.0f;}
    void beginRest(std::uint64_t now){
        if(!canRest()){g.message("Approchez-vous a moins de 3 m du feu actif, a pied.");return;}
        rest=Rest::FadeOut;restSince=now;
    }
    void begin(std::uint64_t now){
        if(phase!=Phase::Idle)return;
        if(objectCount){cleanup();if(objectCount)return;}
        if(!g.ready()){g.message("Version ou fonctions ViceHook incompatibles.");return;}
        owner=g.player();
        if(!g.exists(owner)||!g.suitable(owner)){g.message("Choisir un endroit sec, a pied.");return;}
        pit=g.offset(owner,0,3.0f);logs=g.offset(owner,0.9f,3.0f);
        if(!finite(pit)||!finite(logs))return;
        phase=Phase::Ground;since=now;g.message("Recherche d'un sol stable...");
    }
    void store(){notice=g.save(bind)?"Touches sauvegardees.":"Sauvegarde impossible : session uniquement.";}
    void open(bool v){menu=v;capture=-1;notice.clear();if(v)row=0;}
    Action handle(const Input& in){
        if(in.recovery){open(true);notice="Acces de secours.";return Action::None;}
        if(!menu){
            if(in.has(bind.menu)){open(true);return Action::None;}
            if(in.has(bind.remove))return Action::Remove;
            if(in.has(bind.create))return Action::Create;
            return Action::None;
        }
        if(capture>=0){
            if(in.has(Escape)){capture=-1;notice="Modification annulee.";return Action::None;}
            for(Key k=1;k<256;++k)if(allowed(k)&&in.has(k)){
                Bindings b=bind;
                (capture==3?b.menu:capture==4?b.create:b.remove)=k;
                if(!b.valid()){notice="Touche deja utilisee.";return Action::None;}
                bind=b;capture=-1;store();return Action::None;
            }
            return Action::None;
        }
        if(in.has(Escape)||in.has(bind.menu)){open(false);return Action::None;}
        if(in.has(Up))row=(row+7)%8;
        else if(in.has(Down))row=(row+1)%8;
        else if(row==2&&in.has(Left))hourIndex=(hourIndex+3)%4;
        else if(row==2&&in.has(Right))hourIndex=(hourIndex+1)%4;
        else if(in.has(Enter)){
            if(row==0){open(false);return Action::Create;}
            if(row==1){open(false);return Action::Remove;}
            if(row==2){open(false);return Action::Sleep;}
            if(row>=3&&row<=5){capture=row;notice.clear();}
            else if(row==6){bind={};store();}
            else if(row==7)open(false);
        }
        return Action::None;
    }
};
}
