#include "../src/campfire.hpp"
#include <cassert>
#include <set>
#include <iostream>
using namespace lc;
struct Fake final : Game {
    bool compatible=true,fit=true,live=true,permitted=true,asset=false,fx=false,groundOk=true,spawnFail=false,eraseFail=false,saveOk=true,clockOk=true;
    int spawns=0,advances=0,clock=22,saves=0;
    Vec pos{0,1,0,0};
    std::set<uint64_t> objects;
    Bindings saved{};
    std::string last;
    bool ready()override{return compatible;}
    Entity player()override{return {1,1};}
    bool exists(Entity e)override{return e==player()||objects.contains(e.a);}
    bool suitable(Entity)override{return fit&&live;}
    bool alive(Entity)override{return live;}
    Vec coords(Entity)override{return pos;}
    Vec offset(Entity,float x,float y)override{return {x+pos.x,y+pos.y,pos.z,0};}
    bool ground(Vec v,Vec& out)override{out=v;return groundOk;}
    void requestAsset()override{asset=true;}
    bool assetLoaded()override{return asset;}
    void releaseAsset()override{asset=false;}
    bool spawn(uint64_t,Vec,Entity& out)override{++spawns;if(spawnFail&&spawns==2)return false;out={uint64_t(1+spawns),1};objects.insert(out.a);return true;}
    bool place(Entity)override{return true;}
    bool erase(Entity e)override{if(eraseFail)return false;objects.erase(e.a);return true;}
    int startFx(Vec)override{fx=true;return 3;}
    bool fxExists(int id)override{return id==3&&fx;}
    void stopFx(int id)override{assert(id==3);fx=false;}
    void light(Vec,float a)override{assert(fx&&a>0);}
    bool restAllowed()override{return permitted;}
    bool advanceHours(int n)override{if(!clockOk)return false;++advances;clock=(clock+n)%24;return true;}
    bool save(Bindings b)override{++saves;saved=b;return saveOk;}
    void message(const std::string&s)override{last=s;}
};
struct Test {
    Fake g;Campfire c{g};uint64_t t=1000;
    void key(Key k=0,uint64_t delta=100){Input i;if(k)i.press[k]=true;t+=delta;c.tick(i,t);}
    void create(){key(c.bind.create);key();key();key();assert(c.phase==Phase::Active&&g.fx&&g.objects.size()==2);g.pos.y+=1;}
    void selectSleep(){key(c.bind.menu);key(Down);key(Down);assert(c.row==2);}
    void sleep(){selectSleep();key(Enter);}
    void finish(){key(0,500);key(0,500);assert(c.rest==Rest::None);}
    void empty(){assert(c.phase==Phase::Idle&&g.objects.empty()&&!g.fx&&!g.asset);}
};
int main(){
    for(int i=0;i<4;i++){
        Test a;a.c.tick({},a.t,Action::Create);a.key();a.key();a.key();
        assert(a.c.phase==Phase::Active);a.g.pos.y+=1;a.c.hourIndex=i;
        a.c.tick({},a.t,Action::Sleep);a.finish();
        assert(a.g.clock==(22+a.c.hours())%24&&a.g.advances==1);
        a.c.tick({},a.t,Action::Remove);a.empty();
    }
    std::cout<<"PASS external actions and four sleep durations\n";
    {Test a;a.create();a.key(F8);a.empty();std::cout<<"PASS creation & cleanup\n";}
    {Test a;a.sleep();assert(a.c.rest==Rest::None&&a.g.advances==0);std::cout<<"PASS no camp\n";}
    {Test a;a.create();a.sleep();assert(a.c.rest==Rest::FadeOut);a.key(0,250);assert(a.c.darkness(a.t)==0.5f&&a.g.advances==0);a.key(0,250);assert(a.g.advances==1&&a.g.clock==4);a.key(Enter,500);assert(a.c.rest==Rest::None);a.key();assert(a.g.advances==1);std::cout<<"PASS six hours, midnight, fade & single invocation\n";}
    for(int h:{1,3,6,8}){Test a;a.create();a.selectSleep();while(a.c.hours()!=h)a.key(Right);a.key(Enter);a.finish();assert(a.g.advances==1&&a.g.clock==(22+h)%24);}std::cout<<"PASS all four durations\n";
    {Test a;a.create();a.g.pos.y+=10;a.sleep();assert(a.c.rest==Rest::None);std::cout<<"PASS distance restriction\n";}
    {Test a;a.create();a.g.fit=false;a.sleep();assert(a.c.rest==Rest::None);std::cout<<"PASS vehicle/water restriction\n";}
    {Test a;a.create();a.g.permitted=false;a.sleep();assert(a.c.rest==Rest::None);std::cout<<"PASS unavailable clock/fade/cutscene restriction\n";}
    {Test a;a.create();a.sleep();a.key(0,100);a.key(Escape,100);assert(a.c.rest==Rest::FadeIn&&a.c.darkness(a.t)<0.6f);a.finish();assert(!a.g.advances);std::cout<<"PASS cancel sleep\n";}
    {Test a;a.create();a.sleep();a.g.permitted=false;a.finish();assert(!a.g.advances);std::cout<<"PASS recheck before clock change\n";}
    {Test a;a.create();a.sleep();a.g.live=false;a.key();a.empty();assert(!a.g.advances);std::cout<<"PASS death cleans during sleep\n";}
    {Test a;a.create();a.sleep();a.c.cleanup();a.empty();assert(!a.g.advances&&a.c.rest==Rest::None);std::cout<<"PASS unload during sleep\n";}
    {Test a;a.g.spawnFail=true;a.key(F7);a.key();a.key();a.key();a.empty();std::cout<<"PASS partial spawn rollback\n";}
    {Test a;a.create();a.g.eraseFail=true;a.key(F8);assert(a.g.objects.size()==2);a.g.eraseFail=false;a.key(F8);a.empty();std::cout<<"PASS retry refused cleanup\n";}
    {Test a;a.key(F9);for(int i=0;i<3;i++)a.key(Down);a.key(Enter);a.key(F7);assert(a.c.capture==3&&a.g.saves==0);a.key(0x24);assert(a.c.bind.menu==0x24&&a.g.saved.menu==0x24&&a.g.saves==1);a.key(Escape);a.key(0x24);assert(a.c.menu);Input i;i.recovery=true;a.c.tick(i,a.t);assert(a.c.menu&&a.c.row==0);std::cout<<"PASS binding, conflict, persistence & recovery\n";}
    {Test a;a.g.compatible=false;a.key(F7);a.empty();assert(!a.g.spawns);std::cout<<"PASS incompatible version\n";}
    {Test a;a.create();a.sleep();a.g.clockOk=false;a.finish();assert(!a.g.advances&&a.g.clock==22);std::cout<<"PASS failure to advance time\n";}
    std::cout<<"PASS 17/17 scenarios\n";
}
