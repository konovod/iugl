unit uPlatformSDL;
{$mode delphi}{$H+}

{ Linux-бэкенд окна, OpenGL и ввода через SDL2 2.0.10+.
  Повторяет контракт uPlatform: одно окно, очередь сырого ввода, один
  OpenGL-контекст. SDL владеет событийной очередью процесса. }

interface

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
  SysUtils, Math, uSDL2;

const
  EVENT_QUEUE_CAP = 1024;

var
  Win: Pointer = nil;
  GLContext: Pointer = nil;
  SDLStarted: Boolean = False;
  WindowedMode: Boolean = False;
  ClientW, ClientH: Integer;
  QHead, QTCount: Integer;
  Queue: array[0..EVENT_QUEUE_CAP - 1] of TInputEvent;
  CursorKind: Integer = 0;
  Cursors: array[0..8] of Pointer;
  HandCursor: Boolean = False;
  CloseSeen: Boolean = False;
  MouseDown: array[0..1] of Boolean;

procedure PushEvent(const E: TInputEvent);
var
  idx: Integer;
begin
  if QTCount >= EVENT_QUEUE_CAP then
    Exit;
  idx := (QHead + QTCount) mod EVENT_QUEUE_CAP;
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
  QHead := (QHead + 1) mod EVENT_QUEUE_CAP;
  Dec(QTCount);
  Result := True;
end;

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

function SDLError: string;
var
  p: PAnsiChar;
begin
  p := SDL_GetError;
  if p = nil then
    Result := 'unknown SDL error'
  else
    Result := string(AnsiString(p));
end;

procedure LogLn(const S: string);
begin
  if S = '' then ;
end;

function ClipboardGetText: string;
var
  p: PAnsiChar;
begin
  Result := '';
  p := SDL_GetClipboardText;
  if p = nil then
    Exit;
  try
    Result := string(AnsiString(p));
  finally
    SDL_free(p);
  end;
end;

function ClipboardSetText(const S: string): Boolean;
var
  U: AnsiString;
begin
  U := AnsiString(S);
  if Length(U) = 0 then
    U := #0;
  Result := SDL_SetClipboardText(PAnsiChar(U)) = 0;
end;

procedure PlatformSetHandCursor(Value: Boolean);
begin
  HandCursor := Value;
end;

function CursorIdFor(Kind: Integer): Integer;
begin
  case Kind of
    1: Result := SDL_SYSTEM_CURSOR_HAND;
    2: Result := SDL_SYSTEM_CURSOR_IBEAM;
    3: Result := SDL_SYSTEM_CURSOR_SIZEWE;
    4: Result := SDL_SYSTEM_CURSOR_SIZENS;
    5: Result := SDL_SYSTEM_CURSOR_SIZENWSE;
    6: Result := SDL_SYSTEM_CURSOR_SIZENESW;
    7: Result := SDL_SYSTEM_CURSOR_SIZEALL;
    8: Result := SDL_SYSTEM_CURSOR_CROSSHAIR;
  else
    Result := SDL_SYSTEM_CURSOR_ARROW;
  end;
end;

procedure PlatformSetCursor(Kind: Integer);
var
  idx: Integer;
begin
  if (Kind < 0) or (Kind > 8) then Kind := 0;
  CursorKind := Kind;
  if Win = nil then
    Exit;
  if Cursors[Kind] = nil then
    Cursors[Kind] := SDL_CreateSystemCursor(CursorIdFor(Kind));
  if Cursors[Kind] <> nil then
    SDL_SetCursor(Cursors[Kind]);
end;

function ModsToShift(Mods: UInt32): Integer;
begin
  Result := 0;
  if (Mods and SDL_KMOD_SHIFT) <> 0 then Result := Result or 1;
  if (Mods and SDL_KMOD_CTRL) <> 0 then Result := Result or 2;
  if (Mods and SDL_KMOD_ALT) <> 0 then Result := Result or 4;
end;

function KeyCodeFromSym(Sym: UInt32): Integer;
begin
  Result := 0;
  if (Sym >= Ord('a')) and (Sym <= Ord('z')) then
    Result := Integer(Sym) - 32
  else if (Sym >= Ord('0')) and (Sym <= Ord('9')) then
    Result := Integer(Sym)
  else if (Sym >= Ord('A')) and (Sym <= Ord('Z')) then
    Result := Integer(Sym)
  else
    case Sym of
      SDLK_BACKSPACE: Result := 8;
      SDLK_TAB:       Result := 9;
      SDLK_RETURN:    Result := 13;
      SDLK_ESCAPE:    Result := 27;
      SDLK_SPACE:     Result := 32;
      SDLK_END:       Result := 35;
      SDLK_HOME:      Result := 36;
      SDLK_LEFT:      Result := 37;
      SDLK_UP:        Result := 38;
      SDLK_RIGHT:     Result := 39;
      SDLK_DOWN:      Result := 40;
      SDLK_DELETE:    Result := 46;
    else
      Result := 0;
    end;
end;

procedure RequestClose;
var
  e: TInputEvent;
begin
  FillChar(e, SizeOf(e), 0);
  e.Kind := evCloseRequest;
  if WindowedMode then
    PushEvent(e)
  else
    AppQuit := True;
end;

procedure QueueWheel(Delta: Integer; Shift: Integer);
var
  e: TInputEvent;
  mx, my: Int32;
begin
  mx := 0; my := 0;
  SDL_GetMouseState(mx, my);
  FillChar(e, SizeOf(e), 0);
  e.Kind := evWheel;
  e.X := mx;
  e.Y := my;
  e.Wheel := Delta;
  e.Shift := Shift;
  PushEvent(e);
end;

procedure TranslateEvent(var Ev: TSDL_Event);
var
  typ: UInt32;
  e: TInputEvent;
  we: PSDL_WindowEvent;
  mm: PSDL_MouseMotionEvent;
  mb: PSDL_MouseButtonEvent;
  mw: PSDL_MouseWheelEvent;
  ke: PSDL_KeyboardEvent;
  ti: PSDL_TextInputEvent;
  shift, code, i, n: Integer;
  btn: Integer;
  cp: Cardinal;
  s: AnsiString;
  w, h: Int32;
begin
  typ := UInt32(Ev.raw[0]) or (UInt32(Ev.raw[1]) shl 8) or
         (UInt32(Ev.raw[2]) shl 16) or (UInt32(Ev.raw[3]) shl 24);
  FillChar(e, SizeOf(e), 0);

  case typ of
    SDL_QUIT:
      begin
        if not CloseSeen then
        begin
          CloseSeen := True;
          RequestClose;
        end;
      end;

    SDL_WINDOWEVENT:
      begin
        we := PSDL_WindowEvent(@Ev);
        case we^.event of
          SDL_WINDOWEVENT_RESIZED, SDL_WINDOWEVENT_SIZE_CHANGED,
          SDL_WINDOWEVENT_MAXIMIZED, SDL_WINDOWEVENT_RESTORED:
            begin
              w := we^.data1;
              h := we^.data2;
              if WindowedMode and (w > 0) and (h > 0) then
              begin
                if (w <> ClientW) or (h <> ClientH) then
                begin
                  ClientW := w;
                  ClientH := h;
                  e.Kind := evResize;
                  e.X := w;
                  e.Y := h;
                  PushEvent(e);
                end;
              end;
            end;
          SDL_WINDOWEVENT_LEAVE:
            begin
              e.Kind := evMouseLeave;
              PushEvent(e);
            end;
          SDL_WINDOWEVENT_FOCUS_LOST:
            begin
              MouseDown[0] := False;
              MouseDown[1] := False;
              SDL_CaptureMouse(0);
              e.Kind := evFocusLost;
              PushEvent(e);
            end;
          SDL_WINDOWEVENT_FOCUS_GAINED:
            begin
              SDL_StartTextInput;
            end;
          SDL_WINDOWEVENT_CLOSE:
            begin
              CloseSeen := True;
              RequestClose;
            end;
        end;
      end;

    SDL_MOUSEMOTION:
      begin
        mm := PSDL_MouseMotionEvent(@Ev);
        e.Kind := evMouseMove;
        e.X := mm^.x;
        e.Y := mm^.y;
        e.Shift := ModsToShift(SDL_GetModState);
        PushEvent(e);
      end;

    SDL_MOUSEBUTTONDOWN:
      begin
        mb := PSDL_MouseButtonEvent(@Ev);
        shift := ModsToShift(SDL_GetModState);
        case mb^.button of
          1, 3:
            begin
              btn := 0;
              if mb^.button = 3 then btn := 1;
              MouseDown[btn] := True;
              SDL_CaptureMouse(1);
              e.Kind := evMouseDown;
              e.X := mb^.x;
              e.Y := mb^.y;
              e.ButtonState := btn;
              e.Shift := shift;
              PushEvent(e);
            end;
          4: QueueWheel(120, shift);
          5: QueueWheel(-120, shift);
        end;
      end;

    SDL_MOUSEBUTTONUP:
      begin
        mb := PSDL_MouseButtonEvent(@Ev);
        shift := ModsToShift(SDL_GetModState);
        case mb^.button of
          1, 3:
            begin
              btn := 0;
              if mb^.button = 3 then btn := 1;
              MouseDown[btn] := False;
              if (not MouseDown[0]) and (not MouseDown[1]) then
                SDL_CaptureMouse(0);
              e.Kind := evMouseUp;
              e.X := mb^.x;
              e.Y := mb^.y;
              e.ButtonState := btn;
              e.Shift := shift;
              PushEvent(e);
            end;
        end;
      end;

    SDL_MOUSEWHEEL:
      begin
        mw := PSDL_MouseWheelEvent(@Ev);
        shift := ModsToShift(SDL_GetModState);
        if mw^.y <> 0 then
          QueueWheel(mw^.y * 120, shift)
        else if mw^.x <> 0 then
          QueueWheel(mw^.x * 120, shift or 1);
      end;

    SDL_KEYDOWN:
      begin
        ke := PSDL_KeyboardEvent(@Ev);
        shift := ModsToShift(ke^.keysym.mod_);
        if (ke^.keysym.sym = SDLK_F4) and ((shift and 4) <> 0) then
        begin
          CloseSeen := True;
          RequestClose;
        end
        else
        begin
          code := KeyCodeFromSym(ke^.keysym.sym);
          e.Kind := evKeyDown;
          e.Key := Word(code);
          e.Shift := shift;
          PushEvent(e);
        end;
      end;

    SDL_TEXTINPUT:
      begin
        shift := ModsToShift(SDL_GetModState);
        if (shift and 6) <> 0 then
          Exit;
        ti := PSDL_TextInputEvent(@Ev);
        n := 0;
        while (n < 31) and (ti^.text[n] <> #0) do Inc(n);
        SetLength(s, n);
        if n > 0 then
          Move(ti^.text[0], s[1], n);
        i := 1;
        while i <= Length(s) do
        begin
          cp := Ord(s[i]);
          if cp < $80 then
            Inc(i)
          else if (cp and $E0) = $C0 then
          begin
            if i + 1 > Length(s) then Break;
            cp := ((cp and $1F) shl 6) or (Ord(s[i + 1]) and $3F);
            Inc(i, 2);
          end
          else if (cp and $F0) = $E0 then
          begin
            if i + 2 > Length(s) then Break;
            cp := ((cp and $0F) shl 12) or ((Ord(s[i + 1]) and $3F) shl 6) or
                  (Ord(s[i + 2]) and $3F);
            Inc(i, 3);
          end
          else if (cp and $F8) = $F0 then
          begin
            if i + 3 > Length(s) then Break;
            Inc(i, 4);
            Continue; { non-BMP не поддерживается редактором }
          end
          else
          begin
            Inc(i);
            Continue;
          end;
          if (cp >= 32) and (cp <= $FFFF) and
             not ((cp >= $D800) and (cp <= $DFFF)) then
          begin
            FillChar(e, SizeOf(e), 0);
            e.Kind := evChar;
            e.Ch := WideChar(cp);
            PushEvent(e);
          end;
        end;
      end;
  end;
end;

function PlatformPump: Boolean;
var
  ev: TSDL_Event;
begin
  Result := False;
  CloseSeen := False;
  while SDL_PollEvent(@ev) <> 0 do
  begin
    Result := True;
    TranslateEvent(ev);
  end;
end;

function PlatformInitMode(W, H, AMinW, AMinH: Integer; const Title: string;
  AWindowed: Boolean; out Err: string): Boolean;
var
  flags: UInt32;
  titleU: AnsiString;
  mode: TSDL_DisplayMode;
  display: Int32;
  exactDesktop: Boolean;
begin
  Result := False;
  Err := '';
  AppQuit := False;
  QHead := 0;
  QTCount := 0;
  WindowedMode := AWindowed;
  ClientW := W;
  ClientH := H;
  CursorKind := 0;
  HandCursor := False;
  CloseSeen := False;
  FillChar(Cursors, SizeOf(Cursors), 0);
  MouseDown[0] := False;
  MouseDown[1] := False;

  { Mesa/llvmpipe не ожидает активных FPU-исключений в процессе Free Pascal. }
  SetExceptionMask([exInvalidOp, exDenormalized, exZeroDivide,
    exOverflow, exUnderflow, exPrecision]);

  SDL_SetHint('SDL_VIDEO_HIGHDPI_DISABLED', '1');
  SDL_SetHint('SDL_VIDEO_X11_NET_WM_BYPASS_COMPOSITOR', '0');
  if SDL_Init(SDL_INIT_VIDEO) <> 0 then
  begin
    Err := 'SDL_Init failed: ' + SDLError;
    Exit;
  end;
  SDLStarted := True;

  SDL_GL_SetAttribute(SDL_GL_RED_SIZE, 8);
  SDL_GL_SetAttribute(SDL_GL_GREEN_SIZE, 8);
  SDL_GL_SetAttribute(SDL_GL_BLUE_SIZE, 8);
  SDL_GL_SetAttribute(SDL_GL_ALPHA_SIZE, 8);
  SDL_GL_SetAttribute(SDL_GL_DOUBLEBUFFER, 1);
  SDL_GL_SetAttribute(SDL_GL_DEPTH_SIZE, 0);
  SDL_GL_SetAttribute(SDL_GL_STENCIL_SIZE, 0);
  if SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 3) <> 0 then
  begin
    Err := 'SDL_GL major: ' + SDLError;
    PlatformShutdown;
    Exit;
  end;
  SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 3);
  if SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK,
    SDL_GL_CONTEXT_PROFILE_CORE) <> 0 then
  begin
    Err := 'SDL_GL profile: ' + SDLError;
    PlatformShutdown;
    Exit;
  end;

  exactDesktop := False;
  if not AWindowed then
  begin
    display := 0;
    FillChar(mode, SizeOf(mode), 0);
    if SDL_GetCurrentDisplayMode(display, mode) = 0 then
      exactDesktop := (mode.w = W) and (mode.h = H);
  end;

  flags := SDL_WINDOW_OPENGL or SDL_WINDOW_HIDDEN;
  if AWindowed then
    flags := flags or SDL_WINDOW_RESIZABLE
  else if exactDesktop then
    flags := flags or SDL_WINDOW_FULLSCREEN_DESKTOP
  else
    flags := flags or SDL_WINDOW_BORDERLESS or SDL_WINDOW_ALWAYS_ON_TOP;

  titleU := AnsiString(UTF8String(Title));
  Win := SDL_CreateWindow(PAnsiChar(titleU), SDL_WINDOWPOS_CENTERED,
    SDL_WINDOWPOS_CENTERED, W, H, flags);
  if Win = nil then
  begin
    Err := 'SDL_CreateWindow failed: ' + SDLError;
    PlatformShutdown;
    Exit;
  end;
  if AWindowed and (AMinW > 0) and (AMinH > 0) then
    SDL_SetWindowMinimumSize(Win, AMinW, AMinH);

  GLContext := SDL_GL_CreateContext(Win);
  if GLContext = nil then
  begin
    Err := 'SDL_GL_CreateContext failed: ' + SDLError;
    PlatformShutdown;
    Exit;
  end;
  if SDL_GL_MakeCurrent(Win, GLContext) <> 0 then
  begin
    Err := 'SDL_GL_MakeCurrent failed: ' + SDLError;
    PlatformShutdown;
    Exit;
  end;
  SDL_GL_SetSwapInterval(1);
  ClientW := W;
  ClientH := H;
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
begin
  if Win = nil then
    Exit;
  if Fullscreen then ;
  ClientW := W;
  ClientH := H;
  SDL_ShowWindow(Win);
  SDL_RaiseWindow(Win);
  SDL_StartTextInput;
  PlatformSetCursor(CursorKind);
end;

procedure PlatformBringToFront;
begin
  if Win <> nil then
    SDL_RaiseWindow(Win);
end;

procedure PlatformShutdown;
var
  i: Integer;
begin
  if Win <> nil then
    SDL_StopTextInput;
  for i := 0 to High(Cursors) do
  begin
    if Cursors[i] <> nil then
    begin
      SDL_FreeCursor(Cursors[i]);
      Cursors[i] := nil;
    end;
  end;
  if GLContext <> nil then
  begin
    SDL_GL_MakeCurrent(nil, nil);
    SDL_GL_DeleteContext(GLContext);
    GLContext := nil;
  end;
  if Win <> nil then
  begin
    SDL_DestroyWindow(Win);
    Win := nil;
  end;
  if SDLStarted then
  begin
    SDL_QuitSubSystem(SDL_INIT_VIDEO);
    SDLStarted := False;
  end;
  ClientW := 0;
  ClientH := 0;
end;

procedure PlatformSwap;
begin
  if Win <> nil then
    SDL_GL_SwapWindow(Win);
end;

procedure PlatformRequestQuit;
begin
  AppQuit := True;
end;

initialization
  FillChar(Cursors, SizeOf(Cursors), 0);
end.
