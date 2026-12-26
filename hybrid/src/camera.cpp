// VISE ABI 1.10. All native calls run on the script tick.
#include <vise.hpp>
#include <charconv>
#include <cmath>
#include <array>
namespace {
using namespace vise;
Host api;
vise_handle_t sub{},timer{};
constexpr auto eventName="leonida.camp.camera.v1";
struct Shot {float x,y,z,yaw;};
Shot shot{};
// Distances in metres, angles in radians. Aim from the side of the mat.
struct Frame { float angle,radius,height,forward,side,aim; };
constexpr Frame entry{.72f,3.35f,2.1f,0,0,.62f};
constexpr Frame lying{1.24f,2.45f,1.58f,0,0,.19f};
constexpr Frame phone{1.03f,1.67f,1.18f,-.41f,0,.31f};
constexpr Frame wide{2.03f,4.7f,3.16f,-.28f,1.42f,.38f};
Frame startFrame=entry,frame=entry,goal=lying;
double elapsed=0,duration=2.3;
void transition(Frame to,double seconds){
    startFrame=frame;goal=to;elapsed=0;duration=seconds;
}
Vec3 position(Frame f){
    const float a=shot.yaw+f.angle;
    return {shot.x+f.radius*std::sin(a)+f.side*std::cos(shot.yaw)-f.forward*std::sin(shot.yaw),
            shot.y-f.radius*std::cos(a)+f.side*std::sin(shot.yaw)+f.forward*std::cos(shot.yaw),shot.z+f.height};
}
Vec3 rotation(Frame f){return {std::atan2(f.aim-f.height,f.radius),0,shot.yaw+f.angle};}
int cam=0;
double lease=0;
bool pending=false, rendering=false;
enum Op {Gameplay,Create,Exists,Active,Set,Render,Destroy,Move,Rotate,Count};
const char* names[Count]={"CAMERA::IS_GAMEPLAY_CAM_RENDERING","CAMERA::CREATE_CAMERA_WITH_PARAMS",
    "CAMERA::DOES_CAM_EXIST","CAMERA::IS_CAM_ACTIVE","CAMERA::SET_CAM_ACTIVE",
    "CAMERA::RENDER_SCRIPT_CAMS","CAMERA::DESTROY_CAM","CAMERA::SET_CAM_COORD","CAMERA::SET_CAM_ROT"};
uint64_t ids[Count]{};
bool parse(std::string_view s, Shot& out){
    if(s.size()<9||s.size()>64||s.front()!='"'||s.back()!='"')return false;
    s.remove_prefix(1);s.remove_suffix(1);
    std::array<int,4> v{};
    for(int i=0;i<4;i++){
        auto r=std::from_chars(s.data(),s.data()+s.size(),v[i]);
        if(r.ec!=std::errc{}||v[i]<-10000000||v[i]>10000000)return false;
        s.remove_prefix(r.ptr-s.data());
        if(i<3){if(s.empty()||s.front()!=',')return false;s.remove_prefix(1);}
    }
    if(!s.empty()||std::abs(v[3])>63000)return false;
    out={v[0]*.01f,v[1]*.01f,v[2]*.01f,v[3]*.0001f};
    return true;
}
void VISE_CALL receive(void*,vise_str_view_t,vise_str_view_t json){
    if(!json.data)return;
    std::string_view s(json.data,json.len);
    if(s=="false"){lease=0;pending=false;}
    else if(s=="true"){if(cam||pending)lease=1.5;}
    else if(s==R"("phone")")transition(phone,1.7);
    else if(s==R"("lounge")")transition(lying,2.2);
    else if(s==R"("sleep")")transition(wide,3.5);
    else if(!cam&&!pending&&parse(s,shot)){pending=true;lease=1.5;frame=entry;transition(lying,2.3);}
}
bool invoke(Op op,NativeCall& n){return api.invoke_native(ids[op],n)==VISE_OK;}
bool check(Op op){
    NativeCall n;
    if(op!=Gameplay)n.push_i32(cam);
    return invoke(op,n)&&n.return_bool();
}
bool render(bool on){
    NativeCall n;n.push_bool(on);n.push_bool(true);n.push_i32(350);
    n.push_bool(true);n.push_bool(false);n.push_i32(0);
    return invoke(Render,n);
}
bool toggle(Op op,bool on){
    NativeCall n;n.push_i32(cam);n.push_bool(on);return invoke(op,n);
}
void release(){
    if(cam&&check(Exists)){
        if(rendering&&check(Active))render(false);
        toggle(Set,false);toggle(Destroy,false);
    }
    cam=0;pending=false;rendering=false;lease=0;
}
constexpr uint32_t cameraType(){
    uint32_t h=0;
    for(char c:std::string_view("default_scripted_camera")){h+=c;h+=h<<10;h^=h>>6;}
    h+=h<<3;h^=h>>11;return h+(h<<15);
}
void VISE_CALL tick(void*,double dt){
    if(!pending&&!cam)return;
    lease-=std::isfinite(dt)&&dt>=0?dt:2;
    if(lease<=0){release();return;}
    if(cam){
        if(!check(Exists)||!check(Active)){release();return;}
        if(elapsed>=duration||!ids[Move]||!ids[Rotate])return;
        elapsed+=dt;
        const float u=std::fmin(1.0,elapsed/duration);
        const float t=u*u*(3.f-2.f*u);
        auto mix=[t](float a,float b){return a+(b-a)*t;};
        frame={mix(startFrame.angle,goal.angle),mix(startFrame.radius,goal.radius),
            mix(startFrame.height,goal.height),mix(startFrame.forward,goal.forward),
            mix(startFrame.side,goal.side),mix(startFrame.aim,goal.aim)};
        NativeCall move,rot;
        move.push_i32(cam);move.push_vec3(position(frame));move.push_bool(false);
        rot.push_i32(cam);rot.push_vec3(rotation(frame));rot.push_i32(2);rot.push_bool(false);
        if(!invoke(Move,move)||!invoke(Rotate,rot))release();
        return;
    }
    pending=false;
    for(int i=0;i<Count;i++)
        if(api.resolve_native_name(names[i],&ids[i])!=VISE_OK||!ids[i]){
            ids[i]=0;api.log(VISE_LOG_WARN,names[i]);if(i<Move)return;
        }
    if(!check(Gameplay))return;
    if(!ids[Move]||!ids[Rotate])frame=lying;
    NativeCall n;n.push_u32(cameraType());
    n.push_vec3(position(frame));
    n.push_vec3(rotation(frame));n.push_f32(51.f);n.push_bool(true);n.push_i32(2);
    if(!invoke(Create,n)||!n.return_i32()||n.return_i32()==-1)return;
    cam=n.return_i32();
    if(!toggle(Set,true)||!render(true)){release();return;}
    rendering=true;api.log(VISE_LOG_INFO,"Leonida: camera de repos active");
}
}
VISE_PLUGIN_ENTRY(const vise_host_api_v1* h,vise_plugin_info_v1* info){
    if(api)return VISE_ERR_ALREADY_REGISTERED;
    vise::Host a(h);
    if(auto r=a.check();r!=VISE_OK)return r;
    if(auto r=vise::fill_info(info,"leonida-camera","0.18.0","Wolgou");r!=VISE_OK)return r;
    if(auto r=a.subscribe_event(eventName,receive,nullptr,&sub);r!=VISE_OK)return r;
    if(auto r=a.register_tick(tick,nullptr,&timer);r!=VISE_OK){a.unsubscribe_event(sub);return r;}
    api=a;
    api.log(VISE_LOG_INFO,"Leonida: camera v0.18.0 prete");return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1* h){
    if(!api||api.get()!=h)return;
    api.unsubscribe_event(sub);api.unregister_tick(timer);release();api=vise::Host{};
}
