unit uSDL2;
{$mode delphi}{$H+}{$PACKRECORDS C}

{ Minimal SDL2 2.0.10+ C ABI bindings used by the Linux backend. }

interface

const
  SDL_INIT_VIDEO = $00000020;
  SDL_WINDOWPOS_CENTERED = $2FFF0000;

  SDL_WINDOW_FULLSCREEN         = $00000001;
  SDL_WINDOW_OPENGL             = $00000002;
  SDL_WINDOW_SHOWN              = $00000004;
  SDL_WINDOW_HIDDEN             = $00000008;
  SDL_WINDOW_BORDERLESS         = $00000010;
  SDL_WINDOW_RESIZABLE          = $00000020;
  SDL_WINDOW_ALWAYS_ON_TOP      = $00008000;
  SDL_WINDOW_FULLSCREEN_DESKTOP = SDL_WINDOW_FULLSCREEN or $00001000;

  SDL_GL_RED_SIZE              = 0;
  SDL_GL_GREEN_SIZE            = 1;
  SDL_GL_BLUE_SIZE             = 2;
  SDL_GL_ALPHA_SIZE            = 3;
  SDL_GL_BUFFER_SIZE           = 4;
  SDL_GL_DOUBLEBUFFER          = 5;
  SDL_GL_DEPTH_SIZE            = 6;
  SDL_GL_STENCIL_SIZE          = 7;
  SDL_GL_CONTEXT_MAJOR_VERSION = 17;
  SDL_GL_CONTEXT_MINOR_VERSION = 18;
  SDL_GL_CONTEXT_PROFILE_MASK  = 21;
  SDL_GL_CONTEXT_PROFILE_CORE  = $0001;

  SDL_QUIT            = $100;
  SDL_WINDOWEVENT     = $200;
  SDL_KEYDOWN         = $300;
  SDL_KEYUP           = $301;
  SDL_TEXTEDITING     = $302;
  SDL_TEXTINPUT       = $303;
  SDL_MOUSEMOTION     = $400;
  SDL_MOUSEBUTTONDOWN = $401;
  SDL_MOUSEBUTTONUP   = $402;
  SDL_MOUSEWHEEL      = $403;

  SDL_WINDOWEVENT_NONE         = 0;
  SDL_WINDOWEVENT_SHOWN        = 1;
  SDL_WINDOWEVENT_HIDDEN       = 2;
  SDL_WINDOWEVENT_EXPOSED      = 3;
  SDL_WINDOWEVENT_MOVED        = 4;
  SDL_WINDOWEVENT_RESIZED      = 5;
  SDL_WINDOWEVENT_SIZE_CHANGED = 6;
  SDL_WINDOWEVENT_MINIMIZED    = 7;
  SDL_WINDOWEVENT_MAXIMIZED    = 8;
  SDL_WINDOWEVENT_RESTORED     = 9;
  SDL_WINDOWEVENT_ENTER        = 10;
  SDL_WINDOWEVENT_LEAVE        = 11;
  SDL_WINDOWEVENT_FOCUS_GAINED = 12;
  SDL_WINDOWEVENT_FOCUS_LOST   = 13;
  SDL_WINDOWEVENT_CLOSE        = 14;

  SDL_SYSTEM_CURSOR_ARROW     = 0;
  SDL_SYSTEM_CURSOR_IBEAM     = 1;
  SDL_SYSTEM_CURSOR_WAIT      = 2;
  SDL_SYSTEM_CURSOR_CROSSHAIR = 3;
  SDL_SYSTEM_CURSOR_WAITARROW = 4;
  SDL_SYSTEM_CURSOR_SIZENWSE  = 5;
  SDL_SYSTEM_CURSOR_SIZENESW  = 6;
  SDL_SYSTEM_CURSOR_SIZEWE    = 7;
  SDL_SYSTEM_CURSOR_SIZENS    = 8;
  SDL_SYSTEM_CURSOR_SIZEALL   = 9;
  SDL_SYSTEM_CURSOR_NO        = 10;
  SDL_SYSTEM_CURSOR_HAND      = 11;

  SDL_KMOD_SHIFT = $0003;
  SDL_KMOD_CTRL  = $00C0;
  SDL_KMOD_ALT   = $0300;

  SDLK_BACKSPACE = 8;
  SDLK_TAB       = 9;
  SDLK_RETURN    = 13;
  SDLK_ESCAPE    = 27;
  SDLK_SPACE     = 32;
  SDLK_DELETE    = 127;
  SDLK_HOME      = $4000004A;
  SDLK_END       = $4000004D;
  SDLK_RIGHT     = $4000004F;
  SDLK_LEFT      = $40000050;
  SDLK_DOWN      = $40000051;
  SDLK_UP        = $40000052;
  SDLK_F4        = $4000003D;

type
  TSDL_Keysym = record
    scancode: Int32;
    sym: UInt32;
    mod_: UInt16;
    padding: UInt16;
    unused: UInt32;
  end;
  PSDL_Keysym = ^TSDL_Keysym;

  PSDL_WindowEvent = ^TSDL_WindowEvent;
  TSDL_WindowEvent = record
    typ: UInt32;
    timestamp: UInt32;
    windowID: UInt32;
    event: UInt8;
    padding1, padding2, padding3: UInt8;
    data1, data2: Int32;
  end;

  PSDL_KeyboardEvent = ^TSDL_KeyboardEvent;
  TSDL_KeyboardEvent = record
    typ: UInt32;
    timestamp: UInt32;
    windowID: UInt32;
    state: UInt8;
    repeat_: UInt8;
    padding2, padding3: UInt8;
    keysym: TSDL_Keysym;
  end;

  PSDL_TextInputEvent = ^TSDL_TextInputEvent;
  TSDL_TextInputEvent = record
    typ: UInt32;
    timestamp: UInt32;
    windowID: UInt32;
    text: array[0..31] of AnsiChar;
  end;

  PSDL_MouseMotionEvent = ^TSDL_MouseMotionEvent;
  TSDL_MouseMotionEvent = record
    typ: UInt32;
    timestamp: UInt32;
    windowID: UInt32;
    which: UInt32;
    state: UInt32;
    x, y, xrel, yrel: Int32;
  end;

  PSDL_MouseButtonEvent = ^TSDL_MouseButtonEvent;
  TSDL_MouseButtonEvent = record
    typ: UInt32;
    timestamp: UInt32;
    windowID: UInt32;
    which: UInt32;
    button: UInt8;
    state: UInt8;
    clicks: UInt8;
    padding1: UInt8;
    x, y: Int32;
  end;

  PSDL_MouseWheelEvent = ^TSDL_MouseWheelEvent;
  TSDL_MouseWheelEvent = record
    typ: UInt32;
    timestamp: UInt32;
    windowID: UInt32;
    which: UInt32;
    x, y: Int32;
    direction: UInt32;
  end;

  TSDL_DisplayMode = record
    format: UInt32;
    w, h, refresh_rate: Int32;
    driverdata: Pointer;
  end;

  { SDL_Event is a 56-byte union on 64-bit Linux. The variant forces 8-byte
    alignment while keeping the exact size. }
  TSDL_Event = record
    case Integer of
      0: (raw: array[0..55] of Byte);
      1: (align8: Pointer);
      2: (align4: UInt32);
  end;
  PSDL_Event = ^TSDL_Event;

function SDL_Init(flags: UInt32): Int32; cdecl; external 'SDL2';
procedure SDL_QuitSubSystem(flags: UInt32); cdecl; external 'SDL2';
function SDL_WasInit(flags: UInt32): UInt32; cdecl; external 'SDL2';
function SDL_GetError: PAnsiChar; cdecl; external 'SDL2';
function SDL_SetHint(name, value: PAnsiChar): Int32; cdecl; external 'SDL2';

function SDL_CreateWindow(title: PAnsiChar; x, y, w, h: Int32;
  flags: UInt32): Pointer; cdecl; external 'SDL2';
procedure SDL_DestroyWindow(window: Pointer); cdecl; external 'SDL2';
procedure SDL_ShowWindow(window: Pointer); cdecl; external 'SDL2';
procedure SDL_RaiseWindow(window: Pointer); cdecl; external 'SDL2';
procedure SDL_SetWindowMinimumSize(window: Pointer; w, h: Int32); cdecl; external 'SDL2';
function SDL_GetWindowSize(window: Pointer; var w, h: Int32): Int32; cdecl; external 'SDL2';
procedure SDL_GL_GetDrawableSize(window: Pointer; var w, h: Int32); cdecl; external 'SDL2';
function SDL_GetWindowDisplayIndex(window: Pointer): Int32; cdecl; external 'SDL2';
function SDL_GetCurrentDisplayMode(displayIndex: Int32;
  var mode: TSDL_DisplayMode): Int32; cdecl; external 'SDL2';

function SDL_GL_SetAttribute(attr, value: Int32): Int32; cdecl; external 'SDL2';
function SDL_GL_CreateContext(window: Pointer): Pointer; cdecl; external 'SDL2';
procedure SDL_GL_DeleteContext(context: Pointer); cdecl; external 'SDL2';
function SDL_GL_MakeCurrent(window, context: Pointer): Int32; cdecl; external 'SDL2';
function SDL_GL_SetSwapInterval(interval: Int32): Int32; cdecl; external 'SDL2';
procedure SDL_GL_SwapWindow(window: Pointer); cdecl; external 'SDL2';
function SDL_GL_GetProcAddress(proc: PAnsiChar): Pointer; cdecl; external 'SDL2';

function SDL_PollEvent(event: PSDL_Event): Int32; cdecl; external 'SDL2';
function SDL_GetModState: UInt32; cdecl; external 'SDL2';
function SDL_GetMouseState(var x, y: Int32): UInt32; cdecl; external 'SDL2';
function SDL_CaptureMouse(enabled: Int32): Int32; cdecl; external 'SDL2';
procedure SDL_StartTextInput; cdecl; external 'SDL2';
procedure SDL_StopTextInput; cdecl; external 'SDL2';
function SDL_SetClipboardText(text: PAnsiChar): Int32; cdecl; external 'SDL2';
function SDL_GetClipboardText: PAnsiChar; cdecl; external 'SDL2';
procedure SDL_free(mem: Pointer); cdecl; external 'SDL2';

function SDL_CreateSystemCursor(id: Int32): Pointer; cdecl; external 'SDL2';
procedure SDL_FreeCursor(cursor: Pointer); cdecl; external 'SDL2';
procedure SDL_SetCursor(cursor: Pointer); cdecl; external 'SDL2';

implementation

end.
