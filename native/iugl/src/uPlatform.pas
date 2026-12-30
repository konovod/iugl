unit uPlatform;
{$mode delphi}{$H+}

{ Win32-окно без заголовка, контекст OpenGL 3.3 core через WGL и очередь
  сырых событий ввода. Семантику (hit-test, клики, Edit) строит ngl_core. }

interface

uses
  Windows, Messages, SysUtils, GL, GLExt;

type
  TEventKind = (evMouseMove, evMouseDown, evMouseUp, evMouseLeave,
                evWheel, evKeyDown, evChar, evFocusLost, evResize,
                evCloseRequest);

  TInputEvent = record
    Kind: TEventKind;
    X, Y: Integer;
    Wheel: Integer;
    Key: Word;
    Ch: WideChar;
    Shift: Integer;
    ButtonState: Integer;
  end;

var
  AppQuit: Boolean;

function PlatformInit(W, H: Integer; const Title: string; out Err: string): Boolean;
function PlatformInitWindowed(W, H, MinW, MinH: Integer; const Title: string; out Err: string): Boolean;
function PlatformGetEnv(const Name: string): string;
procedure PlatformShow(Fullscreen: Boolean; W, H: Integer);
procedure PlatformSetCursor(Kind: Integer);
function PlatformClientW: Integer;
function PlatformClientH: Integer;
procedure PlatformShutdown;
procedure PlatformBringToFront;
function PlatformPump: Boolean;
function PollEvent(out E: TInputEvent): Boolean;
procedure PlatformSwap;
procedure PlatformRequestQuit;
procedure PlatformSetHandCursor(Value: Boolean);
function ClipboardGetText: string;
function ClipboardSetText(const S: string): Boolean;
procedure LogLn(const S: string);

implementation

uses
  uGL;

function SetProcessDPIAware: BOOL; stdcall; external 'user32' name 'SetProcessDPIAware';

const
  WGL_CONTEXT_MAJOR_VERSION_ARB = $2091;
  WGL_CONTEXT_MINOR_VERSION_ARB = $2092;
  WGL_CONTEXT_PROFILE_MASK_ARB  = $9126;
  WGL_CONTEXT_CORE_PROFILE_BIT_ARB = $00000001;

type
  TCreateContextAttribs = function(DC: HDC; ShareContext: HGLRC;
    Attribs: PGLint): HGLRC; stdcall;

var
  Wnd: HWND = 0;
  WndDC: HDC = 0;
  RC: HGLRC = 0;
  QHead, QTCount: Integer;
  Queue: array[0..1023] of TInputEvent;
  TrackingLeave: Boolean;
  HandCursor: Boolean;
  WindowedMode: Boolean = False;
  ClientW, ClientH: Integer;
  MinTrackW, MinTrackH: Integer;
  CursorKind: Integer = 0;

function PlatformGetEnv(const Name: string): string;
begin
  Result := GetEnvironmentVariable(Name);
end;

function PlatformClientW: Integer;
begin
  Result := ClientW;
end;

function PlatformClientH: Integer;
begin
  Result := ClientH;
end;

procedure PlatformSetCursor(Kind: Integer);
var
  id: PChar;
begin
  CursorKind := Kind;
  if Wnd = 0 then Exit;
  case Kind of
    1: id := IDC_HAND;
    2: id := IDC_IBEAM;
    3: id := IDC_SIZEWE;
    4: id := IDC_SIZENS;
    5: id := IDC_SIZENWSE;
    6: id := IDC_SIZENESW;
    7: id := IDC_SIZEALL;
    8: id := IDC_CROSS;
  else
    id := IDC_ARROW;
  end;
  SetCursor(LoadCursor(0, id));
end;

procedure LogLn(const S: string);
begin
  { Тихо: лог в файл не нужен. Для отладки можно раскомментировать. }
  if S = '' then ;
end;

function ClipboardGetText: string;
var
  hData: THandle;
  pText: PWideChar;
  wlen, n: Integer;
  buf: AnsiString;
begin
  Result := '';
  if not OpenClipboard(0) then
    Exit;
  try
    hData := GetClipboardData(CF_UNICODETEXT);
    if hData = 0 then
      Exit;
    pText := GlobalLock(hData);
    if pText = nil then
      Exit;
    try
      wlen := 0;
      while pText[wlen] <> #0 do
        Inc(wlen);
      if wlen <= 0 then
        Exit;
      n := WideCharToMultiByte(CP_UTF8, 0, pText, wlen, nil, 0, nil, nil);
      if n <= 0 then
        Exit;
      SetLength(buf, n);
      WideCharToMultiByte(CP_UTF8, 0, pText, wlen, PAnsiChar(buf), n, nil, nil);
      Result := string(buf);
    finally
      GlobalUnlock(hData);
    end;
  finally
    CloseClipboard;
  end;
end;

function ClipboardSetText(const S: string): Boolean;
var
  wlen: Integer;
  wbuf: UnicodeString;
  hMem: HGLOBAL;
  pMem: Pointer;
  pSrc: PAnsiChar;
  srcLen: Integer;
begin
  Result := False;
  if not OpenClipboard(0) then
    Exit;
  try
    if not EmptyClipboard then
      Exit;
    srcLen := Length(S);
    if srcLen > 0 then
    begin
      pSrc := PAnsiChar(S);
      wlen := MultiByteToWideChar(CP_UTF8, 0, pSrc, srcLen, nil, 0);
      if wlen <= 0 then
        Exit;
    end
    else
      wlen := 0;
    SetLength(wbuf, wlen + 1);
    if wlen > 0 then
      MultiByteToWideChar(CP_UTF8, 0, PAnsiChar(S), srcLen, PWideChar(wbuf), wlen);
    wbuf[wlen + 1] := #0;
    hMem := GlobalAlloc(GMEM_MOVEABLE, (wlen + 1) * SizeOf(WideChar));
    if hMem = 0 then
      Exit;
    pMem := GlobalLock(hMem);
    if pMem = nil then
    begin
      GlobalFree(hMem);
      Exit;
    end;
    try
      Move(PWideChar(wbuf)^, pMem^, (wlen + 1) * SizeOf(WideChar));
    finally
      GlobalUnlock(hMem);
    end;
    if SetClipboardData(CF_UNICODETEXT, hMem) = 0 then
    begin
      GlobalFree(hMem);
      Exit;
    end;
    Result := True;
  finally
    CloseClipboard;
  end;
end;

procedure PlatformSetHandCursor(Value: Boolean);
begin
  HandCursor := Value;
end;

procedure PushEvent(const E: TInputEvent);
var
  idx: Integer;
begin
  if QTCount >= Length(Queue) then
    Exit;
  idx := (QHead + QTCount) mod Length(Queue);
  Queue[idx] := E;
  Inc(QTCount);
end;

function PollEvent(out E: TInputEvent): Boolean;
begin
  if QTCount = 0 then
  begin
    Result := False;
    Exit;
  end;
  E := Queue[QHead];
  QHead := (QHead + 1) mod Length(Queue);
  Dec(QTCount);
  Result := True;
end;

function Mods: Integer;
begin
  Result := 0;
  if GetKeyState(VK_SHIFT) < 0 then Result := Result or 1;
  if GetKeyState(VK_CONTROL) < 0 then Result := Result or 2;
  if GetKeyState(VK_MENU) < 0 then Result := Result or 4;
end;

function WndProc(h: HWND; msg: UINT; wParam: WPARAM; lParam: LPARAM): LRESULT; stdcall;
var
  e: TInputEvent;
  tme: TTrackMouseEvent;
  pt: TPoint;
begin
  Result := 0;
  case msg of
    WM_CLOSE, WM_DESTROY:
      begin
        if msg = WM_CLOSE then
        begin
          if WindowedMode then
          begin
            FillChar(e, SizeOf(e), 0);
            e.Kind := evCloseRequest;
            PushEvent(e);
            Result := 0;
            Exit;
          end;
          AppQuit := True;
          Result := 0;
          Exit;
        end;
        AppQuit := True;
        PostQuitMessage(0);
        Result := 0;
      end;
    WM_SIZE:
      begin
        FillChar(e, SizeOf(e), 0);
        e.Kind := evResize;
        e.X := Integer(LoWord(lParam));
        e.Y := Integer(HiWord(lParam));
        PushEvent(e);
        Result := 0;
      end;
    WM_GETMINMAXINFO:
      begin
        Result := DefWindowProcW(h, msg, wParam, lParam);
        if (WindowedMode) and (MinTrackW > 0) then
        begin
          PMinMaxInfo(lParam)^.ptMinTrackSize.x := MinTrackW;
          PMinMaxInfo(lParam)^.ptMinTrackSize.y := MinTrackH;
        end;
      end;
    WM_ERASEBKGND:
      Result := 1;
    WM_PAINT:
      begin
        ValidateRect(h, nil);
        Result := 0;
      end;
    WM_MOUSEMOVE:
      begin
        FillChar(e, SizeOf(e), 0);
        e.Kind := evMouseMove;
        e.X := SmallInt(LoWord(lParam));
        e.Y := SmallInt(HiWord(lParam));
        e.Shift := Mods;
        PushEvent(e);
        if not TrackingLeave then
        begin
          FillChar(tme, SizeOf(tme), 0);
          tme.cbSize := SizeOf(tme);
          tme.dwFlags := TME_LEAVE;
          tme.hwndTrack := h;
          TrackMouseEvent(tme);
          TrackingLeave := True;
        end;
        Result := 0;
      end;
    WM_MOUSELEAVE:
      begin
        TrackingLeave := False;
        FillChar(e, SizeOf(e), 0);
        e.Kind := evMouseLeave;
        PushEvent(e);
        Result := 0;
      end;
    WM_LBUTTONDOWN:
      begin
        SetFocus(h);
        FillChar(e, SizeOf(e), 0);
        e.Kind := evMouseDown;
        e.X := SmallInt(LoWord(lParam));
        e.Y := SmallInt(HiWord(lParam));
        e.ButtonState := 0;
        e.Shift := Mods;
        SetCapture(h);
        PushEvent(e);
        Result := 0;
      end;
    WM_LBUTTONUP:
      begin
        FillChar(e, SizeOf(e), 0);
        e.Kind := evMouseUp;
        e.X := SmallInt(LoWord(lParam));
        e.Y := SmallInt(HiWord(lParam));
        e.ButtonState := 0;
        e.Shift := Mods;
        if GetCapture = h then
          ReleaseCapture;
        PushEvent(e);
        Result := 0;
      end;
    WM_RBUTTONDOWN:
      begin
        FillChar(e, SizeOf(e), 0);
        e.Kind := evMouseDown;
        e.X := SmallInt(LoWord(lParam));
        e.Y := SmallInt(HiWord(lParam));
        e.ButtonState := 1;
        e.Shift := Mods;
        SetCapture(h);
        PushEvent(e);
        Result := 0;
      end;
    WM_RBUTTONUP:
      begin
        FillChar(e, SizeOf(e), 0);
        e.Kind := evMouseUp;
        e.X := SmallInt(LoWord(lParam));
        e.Y := SmallInt(HiWord(lParam));
        e.ButtonState := 1;
        e.Shift := Mods;
        if GetCapture = h then
          ReleaseCapture;
        PushEvent(e);
        Result := 0;
      end;
    WM_MOUSEWHEEL:
      begin
        pt.X := SmallInt(LoWord(lParam));
        pt.Y := SmallInt(HiWord(lParam));
        ScreenToClient(h, pt);
        FillChar(e, SizeOf(e), 0);
        e.Kind := evWheel;
        e.X := pt.X;
        e.Y := pt.Y;
        e.Wheel := SmallInt(HiWord(wParam));
        e.Shift := Mods;
        PushEvent(e);
        Result := 0;
      end;
    WM_KEYDOWN, WM_SYSKEYDOWN:
      begin
        if (msg = WM_SYSKEYDOWN) and (wParam = VK_F4) and
           ((lParam and $20000000) <> 0) then
        begin
          if WindowedMode then
          begin
            FillChar(e, SizeOf(e), 0);
            e.Kind := evCloseRequest;
            PushEvent(e);
          end
          else
            AppQuit := True;
          Result := 0;
        end
        else
        begin
          FillChar(e, SizeOf(e), 0);
          e.Kind := evKeyDown;
          e.Key := Word(wParam);
          e.Shift := Mods;
          PushEvent(e);
          Result := 0;
        end;
      end;
    WM_CHAR:
      begin
        FillChar(e, SizeOf(e), 0);
        e.Kind := evChar;
        e.Ch := WideChar(wParam);
        PushEvent(e);
        Result := 0;
      end;
    WM_KILLFOCUS:
      begin
        FillChar(e, SizeOf(e), 0);
        e.Kind := evFocusLost;
        PushEvent(e);
      end;
    WM_SETCURSOR:
      begin
        if LoWord(lParam) = HTCLIENT then
        begin
          PlatformSetCursor(CursorKind);
          Result := 1;
        end
        else
          Result := DefWindowProcW(h, msg, wParam, lParam);
      end;
    WM_SYSCOMMAND:
      begin
        if (wParam and $FFF0) = SC_KEYMENU then
          Result := 0
        else
          Result := DefWindowProcW(h, msg, wParam, lParam);
      end;
  else
    Result := DefWindowProcW(h, msg, wParam, lParam);
  end;
end;

procedure EnableDpiAwareness;
type
  TSetCtx = function(Value: THandle): BOOL; stdcall;
var
  fn: TSetCtx;
  user32: HMODULE;
begin
  user32 := GetModuleHandle('user32.dll');
  if user32 <> 0 then
  begin
    fn := GetProcAddress(user32, 'SetProcessDpiAwarenessContext');
    if Assigned(fn) then
      if fn(THandle(-4)) then
        Exit;
  end;
  SetProcessDPIAware;
end;

function PlatformInitMode(W, H, AMinW, AMinH: Integer; const Title: string;
  AWindowed: Boolean; out Err: string): Boolean;
var
  wc: WNDCLASSW;
  pfd: PIXELFORMATDESCRIPTOR;
  fmt: Integer;
  tmpRC: HGLRC;
  attribs: array[0..6] of GLint;
  create: TCreateContextAttribs;
  style, exstyle: DWORD;
  r: TRect;
  sw, sh, x, y: Integer;
begin
  Result := False;
  Err := '';
  AppQuit := False;
  QHead := 0;
  QTCount := 0;
  TrackingLeave := False;
  HandCursor := False;
  WindowedMode := AWindowed;
  MinTrackW := AMinW;
  MinTrackH := AMinH;
  CursorKind := 0;

  EnableDpiAwareness;

  FillChar(wc, SizeOf(wc), 0);
  wc.style := CS_OWNDC or CS_HREDRAW or CS_VREDRAW or CS_DBLCLKS;
  wc.lpfnWndProc := @WndProc;
  wc.hInstance := GetModuleHandle(nil);
  wc.hCursor := LoadCursor(0, IDC_ARROW);
  wc.hbrBackground := 0;
  wc.lpszClassName := 'IuglWindow';
  if RegisterClassW(wc) = 0 then
  begin
    Err := 'RegisterClassW failed: ' + IntToStr(GetLastError);
    Exit;
  end;

  if WindowedMode then
  begin
    style := WS_OVERLAPPEDWINDOW;
    exstyle := 0;
    r.Left := 0; r.Top := 0; r.Right := W; r.Bottom := H;
    AdjustWindowRectEx(r, style, False, exstyle);
    sw := GetSystemMetrics(SM_CXSCREEN);
    sh := GetSystemMetrics(SM_CYSCREEN);
    x := (sw - (r.Right - r.Left)) div 2;
    y := (sh - (r.Bottom - r.Top)) div 2;
    if x < 0 then x := 0;
    if y < 0 then y := 0;
    if AMinW > 0 then
      MinTrackW := (AMinW + (r.Right - r.Left) - W);
    if AMinH > 0 then
      MinTrackH := (AMinH + (r.Bottom - r.Top) - H);
    Wnd := CreateWindowExW(exstyle, 'IuglWindow',
      PWideChar(UTF8Decode(Title)), style, x, y, r.Right - r.Left, r.Bottom - r.Top,
      0, 0, GetModuleHandle(nil), nil);
  end
  else
    Wnd := CreateWindowExW(WS_EX_TOPMOST, 'IuglWindow',
      PWideChar(UTF8Decode(Title)), WS_POPUP, 0, 0, W, H, 0, 0,
      GetModuleHandle(nil), nil);
  if Wnd = 0 then
  begin
    Err := 'CreateWindowExW failed: ' + IntToStr(GetLastError);
    Exit;
  end;
  ClientW := W;
  ClientH := H;

  WndDC := GetDC(Wnd);
  FillChar(pfd, SizeOf(pfd), 0);
  pfd.nSize := SizeOf(pfd);
  pfd.nVersion := 1;
  pfd.dwFlags := PFD_DRAW_TO_WINDOW or PFD_SUPPORT_OPENGL or PFD_DOUBLEBUFFER;
  pfd.iPixelType := PFD_TYPE_RGBA;
  pfd.cColorBits := 32;
  pfd.cAlphaBits := 8;
  pfd.cDepthBits := 0;
  pfd.cStencilBits := 0;
  fmt := ChoosePixelFormat(WndDC, @pfd);
  if fmt = 0 then
  begin
    Err := 'ChoosePixelFormat failed';
    Exit;
  end;
  if not SetPixelFormat(WndDC, fmt, @pfd) then
  begin
    Err := 'SetPixelFormat failed';
    Exit;
  end;

  tmpRC := wglCreateContext(WndDC);
  if tmpRC = 0 then
  begin
    Err := 'wglCreateContext failed';
    Exit;
  end;
  if not wglMakeCurrent(WndDC, tmpRC) then
  begin
    Err := 'wglMakeCurrent (temp) failed';
    Exit;
  end;

  create := TCreateContextAttribs(GLExt.wglGetProcAddress(PAnsiChar('wglCreateContextAttribsARB')));
  RC := 0;
  if Assigned(create) then
  begin
    attribs[0] := WGL_CONTEXT_MAJOR_VERSION_ARB; attribs[1] := 3;
    attribs[2] := WGL_CONTEXT_MINOR_VERSION_ARB; attribs[3] := 3;
    attribs[4] := WGL_CONTEXT_PROFILE_MASK_ARB;  attribs[5] := WGL_CONTEXT_CORE_PROFILE_BIT_ARB;
    attribs[6] := 0;
    RC := create(WndDC, 0, @attribs[0]);
  end;

  if RC <> 0 then
  begin
    wglMakeCurrent(0, 0);
    wglDeleteContext(tmpRC);
    if not wglMakeCurrent(WndDC, RC) then
    begin
      Err := 'wglMakeCurrent (3.3 core) failed';
      Exit;
    end;
  end
  else
    RC := tmpRC;

  if Load_WGL_EXT_swap_control then
    if Assigned(wglSwapIntervalEXT) then
      wglSwapIntervalEXT(1);

  Result := True;
end;

function PlatformInit(W, H: Integer; const Title: string; out Err: string): Boolean;
begin
  Result := PlatformInitMode(W, H, 0, 0, Title, False, Err);
end;

function PlatformInitWindowed(W, H, MinW, MinH: Integer; const Title: string;
  out Err: string): Boolean;
begin
  Result := PlatformInitMode(W, H, MinW, MinH, Title, True, Err);
end;

procedure PlatformShow(Fullscreen: Boolean; W, H: Integer);
var
  sw, sh, x, y: Integer;
begin
  if Wnd = 0 then
    Exit;
  if WindowedMode then
  begin
    ShowWindow(Wnd, SW_SHOWNORMAL);
    SetForegroundWindow(Wnd);
    SetFocus(Wnd);
    Exit;
  end;
  sw := GetSystemMetrics(SM_CXSCREEN);
  sh := GetSystemMetrics(SM_CYSCREEN);
  if Fullscreen and (sw = W) and (sh = H) then
  begin
    SetWindowPos(Wnd, HWND_TOPMOST, 0, 0, sw, sh, SWP_SHOWWINDOW);
  end
  else if Fullscreen then
  begin
    x := (sw - W) div 2;
    y := (sh - H) div 2;
    if x < 0 then x := 0;
    if y < 0 then y := 0;
    SetWindowPos(Wnd, HWND_TOPMOST, x, y, W, H, SWP_SHOWWINDOW);
  end
  else
  begin
    x := (sw - W) div 2;
    y := (sh - H) div 2;
    if x < 0 then x := 0;
    if y < 0 then y := 0;
    SetWindowPos(Wnd, HWND_NOTOPMOST, x, y, W, H, SWP_SHOWWINDOW);
  end;
  SetForegroundWindow(Wnd);
  SetFocus(Wnd);
end;

procedure PlatformBringToFront;
begin
  if Wnd = 0 then
    Exit;
  SetForegroundWindow(Wnd);
  SetFocus(Wnd);
end;

procedure PlatformShutdown;
begin
  if RC <> 0 then
  begin
    wglMakeCurrent(0, 0);
    wglDeleteContext(RC);
    RC := 0;
  end;
  if WndDC <> 0 then
  begin
    ReleaseDC(Wnd, WndDC);
    WndDC := 0;
  end;
  if Wnd <> 0 then
  begin
    DestroyWindow(Wnd);
    Wnd := 0;
  end;
end;

function PlatformPump: Boolean;
var
  msg: TMsg;
begin
  Result := False;
  while PeekMessageW(msg, 0, 0, 0, PM_REMOVE) do
  begin
    Result := True;
    if msg.message = WM_QUIT then
    begin
      AppQuit := True;
      Break;
    end;
    TranslateMessage(msg);
    DispatchMessageW(msg);
  end;
end;

procedure PlatformSwap;
begin
  if WndDC <> 0 then
    SwapBuffers(WndDC);
end;

procedure PlatformRequestQuit;
begin
  AppQuit := True;
end;

end.
