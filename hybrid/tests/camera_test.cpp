#include "../src/camera.cpp"
#include <cassert>
#include <iostream>
int main(){
    vise_host_api_v1 h{};h.size=sizeof h;h.abi_major=1;h.abi_minor=VISE_ABI_MINOR;
    static int created=0,deleted=0,visible=0;
    static bool gameplay=true;
    static bool opened=false;
    static vise_pause_select_fn accept=nullptr;
    h.query_capability=[](void*,vise_str_view_t,int32_t* present){*present=1;return VISE_OK;};
    h.register_pause_entry=[](void*,const vise_pause_entry_desc_v1* d,vise_handle_t*){
        accept=d->on_select;return VISE_OK;
    };
    h.emit_event=[](void*,vise_str_view_t event,vise_str_view_t,uint32_t){
        opened=std::string_view(event.data,event.len)=="leonida.camp.menu.v1";return VISE_OK;
    };
    h.subscribe_event=[](void*,vise_str_view_t,vise_event_fn,void*,vise_handle_t*){return VISE_OK;};
    h.register_tick=[](void*,vise_tick_fn,void*,vise_handle_t*){return VISE_OK;};
    h.resolve_native_name=[](void*,vise_str_view_t s,uint64_t* id){
        for(int i=0;i<Count;i++)if(std::string_view(s.data,s.len)==names[i]){*id=i+1;return VISE_OK;}
        return VISE_ERR_NOT_FOUND;
    };
    h.invoke_native=[](void*,uint64_t id,vise_native_ctx_v1* n){
        const int counts[]={0,8,1,1,2,6,2};
        assert(n->arg_count==unsigned(counts[id-1]));
        n->return_count=1;n->returns[0]=1;
        switch(id-1){
        case Gameplay:n->returns[0]=gameplay;break;
        case Create:created++;n->returns[0]=42;break;
        case Render:visible=n->args[0];break;
        case Destroy:assert(n->args[0]==42);deleted++;break;
        }
        return VISE_OK;
    };
    vise_plugin_info_v1 info{};
    assert(vise_plugin_init(&h,&info)==VISE_OK);
    assert(accept&&accept(nullptr,{})==1&&!opened);tick(nullptr,.1);assert(opened);
    auto send=[](std::string_view v){receive(nullptr,{},vise::view(v));tick(nullptr,.1);};
    auto start=R"("-320,365,1010,0")";
    send("null");send("true");send(R"("1,1,1,999999")");assert(!cam);
    gameplay=false;send(start);assert(!cam);gameplay=true;
    send(start);assert(visible&&cam==42&&shot.y>3.64f);
    for(int i=0;i<24;i++)send("true");
    assert(created==1);send("false");assert(!visible&&deleted==1);
    send(start);tick(nullptr,2);assert(!visible&&deleted==2);
    send(start);vise_plugin_shutdown(&h);assert(!visible&&deleted==3);
    std::cout<<"PASS camera framing, ABI, busy camera, cancellation, timeout, shutdown\n";
}
