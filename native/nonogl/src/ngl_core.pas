unit ngl_core;
{$mode delphi}{$H+}

{ Ядро библиотеки nonogl: retained-дерево узлов, ввод, текстовый Edit,
  отрисовка дерева через OpenGL-батчер и C ABI для Crystal. }

interface

uses
  Windows, SysUtils, Classes, Math, GL, GLExt, fpimage, fpwritepng,
  uTheme, uPlatform, uGL, uRender, uFont, uTexture, ShellApi, ShlObj, CommDlg,
  ActiveX;

type
  TNodeHandle = QWord;

  TNglEvent = record
    typ: Int32;
    x, y, button, down, delta, shift, key, text_len: Int32;
    _pad: Int32;
    node: QWord;
    text: array[0..127] of Byte;
  end;

const
  NGL_SHAPE_ELLIPSE = 0;
  NGL_SHAPE_RECT = 1;
  NGL_SHAPE_TRIA_UP = 2;
  NGL_SHAPE_TRIA_DOWN = 3;
  NGL_SHAPE_TRIA_LEFT = 4;
  NGL_SHAPE_TRIA_RIGHT = 5;
  NGL_SHAPE_DIAMOND = 6;
  NGL_SHAPE_ROUND_RECT = 7;

  NGL_EVT_NONE = 0;
  NGL_EVT_CLICK = 1;
  NGL_EVT_CHANGE = 2;
  NGL_EVT_MOUSE_BUTTON = 3;
  NGL_EVT_MOUSE_MOVE = 4;
  NGL_EVT_MOUSE_BORDER = 5;
  NGL_EVT_KEYBOARD = 6;
  NGL_EVT_WHEEL = 7;
  NGL_EVT_RESIZE = 8;
  NGL_EVT_CLOSE_REQUEST = 9;
  NGL_EVT_SCROLL = 10;

  NGL_SCROLL_VERTICAL = 0;
  NGL_SCROLL_HORIZONTAL = 1;
  NGL_SCROLL_OFF = 0;
  NGL_SCROLL_AUTO = 1;
  NGL_SCROLL_PART_TRACK = 0;
  NGL_SCROLL_PART_THUMB = 1;
  NGL_SCROLL_PART_HOVER = 2;
  NGL_SCROLL_PART_ACTIVE = 3;

function ngl_version: PAnsiChar; cdecl;
function ngl_last_error: PAnsiChar; cdecl;
function ngl_app_init: Int32; cdecl;
function ngl_app_init_windowed(title: PAnsiChar; w, h, minw, minh: Int32): Int32; cdecl;
function ngl_create_window: TNodeHandle; cdecl;
procedure ngl_destroy(node: TNodeHandle); cdecl;
procedure ngl_set_fullscreen(window: TNodeHandle; value: Boolean); cdecl;
procedure ngl_show_window(window: TNodeHandle); cdecl;
procedure ngl_quit; cdecl;
function ngl_quitting: Int32; cdecl;
procedure ngl_process; cdecl;

function ngl_create_panel(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_label(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_picture(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_shape(parent: TNodeHandle; shape: Int32): TNodeHandle; cdecl;
function ngl_create_edit(parent: TNodeHandle): TNodeHandle; cdecl;

procedure ngl_set_x(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_y(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_w(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_h(node: TNodeHandle; value: Int32); cdecl;
function ngl_get_x(node: TNodeHandle): Int32; cdecl;
function ngl_get_y(node: TNodeHandle): Int32; cdecl;
function ngl_get_w(node: TNodeHandle): Int32; cdecl;
function ngl_get_h(node: TNodeHandle): Int32; cdecl;
procedure ngl_set_visible(node: TNodeHandle; value: Boolean); cdecl;
function ngl_get_visible(node: TNodeHandle): Int32; cdecl;
procedure ngl_set_enabled(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_parent(node: TNodeHandle; parent: TNodeHandle); cdecl;
procedure ngl_move_node(node: TNodeHandle; parent: TNodeHandle; index: Int32); cdecl;
procedure ngl_raise(node: TNodeHandle); cdecl;

procedure ngl_set_text(node: TNodeHandle; value: PAnsiChar); cdecl;
function ngl_get_text(node: TNodeHandle): PAnsiChar; cdecl;
procedure ngl_set_align(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_color(node: TNodeHandle; rgba: LongWord); cdecl;
procedure ngl_set_transparent(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_border(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_font_name(node: TNodeHandle; name: PAnsiChar); cdecl;
procedure ngl_set_font_size(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_font_height(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_font_color(node: TNodeHandle; rgba: LongWord); cdecl;
procedure ngl_set_font_style(node: TNodeHandle; style: Int32); cdecl;
procedure ngl_set_text_align(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_text_layout(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_pencolor(node: TNodeHandle; rgba: LongWord); cdecl;
procedure ngl_set_brushcolor(node: TNodeHandle; rgba: LongWord); cdecl;
procedure ngl_set_pen_width(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_pen_none(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_brush_none(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_autosize(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_autowrap(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_password_char(node: TNodeHandle; codepoint: Int32); cdecl;
procedure ngl_set_edit_border(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_stretch(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_double_buffered(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_click_through(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_clip_children(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_focus(node: TNodeHandle); cdecl;
procedure ngl_set_image(node: TNodeHandle; image_id: LongWord); cdecl;
procedure ngl_set_margin(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_childmargin(node: TNodeHandle; value: Int32); cdecl;

procedure ngl_set_value(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_checked(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_index(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_lines_count(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_line(node: TNodeHandle; index: Int32; value: PAnsiChar); cdecl;
procedure ngl_set_all_lines(node: TNodeHandle; value: PAnsiChar); cdecl;
procedure ngl_set_vertical(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_flow_scrollable(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_horiz_scroll(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_vert_scroll(node: TNodeHandle; value: Boolean); cdecl;
function ngl_get_value(node: TNodeHandle): Int32; cdecl;
function ngl_get_index(node: TNodeHandle): Int32; cdecl;
function ngl_get_checked(node: TNodeHandle): Int32; cdecl;

function ngl_load_images(directory: PAnsiChar; checksum_ignored: PAnsiChar): Int32; cdecl;
function ngl_measure_text(font_name: PAnsiChar; height: Int32; bold: Boolean;
  text: PAnsiChar): Int32; cdecl;
procedure ngl_set_font_mode(mode: Int32); cdecl;
procedure ngl_set_caret_enabled(value: Boolean); cdecl;
function ngl_poll_event(out ev: TNglEvent): Int32; cdecl;
function ngl_capture_png(path: PAnsiChar): Int32; cdecl;
function ngl_paint_count: Int32; cdecl;
function ngl_pending_events: Int32; cdecl;

function ngl_load_texture(path: PAnsiChar): Int32; cdecl;
procedure ngl_free_texture(image_id: Int32); cdecl;
procedure ngl_set_nine_slice(node: TNodeHandle; l, t, r, b: Int32; scale: Single); cdecl;
procedure ngl_set_viewport(node: TNodeHandle; enabled: Boolean; scale, offx, offy: Single); cdecl;
procedure ngl_set_cursor(kind: Int32); cdecl;
function ngl_get_focus: TNodeHandle; cdecl;
function ngl_pick_folder(title, initial: PAnsiChar): PAnsiChar; cdecl;
function ngl_pick_project(title, initial: PAnsiChar): PAnsiChar; cdecl;
function ngl_pick_png(title, initial: PAnsiChar): PAnsiChar; cdecl;
function ngl_node_valid(node: TNodeHandle): Int32; cdecl;
function ngl_wait_process(timeout_ms: Int32): Int32; cdecl;
procedure ngl_request_render; cdecl;

procedure ngl_set_scroll_mode(node: TNodeHandle; axis, mode: Int32); cdecl;
function ngl_get_scroll_mode(node: TNodeHandle; axis: Int32): Int32; cdecl;
procedure ngl_set_scrollbar_width(node: TNodeHandle; value: Int32); cdecl;
function ngl_get_scrollbar_width(node: TNodeHandle): Int32; cdecl;
procedure ngl_set_scroll_content_size(node: TNodeHandle; w, h: Int32); cdecl;
procedure ngl_set_scroll_pos(node: TNodeHandle; x, y: Int32); cdecl;
function ngl_get_scroll_x(node: TNodeHandle): Int32; cdecl;
function ngl_get_scroll_y(node: TNodeHandle): Int32; cdecl;
function ngl_get_scroll_max_x(node: TNodeHandle): Int32; cdecl;
function ngl_get_scroll_max_y(node: TNodeHandle): Int32; cdecl;
procedure ngl_scroll_into_view(node: TNodeHandle; child: TNodeHandle); cdecl;
procedure ngl_set_scroll_interactive(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_scroll_v(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_scroll_h(node: TNodeHandle; value: Boolean); cdecl;
function ngl_get_scroll_v(node: TNodeHandle): Boolean; cdecl;
function ngl_get_scroll_h(node: TNodeHandle): Boolean; cdecl;
procedure ngl_set_scrollbar_image(node: TNodeHandle; axis, part, image_id: Int32;
  l, t, r, b: Int32; scale: Single); cdecl;

implementation

procedure CoTaskMemFree(pv: Pointer); stdcall; external 'ole32.dll' name 'CoTaskMemFree';
function CoInitializeEx(pvReserved: Pointer; coinit: LongWord): Integer; stdcall; external 'ole32.dll' name 'CoInitializeEx';
procedure CoUninitialize; stdcall; external 'ole32.dll' name 'CoUninitialize';

type
  TNodeKind = (nkWindow, nkPanel, nkLabel, nkPicture, nkShape, nkEdit);

  TScrollPart = record
    ImageId, L, T, R, B: Integer;
    Scale: Single;
  end;

  TNode = class
    Id: TNodeHandle;
    Kind: TNodeKind;
    Parent: TNode;
    Children: TList;
    X, Y, W, H: Integer;
    Visible, Enabled, HitTest, ClipChildren: Boolean;
    Color: TColor32;
    Border, Transparent: Boolean;
    Text, FontName, TextCache: string;
    FontColor: TColor32;
    FontHeight, FontStyle, Align, Valign: Integer;
    PasswordChar, Cursor: Integer;
    EditBorder, Focused: Boolean;
    Shape: Integer;
    Brush, Pen: TColor32;
    PenWidth: Integer;
    PenNone, BrushNone: Boolean;
    ImageId: Integer;
    Stretch: Boolean;
    Fullscreen: Boolean;
    NineOn: Boolean;
    NineL, NineT, NineR, NineB: Integer;
    NineScale: Single;
    IsViewport: Boolean;
    ViewScale, ViewOffX, ViewOffY: Single;
    ScrollVMode, ScrollHMode: Integer;
    ScrollWidth, ScrollX, ScrollY, ScrollContentW, ScrollContentH: Integer;
    ScrollInteractive, ScrollDirty: Boolean;
    ScrollStyleV, ScrollStyleH: array[0..3] of TScrollPart;
    ScrollCorner: TScrollPart;
    constructor Create(AKind: TNodeKind);
  end;

  TImageRec = record
    Tex: GLuint;
    W, H: Integer;
  end;

const
  EVENT_CAP = 16384;

var
  Nodes: array of TNode;
  WindowNode, RootNode: TNode;
  PressedNode, HoveredNode, FocusEdit: TNode;
  ScrollDragNode: TNode;
  ScrollDragAxis, ScrollDragGrab, ScrollDragLen, ScrollDragTravel: Integer;
  ScrollHoverNode: TNode;
  ScrollHoverAxis: Integer;
  PressX, PressY, PressButton: Integer;
  Moved: Boolean;
  CaretEpoch: QWord;
  CaretEnabled: Boolean = True;
  ContextReady: Boolean = False;
  HeadlessMode: Boolean = False;
  EventQueue: array[0..EVENT_CAP - 1] of TNglEvent;
  EHead, ETail, ECount: Integer;
  Images: array of TImageRec;
  PaintCount: Int32 = 0;
  VersionStr: AnsiString = 'nonogl 0.1 (OpenGL 3.3, Free Pascal)';
  LastError: AnsiString = '';
  StartW, StartH: Integer;
  StartWindowed: Boolean = False;
  RenderRequested: Boolean = True;
  DialogBuf: AnsiString = '';

constructor TNode.Create(AKind: TNodeKind);
var I: Integer;
begin
  inherited Create;
  Kind := AKind;
  Children := TList.Create;
  Visible := True;
  Enabled := True;
  HitTest := True;
  ClipChildren := True;
  Color := $FF2F332C;
  FontName := 'Segoe UI';
  FontHeight := 16;
  FontStyle := 0;
  FontColor := $FFCCCCCC;
  Align := 0;
  Valign := 0;
  PasswordChar := 0;
  EditBorder := False;
  Brush := $FFFFFFFF;
  Pen := $FF000000;
  PenWidth := 1;
  Shape := NGL_SHAPE_RECT;
  Stretch := True;
  ImageId := 0;
  NineOn := False;
  NineScale := 1;
  IsViewport := False;
  ViewScale := 1;
  ViewOffX := 0;
  ViewOffY := 0;
  if AKind = nkPanel then
  begin
    ScrollVMode := NGL_SCROLL_AUTO;
    ScrollHMode := NGL_SCROLL_AUTO;
  end
  else
  begin
    ScrollVMode := NGL_SCROLL_OFF;
    ScrollHMode := NGL_SCROLL_OFF;
  end;
  ScrollWidth := 12;
  ScrollX := 0;
  ScrollY := 0;
  ScrollContentW := 0;
  ScrollContentH := 0;
  ScrollInteractive := True;
  ScrollDirty := False;
  for I := 0 to 3 do
  begin
    ScrollStyleV[I].ImageId := -1;
    ScrollStyleH[I].ImageId := -1;
  end;
  ScrollCorner.ImageId := -1;
end;

function CR(U: LongWord): TColor32; inline;
begin
  Result := ((U and $FF) shl 24) or ((U shr 8) and $FFFFFF);
end;

function AlphaOf(C: TColor32): Byte; inline;
begin
  Result := (C shr 24) and $FF;
end;

function WeightOf(N: TNode): Integer; inline;
begin
  if (N.FontStyle and 1) <> 0 then Result := 700 else Result := 400;
end;

function FindNode(Id: TNodeHandle): TNode;
begin
  if (Id = 0) or (Id > QWord(Length(Nodes))) then
    Result := nil
  else
    Result := Nodes[Id - 1];
end;

function NewNode(AParent: TNode; AKind: TNodeKind): TNode;
begin
  Result := TNode.Create(AKind);
  Result.Id := QWord(Length(Nodes) + 1);
  SetLength(Nodes, Length(Nodes) + 1);
  Nodes[High(Nodes)] := Result;
  if AParent <> nil then
  begin
    Result.Parent := AParent;
    AParent.Children.Add(Result);
  end;
end;

procedure SetFocusNode(E: TNode);
begin
  if FocusEdit = E then
    Exit;
  if FocusEdit <> nil then
    FocusEdit.Focused := False;
  FocusEdit := E;
  CaretEpoch := GetTickCount64;
  if E <> nil then
  begin
    E.Focused := True;
    if E.Cursor < 0 then E.Cursor := 0;
    if E.Cursor > Length(E.Text) then E.Cursor := Length(E.Text);
  end;
end;

function IsInside(N, Container: TNode): Boolean;
var
  q: TNode;
begin
  q := N;
  while q <> nil do
  begin
    if q = Container then
      Exit(True);
    q := q.Parent;
  end;
  Result := False;
end;

procedure RemoveNode(N: TNode);
var
  i: Integer;
  child: TNode;
begin
  if N = nil then Exit;
  if FocusEdit <> nil then
    if IsInside(FocusEdit, N) then SetFocusNode(nil);
  if (PressedNode <> nil) and IsInside(PressedNode, N) then PressedNode := nil;
  if (HoveredNode <> nil) and IsInside(HoveredNode, N) then HoveredNode := nil;
  if (ScrollDragNode <> nil) and IsInside(ScrollDragNode, N) then ScrollDragNode := nil;
  if (ScrollHoverNode <> nil) and IsInside(ScrollHoverNode, N) then ScrollHoverNode := nil;
  for i := 0 to N.Children.Count - 1 do
  begin
    child := TNode(N.Children[i]);
    child.Parent := nil;
    RemoveNode(child);
  end;
  N.Children.Clear;
  if N.Parent <> nil then
    N.Parent.Children.Remove(N);
  if (N.Id > 0) and (N.Id <= QWord(Length(Nodes))) then
    Nodes[N.Id - 1] := nil;
  N.Parent := nil;
  N.Free;
end;

procedure QueueEvent(Typ: Integer; N: TNode; LX, LY, Button, Down, Delta, Shift,
  Key: Integer; const Text: string = '');
var
  E: TNglEvent;
  idx, len, i: Integer;
begin
  if ECount >= EVENT_CAP then
    Exit;
  FillChar(E, SizeOf(E), 0);
  E.typ := Typ;
  if N <> nil then E.node := N.Id else E.node := 0;
  E.x := LX; E.y := LY; E.button := Button; E.down := Down;
  E.delta := Delta; E.shift := Shift; E.key := Key;
  if Text <> '' then
  begin
    len := Length(Text);
    if len > 127 then len := 127;
    for i := 1 to len do
      E.text[i - 1] := Ord(Text[i]);
    E.text_len := len;
  end;
  idx := ETail;
  EventQueue[idx] := E;
  ETail := (ETail + 1) mod EVENT_CAP;
  Inc(ECount);
end;

function ClampInt(V, L, H: Integer): Integer; inline;
begin
  if V < L then Result := L
  else if V > H then Result := H
  else Result := V;
end;

function RectMake(L, T, R, B: Integer): TRectI;
begin
  Result.L := L; Result.T := T; Result.R := R; Result.B := B;
end;

function RectEmpty(const R: TRectI): Boolean;
begin
  Result := (R.R <= R.L) or (R.B <= R.T);
end;

function RectIntersect(const A, B: TRectI): TRectI;
begin
  Result.L := Max(A.L, B.L);
  Result.T := Max(A.T, B.T);
  Result.R := Min(A.R, B.R);
  Result.B := Min(A.B, B.B);
end;

function PointInRect(const R: TRectI; X, Y: Integer): Boolean;
begin
  Result := (X >= R.L) and (X < R.R) and (Y >= R.T) and (Y < R.B);
end;

function RectsIntersect(const A, B: TRectI): Boolean;
begin
  Result := (A.L < B.R) and (A.R > B.L) and (A.T < B.B) and (A.B > B.T);
end;

procedure GlobalTopLeft(N: TNode; out GX, GY: Integer);
var
  q: TNode;
begin
  GX := 0; GY := 0;
  q := N;
  while q <> nil do
  begin
    Inc(GX, q.X);
    Inc(GY, q.Y);
    if (q.Parent <> nil) and (q.Parent.Kind = nkPanel) then
    begin
      Dec(GX, q.Parent.ScrollX);
      Dec(GY, q.Parent.ScrollY);
    end;
    q := q.Parent;
  end;
end;

function NodeGlobalRect(N: TNode): TRectI;
var
  gx, gy: Integer;
begin
  GlobalTopLeft(N, gx, gy);
  Result := RectMake(gx, gy, gx + N.W, gy + N.H);
end;

procedure ScrollContentSize(N: TNode; out CW, CH: Integer);
var
  i: Integer;
  c: TNode;
  ex, ey: Integer;
begin
  if N.ScrollContentW > 0 then
    CW := N.ScrollContentW
  else
  begin
    CW := 0;
    for i := 0 to N.Children.Count - 1 do
    begin
      c := TNode(N.Children[i]);
      if not c.Visible then Continue;
      ex := c.X + c.W;
      if ex > CW then CW := ex;
    end;
  end;
  if N.ScrollContentH > 0 then
    CH := N.ScrollContentH
  else
  begin
    CH := 0;
    for i := 0 to N.Children.Count - 1 do
    begin
      c := TNode(N.Children[i]);
      if not c.Visible then Continue;
      ey := c.Y + c.H;
      if ey > CH then CH := ey;
    end;
  end;
end;

function ScrollMax(N: TNode; Axis: Integer): Integer;
var
  cw, ch, vp: Integer;
begin
  Result := 0;
  if (N = nil) or (N.Kind <> nkPanel) then Exit;
  if Axis = NGL_SCROLL_VERTICAL then
  begin
    if N.ScrollVMode <> NGL_SCROLL_AUTO then Exit;
    vp := N.H;
  end
  else
  begin
    if N.ScrollHMode <> NGL_SCROLL_AUTO then Exit;
    vp := N.W;
  end;
  ScrollContentSize(N, cw, ch);
  if Axis = NGL_SCROLL_VERTICAL then
    Result := Max(0, ch - vp)
  else
    Result := Max(0, cw - vp);
end;

function ScrollBarVisible(N: TNode; Axis: Integer): Boolean;
begin
  Result := (N <> nil) and (N.Kind = nkPanel) and (N.ScrollWidth > 0) and
    (ScrollMax(N, Axis) > 0);
  if Result then
  begin
    if Axis = NGL_SCROLL_VERTICAL then
      Result := N.W > N.ScrollWidth
    else
      Result := N.H > N.ScrollWidth;
  end;
end;

function NodeClipsChildren(N: TNode): Boolean;
begin
  Result := N.ClipChildren or (N.ScrollVMode = NGL_SCROLL_AUTO) or
    (N.ScrollHMode = NGL_SCROLL_AUTO);
end;

procedure ClampScroll(N: TNode);
var
  mx, my: Integer;
begin
  if (N = nil) or (N.Kind <> nkPanel) then Exit;
  mx := ScrollMax(N, NGL_SCROLL_HORIZONTAL);
  my := ScrollMax(N, NGL_SCROLL_VERTICAL);
  if N.ScrollX < 0 then N.ScrollX := 0;
  if N.ScrollX > mx then N.ScrollX := mx;
  if N.ScrollY < 0 then N.ScrollY := 0;
  if N.ScrollY > my then N.ScrollY := my;
end;

procedure ScrollMark(N: TNode);
begin
  if N <> nil then N.ScrollDirty := True;
end;

function ScrollBarUsable(N: TNode; Axis: Integer): Integer;
begin
  if Axis = NGL_SCROLL_VERTICAL then
  begin
    Result := N.H;
    if ScrollBarVisible(N, NGL_SCROLL_HORIZONTAL) then Dec(Result, N.ScrollWidth);
  end
  else
  begin
    Result := N.W;
    if ScrollBarVisible(N, NGL_SCROLL_VERTICAL) then Dec(Result, N.ScrollWidth);
  end;
  if Result < 0 then Result := 0;
end;

procedure ScrollThumbMetrics(N: TNode; Axis: Integer;
  out ThumbPos, ThumbLen, Travel: Integer);
var
  usable, vp, content, mx, off, cw, ch: Integer;
begin
  ThumbPos := 0; ThumbLen := 0; Travel := 0;
  usable := ScrollBarUsable(N, Axis);
  if usable <= 0 then Exit;
  ScrollContentSize(N, cw, ch);
  if Axis = NGL_SCROLL_VERTICAL then
  begin
    vp := N.H; off := N.ScrollY; mx := ScrollMax(N, NGL_SCROLL_VERTICAL); content := ch;
  end
  else
  begin
    vp := N.W; off := N.ScrollX; mx := ScrollMax(N, NGL_SCROLL_HORIZONTAL); content := cw;
  end;
  if content <= 0 then content := vp;
  ThumbLen := Round(Int64(usable) * vp / content);
  if ThumbLen < 24 then ThumbLen := 24;
  if ThumbLen > usable then ThumbLen := usable;
  Travel := usable - ThumbLen;
  if (mx > 0) and (Travel > 0) then
    ThumbPos := Round(Int64(Travel) * off / mx)
  else
    ThumbPos := 0;
end;

procedure ScrollSet(N: TNode; X, Y: Integer; Notify: Boolean);
var
  mx, my, ox, oy: Integer;
begin
  if (N = nil) or (N.Kind <> nkPanel) then Exit;
  mx := ScrollMax(N, NGL_SCROLL_HORIZONTAL);
  my := ScrollMax(N, NGL_SCROLL_VERTICAL);
  ox := N.ScrollX; oy := N.ScrollY;
  if X < 0 then X := 0;
  if X > mx then X := mx;
  if Y < 0 then Y := 0;
  if Y > my then Y := my;
  N.ScrollX := X; N.ScrollY := Y;
  if Notify and ((X <> ox) or (Y <> oy)) then ScrollMark(N);
end;

procedure FlushScrollEvents;
var
  i: Integer;
  n: TNode;
begin
  for i := 0 to High(Nodes) do
  begin
    n := Nodes[i];
    if (n <> nil) and n.ScrollDirty then
    begin
      n.ScrollDirty := False;
      ClampScroll(n);
      QueueEvent(NGL_EVT_SCROLL, n, n.ScrollX, n.ScrollY, 0, 0,
        ScrollMax(n, NGL_SCROLL_HORIZONTAL), 0, ScrollMax(n, NGL_SCROLL_VERTICAL));
    end;
  end;
end;

function HitScrollRec(N: TNode; PX, PY: Integer; const Clip: TRectI;
  out Axis: Integer): TNode;
var
  i: Integer;
  c: TNode;
  nr, cr, childClip: TRectI;
  lx, ly, tp, tl, trv, BX, BY, BW, BH: Integer;
begin
  Result := nil; Axis := -1;
  if (N = nil) or (not N.Visible) then Exit;
  nr := NodeGlobalRect(N);
  if (N.Kind = nkWindow) then
  begin
    for i := N.Children.Count - 1 downto 0 do
    begin
      c := TNode(N.Children[i]);
      if not c.Visible then Continue;
      Result := HitScrollRec(c, PX, PY, Clip, Axis);
      if Result <> nil then Exit;
    end;
    Exit;
  end;
  if (not PointInRect(nr, PX, PY)) or (not PointInRect(Clip, PX, PY)) then Exit;
  if (N.Kind = nkPanel) and N.Enabled and N.ScrollInteractive then
  begin
    lx := PX - nr.L; ly := PY - nr.T;
    if ScrollBarVisible(N, NGL_SCROLL_VERTICAL) then
    begin
      BX := N.W - N.ScrollWidth; BY := 0; BW := N.ScrollWidth; BH := N.H;
      if (lx >= BX) and (lx < BX + BW) and (ly >= BY) and (ly < BY + BH) then
      begin
        Result := N; Axis := NGL_SCROLL_VERTICAL; Exit;
      end;
    end;
    if ScrollBarVisible(N, NGL_SCROLL_HORIZONTAL) then
    begin
      BX := 0; BY := N.H - N.ScrollWidth; BW := N.W; BH := N.ScrollWidth;
      if (lx >= BX) and (lx < BX + BW) and (ly >= BY) and (ly < BY + BH) then
      begin
        Result := N; Axis := NGL_SCROLL_HORIZONTAL; Exit;
      end;
    end;
  end;
  if N.Children.Count > 0 then
  begin
    if NodeClipsChildren(N) then childClip := RectIntersect(Clip, nr) else childClip := Clip;
    for i := N.Children.Count - 1 downto 0 do
    begin
      c := TNode(N.Children[i]);
      if not c.Visible then Continue;
      Result := HitScrollRec(c, PX, PY, childClip, Axis);
      if Result <> nil then Exit;
    end;
  end;
end;

function HitScrollbar(X, Y: Integer; out Axis: Integer): TNode;
begin
  Result := nil; Axis := -1;
  if WindowNode = nil then Exit;
  Result := HitScrollRec(WindowNode, X, Y,
    RectMake(0, 0, WindowNode.W, WindowNode.H), Axis);
end;

function HitTestRec(N: TNode; PX, PY: Integer; const Clip: TRectI): TNode;
var
  i: Integer;
  c: TNode;
  nr, cr, childClip: TRectI;
begin
  Result := nil;
  if (N = nil) or (not N.Visible) or (not N.Enabled) then
    Exit;
  if N.Kind = nkWindow then
  begin
    nr := RectMake(0, 0, WindowNode.W, WindowNode.H);
    for i := N.Children.Count - 1 downto 0 do
    begin
      c := TNode(N.Children[i]);
      if (not c.Visible) or (not c.Enabled) or (not c.HitTest) then Continue;
      cr := NodeGlobalRect(c);
      if (not PointInRect(cr, PX, PY)) or (not PointInRect(nr, PX, PY)) then Continue;
      Result := HitTestRec(c, PX, PY, nr);
      if Result <> nil then Exit;
    end;
    Exit;
  end;
  if not N.HitTest then Exit;
  nr := NodeGlobalRect(N);
  if (not PointInRect(nr, PX, PY)) or (not PointInRect(Clip, PX, PY)) then Exit;
  if N.Children.Count > 0 then
  begin
    if NodeClipsChildren(N) then childClip := RectIntersect(Clip, nr) else childClip := Clip;
    for i := N.Children.Count - 1 downto 0 do
    begin
      c := TNode(N.Children[i]);
      if (not c.Visible) or (not c.Enabled) or (not c.HitTest) then Continue;
      cr := NodeGlobalRect(c);
      if (not PointInRect(cr, PX, PY)) or (not PointInRect(childClip, PX, PY)) then Continue;
      Result := HitTestRec(c, PX, PY, childClip);
      if Result <> nil then Exit;
    end;
  end;
  Result := N;
end;

function HitTest(X, Y: Integer): TNode;
begin
  if WindowNode = nil then Exit(nil);
  Result := HitTestRec(WindowNode, X, Y, RectMake(0, 0, WindowNode.W, WindowNode.H));
end;

procedure PathTo(N: TNode; out Path: array of TNode; out Count: Integer);
var
  q, tmp: TNode;
  lo, hi: Integer;
begin
  Count := 0;
  q := N;
  while (q <> nil) and (q.Kind <> nkWindow) do
  begin
    if Count <= High(Path) then
    begin
      Path[Count] := q;
      Inc(Count);
    end;
    q := q.Parent;
  end;
  lo := 0; hi := Count - 1;
  while lo < hi do
  begin
    tmp := Path[lo]; Path[lo] := Path[hi]; Path[hi] := tmp;
    Inc(lo); Dec(hi);
  end;
end;

procedure QueueBorder(N: TNode; Entered: Boolean; GX, GY: Integer);
var
  nx, ny: Integer;
begin
  if (N = nil) or (N.Kind = nkWindow) then Exit;
  GlobalTopLeft(N, nx, ny);
  if Entered then
    QueueEvent(NGL_EVT_MOUSE_BORDER, N, GX - nx, GY - ny, 0, 1, 0, 0, 0)
  else
    QueueEvent(NGL_EVT_MOUSE_BORDER, N, GX - nx, GY - ny, 0, 0, 0, 0, 0);
end;

function InPath(const Path: array of TNode; Count: Integer; N: TNode): Boolean;
var
  i: Integer;
begin
  for i := 0 to Count - 1 do
    if Path[i] = N then Exit(True);
  Result := False;
end;

procedure UpdateHover(Target: TNode; GX, GY: Integer);
var
  oldPath, newPath: array[0..15] of TNode;
  oldCount, newCount, i: Integer;
begin
  if Target = HoveredNode then Exit;
  PathTo(HoveredNode, oldPath, oldCount);
  PathTo(Target, newPath, newCount);
  for i := oldCount - 1 downto 0 do
    if not InPath(newPath, newCount, oldPath[i]) then
      QueueBorder(oldPath[i], False, GX, GY);
  for i := 0 to newCount - 1 do
    if not InPath(oldPath, oldCount, newPath[i]) then
      QueueBorder(newPath[i], True, GX, GY);
  HoveredNode := Target;
end;

function Utf8Prev(const S: string; Pos: Integer): Integer;
begin
  Result := Pos;
  if Result <= 0 then Exit;
  Dec(Result);
  while (Result > 0) and ((Ord(S[Result + 1]) and $C0) = $80) do
    Dec(Result);
end;

function Utf8Next(const S: string; Pos: Integer): Integer;
begin
  Result := Pos;
  if Result >= Length(S) then Exit;
  Inc(Result);
  while (Result < Length(S)) and ((Ord(S[Result + 1]) and $C0) = $80) do
    Inc(Result);
end;

function Utf8Count(const S: string): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 1 to Length(S) do
    if (Ord(S[i]) and $C0) <> $80 then Inc(Result);
end;

function MakeBullets(Count: Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Count do
    Result := Result + #$E2#$80#$A2;
end;

procedure EmitChange(E: TNode);
begin
  if E <> nil then
    QueueEvent(NGL_EVT_CHANGE, E, 0, 0, 0, 0, 0, 0, 0, E.Text);
end;

procedure EditInsert(E: TNode; const Ins: string);
var
  room, n: Integer;
  part: string;
begin
  room := 120 - Length(E.Text);
  if room <= 0 then Exit;
  part := Ins;
  if Length(part) > room then
  begin
    n := room;
    while (n > 0) and ((Ord(part[n]) and $C0) = $80) do Dec(n);
    part := Copy(part, 1, n);
  end;
  if part = '' then Exit;
  E.Text := Copy(E.Text, 1, E.Cursor) + part + Copy(E.Text, E.Cursor + 1, MaxInt);
  Inc(E.Cursor, Length(part));
  CaretEpoch := GetTickCount64;
  EmitChange(E);
end;

function WideCharToUtf8(Ch: WideChar): string;
var
  u: Integer;
begin
  u := Ord(Ch);
  if u < $80 then
    Result := Chr(u)
  else if u < $800 then
    Result := Chr($C0 or (u shr 6)) + Chr($80 or (u and $3F))
  else
    Result := Chr($E0 or (u shr 12)) + Chr($80 or ((u shr 6) and $3F)) + Chr($80 or (u and $3F));
end;

procedure HandleEditKey(E: TNode; VK, Shift: Integer);
var
  c, len: Integer;
  changed, handled: Boolean;
begin
  if (E = nil) or (not E.Enabled) then Exit;
  changed := False; handled := True;
  c := E.Cursor; len := Length(E.Text);
  if (Shift and 2) <> 0 then
  begin
    case VK of
      65: begin E.Cursor := len; handled := True; changed := False; end; // Ctrl+A
      8, 67, 86: begin handled := True; end; // Ctrl+C/V not implemented yet
    else
      handled := True;
    end;
    if Changed then EmitChange(E);
    Exit;
  end;
  if (Shift and 4) <> 0 then Exit;
  case VK of
    8: begin // Backspace
      if c > 0 then
      begin
        c := Utf8Prev(E.Text, c);
        E.Text := Copy(E.Text, 1, c) + Copy(E.Text, E.Cursor + 1, MaxInt);
        E.Cursor := c;
        changed := True;
      end;
    end;
    46: begin // Delete
      if c < len then
      begin
        c := Utf8Next(E.Text, c);
        E.Text := Copy(E.Text, 1, E.Cursor) + Copy(E.Text, c + 1, MaxInt);
        changed := True;
      end;
    end;
    37: E.Cursor := Utf8Prev(E.Text, c); // Left
    39: E.Cursor := Utf8Next(E.Text, c); // Right
    36: E.Cursor := 0; // Home
    35: E.Cursor := len; // End
  else
    handled := False;
  end;
  if handled then
  begin
    CaretEpoch := GetTickCount64;
    if changed then EmitChange(E);
  end;
end;

procedure ProcessRawEvents;
var
  raw: TInputEvent;
  gpX, gpY, nx, ny, btn, code: Integer;
  target: TNode;
  saxis, thumbPos, thumbLen, travel, lx, ly, step: Integer;
  same, consumed: Boolean;
  wt, cur: TNode;
begin
  while PollEvent(raw) do
  begin
    case raw.Kind of
      evMouseMove:
        begin
          gpX := raw.X; gpY := raw.Y;
          if ScrollDragNode <> nil then
          begin
            GlobalTopLeft(ScrollDragNode, nx, ny);
            if ScrollDragAxis = NGL_SCROLL_VERTICAL then
            begin
              if ScrollDragLen > 0 then
                ScrollSet(ScrollDragNode, ScrollDragNode.ScrollX,
                  Round(Int64(ClampInt(gpY - ny - ScrollDragGrab, 0, ScrollDragTravel)) *
                    ScrollMax(ScrollDragNode, NGL_SCROLL_VERTICAL) / ScrollDragLen),
                  True);
            end
            else
            begin
              if ScrollDragLen > 0 then
                ScrollSet(ScrollDragNode,
                  Round(Int64(ClampInt(gpX - nx - ScrollDragGrab, 0, ScrollDragTravel)) *
                    ScrollMax(ScrollDragNode, NGL_SCROLL_HORIZONTAL) / ScrollDragLen),
                  ScrollDragNode.ScrollY, True);
            end;
          end
          else if PressedNode <> nil then
          begin
            if Abs(gpX - PressX) + Abs(gpY - PressY) > 4 then Moved := True;
            GlobalTopLeft(PressedNode, nx, ny);
            QueueEvent(NGL_EVT_MOUSE_MOVE, PressedNode, gpX - nx, gpY - ny, 0, 0, 0, raw.Shift, 0);
          end
          else
          begin
            target := HitScrollbar(gpX, gpY, saxis);
            if target <> nil then
            begin
              ScrollHoverNode := target; ScrollHoverAxis := saxis;
            end
            else begin ScrollHoverNode := nil; ScrollHoverAxis := -1; end;
            target := HitTest(gpX, gpY);
            UpdateHover(target, gpX, gpY);
            if target <> nil then
            begin
              GlobalTopLeft(target, nx, ny);
              QueueEvent(NGL_EVT_MOUSE_MOVE, target, gpX - nx, gpY - ny, 0, 0, 0, raw.Shift, 0);
            end;
          end;
        end;
      evMouseDown:
        begin
          gpX := raw.X; gpY := raw.Y;
          target := HitScrollbar(gpX, gpY, saxis);
          if target <> nil then
          begin
            GlobalTopLeft(target, nx, ny);
            lx := gpX - nx; ly := gpY - ny;
            if saxis = NGL_SCROLL_VERTICAL then btn := ly else btn := lx;
            ScrollThumbMetrics(target, saxis, thumbPos, thumbLen, travel);
            if (btn >= thumbPos) and (btn < thumbPos + thumbLen) then
            begin
              ScrollDragNode := target;
              ScrollDragAxis := saxis;
              ScrollDragGrab := btn - thumbPos;
              ScrollDragLen := travel;
              ScrollDragTravel := travel;
            end
            else if saxis = NGL_SCROLL_VERTICAL then
            begin
              if btn < thumbPos then
                ScrollSet(target, target.ScrollX,
                  target.ScrollY - Max(1, target.H - target.ScrollWidth), True)
              else
                ScrollSet(target, target.ScrollX,
                  target.ScrollY + Max(1, target.H - target.ScrollWidth), True);
            end
            else
            begin
              if btn < thumbPos then
                ScrollSet(target,
                  target.ScrollX - Max(1, target.W - target.ScrollWidth),
                  target.ScrollY, True)
              else
                ScrollSet(target,
                  target.ScrollX + Max(1, target.W - target.ScrollWidth),
                  target.ScrollY, True);
            end;
            target := nil;
          end
          else
          begin
            target := HitTest(gpX, gpY);
            PressedNode := target;
            PressX := gpX; PressY := gpY; PressButton := raw.ButtonState; Moved := False;
            if target <> nil then
            begin
              GlobalTopLeft(target, nx, ny);
              QueueEvent(NGL_EVT_MOUSE_BUTTON, target, gpX - nx, gpY - ny, PressButton, 1, 0, raw.Shift, 0);
            end;
            if (target <> nil) and (target.Kind = nkEdit) then
            begin
              SetFocusNode(target);
              target.Cursor := Length(target.Text);
              CaretEpoch := GetTickCount64;
            end
            else
              SetFocusNode(nil);
          end;
        end;
      evMouseUp:
        begin
          gpX := raw.X; gpY := raw.Y;
          if ScrollDragNode <> nil then
          begin
            ScrollDragNode := nil;
            target := HitScrollbar(gpX, gpY, saxis);
            ScrollHoverNode := target;
            if target <> nil then ScrollHoverAxis := saxis else ScrollHoverAxis := -1;
            UpdateHover(HitTest(gpX, gpY), gpX, gpY);
          end
          else
          begin
            target := PressedNode;
            btn := raw.ButtonState;
            if target <> nil then
            begin
              GlobalTopLeft(target, nx, ny);
              QueueEvent(NGL_EVT_MOUSE_BUTTON, target, gpX - nx, gpY - ny, btn, 0, 0, raw.Shift, 0);
              same := (btn = PressButton) and (not Moved) and
                      (Abs(gpX - PressX) + Abs(gpY - PressY) <= 4) and
                      PointInRect(NodeGlobalRect(target), gpX, gpY);
              if same then
                QueueEvent(NGL_EVT_CLICK, target, gpX - nx, gpY - ny, btn, 0, 0, raw.Shift, 0);
            end;
            PressedNode := nil;
            Moved := False;
            UpdateHover(HitTest(gpX, gpY), gpX, gpY);
          end;
        end;
      evWheel:
        begin
          gpX := raw.X; gpY := raw.Y;
          wt := HitTest(gpX, gpY);
          consumed := False;
          if raw.Wheel <> 0 then
          begin
            step := -Round(raw.Wheel * 60 / 120);
            cur := HitScrollbar(gpX, gpY, saxis);
            if cur = nil then cur := wt;
            while (cur <> nil) and (cur.Kind <> nkWindow) and (not consumed) do
            begin
              if cur.Kind = nkPanel then
              begin
                if (raw.Shift and 1) <> 0 then
                begin
                  if (ScrollMax(cur, NGL_SCROLL_HORIZONTAL) > 0) and
                     (ScrollBarVisible(cur, NGL_SCROLL_HORIZONTAL)) then
                  begin
                    lx := cur.ScrollX;
                    ScrollSet(cur, cur.ScrollX + step, cur.ScrollY, True);
                    consumed := cur.ScrollX <> lx;
                  end;
                end
                else
                begin
                  if (ScrollMax(cur, NGL_SCROLL_VERTICAL) > 0) and
                     (ScrollBarVisible(cur, NGL_SCROLL_VERTICAL)) then
                  begin
                    ly := cur.ScrollY;
                    ScrollSet(cur, cur.ScrollX, cur.ScrollY + step, True);
                    consumed := cur.ScrollY <> ly;
                  end;
                end;
              end;
              cur := cur.Parent;
            end;
          end;
          if (not consumed) and (wt <> nil) and (raw.Wheel <> 0) then
          begin
            GlobalTopLeft(wt, nx, ny);
            QueueEvent(NGL_EVT_WHEEL, wt, gpX - nx, gpY - ny, 0, 0, raw.Wheel, raw.Shift, 0);
          end;
        end;
      evMouseLeave:
        UpdateHover(nil, -1, -1);
      evKeyDown:
        begin
          QueueEvent(NGL_EVT_KEYBOARD, RootNode, 0, 0, 0, 1, 0, raw.Shift, raw.Key);
          HandleEditKey(FocusEdit, raw.Key, raw.Shift);
        end;
      evChar:
        begin
          if (FocusEdit <> nil) and FocusEdit.Enabled then
          begin
            code := Ord(raw.Ch);
            if (code >= 32) and (code <> 127) then
              EditInsert(FocusEdit, WideCharToUtf8(raw.Ch));
          end;
        end;
      evFocusLost:
        begin
          PressedNode := nil;
          ScrollDragNode := nil;
          Moved := False;
        end;
      evResize:
        begin
          if (WindowNode <> nil) and (WindowNode.Visible) then
          begin
            if (raw.X > 0) and (raw.Y > 0) and
               ((WindowNode.W <> raw.X) or (WindowNode.H <> raw.Y)) then
            begin
              WindowNode.W := raw.X;
              WindowNode.H := raw.Y;
              R_Resize(raw.X, raw.Y);
              QueueEvent(NGL_EVT_RESIZE, WindowNode, raw.X, raw.Y, 0, 0, 0, 0, 0);
            end;
          end;
        end;
      evCloseRequest:
        begin
          QueueEvent(NGL_EVT_CLOSE_REQUEST, WindowNode, 0, 0, 0, 0, 0, 0, 0);
        end;
    end;
  end;
  FlushScrollEvents;
end;

{ ---------- отрисовка ---------- }

procedure DrawLabel(N: TNode; AX, AY: Integer);
var
  idx, tw, tx, by: Integer;
begin
  if N.Text = '' then Exit;
  idx := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
  tw := Round(TextWidth(idx, N.Text));
  case N.Align of
    1: tx := AX + (N.W - tw) div 2;
    2: tx := AX + N.W - tw;
  else
    tx := AX;
  end;
  case N.Valign of
    1: by := AY + (N.H - FontHeight(idx)) div 2 + FontAscent(idx);
    2: by := AY + N.H - FontHeight(idx) + FontAscent(idx);
  else
    by := AY + FontAscent(idx);
  end;
  TextOutAt(idx, tx, by, N.Text, N.FontColor);
end;

procedure DrawEdit(N: TNode; AX, AY: Integer; const Clip: TRectI);
var
  idx, tw, startX, baseline, pw: Integer;
  display, prefix: string;
  r: TRectI;
  caretOn: Boolean;
  cx: Integer;
begin
  if not N.Transparent then
    R_Quad(AX, AY, N.W, N.H, N.Color);
  if N.EditBorder then
    R_Frame(AX, AY, N.W, N.H, 1, C(128, 128, 128, 255));
  idx := FontGet('Segoe UI', Max(1, N.FontHeight), WeightOf(N));
  if N.PasswordChar <> 0 then
    display := MakeBullets(Utf8Count(N.Text))
  else
    display := N.Text;
  tw := Round(TextWidth(idx, display));
  case N.Align of
    1: startX := AX + (N.W - tw) div 2;
    2: startX := AX + N.W - 4 - tw;
  else
    startX := AX + 4;
  end;
  baseline := AY + (N.H - FontHeight(idx)) div 2 + FontAscent(idx);
  r := Clip;
  if (r.R > r.L) and (r.B > r.T) then
  begin
    R_SetClip(r.L, r.T, r.R - r.L, r.B - r.T);
    TextOutAt(idx, startX, baseline, display, N.FontColor);
    if N.Focused and CaretEnabled then
    begin
      caretOn := ((GetTickCount64 - CaretEpoch) mod 1000) < 600;
      if caretOn then
      begin
        if N.PasswordChar <> 0 then
          pw := Round(TextWidth(idx, MakeBullets(Utf8Count(Copy(N.Text, 1, N.Cursor)))))
        else
          pw := Round(TextWidth(idx, Copy(N.Text, 1, N.Cursor)));
        cx := startX + pw;
        R_Quad(cx, AY + 9, 1, N.H - 18, C(255, 255, 255, 255));
      end;
    end;
    R_SetClip(Clip.L, Clip.T, Clip.R - Clip.L, Clip.B - Clip.T);
  end;
end;

procedure DrawShape(N: TNode; AX, AY: Integer);
var
  w, h, pw: Single;
  br, pe: TColor32;
  x1, y1, x2, y2, x3, y3, x4, y4: Single;
  doFill, doStroke: Boolean;
begin
  w := N.W; h := N.H;
  br := N.Brush; pe := N.Pen;
  doFill := (not N.BrushNone) and (AlphaOf(br) > 0);
  doStroke := (not N.PenNone) and (N.PenWidth > 0) and (AlphaOf(pe) > 0);
  pw := N.PenWidth;
  case N.Shape of
    NGL_SHAPE_RECT:
      begin
        if doFill then R_Quad(AX, AY, w, h, br);
        if doStroke then R_Frame(AX, AY, w, h, pw, pe);
      end;
    NGL_SHAPE_ELLIPSE:
      begin
        if doFill then R_Ellipse(AX + w / 2, AY + h / 2, w / 2, h / 2, br, 48);
        if doStroke then R_EllipseRing(AX + w / 2, AY + h / 2, w / 2, h / 2, pw, pe, 48);
      end;
    NGL_SHAPE_ROUND_RECT:
      begin
        if doFill then R_RoundRectFill(AX, AY, w, h, br);
      end;
    NGL_SHAPE_TRIA_UP, NGL_SHAPE_TRIA_DOWN, NGL_SHAPE_TRIA_LEFT,
    NGL_SHAPE_TRIA_RIGHT, NGL_SHAPE_DIAMOND:
      begin
        x1 := AX; y1 := AY; x4 := AX + w; y4 := AY + h;
        if N.Shape = NGL_SHAPE_TRIA_UP then
        begin
          x2 := AX + w / 2; y2 := AY;
          x3 := AX + w; y3 := AY + h;
          if doFill then R_Triangle(x2, y2, x3, y3, x1, y4, br);
          if doStroke then
          begin
            R_Line(x2, y2, x3, y3, pw, pe);
            R_Line(x3, y3, x1, y4, pw, pe);
            R_Line(x1, y4, x2, y2, pw, pe);
          end;
        end
        else if N.Shape = NGL_SHAPE_TRIA_DOWN then
        begin
          x2 := AX + w / 2; y2 := AY + h;
          if doFill then R_Triangle(AX, AY, AX + w, AY, x2, y2, br);
          if doStroke then
          begin
            R_Line(AX, AY, AX + w, AY, pw, pe);
            R_Line(AX + w, AY, x2, y2, pw, pe);
            R_Line(x2, y2, AX, AY, pw, pe);
          end;
        end
        else if N.Shape = NGL_SHAPE_TRIA_LEFT then
        begin
          x2 := AX; y2 := AY + h / 2;
          if doFill then R_Triangle(x2, y2, AX + w, AY, AX + w, AY + h, br);
          if doStroke then
          begin
            R_Line(x2, y2, AX + w, AY, pw, pe);
            R_Line(AX + w, AY, AX + w, AY + h, pw, pe);
            R_Line(AX + w, AY + h, x2, y2, pw, pe);
          end;
        end
        else if N.Shape = NGL_SHAPE_TRIA_RIGHT then
        begin
          x2 := AX + w; y2 := AY + h / 2;
          if doFill then R_Triangle(x2, y2, AX, AY, AX, AY + h, br);
          if doStroke then
          begin
            R_Line(x2, y2, AX, AY, pw, pe);
            R_Line(AX, AY, AX, AY + h, pw, pe);
            R_Line(AX, AY + h, x2, y2, pw, pe);
          end;
        end
        else // diamond
        begin
          x2 := AX + w / 2; y2 := AY;
          x3 := AX + w; y3 := AY + h / 2;
          x4 := AX + w / 2; y4 := AY + h;
          if doFill then
          begin
            R_Triangle(AX + w / 2, AY, x3, AY + h / 2, AX + w / 2, AY + h, br);
            R_Triangle(AX + w / 2, AY, AX + w / 2, AY + h, AX, AY + h / 2, br);
          end;
          if doStroke then
          begin
            R_Line(x2, y2, x3, y3, pw, pe);
            R_Line(x3, y3, AX + w / 2, AY + h, pw, pe);
            R_Line(AX + w / 2, AY + h, AX, AY + h / 2, pw, pe);
            R_Line(AX, AY + h / 2, x2, y2, pw, pe);
          end;
        end;
      end;
  end;
end;

procedure DrawPicture(N: TNode; AX, AY: Integer);
var
  img: TImageRec;
  sl, st, sr, sb, cwL, cwT, cwR, cwB: Single;
  xs, us: array[0..3] of Single;
  ys, vs: array[0..3] of Single;
  i, j: Integer;
  white: TColor32;
begin
  if (N.ImageId < 0) or (N.ImageId >= Length(Images)) then Exit;
  img := Images[N.ImageId];
  if img.Tex = 0 then Exit;
  white := C(255, 255, 255, 255);
  if not N.Stretch then
  begin
    R_ImageRect(img.Tex, AX, AY, img.W, img.H, 0, 0, 1, 1, white);
    Exit;
  end;
  if (not N.NineOn) or (N.NineL + N.NineR <= 0) or (N.NineT + N.NineB <= 0) or
     (img.W <= 0) or (img.H <= 0) then
  begin
    R_ImageRect(img.Tex, AX, AY, N.W, N.H, 0, 0, 1, 1, white);
    Exit;
  end;
  sl := Max(0, Min(N.NineL, img.W));
  sr := Max(0, Min(N.NineR, img.W - sl));
  st := Max(0, Min(N.NineT, img.H));
  sb := Max(0, Min(N.NineB, img.H - st));
  cwL := Min(N.W, sl * N.NineScale);
  cwR := Min(N.W - cwL, sr * N.NineScale);
  cwT := Min(N.H, st * N.NineScale);
  cwB := Min(N.H - cwT, sb * N.NineScale);
  xs[0] := AX; xs[1] := AX + cwL; xs[2] := AX + N.W - cwR; xs[3] := AX + N.W;
  ys[0] := AY; ys[1] := AY + cwT; ys[2] := AY + N.H - cwB; ys[3] := AY + N.H;
  us[0] := 0; us[1] := sl / img.W; us[2] := 1 - sr / img.W; us[3] := 1;
  vs[0] := 0; vs[1] := st / img.H; vs[2] := 1 - sb / img.H; vs[3] := 1;
  for j := 0 to 2 do
    for i := 0 to 2 do
      R_ImageRect(img.Tex, xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j],
        us[i], vs[j], us[i + 1], vs[j + 1], white);
end;

function MapScreenRect(AX, AY, AW, AH: Integer): TRectI;
var
  sc, tx, ty: Single;
begin
  sc := R_ViewScale; tx := R_ViewTX; ty := R_ViewTY;
  Result.L := Floor(AX * sc + tx);
  Result.T := Floor(AY * sc + ty);
  Result.R := Ceil((AX + AW) * sc + tx);
  Result.B := Ceil((AY + AH) * sc + ty);
end;

function DrawScrollPartAsset(const Part: TScrollPart; AX, AY, W, H: Integer): Boolean;
var
  img: TImageRec;
  sl, st, sr, sb, cwL, cwT, cwR, cwB: Single;
  xs, us: array[0..3] of Single;
  ys, vs: array[0..3] of Single;
  i, j: Integer;
  white: TColor32;
begin
  Result := False;
  if (Part.ImageId < 0) or (Part.ImageId >= Length(Images)) then Exit;
  img := Images[Part.ImageId];
  if (img.Tex = 0) or (img.W <= 0) or (img.H <= 0) then Exit;
  white := C(255, 255, 255, 255);
  if (Part.L + Part.R <= 0) or (Part.T + Part.B <= 0) then
  begin
    R_ImageRect(img.Tex, AX, AY, W, H, 0, 0, 1, 1, white);
    Exit(True);
  end;
  sl := Max(0, Min(Part.L, img.W));
  sr := Max(0, Min(Part.R, img.W - sl));
  st := Max(0, Min(Part.T, img.H));
  sb := Max(0, Min(Part.B, img.H - st));
  cwL := Min(W, sl * Part.Scale);
  cwR := Min(W - cwL, sr * Part.Scale);
  cwT := Min(H, st * Part.Scale);
  cwB := Min(H - cwT, sb * Part.Scale);
  xs[0] := AX; xs[1] := AX + cwL; xs[2] := AX + W - cwR; xs[3] := AX + W;
  ys[0] := AY; ys[1] := AY + cwT; ys[2] := AY + H - cwB; ys[3] := AY + H;
  us[0] := 0; us[1] := sl / img.W; us[2] := 1 - sr / img.W; us[3] := 1;
  vs[0] := 0; vs[1] := st / img.H; vs[2] := 1 - sb / img.H; vs[3] := 1;
  for j := 0 to 2 do
    for i := 0 to 2 do
      R_ImageRect(img.Tex, xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j],
        us[i], vs[j], us[i + 1], vs[j + 1], white);
  Result := True;
end;

procedure DrawScrollBars(N: TNode; AX, AY: Integer);
var
  vvis, hvis, tp, tl, tr, i: Integer;
  BX, BY, BW, BH, PX, PY, PW, PH: Integer;
  part: TScrollPart;
  active: Boolean;
begin
  vvis := Ord(ScrollBarVisible(N, NGL_SCROLL_VERTICAL));
  hvis := Ord(ScrollBarVisible(N, NGL_SCROLL_HORIZONTAL));
  if (vvis = 0) and (hvis = 0) then Exit;
  if vvis <> 0 then
  begin
    BX := AX + N.W - N.ScrollWidth; BY := AY;
    BW := N.ScrollWidth; BH := N.H;
    part := N.ScrollStyleV[0];
    if not DrawScrollPartAsset(part, BX, BY, BW, BH) then
      R_Quad(BX, BY, BW, BH, C(16, 18, 22, 140));
    ScrollThumbMetrics(N, NGL_SCROLL_VERTICAL, tp, tl, tr);
    active := (ScrollDragNode = N) and (ScrollDragAxis = NGL_SCROLL_VERTICAL);
    i := 1;
    if (ScrollHoverNode = N) and (ScrollHoverAxis = NGL_SCROLL_VERTICAL) then i := 2;
    if active then i := 3;
    part := N.ScrollStyleV[i];
    if part.ImageId < 0 then part := N.ScrollStyleV[1];
    PX := BX; PY := BY + tp; PW := BW; PH := tl;
    if not DrawScrollPartAsset(part, PX, PY, PW, PH) then
    begin
      if PW > 6 then begin Inc(PX, 3); Dec(PW, 6); end;
      if PH > 4 then begin Inc(PY, 2); Dec(PH, 4); end;
      if active then
        R_RoundRectFill(PX, PY, PW, PH, C(210, 216, 225, 255))
      else if i = 2 then
        R_RoundRectFill(PX, PY, PW, PH, C(180, 188, 200, 250))
      else
        R_RoundRectFill(PX, PY, PW, PH, C(150, 158, 170, 230));
    end;
  end;
  if hvis <> 0 then
  begin
    BX := AX; BY := AY + N.H - N.ScrollWidth;
    BW := N.W; BH := N.ScrollWidth;
    part := N.ScrollStyleH[0];
    if not DrawScrollPartAsset(part, BX, BY, BW, BH) then
      R_Quad(BX, BY, BW, BH, C(16, 18, 22, 140));
    ScrollThumbMetrics(N, NGL_SCROLL_HORIZONTAL, tp, tl, tr);
    active := (ScrollDragNode = N) and (ScrollDragAxis = NGL_SCROLL_HORIZONTAL);
    i := 1;
    if (ScrollHoverNode = N) and (ScrollHoverAxis = NGL_SCROLL_HORIZONTAL) then i := 2;
    if active then i := 3;
    part := N.ScrollStyleH[i];
    if part.ImageId < 0 then part := N.ScrollStyleH[1];
    PX := BX + tp; PY := BY; PW := tl; PH := BH;
    if not DrawScrollPartAsset(part, PX, PY, PW, PH) then
    begin
      if PH > 6 then begin Inc(PY, 3); Dec(PH, 6); end;
      if PW > 4 then begin Inc(PX, 2); Dec(PW, 4); end;
      if active then
        R_RoundRectFill(PX, PY, PW, PH, C(210, 216, 225, 255))
      else if i = 2 then
        R_RoundRectFill(PX, PY, PW, PH, C(180, 188, 200, 250))
      else
        R_RoundRectFill(PX, PY, PW, PH, C(150, 158, 170, 230));
    end;
  end;
  if (vvis <> 0) and (hvis <> 0) then
  begin
    if N.ScrollCorner.ImageId >= 0 then
      DrawScrollPartAsset(N.ScrollCorner, AX + N.W - N.ScrollWidth,
        AY + N.H - N.ScrollWidth, N.ScrollWidth, N.ScrollWidth);
  end;
end;

procedure RenderNode(N: TNode; OX, OY: Integer; const ClipScr: TRectI);
var
  ax, ay, i: Integer;
  sr, drawClip, childClip: TRectI;
  child: TNode;
  oldScale, oldTX, oldTY, newScale, baseSX, baseSY: Single;
begin
  if (N = nil) or (not N.Visible) then Exit;
  if N.Kind = nkWindow then
  begin
    for i := 0 to N.Children.Count - 1 do
      RenderNode(TNode(N.Children[i]), 0, 0, ClipScr);
    Exit;
  end;
  ax := OX + N.X;
  ay := OY + N.Y;
  if (N.W <= 0) or (N.H <= 0) then Exit;
  sr := MapScreenRect(ax, ay, N.W, N.H);
  if not RectsIntersect(sr, ClipScr) then Exit;
  drawClip := RectIntersect(sr, ClipScr);
  if RectEmpty(drawClip) then Exit;
  R_SetClip(drawClip.L, drawClip.T, drawClip.R - drawClip.L, drawClip.B - drawClip.T);
  case N.Kind of
    nkPanel:
      begin
        if (not N.Transparent) and (AlphaOf(N.Color) > 0) then
          R_Quad(ax, ay, N.W, N.H, N.Color);
        if N.Border then
          R_Frame(ax, ay, N.W, N.H, 1, C(78, 83, 76, 255));
      end;
    nkLabel:
      DrawLabel(N, ax, ay);
    nkEdit:
      DrawEdit(N, ax, ay, drawClip);
    nkPicture:
      DrawPicture(N, ax, ay);
    nkShape:
      DrawShape(N, ax, ay);
  end;
  if N.Children.Count > 0 then
  begin
    if N.IsViewport then
    begin
      childClip := RectIntersect(sr, ClipScr);
      if not RectEmpty(childClip) then
      begin
        oldScale := R_ViewScale; oldTX := R_ViewTX; oldTY := R_ViewTY;
        newScale := oldScale * N.ViewScale;
        baseSX := ax * oldScale + oldTX + N.ViewOffX * newScale;
        baseSY := ay * oldScale + oldTY + N.ViewOffY * newScale;
        R_SetView(newScale, baseSX, baseSY);
        for i := 0 to N.Children.Count - 1 do
          RenderNode(TNode(N.Children[i]), 0, 0, childClip);
        R_SetView(oldScale, oldTX, oldTY);
      end;
    end
    else
    begin
      if NodeClipsChildren(N) then childClip := RectIntersect(sr, ClipScr) else childClip := ClipScr;
      if not RectEmpty(childClip) then
      begin
        for i := 0 to N.Children.Count - 1 do
        begin
          child := TNode(N.Children[i]);
          if N.Kind = nkPanel then
            RenderNode(child, ax - N.ScrollX, ay - N.ScrollY, childClip)
          else
            RenderNode(child, ax, ay, childClip);
        end;
      end;
    end;
  end;
  if N.Kind = nkPanel then
  begin
    ClampScroll(N);
    R_SetClip(drawClip.L, drawClip.T, drawClip.R - drawClip.L, drawClip.B - drawClip.T);
    DrawScrollBars(N, ax, ay);
  end;
end;

procedure RenderFrame;
begin
  if WindowNode = nil then Exit;
  R_Begin;
  R_ResetView;
  if RootNode <> nil then
    RenderNode(RootNode, 0, 0, RectMake(0, 0, WindowNode.W, WindowNode.H));
  R_EndFrame;
  Inc(PaintCount);
end;

{ ---------- изображения ---------- }

procedure FreeImages;
var
  i: Integer;
  tex: GLuint;
begin
  for i := 0 to High(Images) do
  begin
    tex := Images[i].Tex;
    if tex <> 0 then
      glDeleteTextures(1, @tex);
  end;
  SetLength(Images, 0);
end;

function LoadImageList(const Dir: string): TStringList;
var
  sr: TSearchRec;
  name, ext: string;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  Result.CaseSensitive := True;
  if FindFirst(IncludeTrailingPathDelimiter(Dir) + '*.*', faAnyFile, sr) = 0 then
  begin
    repeat
      if (sr.Attr and faDirectory) <> 0 then Continue;
      name := sr.Name;
      ext := LowerCase(ExtractFileExt(name));
      if ext = '.png' then
        Result.Add(name);
    until FindNext(sr) <> 0;
    FindClose(sr);
  end;
end;

function ngl_load_images(directory: PAnsiChar; checksum_ignored: PAnsiChar): Int32; cdecl;
var
  dir, full: string;
  list: TStringList;
  i: Integer;
  tex: GLuint;
  w, h: Integer;
begin
  if checksum_ignored = nil then ;
  FreeImages;
  if HeadlessMode or (not ContextReady) then Exit(0);
  if directory = nil then Exit(0);
  dir := string(AnsiString(directory));
  if not DirectoryExists(dir) then
  begin
    full := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + dir;
    if DirectoryExists(full) then dir := full
    else
    begin
      full := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'resources';
      if DirectoryExists(full) then dir := full;
    end;
  end;
  if not DirectoryExists(dir) then Exit(0);
  list := LoadImageList(dir);
  try
    SetLength(Images, list.Count);
    for i := 0 to list.Count - 1 do
    begin
      tex := TexLoadEx(IncludeTrailingPathDelimiter(dir) + list[i], w, h);
      Images[i].Tex := tex;
      Images[i].W := w;
      Images[i].H := h;
    end;
    Result := list.Count;
  finally
    list.Free;
  end;
end;

{ ---------- C ABI: жизненный цикл ---------- }

function ngl_version: PAnsiChar; cdecl;
begin
  Result := PAnsiChar(VersionStr);
end;

function ngl_last_error: PAnsiChar; cdecl;
begin
  Result := PAnsiChar(LastError);
end;

function ngl_app_init: Int32; cdecl;
var
  err: string;
begin
  if ContextReady then Exit(0);
  StartW := SCREEN_W;
  StartH := SCREEN_H;
  StartWindowed := False;
  if not PlatformInit(SCREEN_W, SCREEN_H, 'Пульт', err) then
  begin
    LastError := err;
    Exit(1);
  end;
  if not GLLoad then
  begin
    LastError := 'OpenGL 3.3 functions not available';
    Exit(2);
  end;
  try
    R_Init(SCREEN_W, SCREEN_H);
    FontInit;
  except
    on E: Exception do
    begin
      LastError := E.Message;
      Exit(3);
    end;
  end;
  ContextReady := True;
  Result := 0;
end;

function ngl_app_init_windowed(title: PAnsiChar; w, h, minw, minh: Int32): Int32; cdecl;
var
  err, t: string;
begin
  if ContextReady then Exit(0);
  if w < 320 then w := 320;
  if h < 240 then h := 240;
  if (minw > w) then minw := w;
  if (minh > h) then minh := h;
  if title <> nil then t := string(AnsiString(title)) else t := 'nonogl';
  StartW := w;
  StartH := h;
  StartWindowed := True;
  if not PlatformInitWindowed(w, h, minw, minh, t, err) then
  begin
    LastError := err;
    Exit(1);
  end;
  if not GLLoad then
  begin
    LastError := 'OpenGL 3.3 functions not available';
    Exit(2);
  end;
  try
    R_Init(w, h);
    FontInit;
  except
    on E: Exception do
    begin
      LastError := E.Message;
      Exit(3);
    end;
  end;
  ContextReady := True;
  Result := 0;
end;

function HeadlessRequested: Boolean;
var
  v: string;
begin
  v := GetEnvironmentVariable('NONOGL_HEADLESS');
  Result := (v <> '') and (v <> '0');
end;

function ngl_create_window: TNodeHandle; cdecl;
var
  initErr: string;
begin
  if WindowNode <> nil then Exit(WindowNode.Id);
  if not ContextReady and not HeadlessMode then
  begin
    if HeadlessRequested then
      HeadlessMode := True
    else if ngl_app_init <> 0 then
    begin
      initErr := string(LastError);
      PlatformShutdown;
      HeadlessMode := True;
      LastError := initErr;
    end;
  end;
  if StartW <= 0 then StartW := SCREEN_W;
  if StartH <= 0 then StartH := SCREEN_H;
  WindowNode := NewNode(nil, nkWindow);
  if StartW > 0 then WindowNode.W := StartW else WindowNode.W := SCREEN_W;
  if StartH > 0 then WindowNode.H := StartH else WindowNode.H := SCREEN_H;
  WindowNode.Visible := False;
  WindowNode.Fullscreen := not StartWindowed;
  RootNode := WindowNode;
  Result := WindowNode.Id;
end;

procedure ngl_destroy(node: TNodeHandle); cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n = RootNode) then Exit;
  RemoveNode(n);
end;

procedure ngl_set_fullscreen(window: TNodeHandle; value: Boolean); cdecl;
var
  n: TNode;
begin
  n := FindNode(window);
  if (n <> nil) and (n.Kind = nkWindow) then n.Fullscreen := value;
end;

procedure ngl_show_window(window: TNodeHandle); cdecl;
var
  n: TNode;
begin
  n := FindNode(window);
  if (n = nil) or (n.Kind <> nkWindow) then Exit;
  n.Visible := True;
  PlatformShow(n.Fullscreen, n.W, n.H);
end;

procedure ngl_quit; cdecl;
begin
  PlatformRequestQuit;
end;

function ngl_quitting: Int32; cdecl;
begin
  if AppQuit then Result := 1 else Result := 0;
end;

procedure ngl_process; cdecl;
begin
  if WindowNode = nil then Exit;
  if HeadlessMode or (not ContextReady) then Exit;
  PlatformPump;
  ProcessRawEvents;
  RenderFrame;
  PlatformSwap;
end;

{ ---------- C ABI: узлы и свойства ---------- }

function NewChild(parent: TNodeHandle; kind: TNodeKind): TNodeHandle; cdecl;
var
  p, n: TNode;
begin
  p := FindNode(parent);
  if p = nil then p := RootNode;
  if p = nil then Exit(0);
  n := NewNode(p, kind);
  if kind = nkLabel then
  begin
    n.W := 0; n.H := 0;
  end;
  Result := n.Id;
end;

function ngl_create_panel(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkPanel); end;

function ngl_create_label(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkLabel); end;

function ngl_create_picture(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkPicture); end;

function ngl_create_shape(parent: TNodeHandle; shape: Int32): TNodeHandle; cdecl;
var
  n: TNode;
begin
  Result := NewChild(parent, nkShape);
  n := FindNode(Result);
  if n <> nil then n.Shape := shape;
end;

function ngl_create_edit(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkEdit); end;

procedure ngl_set_x(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.X := value; end;

procedure ngl_set_y(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Y := value; end;

procedure ngl_set_w(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then begin if n.Kind = nkWindow then n.W := Max(1, value) else n.W := Max(0, value); end; end;

procedure ngl_set_h(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then begin if n.Kind = nkWindow then n.H := Max(1, value) else n.H := Max(0, value); end; end;

function ngl_get_x(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then Result := n.X else Result := 0; end;

function ngl_get_y(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then Result := n.Y else Result := 0; end;

function ngl_get_w(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then Result := n.W else Result := 0; end;

function ngl_get_h(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then Result := n.H else Result := 0; end;

procedure ngl_set_visible(node: TNodeHandle; value: Boolean); cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind = nkWindow) then Exit;
  n.Visible := value;
  if not value then
  begin
    if (FocusEdit <> nil) and IsInside(FocusEdit, n) then SetFocusNode(nil);
    if (PressedNode <> nil) and IsInside(PressedNode, n) then PressedNode := nil;
    if (HoveredNode <> nil) and IsInside(HoveredNode, n) then HoveredNode := nil;
  end;
end;

function ngl_get_visible(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin n := FindNode(node); if (n <> nil) and n.Visible then Result := 1 else Result := 0; end;

procedure ngl_set_enabled(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Enabled := value; end;

procedure ngl_set_parent(node: TNodeHandle; parent: TNodeHandle); cdecl;
var
  n, p, q: TNode;
  cycle: Boolean;
begin
  n := FindNode(node);
  p := FindNode(parent);
  if (n = nil) or (p = nil) or (n = p) or (n = RootNode) then Exit;
  cycle := False;
  q := p;
  while q <> nil do
  begin
    if q = n then begin cycle := True; Break; end;
    q := q.Parent;
  end;
  if cycle then Exit;
  if n.Parent <> nil then n.Parent.Children.Remove(n);
  n.Parent := p;
  p.Children.Add(n);
end;

procedure ngl_move_node(node: TNodeHandle; parent: TNodeHandle; index: Int32); cdecl;
var
  n, p, q: TNode;
  idx: Integer;
begin
  n := FindNode(node);
  p := FindNode(parent);
  if (n = nil) or (p = nil) or (n = p) or (n = RootNode) then Exit;
  q := p;
  while q <> nil do
  begin
    if q = n then Exit;
    q := q.Parent;
  end;
  if n.Parent <> nil then n.Parent.Children.Remove(n);
  n.Parent := p;
  idx := index;
  if idx < 0 then idx := 0;
  if idx > p.Children.Count then idx := p.Children.Count;
  p.Children.Insert(idx, n);
end;

procedure ngl_raise(node: TNodeHandle); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Parent = nil) then Exit;
  n.Parent.Children.Remove(n);
  n.Parent.Children.Add(n);
end;

procedure ngl_set_text(node: TNodeHandle; value: PAnsiChar); cdecl;
var
  n: TNode;
  s: string;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if value = nil then s := '' else s := string(AnsiString(value));
  n.Text := s;
  if n.Kind = nkEdit then
  begin
    if n.Cursor > Length(n.Text) then n.Cursor := Length(n.Text);
    CaretEpoch := GetTickCount64;
  end;
end;

function ngl_get_text(node: TNodeHandle): PAnsiChar; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit(PAnsiChar(''));
  n.TextCache := n.Text;
  if n.TextCache = '' then Result := PAnsiChar('') else Result := PAnsiChar(n.TextCache);
end;

procedure ngl_set_align(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Align := value; end;

procedure ngl_set_color(node: TNodeHandle; rgba: LongWord); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Color := CR(rgba); end;

procedure ngl_set_transparent(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Transparent := value; end;

procedure ngl_set_border(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if n.Kind = nkEdit then n.EditBorder := value else n.Border := value;
end;

procedure ngl_set_font_name(node: TNodeHandle; name: PAnsiChar); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (name = nil) then Exit;
  if string(AnsiString(name)) <> '' then n.FontName := string(AnsiString(name));
end;

procedure ngl_set_font_size(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.FontHeight := Max(1, value); end;

procedure ngl_set_font_height(node: TNodeHandle; value: Int32); cdecl;
begin ngl_set_font_size(node, value); end;

procedure ngl_set_font_color(node: TNodeHandle; rgba: LongWord); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.FontColor := CR(rgba); end;

procedure ngl_set_font_style(node: TNodeHandle; style: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.FontStyle := style; end;

procedure ngl_set_text_align(node: TNodeHandle; value: Int32); cdecl;
begin ngl_set_align(node, value); end;

procedure ngl_set_text_layout(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Valign := value; end;

procedure ngl_set_pencolor(node: TNodeHandle; rgba: LongWord); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Pen := CR(rgba); end;

procedure ngl_set_brushcolor(node: TNodeHandle; rgba: LongWord); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Brush := CR(rgba); end;

procedure ngl_set_pen_width(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.PenWidth := Max(0, value); end;

procedure ngl_set_pen_none(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.PenNone := value; end;

procedure ngl_set_brush_none(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.BrushNone := value; end;

procedure ngl_set_autosize(node: TNodeHandle; value: Boolean); cdecl;
begin if value then ; end;

procedure ngl_set_autowrap(node: TNodeHandle; value: Boolean); cdecl;
begin if value then ; end;

procedure ngl_set_password_char(node: TNodeHandle; codepoint: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.PasswordChar := codepoint; end;

procedure ngl_set_edit_border(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.EditBorder := value; end;

procedure ngl_set_stretch(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Stretch := value; end;

procedure ngl_set_double_buffered(node: TNodeHandle; value: Boolean); cdecl;
begin if value then ; end;

procedure ngl_set_click_through(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.HitTest := not value; end;

procedure ngl_set_clip_children(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.ClipChildren := value; end;

procedure ngl_set_focus(node: TNodeHandle); cdecl;
var n: TNode;
begin
  if node = 0 then
  begin
    SetFocusNode(nil);
    Exit;
  end;
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkEdit) then
  begin
    SetFocusNode(n);
    n.Cursor := Length(n.Text);
    CaretEpoch := GetTickCount64;
  end;
end;

procedure ngl_set_image(node: TNodeHandle; image_id: LongWord); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.ImageId := Integer(image_id); end;

procedure ngl_set_margin(node: TNodeHandle; value: Int32); cdecl;
begin if (node = 0) and (value = 0) then ; end;

procedure ngl_set_childmargin(node: TNodeHandle; value: Int32); cdecl;
begin if (node = 0) and (value = 0) then ; end;

procedure ngl_set_value(node: TNodeHandle; value: Int32); cdecl;
begin if (node = 0) and (value = 0) then ; end;

procedure ngl_set_checked(node: TNodeHandle; value: Boolean); cdecl;
begin if (node = 0) and value then ; end;

procedure ngl_set_index(node: TNodeHandle; value: Int32); cdecl;
begin if (node = 0) and (value = 0) then ; end;

procedure ngl_set_lines_count(node: TNodeHandle; value: Int32); cdecl;
begin if (node = 0) and (value = 0) then ; end;

procedure ngl_set_line(node: TNodeHandle; index: Int32; value: PAnsiChar); cdecl;
begin if (node = 0) and (index = 0) and (value = nil) then ; end;

procedure ngl_set_all_lines(node: TNodeHandle; value: PAnsiChar); cdecl;
begin if (node = 0) and (value = nil) then ; end;

procedure ngl_set_vertical(node: TNodeHandle; value: Boolean); cdecl;
begin if (node = 0) and value then ; end;

procedure ngl_set_flow_scrollable(node: TNodeHandle; value: Boolean); cdecl;
begin if (node = 0) and value then ; end;

procedure ngl_set_horiz_scroll(node: TNodeHandle; value: Boolean); cdecl;
begin if (node = 0) and value then ; end;

procedure ngl_set_vert_scroll(node: TNodeHandle; value: Boolean); cdecl;
begin if (node = 0) and value then ; end;

function ngl_get_value(node: TNodeHandle): Int32; cdecl;
begin if node = 0 then ; Result := 0; end;

function ngl_get_index(node: TNodeHandle): Int32; cdecl;
begin if node = 0 then ; Result := 0; end;

function ngl_get_checked(node: TNodeHandle): Int32; cdecl;
begin if node = 0 then ; Result := 0; end;

function ngl_measure_text(font_name: PAnsiChar; height: Int32; bold: Boolean;
  text: PAnsiChar): Int32; cdecl;
var
  face, s: string;
  idx: Integer;
begin
  if font_name <> nil then face := string(AnsiString(font_name)) else face := 'Segoe UI';
  if face = '' then face := 'Segoe UI';
  if text <> nil then s := string(AnsiString(text)) else s := '';
  if bold then idx := FontGet(face, Max(1, height), 700)
  else idx := FontGet(face, Max(1, height), 400);
  Result := Ceil(TextWidth(idx, s));
end;

procedure ngl_set_font_mode(mode: Int32); cdecl;
begin
  FontSubpixel := (mode = 0);
end;

procedure ngl_set_caret_enabled(value: Boolean); cdecl;
begin
  CaretEnabled := value;
end;

function ngl_poll_event(out ev: TNglEvent): Int32; cdecl;
begin
  if ECount = 0 then
  begin
    FillChar(ev, SizeOf(ev), 0);
    Exit(0);
  end;
  ev := EventQueue[EHead];
  EHead := (EHead + 1) mod EVENT_CAP;
  Dec(ECount);
  Result := 1;
end;

function ngl_capture_png(path: PAnsiChar): Int32; cdecl;
var
  W, H, x, y, p, row: Integer;
  pix: array of Byte;
  img: TFPMemoryImage;
  writer: TFPWriterPNG;
  fs: TFileStream;
  col: TFPColor;
  fileName: string;
begin
  Result := 0;
  if (WindowNode = nil) or (path = nil) then Exit;
  if HeadlessMode or (not ContextReady) then
  begin
    LastError := 'capture unavailable in headless mode';
    Exit;
  end;
  fileName := string(AnsiString(path));
  RenderFrame;
  W := WindowNode.W; H := WindowNode.H;
  SetLength(pix, W * H * 4);
  glReadBuffer(GL_BACK);
  glPixelStorei(GL_PACK_ALIGNMENT, 1);
  glReadPixels(0, 0, W, H, GL_RGBA, GL_UNSIGNED_BYTE, @pix[0]);
  img := TFPMemoryImage.Create(W, H);
  writer := TFPWriterPNG.Create;
  fs := nil;
  try
    try
      for y := 0 to H - 1 do
      begin
        row := H - 1 - y;
        for x := 0 to W - 1 do
        begin
          p := (row * W + x) * 4;
          col.Red := pix[p + 0] * 257;
          col.Green := pix[p + 1] * 257;
          col.Blue := pix[p + 2] * 257;
          col.Alpha := 65535;
          img.Colors[x, y] := col;
        end;
      end;
      writer.Indexed := False;
      writer.UseAlpha := False;
      writer.WordSized := False;
      fs := TFileStream.Create(fileName, fmCreate);
      img.SaveToStream(fs, writer);
      Result := 1;
    except
      on E: Exception do
      begin
        LastError := E.Message;
        Result := 0;
      end;
    end;
  finally
    fs.Free;
    writer.Free;
    img.Free;
  end;
end;

function ngl_paint_count: Int32; cdecl;
begin
  Result := PaintCount;
end;

function ngl_pending_events: Int32; cdecl;
begin
  Result := ECount;
end;

{ ---------- расширения для редактора форм ---------- }

function ngl_load_texture(path: PAnsiChar): Int32; cdecl;
var
  tex: GLuint;
  w, h, idx: Integer;
  p: string;
begin
  Result := -1;
  if path = nil then Exit;
  if HeadlessMode or (not ContextReady) then Exit;
  p := string(AnsiString(path));
  tex := TexLoadEx(p, w, h);
  if tex = 0 then Exit;
  idx := Length(Images);
  SetLength(Images, idx + 1);
  Images[idx].Tex := tex;
  Images[idx].W := w;
  Images[idx].H := h;
  Result := idx;
end;

procedure ngl_free_texture(image_id: Int32); cdecl;
var
  tex: GLuint;
begin
  if (image_id < 0) or (image_id >= Length(Images)) then Exit;
  tex := Images[image_id].Tex;
  if (tex <> 0) and not HeadlessMode and ContextReady then
    glDeleteTextures(1, @tex);
  Images[image_id].Tex := 0;
end;

procedure ngl_set_nine_slice(node: TNodeHandle; l, t, r, b: Int32; scale: Single); cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  n.NineL := Max(0, l);
  n.NineT := Max(0, t);
  n.NineR := Max(0, r);
  n.NineB := Max(0, b);
  if scale <= 0 then scale := 1;
  n.NineScale := scale;
  n.NineOn := (n.NineL + n.NineT + n.NineR + n.NineB) > 0;
end;

procedure ngl_set_viewport(node: TNodeHandle; enabled: Boolean; scale, offx, offy: Single); cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  n.IsViewport := enabled;
  if not enabled then
  begin
    n.ViewScale := 1; n.ViewOffX := 0; n.ViewOffY := 0;
    Exit;
  end;
  if scale <= 0.01 then scale := 0.01;
  n.ViewScale := scale;
  n.ViewOffX := offx;
  n.ViewOffY := offy;
end;

procedure ngl_set_cursor(kind: Int32); cdecl;
begin
  PlatformSetCursor(kind);
end;

function ngl_get_focus: TNodeHandle; cdecl;
begin
  if FocusEdit <> nil then Result := FocusEdit.Id else Result := 0;
end;

function ngl_node_valid(node: TNodeHandle): Int32; cdecl;
begin
  if FindNode(node) <> nil then Result := 1 else Result := 0;
end;

function ngl_wait_process(timeout_ms: Int32): Int32; cdecl;
var
  had: Boolean;
begin
  Result := 0;
  if WindowNode = nil then Exit;
  if HeadlessMode or (not ContextReady) then Exit;
  had := PlatformPump;
  ProcessRawEvents;
  if had or (ECount > 0) or RenderRequested then
  begin
    RenderFrame;
    PlatformSwap;
    RenderRequested := False;
    Result := 1;
  end
  else
    Sleep(Max(1, timeout_ms));
end;

procedure ngl_request_render; cdecl;
begin
  RenderRequested := True;
end;

const
  IID_IFileOpenDialog: TGUID = '{d57c7288-d4ad-4768-be02-9d969532d960}';
  IID_IShellItem: TGUID = '{43826d1e-e718-42ee-bc55-a1e261c37bfe}';
  { SIGDN_FILESYSPATH ($80058000) в shlobj объявлен беззнаковой константой,
    а SIGDN — знаковый LongInt; приводим явно, чтобы не было range warning. }
  SIGDN_FILESYSPATH_SIGNED: SIGDN = -2147123200;

function SHCreateItemFromParsingName(pszPath: LPCWSTR; pbc: Pointer;
  const riid: TGUID; out ppv): HRESULT; stdcall; external 'shell32.dll'
  name 'SHCreateItemFromParsingName';

type
  TPickDialogKind = (pdkFolder, pdkProject, pdkPng);

function PickUtf8(p: PAnsiChar): UnicodeString;
begin
  if p = nil then
    Result := ''
  else
    Result := UTF8Decode(string(AnsiString(p)));
end;

function PickDialogPath(kind: TPickDialogKind;
  const titleW, initialW: UnicodeString): UnicodeString;
var
  dialog: IFileOpenDialog;
  folder, item: IShellItem;
  options: FILEOPENDIALOGOPTIONS;
  hr: HRESULT;
  filterName, filterSpec: UnicodeString;
  filter: COMDLG_FILTERSPEC;
  namePtr: LPWSTR;
begin
  Result := '';
  hr := CoCreateInstance(CLSID_FileOpenDialog, nil, CLSCTX_INPROC_SERVER,
    IID_IFileOpenDialog, dialog);
  if Failed(hr) or (dialog = nil) then Exit;

  options := 0;
  hr := dialog.GetOptions(@options);
  if Failed(hr) then options := 0;
  options := options or FOS_FORCEFILESYSTEM or FOS_PATHMUSTEXIST or
    FOS_NOCHANGEDIR;
  if kind = pdkFolder then
    options := options or FOS_PICKFOLDERS
  else
    options := options or FOS_FILEMUSTEXIST;
  dialog.SetOptions(options);

  if titleW <> '' then
    dialog.SetTitle(PWideChar(titleW));
  if initialW <> '' then
  begin
    if Succeeded(SHCreateItemFromParsingName(PWideChar(initialW), nil,
      IID_IShellItem, folder)) and (folder <> nil) then
      dialog.SetFolder(folder);
  end;

  if kind = pdkProject then
  begin
    filterName := 'Проект Form Studio (project.xml)';
    filterSpec := 'project.xml';
    filter.pszName := PWideChar(filterName);
    filter.pszSpec := PWideChar(filterSpec);
    dialog.SetFileTypes(1, @filter);
  end
  else if kind = pdkPng then
  begin
    filterName := 'PNG (*.png)';
    filterSpec := '*.png';
    filter.pszName := PWideChar(filterName);
    filter.pszSpec := PWideChar(filterSpec);
    dialog.SetFileTypes(1, @filter);
  end;

  hr := dialog.Show(GetActiveWindow);
  if Failed(hr) then Exit;
  hr := dialog.GetResult(@item);
  if Failed(hr) or (item = nil) then Exit;
  namePtr := nil;
  hr := item.GetDisplayName(SIGDN_FILESYSPATH_SIGNED, LPWSTR(@namePtr));
  if Succeeded(hr) and (namePtr <> nil) then
  begin
    Result := UnicodeString(WideString(namePtr));
    CoTaskMemFree(namePtr);
  end;
end;

function PickDialog(kind: TPickDialogKind; title, initial: PAnsiChar): PAnsiChar;
var
  titleW, initialW, path: UnicodeString;
  hr: HRESULT;
  needUninit: Boolean;
begin
  DialogBuf := '';
  titleW := PickUtf8(title);
  if titleW = '' then
  begin
    case kind of
      pdkFolder: titleW := 'Выберите папку';
      pdkProject: titleW := 'Выберите project.xml';
    else
      titleW := 'Выберите изображение';
    end;
  end;
  initialW := PickUtf8(initial);

  hr := CoInitializeEx(nil, COINIT_APARTMENTTHREADED or COINIT_DISABLE_OLE1DDE);
  needUninit := Succeeded(hr);
  if Failed(hr) and (hr <> RPC_E_CHANGED_MODE) then Exit;
  path := '';
  try
    path := PickDialogPath(kind, titleW, initialW);
  finally
    if needUninit then CoUninitialize;
  end;
  if path <> '' then
    DialogBuf := AnsiString(UTF8Encode(UnicodeString(path)));
  Result := PAnsiChar(DialogBuf);
end;

function ngl_pick_folder(title, initial: PAnsiChar): PAnsiChar; cdecl;
begin
  Result := PickDialog(pdkFolder, title, initial);
end;

function ngl_pick_project(title, initial: PAnsiChar): PAnsiChar; cdecl;
begin
  Result := PickDialog(pdkProject, title, initial);
end;

function ngl_pick_png(title, initial: PAnsiChar): PAnsiChar; cdecl;
begin
  Result := PickDialog(pdkPng, title, initial);
end;

procedure ngl_set_scroll_mode(node: TNodeHandle; axis, mode: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkPanel) then Exit;
  if mode <> NGL_SCROLL_AUTO then mode := NGL_SCROLL_OFF;
  if axis = NGL_SCROLL_VERTICAL then n.ScrollVMode := mode
  else if axis = NGL_SCROLL_HORIZONTAL then n.ScrollHMode := mode;
  ClampScroll(n);
end;

function ngl_get_scroll_mode(node: TNodeHandle; axis: Int32): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  Result := NGL_SCROLL_OFF;
  if (n = nil) or (n.Kind <> nkPanel) then Exit;
  if axis = NGL_SCROLL_VERTICAL then Result := n.ScrollVMode
  else if axis = NGL_SCROLL_HORIZONTAL then Result := n.ScrollHMode;
end;

procedure ngl_set_scrollbar_width(node: TNodeHandle; value: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkPanel) then Exit;
  n.ScrollWidth := Max(1, Min(256, value));
  ClampScroll(n);
end;

function ngl_get_scrollbar_width(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkPanel) then Result := n.ScrollWidth else Result := 0;
end;

procedure ngl_set_scroll_content_size(node: TNodeHandle; w, h: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkPanel) then Exit;
  if w > 0 then n.ScrollContentW := w else n.ScrollContentW := 0;
  if h > 0 then n.ScrollContentH := h else n.ScrollContentH := 0;
  ClampScroll(n);
end;

procedure ngl_set_scroll_pos(node: TNodeHandle; x, y: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkPanel) then ScrollSet(n, x, y, False);
end;

function ngl_get_scroll_x(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkPanel) then begin ClampScroll(n); Result := n.ScrollX; end
  else Result := 0;
end;

function ngl_get_scroll_y(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkPanel) then begin ClampScroll(n); Result := n.ScrollY; end
  else Result := 0;
end;

function ngl_get_scroll_max_x(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkPanel) then Result := ScrollMax(n, NGL_SCROLL_HORIZONTAL)
  else Result := 0;
end;

function ngl_get_scroll_max_y(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkPanel) then Result := ScrollMax(n, NGL_SCROLL_VERTICAL)
  else Result := 0;
end;

procedure ngl_scroll_into_view(node: TNodeHandle; child: TNodeHandle); cdecl;
var
  n, c, q: TNode;
  nx, ny, cx, cy, rx, ry, sx, sy: Integer;
begin
  n := FindNode(node);
  c := FindNode(child);
  if (n = nil) or (c = nil) or (n.Kind <> nkPanel) then Exit;
  q := c;
  while (q <> nil) and (q <> n) do q := q.Parent;
  if q = nil then Exit;
  GlobalTopLeft(n, nx, ny);
  GlobalTopLeft(c, cx, cy);
  rx := cx - nx + n.ScrollX;
  ry := cy - ny + n.ScrollY;
  sx := n.ScrollX; sy := n.ScrollY;
  if (n.ScrollHMode = NGL_SCROLL_AUTO) and (n.W > 0) then
  begin
    if rx < sx then sx := rx;
    if rx + c.W > sx + n.W then sx := rx + c.W - n.W;
  end;
  if (n.ScrollVMode = NGL_SCROLL_AUTO) and (n.H > 0) then
  begin
    if ry < sy then sy := ry;
    if ry + c.H > sy + n.H then sy := ry + c.H - n.H;
  end;
  ScrollSet(n, sx, sy, False);
end;

procedure ngl_set_scroll_interactive(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkPanel) then n.ScrollInteractive := value;
end;

procedure ngl_set_scroll_v(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkPanel) then Exit;
  if value then n.ScrollVMode := NGL_SCROLL_AUTO else n.ScrollVMode := NGL_SCROLL_OFF;
  ClampScroll(n);
end;

procedure ngl_set_scroll_h(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkPanel) then Exit;
  if value then n.ScrollHMode := NGL_SCROLL_AUTO else n.ScrollHMode := NGL_SCROLL_OFF;
  ClampScroll(n);
end;

function ngl_get_scroll_v(node: TNodeHandle): Boolean; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  Result := (n <> nil) and (n.Kind = nkPanel) and (n.ScrollVMode = NGL_SCROLL_AUTO);
end;

function ngl_get_scroll_h(node: TNodeHandle): Boolean; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  Result := (n <> nil) and (n.Kind = nkPanel) and (n.ScrollHMode = NGL_SCROLL_AUTO);
end;

procedure ngl_set_scrollbar_image(node: TNodeHandle; axis, part, image_id: Int32;
  l, t, r, b: Int32; scale: Single); cdecl;
var n: TNode; p: TScrollPart;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkPanel) then Exit;
  p.ImageId := image_id;
  p.L := Max(0, l); p.T := Max(0, t); p.R := Max(0, r); p.B := Max(0, b);
  if scale <= 0 then scale := 1;
  p.Scale := scale;
  if part = 4 then
    n.ScrollCorner := p
  else if (part >= 0) and (part <= 3) then
  begin
    if axis = NGL_SCROLL_HORIZONTAL then n.ScrollStyleH[part] := p
    else n.ScrollStyleV[part] := p;
  end;
end;

end.
