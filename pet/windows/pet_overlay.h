#pragma once
#include <windows.h>
#include <shellapi.h>
#include <mmsystem.h>
#include <algorithm>
#include <cmath>
#include <fstream>
#include <filesystem>
#include <cstdint>
#include <array>
#include <vector>
#include <sapi.h>
#include <string>
#include <random>

namespace pet {
inline const std::vector<std::vector<std::array<int,6>>> animalShapes={
  {{2,49,32,14,0,1},{28,70,8,17,2,-1},{40,70,8,17,2,1},{59,70,8,17,2,-1},{70,70,8,17,2,1},{23,44,55,33,0,0},{58,25,24,36,0,0},{67,39,28,17,1,0},{88,40,7,7,2,0},{57,15,12,22,0,0},{71,13,11,23,0,0},{73,35,5,6,2,0},{74,36,1,1,1,0}},
  {{3,30,12,40,0,1},{28,70,8,17,2,-1},{42,70,8,17,2,1},{58,70,8,17,2,-1},{70,70,8,17,2,1},{22,46,55,31,0,0},{57,24,33,35,0,0},{57,15,12,23,0,0},{77,14,12,22,0,0},{69,43,17,12,1,0},{76,34,5,6,2,0},{77,35,1,1,1,0},{84,43,4,4,2,0}},
  {{2,40,26,12,0,1},{25,70,8,17,2,-1},{40,70,8,17,2,1},{59,70,8,17,2,-1},{71,70,8,17,2,1},{21,46,54,32,0,0},{57,24,30,37,0,0},{52,25,13,28,2,0},{76,41,20,16,1,0},{89,42,6,7,2,0},{74,34,5,6,2,0},{75,35,1,1,1,0}},
  {{20,36,8,23,2,1},{20,61,8,25,2,-1},{32,32,8,23,2,1},{32,61,8,25,2,-1},{51,36,8,23,2,1},{51,61,8,25,2,-1},{63,32,8,23,2,1},{63,61,8,25,2,-1},{19,43,47,33,0,0},{55,43,25,26,0,0},{72,49,5,6,2,0},{73,50,1,1,1,0},{62,49,5,6,2,0},{63,50,1,1,1,0}},
  {{13,17,33,41,0,2},{50,17,33,41,0,-2},{18,49,28,27,3,2},{50,49,28,27,3,-2},{28,30,11,14,1,2},{57,30,11,14,1,-2},{43,27,10,49,2,0},{40,18,4,14,2,0},{52,18,4,14,2,0}},
  {{7,70,83,17,0,0},{60,48,29,30,0,0},{66,34,4,23,0,0},{83,34,4,23,0,0},{19,29,48,49,3,0},{27,37,32,32,1,0},{34,44,18,18,3,0},{65,32,5,6,2,0},{66,33,1,1,1,0},{82,32,5,6,2,0},{83,33,1,1,1,0}},
  {{7,62,4,16,2,1},{17,62,4,16,2,-1},{4,54,13,12,0,0},{14,56,9,10,0,0},{21,53,10,12,0,0},{26,49,2,9,2,0},{38,67,4,16,2,1},{48,67,4,16,2,-1},{35,59,13,12,0,0},{45,61,9,10,0,0},{52,58,10,12,0,0},{57,54,2,9,2,0},{69,62,4,16,2,1},{79,62,4,16,2,-1},{66,54,13,12,0,0},{76,56,9,10,0,0},{83,53,10,12,0,0},{88,49,2,9,2,0}},
  {{1,57,38,12,0,0},{31,71,8,17,2,-1},{42,71,8,17,2,1},{62,71,8,17,2,-1},{73,71,8,17,2,1},{20,47,52,29,0,0},{58,39,35,27,0,0},{70,53,24,13,1,0},{61,35,12,12,0,0},{66,38,5,6,2,0},{67,39,1,1,1,0},{30,43,5,8,2,0},{37,43,5,8,2,0},{44,43,5,8,2,0},{51,43,5,8,2,0},{58,43,5,8,2,0}},
  {{25,31,5,21,2,1},{25,66,5,19,2,-1},{42,31,5,21,2,1},{42,66,5,19,2,-1},{59,31,5,21,2,1},{59,66,5,19,2,-1},{17,35,51,42,0,0},{56,44,23,22,2,0},{72,23,3,28,2,0},{80,27,3,25,2,0},{39,39,3,32,2,0},{71,48,5,6,2,0},{72,49,1,1,1,0}},
  {{4,51,31,17,0,1},{33,70,8,17,2,-1},{57,70,8,17,2,1},{26,43,44,39,0,0},{29,23,23,34,3,2},{52,23,23,34,3,-2},{56,17,32,37,0,0},{59,9,8,17,3,0},{76,9,8,17,3,0},{71,37,22,16,1,0},{76,27,5,6,2,0},{77,28,1,1,1,0}},
  {{4,44,30,30,0,0},{9,49,18,18,1,0},{13,53,10,10,0,0},{32,70,8,17,2,-1},{45,70,8,17,2,1},{59,70,8,17,2,-1},{70,70,8,17,2,1},{27,43,46,30,0,0},{61,30,27,31,0,0},{72,34,13,13,1,0},{77,37,5,6,2,0},{78,38,1,1,1,0}},
  {{29,30,40,54,0,0},{36,45,27,36,1,0},{30,14,38,35,0,0},{38,23,22,20,1,0},{52,27,5,6,2,0},{53,28,1,1,1,0},{60,33,15,8,3,0},{20,46,13,31,0,1},{65,46,13,31,0,-1},{31,80,15,8,3,0},{51,80,15,8,3,0}},
  {{4,14,31,59,0,1},{15,22,17,36,3,0},{30,45,42,39,0,0},{52,25,30,35,0,0},{51,15,12,21,0,0},{70,14,10,21,0,0},{57,44,20,12,1,0},{72,34,5,6,2,0},{73,35,1,1,1,0},{38,77,18,10,2,0},{61,77,18,10,2,0}},
  {{24,43,53,40,0,0},{30,22,45,37,0,0},{28,14,15,18,0,0},{62,14,15,18,0,0},{37,44,30,26,1,0},{45,34,5,6,2,0},{46,35,1,1,1,0},{62,34,5,6,2,0},{63,35,1,1,1,0},{53,45,5,4,2,0},{32,77,15,10,1,1},{59,77,15,10,1,-1}},
  {{28,16,40,60,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{17,29,18,8,1,0},{61,29,18,8,1,0},{25,12,46,43,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0},{9,15,4,12,3,1},{5,19,12,4,3,1}},
  {{28,16,40,34,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{17,29,18,8,1,0},{61,29,18,8,1,0},{25,12,46,43,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0},{9,15,4,12,3,1},{5,19,12,4,3,1}},
  {{28,16,40,60,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{25,12,46,43,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0},{9,15,4,12,3,1},{5,19,12,4,3,1}},
  {{28,16,40,34,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{25,12,46,43,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0},{9,15,4,12,3,1},{5,19,12,4,3,1}},
  {{2,40,26,12,0,1},{25,70,8,17,2,-1},{40,70,8,17,2,1},{59,70,8,17,2,-1},{71,70,8,17,2,1},{21,46,54,32,0,0},{57,24,30,37,0,0},{52,25,13,28,2,0},{76,41,20,16,1,0},{89,42,6,7,2,0},{74,34,5,6,2,0},{75,35,1,1,1,0},{9,15,4,12,3,1},{5,19,12,4,3,1}},
  {{3,30,12,40,0,1},{28,70,8,17,2,-1},{42,70,8,17,2,1},{58,70,8,17,2,-1},{70,70,8,17,2,1},{22,46,55,31,0,0},{57,24,33,35,0,0},{57,15,12,23,0,0},{77,14,12,22,0,0},{69,43,17,12,1,0},{76,34,5,6,2,0},{77,35,1,1,1,0},{84,43,4,4,2,0},{9,15,4,12,3,1},{5,19,12,4,3,1}},
  {{12,65,21,17,1,0},{29,48,43,35,0,0},{56,24,33,36,0,0},{59,4,12,34,0,0},{75,2,12,34,0,0},{66,8,4,20,3,0},{79,7,4,20,3,0},{70,36,6,8,2,0},{84,44,5,5,2,0},{34,75,17,12,1,0},{63,73,18,14,1,0},{9,15,4,12,3,1},{5,19,12,4,3,1}},
  {{28,16,40,60,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{25,12,46,43,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0}},
  {{28,16,40,34,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{25,12,46,43,0,0},{32,3,9,24,0,0},{45,0,9,24,0,0},{58,5,9,24,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0}},
  {{28,16,40,34,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{25,12,46,43,0,0},{32,3,9,24,0,0},{45,0,9,24,0,0},{58,5,9,24,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0}},
  {{28,16,40,60,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{25,12,46,43,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0}},
  {{28,16,40,34,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{25,12,46,43,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0}},
  {{28,16,40,34,0,0},{33,73,11,16,2,1},{53,73,11,16,2,-1},{30,48,36,32,3,0},{22,51,10,22,1,-1},{64,51,10,22,1,1},{25,12,46,43,0,0},{31,23,34,32,1,0},{27,15,37,13,0,0},{37,34,8,12,2,0},{52,34,8,12,2,0},{39,36,3,4,1,0},{54,36,3,4,1,0},{45,48,6,3,2,0},{73,35,5,43,2,0},{69,69,13,4,3,0}}
};
inline HWND overlay = nullptr;
inline bool paused = false;
inline HWND bubble=nullptr;
inline ISpVoice* speech=nullptr;
inline ULONGLONG bubbleUntil=0;
inline bool wasFullscreen=false;
inline int x = 0, y = 0, dir = 1, ground = 0;
inline double phase = 0;
inline bool dragging = false;
inline bool jumping=false,moved=false,dropped=false;
inline unsigned restTicks=0, walkTicks=0, routine=0;
inline std::mt19937 rng{std::random_device{}()};
inline unsigned nextWalk=150;
inline bool wet=false;
inline unsigned splash=0;
inline unsigned landingTicks=0;
inline bool sheepHardLanding=false;
inline int obstacleX=0, obstacleY=0;
inline HWND prop=nullptr;
inline bool propPuddle=false;
inline unsigned propTicks=0;
inline int vy=0;
inline int sheepThrowX=0,sheepDragX=0,sheepDragY=0;
inline unsigned sheepFrame=0;
inline double sheepFacing=1.0,sheepGait=0.0,sheepHeadDip=0.0;
inline int sheepLastRoutine=-1,sheepClimbY=0,sheepClimbX=0;
inline unsigned sheepClimbTicks=0;
inline bool sheepDescending=false;
inline unsigned sheepCrossTicks=0;
inline HWND sheepCrossWindow=nullptr;
inline RECT sheepCrossRect{};
inline int sheepCrossDirection=1;
inline RECT sheepEdgeRect{};
inline HWND sheepClimbWindow=nullptr;
inline ULONGLONG sheepDragTime=0;
inline POINT down{};
inline POINT last{};
inline NOTIFYICONDATAW tray{};
inline constexpr UINT kTray = WM_APP + 71;
inline constexpr int size = 96;
inline int footOffset();
inline BOOL CALLBACK FindSurface(HWND h, LPARAM data) {
  if (h == overlay || !IsWindowVisible(h) || IsIconic(h) ||
      GetWindow(h, GW_OWNER) || (GetWindowLongPtr(h,GWL_EXSTYLE)&WS_EX_TOOLWINDOW)) return TRUE;
  RECT r{};
  if (!GetWindowRect(h,&r) || r.right-r.left < 150 || r.bottom-r.top < 100) return TRUE;
  auto* best = reinterpret_cast<int*>(data);
  if (x+size/2 >= r.left && x+size/2 < r.right && r.top >= 100 &&
      r.top-footOffset() >= y-12 && r.top-footOffset() < *best) *best=r.top-footOffset();
  return TRUE;
}
inline bool custom=false;
// A nearby visible window edge, not its contents, is the climbing target.
inline BOOL CALLBACK FindSheepClimb(HWND h,LPARAM data){
  if(h==overlay||!IsWindowVisible(h)||IsIconic(h)||GetWindow(h,GW_OWNER)||(GetWindowLongPtr(h,GWL_EXSTYLE)&WS_EX_TOOLWINDOW))return TRUE;
  RECT r{};if(!GetWindowRect(h,&r)||r.right-r.left<150||r.bottom-r.top<100)return TRUE;
  auto* work=reinterpret_cast<RECT*>(data);int target=r.top-87;if(target<work->top||y-target<24||y-target>220||r.top>=y+87)return TRUE;
  int edge=dir>0?r.left:r.right;int gap=dir>0?edge-(x+70):(x+28)-edge;
  if(gap<0||gap>12)return TRUE;
  sheepDescending=false;sheepEdgeRect=r;sheepClimbWindow=h;sheepClimbY=target;sheepClimbX=dir>0?r.left+4:r.right-size-4;return FALSE;
}
inline BOOL CALLBACK FindSheepDescent(HWND h,LPARAM data){
  if(h==overlay||!IsWindowVisible(h)||IsIconic(h)||GetWindow(h,GW_OWNER)||(GetWindowLongPtr(h,GWL_EXSTYLE)&WS_EX_TOOLWINDOW))return TRUE;
  RECT r{};if(!GetWindowRect(h,&r)||r.right-r.left<150||r.bottom-r.top<100||std::abs(y-(r.top-87))>8)return TRUE;
  auto* work=reinterpret_cast<RECT*>(data);
  int center=x+48,edge=dir>0?r.right:r.left;
  if(std::abs(center-edge)>12)return TRUE;
  int target=(std::min)(int(work->bottom)-87,(std::min)(y+180,int(r.bottom)-87));
  if(target-y<24)return TRUE;
  sheepDescending=true;sheepEdgeRect=r;sheepClimbWindow=h;sheepClimbY=target;
  sheepClimbX=std::clamp(int(dir>0?r.right+2:r.left-size-2),int(work->left),(std::max)(int(work->left),int(work->right)-size));
  return FALSE;
}
// A purely visual pass-through gag; never changes the target application's window.
inline BOOL CALLBACK FindSheepCross(HWND h,LPARAM data){
  if(h==overlay||!IsWindowVisible(h)||IsIconic(h)||GetWindow(h,GW_OWNER)||(GetWindowLongPtr(h,GWL_EXSTYLE)&WS_EX_TOOLWINDOW))return TRUE;
  RECT r{};if(!GetWindowRect(h,&r)||r.right-r.left<150||r.bottom-r.top<100)return TRUE;
  const auto* work=reinterpret_cast<RECT*>(data);
  const int feet=y+87,edge=dir>0?r.left:r.right;
  if(feet<r.top+24||feet>r.bottom||std::abs(x+48-edge)>10)return TRUE;
  if(x+dir*56<work->left||x+dir*56+size>work->right)return TRUE;
  sheepCrossWindow=h;sheepCrossRect=r;sheepCrossDirection=dir;return FALSE;
}
inline int footOffset(){return custom?90:87;}
inline void ResetSheepCross(){sheepCrossTicks=0;sheepCrossWindow=nullptr;if(overlay)SetLayeredWindowAttributes(overlay,RGB(255,0,255),255,LWA_COLORKEY|LWA_ALPHA);}
inline COLORREF skin{},hair{},outfit{};
inline unsigned style=0;
inline int faceWidth=16,eyeSpacing=9,hairLength=0,kind=0;
inline bool VocalAnimal(){switch(kind){case 1:case 3:case 4:case 5:case 10:case 12:case 14:case 15:case 16:case 21:case 22:return true;default:return false;}}
inline std::array<uint32_t,144> portrait{};
inline bool hasPortrait=false;
inline bool EffectsEnabled(){
  wchar_t root[32768]{};
  const DWORD n=GetEnvironmentVariableW(L"LOCALAPPDATA",root,32768);
  if(!n||n>=32768)return false;
  std::ifstream input(std::filesystem::path(root)/L"AIVEXUS Pet"/L"effects.txt");
  int value=0;return bool(input>>value)&&value==1;
}
inline void PlayPetEffect(bool ambient=false){if(!EffectsEnabled())return;if(custom)MessageBeep(MB_OK);else PlaySoundW(MAKEINTRESOURCEW(ambient?702:701),GetModuleHandleW(nullptr),SND_RESOURCE|SND_ASYNC|SND_NODEFAULT);}
inline void ClearProp(){if(prop){DestroyWindow(prop);prop=nullptr;}propTicks=0;}
inline void StartSheepScene(unsigned id){if(custom||!(id<=19||(id>=23&&id<=33)))return;ResetSheepCross();ClearProp();sheepClimbTicks=0;sheepClimbWindow=nullptr;dragging=false;jumping=false;dropped=false;vy=0;sheepThrowX=0;wet=false;splash=0;landingTicks=0;routine=id;restTicks=id==0?100:id==3||id==8?90:id>=13?150:id>=5?65:45;walkTicks=0;paused=false;if(id==3)PlayPetEffect(true);}
inline void Silence(){
  PlaySoundW(nullptr,nullptr,0);
  ClearProp();
  if(bubble){DestroyWindow(bubble);bubble=nullptr;}
  if(speech)speech->Speak(nullptr,SPF_ASYNC|SPF_PURGEBEFORESPEAK,nullptr);
}
inline std::wstring Greeting(){
  const auto lang=PRIMARYLANGID(GetUserDefaultUILanguage());
  if(lang==LANG_ITALIAN)return L"Ciao! Sono qui con te.";
  if(lang==LANG_FRENCH)return L"Salut ! Je suis l\u00e0 avec toi.";
  if(lang==LANG_SPANISH)return L"\u00a1Hola! Estoy aqu\u00ed contigo.";
  return L"Hi! I am here with you.";
}
inline void Talk(){
  if(paused||!overlay||!IsWindowVisible(overlay))return;
  Silence();
  std::string mode="bubble";
  wchar_t root[32768]{};
  const DWORD n=GetEnvironmentVariableW(L"LOCALAPPDATA",root,32768);
  if(n&&n<32768){std::ifstream input(std::filesystem::path(root)/L"AIVEXUS Pet"/L"dialogue.txt");std::string value;if(input>>value&&(value=="voice"||value=="both"||value=="bubble"))mode=value;}
  auto message=Greeting();
  bool spoken=false;
  if(mode!="bubble"){
    if(!speech)CoCreateInstance(CLSID_SpVoice,nullptr,CLSCTX_INPROC_SERVER,IID_ISpVoice,reinterpret_cast<void**>(&speech));
    if(speech)spoken=SUCCEEDED(speech->Speak(message.c_str(),SPF_ASYNC|SPF_PURGEBEFORESPEAK,nullptr));
  }
  if(mode!="voice"||!spoken){
    RECT work{};SystemParametersInfoW(SPI_GETWORKAREA,0,&work,0);
    const int width=240,height=58;
    const int bx=std::clamp(x,int(work.left),(std::max)(int(work.left),int(work.right)-width));
    const int by=(std::max)(int(work.top),y-height-8);
    bubble=CreateWindowExW(WS_EX_TOPMOST|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE|WS_EX_TRANSPARENT,L"STATIC",message.c_str(),WS_POPUP|WS_BORDER|SS_CENTER|SS_CENTERIMAGE,bx,by,width,height,overlay,nullptr,GetModuleHandleW(nullptr),nullptr);
    if(bubble){SendMessageW(bubble,WM_SETFONT,reinterpret_cast<WPARAM>(GetStockObject(DEFAULT_GUI_FONT)),TRUE);ShowWindow(bubble,SW_SHOWNOACTIVATE);bubbleUntil=GetTickCount64()+4500;}
  }
}
inline void ReadAvatar(){
  hasPortrait=false;
  wchar_t root[32768]{};
  const DWORD n=GetEnvironmentVariableW(L"LOCALAPPDATA",root,32768);
  if(!n||n>=32768){custom=false;return;}
  std::ifstream input(std::filesystem::path(root)/L"AIVEXUS Pet"/L"avatar-rig.txt");
  uint32_t a{},b{},c{}; unsigned d{};
  if(!(input>>a>>b>>c>>d)||d>2){custom=false;std::ifstream sheep(std::filesystem::path(root)/L"AIVEXUS Pet"/L"sheep-style.txt");unsigned s=0;style=(sheep>>s)&&s<=2?s:0;return;}
  auto rgb=[](uint32_t v){return RGB((v>>16)&255,(v>>8)&255,v&255);};
  skin=rgb(a);hair=rgb(b);outfit=rgb(c);style=d;custom=true;
  int fw=16,es=9,hl=0;if(input>>fw>>es>>hl){faceWidth=std::clamp(fw,13,20);eyeSpacing=std::clamp(es,7,12);hairLength=std::clamp(hl,0,2);}else{faceWidth=16;eyeSpacing=9;hairLength=0;}
  int k=0;kind=(input>>k)?std::clamp(k,0,29):0;
  if(kind==0){hasPortrait=true;for(auto& v:portrait){if(!(input>>v)||v>0xffffff){hasPortrait=false;break;}}}
}
inline void Draw(HWND h) {
  HDC screen=GetDC(nullptr), dc=CreateCompatibleDC(screen);
  HBITMAP bitmap=CreateCompatibleBitmap(screen,size,size);
  HGDIOBJ old=SelectObject(dc,bitmap);
  RECT bounds{0,0,size,size}; HBRUSH bg=CreateSolidBrush(RGB(255,0,255));
  FillRect(dc,&bounds,bg); DeleteObject(bg);
  bool sheepPose=false;
  auto ellipse=[&](int a,int b,int c,int d,COLORREF color){
    if(sheepPose){
      if(landingTicks&&!jumping){int q=(std::min)(10,int(landingTicks)),s= sheepHardLanding?24:10;b+=(87-b)*s*q/1000;d+=(87-d)*s*q/1000;}
      {double turn=(std::max)(.15,std::abs(sheepFacing));a=48+int((a-48)*turn);c=48+int((c-48)*turn);}
      if(sheepClimbTicks){int dy=(a-48)*(sheepDescending?-35:35)/57;b+=dy;d+=dy;}
      if(dragging||jumping){int tilt=dragging?-12:vy<0?-10:10;int dy=(a-48)*tilt/57;b+=dy;d+=dy;}
      if(restTicks&&routine==32){int dy=int(std::sin((150-int(restTicks))*3.1415927/150)*19);b-=dy;d-=dy;}
      if(restTicks&&routine==12){int dy=int(std::abs(std::sin(restTicks*.22))*9);b-=dy;d-=dy;}
      if(restTicks&&(routine==0||routine==18)){int duration=routine==18?150:100;int crouch=(std::max)(0,(std::min)(15,(std::min)(int(restTicks),duration-int(restTicks))));int breath=int(std::sin(restTicks*.12)*2*crouch/15);b+=((20-b*23/100)*crouch)/15;d+=((20-d*23/100)*crouch)/15+breath;}
      if(restTicks&&routine==24){int dx=int(std::abs(std::sin(restTicks*.045))*25);a-=dx;c-=dx;}
      if(restTicks&&routine==15){int dy=int(std::sin(restTicks*.35)*(a-43)*.07);b+=dy;d+=dy;}
      if(restTicks&&routine==16&&restTicks>=55&&restTicks<=75){int dx=int(std::abs(std::sin(restTicks*.9))*6);a-=dx;c-=dx;}
      if(restTicks&&routine==17){b=5+b*94/100;d=5+d*94/100;}
      if(splash||(restTicks&&(routine==8||(routine==25&&restTicks<85)))){int dx=int(std::sin((splash?splash:restTicks)*1.5)*3);a+=dx;c+=dx;}
      if(restTicks&&(routine==9||routine==31)){double duration=routine==31?150.0:65.0;double angle=(duration-restTicks)*6.2831853/duration;double cx=(a+c)*.5-48,cy=(b+d)*.5-52;int nx=int(cx*std::cos(angle)-cy*std::sin(angle)+48),ny=int(cx*std::sin(angle)+cy*std::cos(angle)+52);int rx=(c-a)/2,ry=(d-b)/2;a=nx-rx;c=nx+rx;b=ny-ry;d=ny+ry;}
    }
    HBRUSH brush=CreateSolidBrush(color); HGDIOBJ prev=SelectObject(dc,brush);
    HGDIOBJ pen=SelectObject(dc,GetStockObject(NULL_PEN));
    if(dir<0){int t=a;a=size-c;c=size-t;}
    Ellipse(dc,a,b,c,d);SelectObject(dc,pen);SelectObject(dc,prev);DeleteObject(brush);
  };
  if(!custom&&restTicks&&routine==33){
    const COLORREF dark=RGB(69,60,72);int offset=int(std::sin(restTicks*.1)*5);
    for(int j=0;j<2;j++){int xx=j==0?5+offset:48-offset;for(int i=0;i<3;i++)ellipse(xx+6+i*7,77,xx+10+i*7,87,dark);COLORREF wool=j==0?RGB(245,234,213):RGB(72,73,81);
      for(int i=0;i<3;i++)ellipse(xx+i*9,60,xx+20+i*9,80,wool);int hx=j==0?xx+27:xx-2;ellipse(hx,63,hx+13,78,dark);ellipse(hx+4,66,hx+8,70,RGB(255,255,255));}
  }else if(!custom&&restTicks&&routine>=13&&routine<=14){
    const int elapsed=150-int(restTicks);const bool chase=routine==13&&elapsed<95;
    const int sx=chase?48+int(std::sin(elapsed*.21)*10):51,wx=chase?3+int(std::sin(elapsed*.21-1)*8):8;
    const COLORREF dark=RGB(53,45,57),wool=RGB(248,238,217),grey=RGB(104,115,132);
    const COLORREF colors[]={grey,wool,dark,grey};
    for(const auto& part:animalShapes[0])ellipse(wx+part[0]*48/100,43+part[1]*48/100,wx+(part[0]+part[2])*48/100,43+(part[1]+part[3])*48/100,colors[part[4]]);
    int bob=chase?int(std::abs(std::sin(elapsed*.35))*5):0;
    for(int i=0;i<4;i++)ellipse(sx+5+i*6,80-bob,sx+9+i*6,89-bob,dark);
    ellipse(sx-4,69-bob,sx+5,77-bob,wool);
    for(int i=0;i<4;i++)ellipse(sx+i*6,66-bob,sx+i*6+14,82-bob,wool);
    ellipse(sx+23,68-bob,sx+36,84-bob,dark);ellipse(sx+20,66-bob,sx+29,71-bob,dark);ellipse(sx+31,71-bob,sx+34,75-bob,RGB(255,255,255));
    if(!chase){ellipse(42,47,50,55,RGB(235,130,155));ellipse(49,47,57,55,RGB(235,130,155));ellipse(46,52,53,59,RGB(235,130,155));}
  }else if(custom&&kind==3&&restTicks&&routine>=20&&routine<=22){
    const COLORREF moon=RGB(190,224,255),cloud=RGB(83,111,155),dark=RGB(48,49,61);
    const int elapsed=150-int(restTicks);
    if(routine!=22){ellipse(7,3,36,32,moon);ellipse(13,10,19,17,RGB(148,185,221));ellipse(23,19,30,24,RGB(158,194,228));ellipse(1,25,23,33,cloud);ellipse(15,23,42,32,cloud);}
    if(routine==21&&elapsed>=35&&elapsed<=115){
      int lift=int(std::sin(elapsed*.18)*5);
      ellipse(27,39,70,75,hair);ellipse(29,69,42,90,dark);ellipse(55,69,68,90,dark);ellipse(13,40+lift,31,68+lift,hair);ellipse(66,40-lift,84,68-lift,hair);
      ellipse(28,19,68,51,hair);ellipse(29,8,41,30,hair);ellipse(56,8,68,30,hair);ellipse(41,34,64,49,RGB(220,221,225));ellipse(51,33,59,39,dark);ellipse(36,27,42,32,RGB(255,199,76));ellipse(57,27,63,32,RGB(255,199,76));
      if(elapsed<48||elapsed>103)for(int i=0;i<6;i++){int yy=40+int(std::sin(elapsed*.3+i)*18);ellipse(8+i*14,yy,13+i*14,yy+5,moon);}
    }else if(routine==22){
      int sx=elapsed<85?55+int(std::sin(elapsed*.18)*9):55,wx=elapsed<85?4+int(std::sin(elapsed*.18-1)*8):14;
      const COLORREF colors[]={hair,RGB(255,236,213),dark,outfit};
      for(const auto& part:animalShapes[0])ellipse(wx+part[0]*53/100,43+part[1]*53/100,wx+(part[0]+part[2])*53/100,43+(part[1]+part[3])*53/100,colors[part[4]]);
      ellipse(sx,70,sx+27,85,RGB(245,234,213));ellipse(sx+18,73,sx+31,85,dark);ellipse(sx-4,72,sx+4,79,RGB(245,234,213));for(int i=0;i<3;i++)ellipse(sx+4+i*8,82,sx+8+i*8,90,dark);
      if(elapsed>=85){ellipse(43,54,51,62,RGB(235,130,155));ellipse(50,54,58,62,RGB(235,130,155));ellipse(47,59,54,66,RGB(235,130,155));}
    }else{
      ellipse(28,51,67,85,hair);ellipse(14,70,43,82,hair);ellipse(46,72,57,89,dark);ellipse(62,72,73,89,dark);
      ellipse(48,25,74,60,hair);ellipse(47,15,57,34,hair);ellipse(61,15,71,34,hair);ellipse(65,24,90,38,RGB(220,221,225));ellipse(84,23,91,31,dark);ellipse(67,30,71,35,dark);
      for(int i=0;i<3;i++){int yy=28-((elapsed+i*11)%25);ellipse(80+i*4,yy,83+i*4,yy+3,moon);}
    }
  }else if(custom&&kind>=3){
    const bool acting=restTicks&&routine>=20;
    if(acting){switch(kind){case 3:ellipse(14,10,32,28,RGB(240,189,72));break;case 4:case 22:ellipse(76,73,90,87,RGB(240,189,72));break;case 5:case 21:ellipse(73,69,91,87,RGB(240,189,72));break;case 10:ellipse(5,77,94,90,RGB(82,170,215));break;case 12:ellipse(83,30,93,40,RGB(240,189,72));break;case 14:ellipse(9,80,90,89,RGB(160,218,240));break;case 15:case 16:ellipse(79,65,91,74,RGB(240,189,72));break;}}
    const COLORREF colors[]={hair,RGB(255,236,213),RGB(53,43,53),outfit};
    for(const auto& part:animalShapes[kind-3]){
      int dy=restTicks&&routine==0?0:int(std::sin(phase)*part[5]*2);if(acting&&routine==22)dy+=int(std::abs(std::sin(restTicks*.18))*5);
      ellipse(part[0],part[1]+dy,part[0]+part[2],part[1]+part[3]+dy,colors[part[4]]);
    }
  }else if(custom&&kind==1){
    const COLORREF cream=RGB(255,236,213),dark=RGB(86,51,34);
    int step=int(std::sin(phase)*4);
    auto poly=[&](COLORREF color,POINT a,POINT b,POINT c){POINT pts[3]={a,b,c};if(dir<0)for(auto& pt:pts)pt.x=size-pt.x;auto brush=CreateSolidBrush(color);auto prev=SelectObject(dc,brush);auto pen=SelectObject(dc,GetStockObject(NULL_PEN));Polygon(dc,pts,3);SelectObject(dc,pen);SelectObject(dc,prev);DeleteObject(brush);};
    ellipse(2,40+step,35,81+step,hair);ellipse(1,36+step,15,61+step,cream);ellipse(12,65,46,85,hair);
    ellipse(30,49,69,84,hair);ellipse(39,70,48,90+step,dark);ellipse(60,70,69,90-step,dark);ellipse(51,37,69,77,cream);
    for(int cx:{46,66}){poly(hair,{cx-12,32},{cx-5,3},{cx+10,29});poly(cream,{cx-7,27},{cx-4,9},{cx+5,27});}
    ellipse(36,23,73,57,hair);poly(hair,{55,29},{92,43},{52,56});poly(cream,{43,44},{91,43},{52,57});
    ellipse(87,39,95,46,dark);ellipse(59,33,65,42,dark);ellipse(60,34,62,36,RGB(255,255,255));
  }else if(custom){
    int step=int(std::sin(phase)*5);
    ellipse(35,68,44,90+step,hair);ellipse(52,68,61,90-step,hair);
    ellipse(25,52,36,73-step,skin);ellipse(60,52,71,73+step,skin);
    ellipse(31,46,65,77,outfit);
    const int radius=style==0?29:25;
    if(hairLength>0)ellipse(48-radius,23,48+radius,53+hairLength*7,hair);
    ellipse(48-radius,29-radius,48+radius,29+radius,hair);
    ellipse(48-int(radius*faceWidth/20.0),34-int(radius*.76),48+int(radius*faceWidth/20.0),34+int(radius*.76),skin);
    if(hasPortrait){
      const int rx=int(radius*faceWidth/20.0),ry=int(radius*.76);
      HRGN mask=CreateEllipticRgn(48-rx,34-ry,48+rx,34+ry);
      if(mask){
        SelectClipRgn(dc,mask);
        // A single 12x12 DIB blit avoids allocating brushes per pixel.
        std::array<uint32_t,144> pixels{};
        for(int row=0;row<12;row++)for(int col=0;col<12;col++){
          uint32_t v=portrait[row*12+(dir<0?11-col:col)];
          auto mix=[](unsigned a,unsigned b){return (a*4+b)/5;};
          pixels[row*12+col]=(mix((v>>16)&255,GetRValue(skin))<<16)|(mix((v>>8)&255,GetGValue(skin))<<8)|mix(v&255,GetBValue(skin));
        }
        BITMAPINFO info{};info.bmiHeader.biSize=sizeof(BITMAPINFOHEADER);info.bmiHeader.biWidth=12;info.bmiHeader.biHeight=-12;info.bmiHeader.biPlanes=1;info.bmiHeader.biBitCount=32;info.bmiHeader.biCompression=BI_RGB;
        SetStretchBltMode(dc,COLORONCOLOR);
        StretchDIBits(dc,48-rx,34-ry,rx*2,ry*2,0,0,12,12,pixels.data(),&info,DIB_RGB_COLORS,SRCCOPY);
        SelectClipRgn(dc,nullptr);DeleteObject(mask);
      }
    }
    if(kind==2){for(int cx:{23,73})for(int i=0;i<3;i++)ellipse(cx-7,15+i*6,cx+7,29+i*6,hair);ellipse(36,39,49,45,hair);ellipse(47,39,60,45,hair);}
    ellipse(45-eyeSpacing,29,51-eyeSpacing,39,RGB(36,32,44));ellipse(45+eyeSpacing,29,51+eyeSpacing,39,RGB(36,32,44));
    ellipse(44,42,52,45,RGB(105,65,60));
    if(style==2){for(int j=17;j<47;j+=5)for(int i=32;i<65;i+=6)if((i-48)*(i-48)+(j-31)*(j-31)<361)ellipse(i,j,i+3,j+2,RGB(220,210,190));}
  }else{
  if(restTicks&&(routine==8||(routine==25&&restTicks<85)))ellipse(5,76,94,91,RGB(100,185,221));
  sheepPose=true;
  const bool blackWool=restTicks&&routine==29&&restTicks>=35&&restTicks<=115;
  const COLORREF fleece=blackWool?RGB(73,74,85):style==1?RGB(255,248,238):RGB(245,234,213);
  const COLORREF fleeceShadow=blackWool?RGB(49,50,62):RGB(205,186,159),fleeceLight=blackWool?RGB(98,99,112):RGB(255,249,235);
  int tail=int(std::sin(phase)*2);ellipse(1,43+tail,20,58+tail,fleeceShadow);ellipse(3,43+tail,18,55+tail,fleece);
  for(int i=0;i<4;i++){int a=22+i*13;int step=jumping?8:dragging?int(std::sin(i*1.6)*5):int(std::sin(phase+i*1.5708)*5*sheepGait);ellipse(a,60,a+9,87-(std::abs)(step),RGB(69,60,72));ellipse(a+1,62,a+4,78-(std::abs)(step),RGB(102,90,104));ellipse(a,82-(std::abs)(step),a+9,87-(std::abs)(step),RGB(40,34,45));}
  const int tufts[][4]={{5,29,43,68},{20,17,58,56},{39,19,77,58},{47,32,85,71},{21,37,59,76},{4,39,42,77}};
  for(const auto& tuft:tufts)ellipse(tuft[0],tuft[1],tuft[2],tuft[3],fleeceShadow);
  for(const auto& tuft:tufts)ellipse(tuft[0]+1,tuft[1],tuft[2]-1,tuft[3]-3,fleece);
  if(style!=2){ellipse(25,21,39,27,fleeceLight);ellipse(44,23,59,29,fleeceLight);ellipse(10,36,23,42,fleeceLight);}
  if(style==2){for(int j=28;j<72;j+=5)for(int i=14;i<70;i+=6)if((i-42)*(i-42)+(j-49)*(j-49)<576)ellipse(i,j,i+4,j+2,RGB(182,164,138));}
  if(wet||(restTicks&&routine==25&&restTicks>=85)){for(int i=0;i<5;i++)ellipse(15+i*11,47+i%2*10,22+i*11,53+i%2*10,RGB(136,110,87));}
  if(splash){for(int i=0;i<6;i++){int dx=9+i*14;int dy=75-int((32-splash)*(i%3+1)/2);ellipse(dx,dy,dx+4,dy+7,RGB(79,170,215));}}
  if(restTicks&&routine==3&&!wet){ellipse(72,77,91,84,RGB(103,173,88));}
  if(restTicks&&routine==5)ellipse(65,81,94,87,RGB(79,170,215));
  if(restTicks&&routine==6){ellipse(79,75,82,87,RGB(79,150,68));for(int i=0;i<5;i++){int fx=80+int(std::cos(i*1.2566)*5),fy=73+int(std::sin(i*1.2566)*5);ellipse(fx-4,fy-4,fx+4,fy+4,RGB(234,133,173));}ellipse(78,71,83,76,RGB(255,215,45));}
  if(restTicks&&routine==7)for(int i=0;i<3;i++){int fy=18+int(std::abs(std::sin(restTicks*.15+i))*8);ellipse(15+i*8,fy-3,21+i*8,fy+3,RGB(230,172,46));}
  int dip=int(sheepHeadDip);
  ellipse(55,36+dip,74,45+dip,RGB(69,60,72));ellipse(60,40+dip,90,74+dip,RGB(69,60,72));ellipse(64,40+dip,81,50+dip,RGB(69,60,72));ellipse(57,38+dip,70,42+dip,RGB(128,101,119));ellipse(66,42+dip,77,46+dip,RGB(128,101,119));ellipse(59,29+dip,78,43+dip,fleece);ellipse(83,61+dip,88,65+dip,RGB(35,29,39));if(landingTicks||dragging||(jumping&&dropped)){ellipse(73,48,85,58,RGB(255,255,255));ellipse(77,51,81,55,RGB(0,0,0));ellipse(77,63,84,70,RGB(20,18,24));}else if((restTicks>=15&&(routine==0||routine==18))||(!jumping&&!dragging&&sheepFrame%97<3)){ellipse(74,52,84,54,RGB(255,255,255));}else{ellipse(74,48+dip,84,58+dip,RGB(255,255,255));ellipse(79,50+dip,83,56+dip,RGB(0,0,0));ellipse(79,50+dip,81,52+dip,RGB(255,255,255));}
  if(restTicks&&(routine==17||(routine==16&&restTicks>=55&&restTicks<=75)))ellipse(76,62,85,70,RGB(35,29,39));
  if(restTicks&&(routine==26||routine==27))ellipse(76,62,85,routine==26?66:70,RGB(35,29,39));
  sheepPose=false;
  if(restTicks){
    switch(routine){
      case 15:for(int i=0;i<3;i++){int yy=29+int(std::sin(restTicks*.3+i)*5);ellipse(11+i*7,yy-2,15+i*7,yy+2,RGB(236,177,71));}break;
      case 16:if(restTicks>=45&&restTicks<=75)for(int i=0;i<4;i++)ellipse(86+i%2*4,46+i*5,90+i%2*4,50+i*5,RGB(185,221,245));break;
      case 18:for(int i=0;i<3;i++){int yy=28-int((150-restTicks+i*10)%25);ellipse(68+i*7,yy,73+i*7,yy+3,RGB(170,196,230));ellipse(68+i*7,yy+5,73+i*7,yy+8,RGB(170,196,230));}break;
      case 19:{int bx=72+int(std::sin(restTicks*.12)*13),by=19+int(std::cos(restTicks*.14)*9),wing=4+int(std::abs(std::sin(restTicks*.7))*6);ellipse(bx-wing,by-5,bx,by+5,RGB(223,143,229));ellipse(bx,by-5,bx+wing,by+5,RGB(223,143,229));ellipse(bx-1,by-5,bx+1,by+6,RGB(70,49,74));break;}
      case 23:{int bx=77+int(std::sin(restTicks*.15)*9),by=81-int(std::abs(std::sin(restTicks*.15))*9);ellipse(bx-7,by-7,bx+7,by+7,RGB(220,108,76));break;}
      case 26:for(int i=0;i<3;i++){int yy=30-int((150-int(restTicks)+i*11)%25);ellipse(62+i*8,yy-3,68+i*8,yy+3,RGB(240,153,172));}break;
      case 27:for(int i=0;i<3;i++){int yy=23+int(std::sin(restTicks*.18+i)*6);ellipse(67+i*8,yy-3,73+i*8,yy+3,RGB(235,188,70));}break;
      case 28:ellipse(70,11,88,29,RGB(140,193,234));ellipse(75,10,89,24,RGB(255,255,255));break;
      case 30:if(restTicks<95)ellipse(5,83,24,89,RGB(219,192,87));break;
      case 24:for(int i=0;i<4;i++)ellipse(2+i*6,56-i%2*8,19+i*6,87,RGB(102,156,78));break;
    }
  }
  if(restTicks&&(routine==8||(routine==25&&restTicks<85)))for(int i=0;i<6;i++){int yy=76-int((restTicks+i*11)%45);ellipse(12+i*13,yy-3,18+i*13,yy+3,RGB(220,245,255));}
  }
  HDC target=GetDC(h);BitBlt(target,0,0,size,size,dc,0,0,SRCCOPY);ReleaseDC(h,target);
  SelectObject(dc,old);DeleteObject(bitmap);DeleteDC(dc);ReleaseDC(nullptr,screen);
}
inline LRESULT CALLBACK PropProc(HWND h,UINT msg,WPARAM wp,LPARAM lp){
 if(msg==WM_NCHITTEST)return HTTRANSPARENT;
 if(msg==WM_PAINT){
  PAINTSTRUCT ps{};HDC dc=BeginPaint(h,&ps);RECT r{0,0,48,32};HBRUSH bg=CreateSolidBrush(RGB(255,0,255));FillRect(dc,&r,bg);DeleteObject(bg);
  auto shape=[&](int l,int t,int rr,int bb,COLORREF color,bool oval){HBRUSH brush=CreateSolidBrush(color);auto old=SelectObject(dc,brush);auto pen=SelectObject(dc,GetStockObject(NULL_PEN));if(oval)Ellipse(dc,l,t,rr,bb);else Rectangle(dc,l,t,rr,bb);SelectObject(dc,pen);SelectObject(dc,old);DeleteObject(brush);};
  if(propPuddle){shape(0,24,48,32,RGB(70,157,205),true);shape(7,25,33,28,RGB(164,224,246),true);}
  else{shape(5,2,12,32,RGB(152,102,57),false);shape(36,2,43,32,RGB(152,102,57),false);shape(0,9,48,14,RGB(174,123,72),false);shape(0,21,48,26,RGB(174,123,72),false);}
  EndPaint(h,&ps);return 0;
 }
 return DefWindowProcW(h,msg,wp,lp);
}
inline void SpawnProp(const RECT& work){
 ClearProp();if(custom)return;
 propPuddle=routine==4;
 obstacleX=x+(dir>0?75:-27);obstacleY=ground+footOffset()-32;
 if(obstacleX<work.left||obstacleX+48>work.right)return;
 WNDCLASSW wc{};wc.lpfnWndProc=PropProc;wc.hInstance=GetModuleHandleW(nullptr);wc.lpszClassName=L"AivexusPetProp";RegisterClassW(&wc);
 prop=CreateWindowExW(WS_EX_LAYERED|WS_EX_TRANSPARENT|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE|WS_EX_TOPMOST,wc.lpszClassName,L"",WS_POPUP,obstacleX,obstacleY,48,32,overlay,nullptr,wc.hInstance,nullptr);
 if(prop){SetLayeredWindowAttributes(prop,RGB(255,0,255),0,LWA_COLORKEY);ShowWindow(prop,SW_SHOWNOACTIVATE);propTicks=90;}
}
inline LRESULT CALLBACK Proc(HWND h,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg) {
    case WM_TIMER:{
      static unsigned ticks=0;
      if(++ticks%25==1){ReadAvatar();if(paused)Draw(h);}
      if(bubble&&GetTickCount64()>=bubbleUntil){DestroyWindow(bubble);bubble=nullptr;}
      if(dragging)return 0;
      RECT work{};SystemParametersInfoW(SPI_GETWORKAREA,0,&work,0);
      HWND fg=GetForegroundWindow();RECT fr{};MONITORINFO mi{sizeof(mi)};
      GetMonitorInfoW(MonitorFromWindow(fg,MONITOR_DEFAULTTONEAREST),&mi);
      bool full=fg && fg!=GetShellWindow() && GetWindowRect(fg,&fr) &&
        fr.left<=mi.rcMonitor.left && fr.top<=mi.rcMonitor.top &&
        fr.right>=mi.rcMonitor.right && fr.bottom>=mi.rcMonitor.bottom;
      ShowWindow(h,full?SW_HIDE:SW_SHOWNOACTIVATE);if(full&&!wasFullscreen){ResetSheepCross();Silence();}wasFullscreen=full;if(full||paused)return 0;
      if(!custom){++sheepFrame;sheepFacing+=(dir-sheepFacing)*.34;const bool moving=!jumping&&(!restTicks||routine==11||routine==12||routine==15||sheepClimbTicks);sheepGait+=((moving?1.0:0.0)-sheepGait)*.22;double target=restTicks&&routine==10?9.0:restTicks&&(routine==3||routine==5||routine==6)?std::abs(std::sin(restTicks*.22))*12:0.0;sheepHeadDip+=(target-sheepHeadDip)*.28;}
      if(custom){sheepClimbTicks=0;sheepClimbWindow=nullptr;sheepDescending=false;if(sheepCrossTicks)ResetSheepCross();}
      if(!custom&&sheepCrossTicks){RECT r{};if(!IsWindow(sheepCrossWindow)||!IsWindowVisible(sheepCrossWindow)||IsIconic(sheepCrossWindow)||!GetWindowRect(sheepCrossWindow,&r)||!EqualRect(&r,&sheepCrossRect)){ResetSheepCross();}else{const unsigned elapsed=28-sheepCrossTicks;const int alpha=elapsed<14?255-int(elapsed)*17:17+int(elapsed-14)*17;x=std::clamp(x+sheepCrossDirection*2,int(work.left),(std::max)(int(work.left),int(work.right)-size));phase+=.3;SetLayeredWindowAttributes(h,RGB(255,0,255),BYTE(std::clamp(alpha,17,255)),LWA_COLORKEY|LWA_ALPHA);if(!--sheepCrossTicks)ResetSheepCross();SetWindowPos(h,HWND_TOPMOST,x,y,size,size,SWP_NOACTIVATE);Draw(h);return 0;}}
      if(!custom&&sheepClimbTicks){RECT r{};if(!IsWindow(sheepClimbWindow)||!IsWindowVisible(sheepClimbWindow)||IsIconic(sheepClimbWindow)||!GetWindowRect(sheepClimbWindow,&r)||!EqualRect(&r,&sheepEdgeRect)){sheepClimbTicks=0;sheepClimbWindow=nullptr;jumping=true;dropped=true;vy=0;}else{if(sheepDescending){y=(std::min)(sheepClimbY,y+4);x=sheepClimbX;}else y=(std::max)(sheepClimbY,y-4);phase+=.5;if(y==sheepClimbY){x=std::clamp(sheepClimbX,int(work.left),(std::max)(int(work.left),int(work.right)-size));ground=y;sheepClimbTicks=0;sheepClimbWindow=nullptr;if(sheepDescending){sheepDescending=false;jumping=true;dropped=true;vy=0;}else{restTicks=20;routine=27;}}else if(!--sheepClimbTicks){sheepClimbWindow=nullptr;jumping=true;dropped=true;vy=0;}SetWindowPos(h,HWND_TOPMOST,x,y,size,size,SWP_NOACTIVATE);Draw(h);return 0;}}
      if(splash)--splash;
      if(landingTicks)--landingTicks;
      if(propTicks&&!--propTicks)ClearProp();
      if(!jumping&&restTicks==0&&++walkTicks>=nextWalk){walkTicks=0;nextWalk=100+rng()%200;routine=custom?(VocalAnimal()?20+unsigned(rng()%3):0):([](){unsigned n=unsigned(rng()%31),v=n>=20?n+3:n;if(int(v)==sheepLastRoutine){n=(n+1)%31;v=n>=20?n+3:n;}sheepLastRoutine=int(v);return v;})();restTicks=custom&&kind==3&&routine>=20?150:routine==0?100:routine==3?90:routine==8?90:!custom&&routine>=13?150:routine>=5?65:45;wet=false;if(!custom&&routine==3)PlayPetEffect(true);}
      if(restTicks){
        --restTicks;
        if(!custom&&routine==11){int ramp=(std::min)(12,(std::min)(65-int(restTicks),int(restTicks)));x+=dir*(2+3*(std::max)(0,ramp)/12);}
        if(routine==1&&restTicks%9==0)dir=-dir;
        if(!custom&&restTicks==0&&(routine==1||routine==2||routine==4)){SpawnProp(work);if(prop){jumping=true;vy=routine==4?-8:-21;}else routine=0;}
      }else if(!custom&&jumping&&dropped){x+=sheepThrowX;sheepThrowX=sheepThrowX*94/100;}else{x+=dir*(jumping&&prop?8:routine%3==2?4:2);}
      if(x>=work.right-size){x=work.right-size;dir=-1;}if(x<=work.left){x=work.left;dir=1;}
      if(!custom&&!jumping&&!restTicks&&!prop&&ticks%3==0&&sheepFrame%120<12){sheepClimbWindow=nullptr;if(sheepFrame%240<12)EnumWindows(FindSheepDescent,reinterpret_cast<LPARAM>(&work));if(!sheepClimbWindow)EnumWindows(FindSheepClimb,reinterpret_cast<LPARAM>(&work));if(sheepClimbWindow){sheepClimbTicks=65;return 0;}}
      if(!custom&&!jumping&&!restTicks&&!prop&&ticks%3==0&&sheepFrame%360<12){sheepCrossWindow=nullptr;EnumWindows(FindSheepCross,reinterpret_cast<LPARAM>(&work));if(sheepCrossWindow){sheepCrossTicks=28;return 0;}}
      // Refresh surface candidates at 10 Hz rather than enumerating every frame.
      // Refresh immediately while falling or jumping to preserve landing detection.
      if(ticks%3==0||jumping||y!=ground||ground<work.top||ground>work.bottom-footOffset()){
        ground=work.bottom-footOffset();EnumWindows(FindSurface,reinterpret_cast<LPARAM>(&ground));
      }
      if(jumping){const int oldY=y;vy+=2;y+=vy;if(y<work.top){y=work.top;vy=0;}
        if(!custom&&prop&&!propPuddle&&vy>=0&&oldY+87<=obstacleY&&y+87>=obstacleY&&x+70>obstacleX&&x+28<obstacleX+48){vy=-10;landingTicks=18;ClearProp();}if(vy>=0&&y>=ground){y=ground;jumping=false;sheepHardLanding=!custom&&vy>21;vy=0;if(dropped){dropped=false;sheepThrowX=0;if(!custom){landingTicks=sheepHardLanding?40:16;restTicks=landingTicks;routine=7;}}if(!custom&&prop&&x+75>=obstacleX&&x+20<=obstacleX+48){if(propPuddle){wet=true;splash=32;restTicks=55;routine=3;}else{landingTicks=25;restTicks=25;routine=7;}ClearProp();}}}
      else if(y<ground){if(!custom&&ground-y>12){jumping=true;vy=0;dropped=true;sheepThrowX=0;}else y=(std::min)(y+7,ground);}else if(y>ground)y=ground;
      if(!custom)phase=std::fmod(phase+(jumping?.12:routine==11&&restTicks?.48:.3*sheepGait),6283.185);else if(!restTicks||routine%3==1||splash||routine>=11)phase+=.3;SetWindowPos(h,HWND_TOPMOST,x,y,size,size,SWP_NOACTIVATE);Draw(h);return 0;
    }
    case WM_SETCURSOR:if(LOWORD(lp)==HTCLIENT){SetCursor(LoadCursor(nullptr,IDC_HAND));return TRUE;}break;
    case WM_LBUTTONDOWN:ResetSheepCross();sheepDescending=false;sheepClimbTicks=0;sheepClimbWindow=nullptr;ClearProp();if(bubble){DestroyWindow(bubble);bubble=nullptr;}dragging=true;jumping=false;dropped=false;restTicks=0;vy=0;moved=false;GetCursorPos(&last);down=last;sheepThrowX=0;sheepDragX=0;sheepDragY=0;sheepDragTime=GetTickCount64();SetCapture(h);Draw(h);return 0;
    case WM_MOUSEMOVE:if(dragging){POINT p{};GetCursorPos(&p);if(std::abs(p.x-down.x)>4||std::abs(p.y-down.y)>4)moved=true;if(!custom){auto now=GetTickCount64();int dt=int((std::max)(8ULL,(std::min)(120ULL,now-sheepDragTime)));sheepDragX=(p.x-last.x)*40/dt;sheepDragY=(p.y-last.y)*40/dt;sheepDragTime=now;}x+=p.x-last.x;y+=p.y-last.y;last=p;SetWindowPos(h,HWND_TOPMOST,x,y,size,size,SWP_NOACTIVATE);if(!custom)Draw(h);}return 0;
    case WM_LBUTTONUP:dragging=false;ReleaseCapture();if(!paused){if(moved||!custom){jumping=true;dropped=moved;vy=moved?0:-17;if(moved&&!custom&&GetTickCount64()-sheepDragTime<120){sheepThrowX=std::clamp(sheepDragX,-23,23);vy=std::clamp(sheepDragY,-21,19);}if(!moved)PlayPetEffect();}else if(VocalAnimal()){routine=kind==3?20+unsigned(rng()%3):20;restTicks=kind==3?150:65;}}return 0;
    case WM_CAPTURECHANGED:dragging=false;return 0;
    case WM_PAINT:{PAINTSTRUCT ps{};BeginPaint(h,&ps);EndPaint(h,&ps);Draw(h);return 0;}
    case kTray:if(lp==WM_RBUTTONUP||lp==WM_LBUTTONUP){POINT p{};GetCursorPos(&p);HMENU menu=CreatePopupMenu();AppendMenuW(menu,MF_STRING,1,paused?L"Resume":L"Pause");AppendMenuW(menu,MF_STRING,2,L"Stop");AppendMenuW(menu,MF_STRING,3,L"Talk");if(!custom){HMENU scenes=CreatePopupMenu();auto lang=PRIMARYLANGID(GetUserDefaultUILanguage());AppendMenuW(scenes,MF_STRING,100,lang==LANG_ITALIAN?L"Riposo":lang==LANG_FRENCH?L"Repos":lang==LANG_SPANISH?L"Descanso":L"Rest");
AppendMenuW(scenes,MF_STRING,101,lang==LANG_ITALIAN?L"Danza e salto":lang==LANG_FRENCH?L"Danse et saut":lang==LANG_SPANISH?L"Baile y salto":L"Dance and jump");
AppendMenuW(scenes,MF_STRING,102,lang==LANG_ITALIAN?L"Staccionata":lang==LANG_FRENCH?L"Clôture":lang==LANG_SPANISH?L"Valla":L"Fence");
AppendMenuW(scenes,MF_STRING,103,lang==LANG_ITALIAN?L"Pascolo":lang==LANG_FRENCH?L"Pâturage":lang==LANG_SPANISH?L"Pastoreo":L"Grazing");
AppendMenuW(scenes,MF_STRING,104,lang==LANG_ITALIAN?L"Pozzanghera":lang==LANG_FRENCH?L"Flaque":lang==LANG_SPANISH?L"Charco":L"Puddle");
AppendMenuW(scenes,MF_STRING,105,lang==LANG_ITALIAN?L"Bere":lang==LANG_FRENCH?L"Boire":lang==LANG_SPANISH?L"Beber":L"Drink");
AppendMenuW(scenes,MF_STRING,106,lang==LANG_ITALIAN?L"Fiore":lang==LANG_FRENCH?L"Fleur":lang==LANG_SPANISH?L"Flor":L"Flower");
AppendMenuW(scenes,MF_STRING,107,lang==LANG_ITALIAN?L"Sorpresa":lang==LANG_FRENCH?L"Surprise":lang==LANG_SPANISH?L"Sorpresa":L"Surprise");
AppendMenuW(scenes,MF_STRING,108,lang==LANG_ITALIAN?L"Bagnetto":lang==LANG_FRENCH?L"Bain":lang==LANG_SPANISH?L"Baño":L"Bath");
AppendMenuW(scenes,MF_STRING,109,lang==LANG_ITALIAN?L"Capriola":lang==LANG_FRENCH?L"Roulade":lang==LANG_SPANISH?L"Voltereta":L"Roll");
AppendMenuW(scenes,MF_STRING,110,lang==LANG_ITALIAN?L"Guarda giù":lang==LANG_FRENCH?L"Regarder en bas":lang==LANG_SPANISH?L"Mirar abajo":L"Look down");
AppendMenuW(scenes,MF_STRING,111,lang==LANG_ITALIAN?L"Corsa":lang==LANG_FRENCH?L"Course":lang==LANG_SPANISH?L"Carrera":L"Run");
AppendMenuW(scenes,MF_STRING,112,lang==LANG_ITALIAN?L"Saltelli":lang==LANG_FRENCH?L"Petits sauts":lang==LANG_SPANISH?L"Saltitos":L"Bouncing");
AppendMenuW(scenes,MF_STRING,113,lang==LANG_ITALIAN?L"Inseguimento lupo":lang==LANG_FRENCH?L"Poursuite du loup":lang==LANG_SPANISH?L"Persecución del lobo":L"Wolf chase");
AppendMenuW(scenes,MF_STRING,114,lang==LANG_ITALIAN?L"Amicizia col lupo":lang==LANG_FRENCH?L"Amitié avec le loup":lang==LANG_SPANISH?L"Amistad con el lobo":L"Wolf friendship");
AppendMenuW(scenes,MF_STRING,115,lang==LANG_ITALIAN?L"Grattatina":lang==LANG_FRENCH?L"Grattage":lang==LANG_SPANISH?L"Rascarse":L"Scratch");
AppendMenuW(scenes,MF_STRING,116,lang==LANG_ITALIAN?L"Starnuto":lang==LANG_FRENCH?L"Éternuement":lang==LANG_SPANISH?L"Estornudo":L"Sneeze");
AppendMenuW(scenes,MF_STRING,117,lang==LANG_ITALIAN?L"Sbadiglio":lang==LANG_FRENCH?L"Bâillement":lang==LANG_SPANISH?L"Bostezo":L"Yawn");
AppendMenuW(scenes,MF_STRING,118,lang==LANG_ITALIAN?L"Sogno":lang==LANG_FRENCH?L"Rêve":lang==LANG_SPANISH?L"Sueño":L"Dream");
AppendMenuW(scenes,MF_STRING,119,lang==LANG_ITALIAN?L"Farfalla":lang==LANG_FRENCH?L"Papillon":lang==LANG_SPANISH?L"Mariposa":L"Butterfly");
AppendMenuW(scenes,MF_STRING,123,lang==LANG_ITALIAN?L"Pallina":lang==LANG_FRENCH?L"Balle":lang==LANG_SPANISH?L"Pelota":L"Ball");
AppendMenuW(scenes,MF_STRING,124,lang==LANG_ITALIAN?L"Nascondino":lang==LANG_FRENCH?L"Cache-cache":lang==LANG_SPANISH?L"Escondite":L"Hide and seek");
AppendMenuW(scenes,MF_STRING,125,lang==LANG_ITALIAN?L"Pulizia":lang==LANG_FRENCH?L"Nettoyage":lang==LANG_SPANISH?L"Limpieza":L"Wash");
AppendMenuW(scenes,MF_STRING,126,lang==LANG_ITALIAN?L"Affetto":lang==LANG_FRENCH?L"Affection":lang==LANG_SPANISH?L"Cariño":L"Affection");
AppendMenuW(scenes,MF_STRING,127,lang==LANG_ITALIAN?L"Festa":lang==LANG_FRENCH?L"Fête":lang==LANG_SPANISH?L"Fiesta":L"Celebration");
AppendMenuW(scenes,MF_STRING,128,lang==LANG_ITALIAN?L"Luna":lang==LANG_FRENCH?L"Lune":lang==LANG_SPANISH?L"Luna":L"Moon");
AppendMenuW(scenes,MF_STRING,129,lang==LANG_ITALIAN?L"Pecora nera":lang==LANG_FRENCH?L"Mouton noir":lang==LANG_SPANISH?L"Oveja negra":L"Black sheep");
AppendMenuW(scenes,MF_STRING,130,lang==LANG_ITALIAN?L"Bisognino":lang==LANG_FRENCH?L"Petit besoin":lang==LANG_SPANISH?L"Necesidades":L"Toilet break");
AppendMenuW(scenes,MF_STRING,131,lang==LANG_ITALIAN?L"Rimbalzo e capriola":lang==LANG_FRENCH?L"Rebond et roulade":lang==LANG_SPANISH?L"Rebote y voltereta":L"Bounce and flip");
AppendMenuW(scenes,MF_STRING,132,lang==LANG_ITALIAN?L"Salto dal bordo":lang==LANG_FRENCH?L"Saut du bord":lang==LANG_SPANISH?L"Salto del borde":L"Edge jump");
AppendMenuW(scenes,MF_STRING,133,lang==LANG_ITALIAN?L"Incontro con un'altra pecora":lang==LANG_FRENCH?L"Rencontre d'un mouton":lang==LANG_SPANISH?L"Encuentro con otra oveja":L"Meet another sheep");
AppendMenuW(menu,MF_POPUP,reinterpret_cast<UINT_PTR>(scenes),lang==LANG_ITALIAN?L"Teatrini":lang==LANG_FRENCH?L"Scènes":lang==LANG_SPANISH?L"Escenas":L"Scenes");}SetForegroundWindow(h);int cmd=TrackPopupMenu(menu,TPM_RETURNCMD|TPM_NONOTIFY,p.x,p.y,0,h,nullptr);DestroyMenu(menu);if(cmd==1){paused=!paused;if(paused){ResetSheepCross();Silence();}}if(cmd==2)DestroyWindow(h);if(cmd==3)Talk();if(cmd>=100&&cmd<=133)StartSheepScene(unsigned(cmd-100)); }return 0;
    case WM_DESTROY:ResetSheepCross();Silence();if(speech){speech->Release();speech=nullptr;}KillTimer(h,1);Shell_NotifyIconW(NIM_DELETE,&tray);overlay=nullptr;return 0;
  }
  return DefWindowProcW(h,msg,wp,lp);
}
inline void Start(){
  if(overlay)return;
  WNDCLASSW wc{};wc.lpfnWndProc=Proc;wc.hInstance=GetModuleHandleW(nullptr);wc.lpszClassName=L"AivexusPetOverlay";wc.hCursor=LoadCursor(nullptr,IDC_HAND);RegisterClassW(&wc);
  RECT work{};SystemParametersInfoW(SPI_GETWORKAREA,0,&work,0);x=work.left;y=work.bottom-footOffset();paused=false;wasFullscreen=false;sheepDescending=false;sheepClimbTicks=0;sheepClimbWindow=nullptr;sheepFrame=0;sheepFacing=1;sheepGait=0;sheepHeadDip=0;sheepLastRoutine=-1;restTicks=0;walkTicks=0;routine=0;wet=false;splash=0;landingTicks=0;
  overlay=CreateWindowExW(WS_EX_LAYERED|WS_EX_TOPMOST|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE,wc.lpszClassName,L"AIVEXUS Pet",WS_POPUP,x,y,size,size,nullptr,nullptr,wc.hInstance,nullptr);
  if(!overlay)return;
  SetLayeredWindowAttributes(overlay,RGB(255,0,255),0,LWA_COLORKEY);
  tray={};tray.cbSize=sizeof(tray);tray.hWnd=overlay;tray.uID=1;tray.uFlags=NIF_MESSAGE|NIF_ICON|NIF_TIP;tray.uCallbackMessage=kTray;tray.hIcon=LoadIconW(nullptr,IDI_APPLICATION);lstrcpynW(tray.szTip,L"AIVEXUS Pet",128);Shell_NotifyIconW(NIM_ADD,&tray);
  ShowWindow(overlay,SW_SHOWNOACTIVATE);SetTimer(overlay,1,40,nullptr);
}
inline void Stop(){if(overlay)DestroyWindow(overlay);}
}
