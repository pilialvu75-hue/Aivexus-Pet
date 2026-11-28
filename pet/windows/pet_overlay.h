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
#include <sapi.h>
#include <string>
#include <random>

namespace pet {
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
inline int obstacleX=0, obstacleY=0;
inline HWND prop=nullptr;
inline bool propPuddle=false;
inline unsigned propTicks=0;
inline int vy=0;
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
inline int footOffset(){return custom?90:87;}
inline COLORREF skin{},hair{},outfit{};
inline unsigned style=0;
inline int faceWidth=16,eyeSpacing=9,hairLength=0,kind=0;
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
  int k=0;kind=(input>>k)?std::clamp(k,0,2):0;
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
      if(restTicks&&routine==0){b=20+b*77/100;d=20+d*77/100;}
      if(splash||(restTicks&&routine==8)){int dx=int(std::sin((splash?splash:restTicks)*1.5)*3);a+=dx;c+=dx;}
      if(restTicks&&routine==9){double angle=(65-restTicks)*6.2831853/65;double cx=(a+c)*.5-48,cy=(b+d)*.5-52;int nx=int(cx*std::cos(angle)-cy*std::sin(angle)+48),ny=int(cx*std::sin(angle)+cy*std::cos(angle)+52);int rx=(c-a)/2,ry=(d-b)/2;a=nx-rx;c=nx+rx;b=ny-ry;d=ny+ry;}
    }
    HBRUSH brush=CreateSolidBrush(color); HGDIOBJ prev=SelectObject(dc,brush);
    HGDIOBJ pen=SelectObject(dc,GetStockObject(NULL_PEN));
    if(dir<0){int t=a;a=size-c;c=size-t;}
    Ellipse(dc,a,b,c,d);SelectObject(dc,pen);SelectObject(dc,prev);DeleteObject(brush);
  };
  if(custom&&kind==1){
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
  if(restTicks&&routine==8)ellipse(5,76,94,91,RGB(100,185,221));
  sheepPose=true;
  int tail=int(std::sin(phase)*2);ellipse(1,43+tail,20,58+tail,RGB(245,234,213));
  for(int i=0;i<4;i++){int a=22+i*13;int step=restTicks?0:int(std::sin(phase+i)*5);ellipse(a,60,a+9,87-(std::abs)(step),RGB(69,60,72));}
  ellipse(5,29,43,68,(style==1?RGB(255,248,238):RGB(245,234,213)));ellipse(20,17,58,56,(style==1?RGB(255,248,238):RGB(245,234,213)));
  ellipse(39,19,77,58,(style==1?RGB(255,248,238):RGB(245,234,213)));ellipse(47,32,85,71,(style==1?RGB(255,248,238):RGB(245,234,213)));
  ellipse(21,37,59,76,(style==1?RGB(255,248,238):RGB(245,234,213)));ellipse(4,39,42,77,(style==1?RGB(255,248,238):RGB(245,234,213)));
  if(style==2){for(int j=28;j<72;j+=5)for(int i=14;i<70;i+=6)if((i-42)*(i-42)+(j-49)*(j-49)<576)ellipse(i,j,i+4,j+2,RGB(182,164,138));}
  if(wet){for(int i=0;i<5;i++)ellipse(15+i*11,47+i%2*10,22+i*11,53+i%2*10,RGB(136,110,87));}
  if(splash){for(int i=0;i<6;i++){int dx=9+i*14;int dy=75-int((32-splash)*(i%3+1)/2);ellipse(dx,dy,dx+4,dy+7,RGB(79,170,215));}}
  if(restTicks&&routine==3&&!wet){ellipse(72,77,91,84,RGB(103,173,88));}
  if(restTicks&&routine==5)ellipse(65,81,94,87,RGB(79,170,215));
  if(restTicks&&routine==6){ellipse(79,75,82,87,RGB(79,150,68));for(int i=0;i<5;i++){int fx=80+int(std::cos(i*1.2566)*5),fy=73+int(std::sin(i*1.2566)*5);ellipse(fx-4,fy-4,fx+4,fy+4,RGB(234,133,173));}ellipse(78,71,83,76,RGB(255,215,45));}
  if(restTicks&&routine==7)for(int i=0;i<3;i++){int fy=18+int(std::abs(std::sin(restTicks*.15+i))*8);ellipse(15+i*8,fy-3,21+i*8,fy+3,RGB(230,172,46));}
  int dip=restTicks&&routine==10?9:restTicks&&(routine==5||routine==6)?int(std::abs(std::sin(restTicks*.22))*12):0;
  ellipse(55,36+dip,74,45+dip,RGB(69,60,72));ellipse(60,40+dip,90,74+dip,RGB(69,60,72));ellipse(64,40+dip,81,50+dip,RGB(69,60,72));if(landingTicks){ellipse(73,48,85,58,RGB(255,255,255));ellipse(77,51,81,55,RGB(0,0,0));ellipse(77,63,84,70,RGB(20,18,24));}else if(restTicks&&routine==0){ellipse(74,52,84,54,RGB(255,255,255));}else{ellipse(74,48+dip,84,58+dip,RGB(255,255,255));ellipse(79,50+dip,83,56+dip,RGB(0,0,0));}
  sheepPose=false;
  if(restTicks&&routine==8)for(int i=0;i<6;i++){int yy=76-int((restTicks+i*11)%45);ellipse(12+i*13,yy-3,18+i*13,yy+3,RGB(220,245,255));}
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
      ShowWindow(h,full?SW_HIDE:SW_SHOWNOACTIVATE);if(full&&!wasFullscreen)Silence();wasFullscreen=full;if(full||paused)return 0;
      if(splash)--splash;
      if(landingTicks)--landingTicks;
      if(propTicks&&!--propTicks)ClearProp();
      if(!jumping&&restTicks==0&&++walkTicks>=nextWalk){walkTicks=0;nextWalk=100+rng()%200;routine=unsigned(rng()%(custom?5:11));restTicks=routine==0?100:routine==3?90:routine==8?90:routine>=5?65:45;wet=false;if(!custom&&routine==3)PlayPetEffect(true);}
      if(restTicks){
        --restTicks;
        if(routine==1&&restTicks%9==0)dir=-dir;
        if(restTicks==0&&(routine==1||routine==2||routine==4)){SpawnProp(work);jumping=true;vy=routine==4?-8:-16;}
      }else{x+=dir*(jumping&&prop?6:routine%3==2?4:2);}
      if(x>=work.right-size){x=work.right-size;dir=-1;}if(x<=work.left){x=work.left;dir=1;}
      // Refresh surface candidates at 10 Hz rather than enumerating every frame.
      // Refresh immediately while falling or jumping to preserve landing detection.
      if(ticks%3==0||jumping||y!=ground||ground<work.top||ground>work.bottom-footOffset()){
        ground=work.bottom-footOffset();EnumWindows(FindSurface,reinterpret_cast<LPARAM>(&ground));
      }
      if(jumping){vy+=2;y+=vy;if(y<work.top){y=work.top;vy=0;}if(vy>=0&&y>=ground){y=ground;jumping=false;vy=0;if(dropped){dropped=false;if(!custom){landingTicks=25;restTicks=25;routine=7;}}if(!custom&&prop&&x+75>=obstacleX&&x+20<=obstacleX+48){if(propPuddle){wet=true;splash=32;restTicks=55;routine=3;}else{landingTicks=25;restTicks=25;routine=3;}}}}
      else if(y<ground)y=(std::min)(y+7,ground);else if(y>ground)y=ground;
      if(!restTicks||routine%3==1||splash)phase+=.3;SetWindowPos(h,HWND_TOPMOST,x,y,size,size,SWP_NOACTIVATE);Draw(h);return 0;
    }
    case WM_SETCURSOR:if(LOWORD(lp)==HTCLIENT){SetCursor(LoadCursor(nullptr,IDC_HAND));return TRUE;}break;
    case WM_LBUTTONDOWN:ClearProp();if(bubble){DestroyWindow(bubble);bubble=nullptr;}dragging=true;jumping=false;dropped=false;restTicks=0;vy=0;moved=false;GetCursorPos(&last);down=last;SetCapture(h);return 0;
    case WM_MOUSEMOVE:if(dragging){POINT p{};GetCursorPos(&p);if(std::abs(p.x-down.x)>4||std::abs(p.y-down.y)>4)moved=true;x+=p.x-last.x;y+=p.y-last.y;last=p;SetWindowPos(h,HWND_TOPMOST,x,y,size,size,SWP_NOACTIVATE);}return 0;
    case WM_LBUTTONUP:dragging=false;ReleaseCapture();if(!paused){jumping=true;dropped=moved;vy=moved?0:-17;if(!moved)PlayPetEffect();}return 0;
    case WM_CAPTURECHANGED:dragging=false;return 0;
    case WM_PAINT:{PAINTSTRUCT ps{};BeginPaint(h,&ps);EndPaint(h,&ps);Draw(h);return 0;}
    case kTray:if(lp==WM_RBUTTONUP||lp==WM_LBUTTONUP){POINT p{};GetCursorPos(&p);HMENU menu=CreatePopupMenu();AppendMenuW(menu,MF_STRING,1,paused?L"Resume":L"Pause");AppendMenuW(menu,MF_STRING,2,L"Stop");AppendMenuW(menu,MF_STRING,3,L"Talk");SetForegroundWindow(h);int cmd=TrackPopupMenu(menu,TPM_RETURNCMD|TPM_NONOTIFY,p.x,p.y,0,h,nullptr);DestroyMenu(menu);if(cmd==1){paused=!paused;if(paused)Silence();}if(cmd==2)DestroyWindow(h);if(cmd==3)Talk(); }return 0;
    case WM_DESTROY:Silence();if(speech){speech->Release();speech=nullptr;}KillTimer(h,1);Shell_NotifyIconW(NIM_DELETE,&tray);overlay=nullptr;return 0;
  }
  return DefWindowProcW(h,msg,wp,lp);
}
inline void Start(){
  if(overlay)return;
  WNDCLASSW wc{};wc.lpfnWndProc=Proc;wc.hInstance=GetModuleHandleW(nullptr);wc.lpszClassName=L"AivexusPetOverlay";wc.hCursor=LoadCursor(nullptr,IDC_HAND);RegisterClassW(&wc);
  RECT work{};SystemParametersInfoW(SPI_GETWORKAREA,0,&work,0);x=work.left;y=work.bottom-footOffset();paused=false;wasFullscreen=false;restTicks=0;walkTicks=0;routine=0;wet=false;splash=0;landingTicks=0;
  overlay=CreateWindowExW(WS_EX_LAYERED|WS_EX_TOPMOST|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE,wc.lpszClassName,L"AIVEXUS Pet",WS_POPUP,x,y,size,size,nullptr,nullptr,wc.hInstance,nullptr);
  if(!overlay)return;
  SetLayeredWindowAttributes(overlay,RGB(255,0,255),0,LWA_COLORKEY);
  tray={};tray.cbSize=sizeof(tray);tray.hWnd=overlay;tray.uID=1;tray.uFlags=NIF_MESSAGE|NIF_ICON|NIF_TIP;tray.uCallbackMessage=kTray;tray.hIcon=LoadIconW(nullptr,IDI_APPLICATION);lstrcpynW(tray.szTip,L"AIVEXUS Pet",128);Shell_NotifyIconW(NIM_ADD,&tray);
  ShowWindow(overlay,SW_SHOWNOACTIVATE);SetTimer(overlay,1,40,nullptr);
}
inline void Stop(){if(overlay)DestroyWindow(overlay);}
}
