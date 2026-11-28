#pragma once
#include <windows.h>
#include <shellapi.h>
#include <algorithm>
#include <cmath>

namespace pet {
inline HWND overlay = nullptr;
inline bool paused = false;
inline int x = 0, y = 0, dir = 1, ground = 0;
inline double phase = 0;
inline bool dragging = false;
inline POINT last{};
inline NOTIFYICONDATAW tray{};
inline constexpr UINT kTray = WM_APP + 71;
inline constexpr int size = 96;
inline BOOL CALLBACK FindSurface(HWND h, LPARAM data) {
  if (h == overlay || !IsWindowVisible(h) || IsIconic(h) ||
      GetWindow(h, GW_OWNER) || (GetWindowLongPtr(h,GWL_EXSTYLE)&WS_EX_TOOLWINDOW)) return TRUE;
  RECT r{};
  if (!GetWindowRect(h,&r) || r.right-r.left < 150 || r.bottom-r.top < 100) return TRUE;
  auto* best = reinterpret_cast<int*>(data);
  if (x+size/2 >= r.left && x+size/2 < r.right && r.top >= 100 &&
      r.top-size >= y-12 && r.top-size < *best) *best=r.top-size;
  return TRUE;
}
inline void Draw(HWND h) {
  HDC screen=GetDC(nullptr), dc=CreateCompatibleDC(screen);
  HBITMAP bitmap=CreateCompatibleBitmap(screen,size,size);
  HGDIOBJ old=SelectObject(dc,bitmap);
  RECT bounds{0,0,size,size}; HBRUSH bg=CreateSolidBrush(RGB(255,0,255));
  FillRect(dc,&bounds,bg); DeleteObject(bg);
  auto ellipse=[&](int a,int b,int c,int d,COLORREF color){
    HBRUSH brush=CreateSolidBrush(color); HGDIOBJ prev=SelectObject(dc,brush);
    HGDIOBJ pen=SelectObject(dc,GetStockObject(NULL_PEN));
    if(dir<0){int t=a;a=size-c;c=size-t;}
    Ellipse(dc,a,b,c,d);SelectObject(dc,pen);SelectObject(dc,prev);DeleteObject(brush);
  };
  for(int i=0;i<4;i++){int a=22+i*13;int step=int(std::sin(phase+i)*5);ellipse(a,60,a+9,82+step,RGB(69,60,72));}
  ellipse(5,29,43,68,RGB(245,234,213));ellipse(20,17,58,56,RGB(245,234,213));
  ellipse(39,19,77,58,RGB(245,234,213));ellipse(47,32,85,71,RGB(245,234,213));
  ellipse(21,37,59,76,RGB(245,234,213));ellipse(4,39,42,77,RGB(245,234,213));
  ellipse(60,40,90,74,RGB(69,60,72));ellipse(74,48,84,58,RGB(255,255,255));ellipse(79,50,83,56,RGB(0,0,0));
  HDC target=GetDC(h);BitBlt(target,0,0,size,size,dc,0,0,SRCCOPY);ReleaseDC(h,target);
  SelectObject(dc,old);DeleteObject(bitmap);DeleteDC(dc);ReleaseDC(nullptr,screen);
}
inline LRESULT CALLBACK Proc(HWND h,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg) {
    case WM_TIMER:{
      if(paused||dragging)return 0;
      RECT work{};SystemParametersInfoW(SPI_GETWORKAREA,0,&work,0);
      HWND fg=GetForegroundWindow();RECT fr{};MONITORINFO mi{sizeof(mi)};
      GetMonitorInfoW(MonitorFromWindow(fg,MONITOR_DEFAULTTONEAREST),&mi);
      bool full=fg && fg!=GetShellWindow() && GetWindowRect(fg,&fr) &&
        fr.left<=mi.rcMonitor.left && fr.top<=mi.rcMonitor.top &&
        fr.right>=mi.rcMonitor.right && fr.bottom>=mi.rcMonitor.bottom;
      ShowWindow(h,full?SW_HIDE:SW_SHOWNOACTIVATE);if(full)return 0;
      x+=dir*2;if(x>=work.right-size){x=work.right-size;dir=-1;}if(x<=work.left){x=work.left;dir=1;}
      ground=work.bottom-size;EnumWindows(FindSurface,reinterpret_cast<LPARAM>(&ground));
      if(y<ground)y=(std::min)(y+7,ground);else if(y>ground)y=ground;
      phase+=.3;SetWindowPos(h,HWND_TOPMOST,x,y,size,size,SWP_NOACTIVATE);Draw(h);return 0;
    }
    case WM_LBUTTONDOWN:dragging=true;GetCursorPos(&last);SetCapture(h);return 0;
    case WM_MOUSEMOVE:if(dragging){POINT p{};GetCursorPos(&p);x+=p.x-last.x;y+=p.y-last.y;last=p;SetWindowPos(h,HWND_TOPMOST,x,y,size,size,SWP_NOACTIVATE);}return 0;
    case WM_LBUTTONUP:dragging=false;ReleaseCapture();return 0;
    case WM_CAPTURECHANGED:dragging=false;return 0;
    case WM_PAINT:{PAINTSTRUCT ps{};BeginPaint(h,&ps);EndPaint(h,&ps);Draw(h);return 0;}
    case kTray:if(lp==WM_RBUTTONUP||lp==WM_LBUTTONUP){POINT p{};GetCursorPos(&p);HMENU menu=CreatePopupMenu();AppendMenuW(menu,MF_STRING,1,paused?L"Resume":L"Pause");AppendMenuW(menu,MF_STRING,2,L"Stop");SetForegroundWindow(h);int cmd=TrackPopupMenu(menu,TPM_RETURNCMD|TPM_NONOTIFY,p.x,p.y,0,h,nullptr);DestroyMenu(menu);if(cmd==1)paused=!paused;if(cmd==2)DestroyWindow(h); }return 0;
    case WM_DESTROY:KillTimer(h,1);Shell_NotifyIconW(NIM_DELETE,&tray);overlay=nullptr;return 0;
  }
  return DefWindowProcW(h,msg,wp,lp);
}
inline void Start(){
  if(overlay)return;
  WNDCLASSW wc{};wc.lpfnWndProc=Proc;wc.hInstance=GetModuleHandleW(nullptr);wc.lpszClassName=L"AivexusPetOverlay";wc.hCursor=LoadCursor(nullptr,IDC_ARROW);RegisterClassW(&wc);
  RECT work{};SystemParametersInfoW(SPI_GETWORKAREA,0,&work,0);x=work.left;y=work.bottom-size;paused=false;
  overlay=CreateWindowExW(WS_EX_LAYERED|WS_EX_TOPMOST|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE,wc.lpszClassName,L"AIVEXUS Pet",WS_POPUP,x,y,size,size,nullptr,nullptr,wc.hInstance,nullptr);
  if(!overlay)return;
  SetLayeredWindowAttributes(overlay,RGB(255,0,255),0,LWA_COLORKEY);
  tray={};tray.cbSize=sizeof(tray);tray.hWnd=overlay;tray.uID=1;tray.uFlags=NIF_MESSAGE|NIF_ICON|NIF_TIP;tray.uCallbackMessage=kTray;tray.hIcon=LoadIconW(nullptr,IDI_APPLICATION);lstrcpynW(tray.szTip,L"AIVEXUS Pet",128);Shell_NotifyIconW(NIM_ADD,&tray);
  ShowWindow(overlay,SW_SHOWNOACTIVATE);SetTimer(overlay,1,40,nullptr);
}
inline void Stop(){if(overlay)DestroyWindow(overlay);}
}
