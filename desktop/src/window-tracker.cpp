#include <QCoreApplication>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QString>
#include <wayland-client.h>
#include "wlr-foreign-toplevel-management-unstable-v1-client-protocol.h"
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <map>
#include <string>
struct WindowState{zwlr_foreign_toplevel_handle_v1 *handle=nullptr;QString title;QString appId;bool activated=false;};
static wl_display *display=nullptr;static wl_registry *registry=nullptr;static zwlr_foreign_toplevel_manager_v1 *manager=nullptr;static std::map<zwlr_foreign_toplevel_handle_v1 *,WindowState> windows;
static void publish(){QJsonArray rows;for(const auto &[h,w]:windows){Q_UNUSED(h);rows.append(QJsonObject{{"title",w.title},{"appId",w.appId},{"activated",w.activated}});}const QByteArray line=QJsonDocument(QJsonObject{{"available",true},{"windows",rows}}).toJson(QJsonDocument::Compact)+'\n';std::fwrite(line.constData(),1,static_cast<size_t>(line.size()),stdout);std::fflush(stdout);}
static void title(void *,zwlr_foreign_toplevel_handle_v1 *h,const char *v){windows[h].title=QString::fromUtf8(v?v:"");}
static void appid(void *,zwlr_foreign_toplevel_handle_v1 *h,const char *v){windows[h].appId=QString::fromUtf8(v?v:"");}
static void enter(void *,zwlr_foreign_toplevel_handle_v1 *,wl_output *){}static void leave(void *,zwlr_foreign_toplevel_handle_v1 *,wl_output *){}
static void state(void *,zwlr_foreign_toplevel_handle_v1 *h,wl_array *states){bool active=false;for(size_t offset=0;offset+sizeof(uint32_t)<=states->size;offset+=sizeof(uint32_t)){const auto *value=reinterpret_cast<const uint32_t *>(static_cast<const unsigned char *>(states->data)+offset);if(*value==ZWLR_FOREIGN_TOPLEVEL_HANDLE_V1_STATE_ACTIVATED)active=true;}windows[h].activated=active;}
static void done(void *,zwlr_foreign_toplevel_handle_v1 *){publish();}
static void closed(void *,zwlr_foreign_toplevel_handle_v1 *h){windows.erase(h);zwlr_foreign_toplevel_handle_v1_destroy(h);publish();}
static void parent(void *,zwlr_foreign_toplevel_handle_v1 *,zwlr_foreign_toplevel_handle_v1 *){}
static const zwlr_foreign_toplevel_handle_v1_listener hl{title,appid,enter,leave,state,done,closed,parent};
static void top(void *,zwlr_foreign_toplevel_manager_v1 *,zwlr_foreign_toplevel_handle_v1 *h){windows.emplace(h,WindowState{h,{},{},false});zwlr_foreign_toplevel_handle_v1_add_listener(h,&hl,nullptr);}
static void finished(void *,zwlr_foreign_toplevel_manager_v1 *){manager=nullptr;}
static const zwlr_foreign_toplevel_manager_v1_listener ml{top,finished};
static void global(void *,wl_registry *r,uint32_t n,const char *i,uint32_t v){if(std::string(i)==zwlr_foreign_toplevel_manager_v1_interface.name){manager=static_cast<zwlr_foreign_toplevel_manager_v1 *>(wl_registry_bind(r,n,&zwlr_foreign_toplevel_manager_v1_interface,std::min(v,3u)));zwlr_foreign_toplevel_manager_v1_add_listener(manager,&ml,nullptr);}}
static void removeGlobal(void *,wl_registry *,uint32_t){}static const wl_registry_listener rl{global,removeGlobal};
int main(int argc,char **argv){QCoreApplication app(argc,argv);display=wl_display_connect(nullptr);if(!display){std::fprintf(stderr,"No Wayland display\n");return 2;}registry=wl_display_get_registry(display);wl_registry_add_listener(registry,&rl,nullptr);if(wl_display_roundtrip(display)<0||!manager){std::fprintf(stderr,"labwc foreign-toplevel protocol unavailable\n");wl_registry_destroy(registry);wl_display_disconnect(display);return 3;}if(wl_display_roundtrip(display)<0){zwlr_foreign_toplevel_manager_v1_destroy(manager);wl_registry_destroy(registry);wl_display_disconnect(display);return 4;}while(wl_display_dispatch(display)>=0){}for(const auto &[h,w]:windows){Q_UNUSED(w);zwlr_foreign_toplevel_handle_v1_destroy(h);}if(manager)zwlr_foreign_toplevel_manager_v1_destroy(manager);wl_registry_destroy(registry);wl_display_disconnect(display);return 0;}
