unit ngl_core;
{$mode delphi}{$H+}

{ Ядро библиотеки iugl: retained-дерево узлов, ввод, текстовый Edit,
  отрисовка дерева через OpenGL-батчер и C ABI для Crystal. }

interface

uses
  SysUtils, Classes, Math, GL, GLExt, fpimage, fpwritepng,
  uTheme, uGL, uRender, uTexture,
  {$IFDEF MSWINDOWS}
  Windows, uPlatform, uFont, uDialogsWin;
  {$ELSE}
  uPlatformSDL, uFontLinux, uDialogsGTK;
  {$ENDIF}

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
  NGL_SHAPE_LINE = 8;
  NGL_SHAPE_BRACKET = 9;
  NGL_SHAPE_ARC = 10;
  NGL_SHAPE_CUSTOM = 11;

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
  NGL_EVT_TOGGLE = 11;

  NGL_SCROLL_VERTICAL = 0;
  NGL_SCROLL_HORIZONTAL = 1;
  NGL_SCROLL_OFF = 0;
  NGL_SCROLL_AUTO = 1;
  NGL_SCROLL_PART_TRACK = 0;
  NGL_SCROLL_PART_THUMB = 1;
  NGL_SCROLL_PART_HOVER = 2;
  NGL_SCROLL_PART_ACTIVE = 3;
  NGL_SCROLL_PART_CORNER = 4;

  { Skin part ids are local to the node kind. }
  NGL_BUTTON_PART_NORMAL = 0;
  NGL_BUTTON_PART_HOVER = 1;
  NGL_BUTTON_PART_PRESSED = 2;
  NGL_BUTTON_PART_DISABLED = 3;

  NGL_CHECKBOX_PART_BOX = 0;
  NGL_CHECKBOX_PART_BOX_HOVER = 1;
  NGL_CHECKBOX_PART_BOX_PRESSED = 2;
  NGL_CHECKBOX_PART_BOX_CHECKED = 3;
  NGL_CHECKBOX_PART_BOX_CHECKED_HOVER = 4;
  NGL_CHECKBOX_PART_BOX_CHECKED_PRESSED = 5;
  NGL_CHECKBOX_PART_BOX_DISABLED = 6;
  NGL_CHECKBOX_PART_BOX_CHECKED_DISABLED = 7;
  NGL_CHECKBOX_PART_CHECK = 8;

  NGL_LISTBOX_PART_BACKGROUND = 0;
  NGL_LISTBOX_PART_ROW = 1;
  NGL_LISTBOX_PART_ROW_HOVER = 2;
  NGL_LISTBOX_PART_ROW_SELECTED = 3;
  NGL_LISTBOX_PART_ROW_SELECTED_HOVER = 4;
  NGL_LISTBOX_PART_ROW_DISABLED = 5;

  NGL_TREE_PART_BACKGROUND = 0;
  NGL_TREE_PART_ROW = 1;
  NGL_TREE_PART_ROW_HOVER = 2;
  NGL_TREE_PART_ROW_SELECTED = 3;
  NGL_TREE_PART_ROW_SELECTED_HOVER = 4;
  NGL_TREE_PART_ROW_DISABLED = 5;

  NGL_FLOW_PART_BACKGROUND = 0;

  NGL_SLIDER_PART_TRACK = 0;
  NGL_SLIDER_PART_TRACK_V = 1;
  NGL_SLIDER_PART_FILL = 2;
  NGL_SLIDER_PART_FILL_V = 3;
  NGL_SLIDER_PART_THUMB = 4;
  NGL_SLIDER_PART_THUMB_V = 5;
  NGL_SLIDER_PART_THUMB_HOVER = 6;
  NGL_SLIDER_PART_THUMB_HOVER_V = 7;
  NGL_SLIDER_PART_THUMB_PRESSED = 8;
  NGL_SLIDER_PART_THUMB_PRESSED_V = 9;
  NGL_SLIDER_PART_THUMB_DISABLED = 10;
  NGL_SLIDER_PART_THUMB_DISABLED_V = 11;

  NGL_PROGRESSBAR_PART_TRACK = 0;
  NGL_PROGRESSBAR_PART_TRACK_V = 1;
  NGL_PROGRESSBAR_PART_FILL = 2;
  NGL_PROGRESSBAR_PART_FILL_V = 3;
  NGL_PART_MAX = 64;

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
procedure ngl_set_shape_angle(node: TNodeHandle; degrees: Single); cdecl;
function ngl_get_shape_angle(node: TNodeHandle): Single; cdecl;
procedure ngl_set_shape_points(node: TNodeHandle; points: PSingle; point_count: Int32); cdecl;
function ngl_get_shape_point_count(node: TNodeHandle): Int32; cdecl;
function ngl_get_shape(node: TNodeHandle): Int32; cdecl;
function ngl_create_edit(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_button(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_checkbox(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_listbox(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_tree(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_flow(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_slider(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_progressbar(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_scroll(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_memo(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_combobox(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_create_pages(parent: TNodeHandle): TNodeHandle; cdecl;
function ngl_pages_add_page(parent: TNodeHandle; caption: PAnsiChar): TNodeHandle; cdecl;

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
procedure ngl_set_layout_align(node: TNodeHandle; value: Int32); cdecl;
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
function ngl_edit_get_cursor(node: TNodeHandle): Int32; cdecl;
procedure ngl_edit_set_cursor(node: TNodeHandle; pos: Int32); cdecl;
function ngl_edit_get_sel_start(node: TNodeHandle): Int32; cdecl;
function ngl_edit_get_sel_end(node: TNodeHandle): Int32; cdecl;
procedure ngl_edit_set_selection(node: TNodeHandle; start_pos, end_pos: Int32); cdecl;
procedure ngl_edit_select_all(node: TNodeHandle); cdecl;
function ngl_edit_copy(node: TNodeHandle): Int32; cdecl;
function ngl_edit_cut(node: TNodeHandle): Int32; cdecl;
function ngl_edit_paste(node: TNodeHandle): Int32; cdecl;
function ngl_clipboard_set_text(text: PAnsiChar): Int32; cdecl;
function ngl_clipboard_get_text: PAnsiChar; cdecl;
procedure ngl_set_image(node: TNodeHandle; image_id: LongWord); cdecl;
procedure ngl_set_margin(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_childmargin(node: TNodeHandle; value: Int32); cdecl;

procedure ngl_set_value(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_button_pressed(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_checked(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_index(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_tabs_visible(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_lines_count(node: TNodeHandle; value: Int32); cdecl;
procedure ngl_set_line(node: TNodeHandle; index: Int32; value: PAnsiChar); cdecl;
procedure ngl_set_all_lines(node: TNodeHandle; value: PAnsiChar); cdecl;
procedure ngl_set_vertical(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_flow_scrollable(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_horiz_scroll(node: TNodeHandle; value: Boolean); cdecl;
procedure ngl_set_vert_scroll(node: TNodeHandle; value: Boolean); cdecl;
function ngl_get_value(node: TNodeHandle): Int32; cdecl;
function ngl_get_button_pressed(node: TNodeHandle): Int32; cdecl;
function ngl_get_index(node: TNodeHandle): Int32; cdecl;
function ngl_get_tabs_visible(node: TNodeHandle): Int32; cdecl;
function ngl_get_checked(node: TNodeHandle): Int32; cdecl;

function ngl_tree_add_node(node: TNodeHandle; parent_id: Int32;
  text: PAnsiChar; expanded: Int32): Int32; cdecl;
procedure ngl_tree_remove_node(node: TNodeHandle; node_id: Int32); cdecl;
procedure ngl_tree_clear(node: TNodeHandle); cdecl;
procedure ngl_tree_set_node_text(node: TNodeHandle; node_id: Int32; text: PAnsiChar); cdecl;
procedure ngl_tree_set_expanded(node: TNodeHandle; node_id, expanded: Int32); cdecl;
function ngl_tree_get_expanded(node: TNodeHandle; node_id: Int32): Int32; cdecl;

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
function ngl_pick_color(title: PAnsiChar; initial_rgba: LongWord; out_rgba: PLongWord): Int32; cdecl;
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
procedure ngl_set_part_image(node: TNodeHandle; part, image_id: Int32;
  l, t, r, b: Int32; scale: Single); cdecl;
function ngl_get_part_image(node: TNodeHandle; part: Int32): Int32; cdecl;

implementation

type
  TNodeKind = (nkWindow, nkPanel, nkLabel, nkPicture, nkShape, nkEdit,
    nkButton, nkCheckBox, nkListBox, nkFlow, nkSlider, nkProgressBar, nkScroll,
    nkMemo, nkComboBox, nkPages, nkPage, nkTree);

  TTreeNode = record
    Id, ParentId: Integer;
    Text: string;
    Expanded, Removed: Boolean;
  end;
  TTreeRow = record
    NodeIndex, Depth: Integer;
  end;
  TTreeState = class
    Nodes: array of TTreeNode;
    Rows: array of TTreeRow;
    Dirty: Boolean;
    ScrollY, NextId: Integer;
    constructor Create;
    procedure Invalidate;
    procedure Rebuild;
    function FindIndex(Id: Integer): Integer;
    function HasChildren(Id: Integer): Boolean;
  end;

  TScrollPart = record
    ImageId, L, T, R, B: Integer;
    Scale: Single;
  end;
  TImageSlice = TScrollPart;

  TShapePoint = record
    X, Y: Single;
  end;
  TShapePointArray = array of TShapePoint;
  TShapeTriArray = array of Integer;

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
    FontHeight, FontStyle, Align, Valign, LayoutAlign: Integer;
    PasswordChar, Cursor, SelAnchor: Integer;
    EditBorder, Focused: Boolean;
    Shape: Integer;
    ShapeAngle: Single;
    ShapePoints: TShapePointArray;
    ShapeTris: TShapeTriArray;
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
    Checked, ButtonPressed: Boolean;
    TabsVisible: Boolean;
    Value: Integer;
    Vertical, FlowAutowrap: Boolean;
    FlowLimitW, FlowLimitH: Integer;
    Index, ItemHeight: Integer;
    Lines: TStringList;
    Tree: TTreeState;
    Skin: array of TImageSlice;
    ListScrollY: Integer;
    MemoLines: TStringList;
    MemoDirty: Boolean;
    MemoContentW, MemoContentH, MemoViewW, MemoViewH: Integer;
    MemoScrollX, MemoScrollY: Integer;
    MemoBarV, MemoBarH: Boolean;
    constructor Create(AKind: TNodeKind);
    destructor Destroy; override;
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
  EditDragNode: TNode;
  ScrollDragNode, SliderDragNode: TNode;
  HoveredListNode: TNode;
  HoveredListRow: Integer = -1;
  HoveredTreeNode: TNode;
  HoveredTreeId: Integer = -1;
  OpenCombo: TNode;
  ComboHoverRow: Integer = -1;
  ComboScroll: Integer = 0;
  ComboDrag: Boolean = False;
  ComboDragGrab: Integer;
  MemoDragNode: TNode;
  MemoDragAxis, MemoDragGrab, MemoDragLen: Integer;
  ScrollDragAxis, ScrollDragGrab, ScrollDragLen, ScrollDragTravel: Integer;
  ScrollHoverNode: TNode;
  ScrollHoverAxis: Integer;
  PressX, PressY, PressButton: Integer;
  Moved: Boolean;
  LayoutDirty: Boolean = True;
  CaretEpoch: QWord;
  CaretEnabled: Boolean = True;
  ContextReady: Boolean = False;
  HeadlessMode: Boolean = False;
  EventQueue: array[0..EVENT_CAP - 1] of TNglEvent;
  EHead, ETail, ECount: Integer;
  Images: array of TImageRec;
  PaintCount: Int32 = 0;
  VersionStr: AnsiString = 'iugl 0.1 (OpenGL 3.3, Free Pascal)';
  LastError: AnsiString = '';
  HeadlessClipboard: string = '';
  ClipboardCache: AnsiString = '';
  StartW, StartH: Integer;
  StartWindowed: Boolean = False;
  RenderRequested: Boolean = True;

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
  LayoutAlign := 0;
  PasswordChar := 0;
  Cursor := 0;
  SelAnchor := -1;
  EditBorder := False;
  Brush := $FFFFFFFF;
  Pen := $FF000000;
  PenWidth := 1;
  Shape := NGL_SHAPE_RECT;
  ShapeAngle := 0;
  SetLength(ShapePoints, 0);
  SetLength(ShapeTris, 0);
  Stretch := True;
  ImageId := 0;
  NineOn := False;
  NineScale := 1;
  IsViewport := False;
  ViewScale := 1;
  ViewOffX := 0;
  ViewOffY := 0;
  Checked := False;
  ButtonPressed := False;
  TabsVisible := True;
  Value := 50;
  Vertical := False;
  FlowAutowrap := False;
  FlowLimitW := 0;
  FlowLimitH := 0;
  Index := -1;
  ItemHeight := 0;
  Lines := nil;
  Tree := nil;
  ListScrollY := 0;
  MemoLines := nil;
  MemoDirty := True;
  MemoContentW := 0; MemoContentH := 0;
  MemoViewW := 0; MemoViewH := 0;
  MemoScrollX := 0; MemoScrollY := 0;
  MemoBarV := False; MemoBarH := False;
  SetLength(Skin, 0);
  if AKind = nkScroll then
  begin
    ScrollVMode := NGL_SCROLL_AUTO;
    ScrollHMode := NGL_SCROLL_AUTO;
  end
  else
  begin
    ScrollVMode := NGL_SCROLL_OFF;
    ScrollHMode := NGL_SCROLL_OFF;
  end;
  if AKind in [nkButton, nkCheckBox] then
  begin
    Align := 1;
    Valign := 1;
  end;
  if AKind in [nkPanel, nkScroll, nkButton, nkListBox, nkTree, nkMemo, nkComboBox,
    nkPages] then
    Border := True;
  if AKind = nkFlow then
    Transparent := True;
  if AKind = nkPage then
    Transparent := True;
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
    ScrollStyleV[I].Scale := 1;
    ScrollStyleH[I].ImageId := -1;
    ScrollStyleH[I].Scale := 1;
  end;
  ScrollCorner.ImageId := -1;
  ScrollCorner.Scale := 1;
end;

destructor TNode.Destroy;
begin
  Lines.Free;
  Lines := nil;
  Tree.Free;
  Tree := nil;
  MemoLines.Free;
  MemoLines := nil;
  inherited Destroy;
end;

constructor TTreeState.Create;
begin
  inherited Create;
  Dirty := True;
  ScrollY := 0;
  NextId := 0;
  SetLength(Nodes, 0);
  SetLength(Rows, 0);
end;

procedure TTreeState.Invalidate;
begin
  Dirty := True;
end;

function TTreeState.FindIndex(Id: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(Nodes) do
    if (not Nodes[I].Removed) and (Nodes[I].Id = Id) then
    begin
      Result := I;
      Exit;
    end;
end;

function TTreeState.HasChildren(Id: Integer): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(Nodes) do
    if (not Nodes[I].Removed) and (Nodes[I].ParentId = Id) then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TTreeState.Rebuild;
var
  I, Count: Integer;
  procedure Visit(Index, Depth: Integer);
  var
    J: Integer;
  begin
    if Count >= Length(Rows) then
      SetLength(Rows, Max(8, Count * 2));
    Rows[Count].NodeIndex := Index;
    Rows[Count].Depth := Depth;
    Inc(Count);
    if not Nodes[Index].Expanded then Exit;
    for J := 0 to High(Nodes) do
      if (not Nodes[J].Removed) and (Nodes[J].ParentId = Nodes[Index].Id) then
        Visit(J, Depth + 1);
  end;
begin
  if not Dirty then Exit;
  Dirty := False;
  Count := 0;
  for I := 0 to High(Nodes) do
    if (not Nodes[I].Removed) and (Nodes[I].ParentId < 0) then
      Visit(I, 0);
  SetLength(Rows, Count);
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
  LayoutDirty := True;
end;

function IsScrollNode(N: TNode): Boolean; inline;
begin
  Result := (N <> nil) and (N.Kind = nkScroll);
end;

procedure LayoutFlow(N: TNode);
var
  i, curX, curY, lineH, colW, desiredW, desiredH, limit: Integer;
  c: TNode;
begin
  desiredW := 0;
  desiredH := 0;
  if not N.Vertical then
  begin
    curX := 0; curY := 0; lineH := 0;
    limit := N.FlowLimitW;
    for i := 0 to N.Children.Count - 1 do
    begin
      c := TNode(N.Children[i]);
      if not c.Visible then Continue;
      if N.FlowAutowrap and (limit > 0) and (curX > 0) and
         (curX + c.W > limit) then
      begin
        curX := 0;
        Inc(curY, lineH);
        lineH := 0;
      end;
      c.X := curX;
      c.Y := curY;
      Inc(curX, c.W);
      if curX > desiredW then desiredW := curX;
      if c.H > lineH then lineH := c.H;
    end;
    desiredH := curY + lineH;
  end
  else
  begin
    curX := 0; curY := 0; colW := 0;
    limit := N.FlowLimitH;
    for i := 0 to N.Children.Count - 1 do
    begin
      c := TNode(N.Children[i]);
      if not c.Visible then Continue;
      if N.FlowAutowrap and (limit > 0) and (curY > 0) and
         (curY + c.H > limit) then
      begin
        curY := 0;
        Inc(curX, colW);
        colW := 0;
      end;
      c.X := curX;
      c.Y := curY;
      Inc(curY, c.H);
      if curY > desiredH then desiredH := curY;
      if c.W > colW then colW := c.W;
    end;
    desiredW := curX + colW;
  end;
  N.W := desiredW;
  N.H := desiredH;
end;

procedure LayoutMemo(N: TNode); forward;
procedure LayoutPages(N: TNode); forward;
procedure CloseCombo; forward;
function PageIsActive(N: TNode): Boolean; forward;
function Utf8ClampByte(const S: string; Pos: Integer): Integer; forward;
function MapScreenRect(AX, AY, AW, AH: Integer): TRectI; forward;

procedure LayoutAlignChildren(N: TNode);
var
  i, l, t, r, b: Integer;
  c: TNode;
begin
  if N.Kind in [nkFlow, nkScroll, nkPages] then Exit;
  l := 0; t := 0; r := N.W; b := N.H;
  for i := 0 to N.Children.Count - 1 do
  begin
    c := TNode(N.Children[i]);
    if not c.Visible then Continue;
    case c.LayoutAlign of
      2: begin
        c.X := l;
        c.Y := t;
        c.W := Max(0, r - l);
        Inc(t, c.H);
      end;
      3: begin
        c.X := l;
        c.W := Max(0, r - l);
        Dec(b, c.H);
        c.Y := b;
      end;
      4: begin
        c.X := l;
        c.Y := t;
        c.H := Max(0, b - t);
        Inc(l, c.W);
      end;
      5: begin
        c.Y := t;
        c.H := Max(0, b - t);
        Dec(r, c.W);
        c.X := r;
      end;
    end;
  end;
  for i := 0 to N.Children.Count - 1 do
  begin
    c := TNode(N.Children[i]);
    if not c.Visible then Continue;
    case c.LayoutAlign of
      1: begin
        c.X := l;
        c.Y := t;
        c.W := Max(0, r - l);
        c.H := Max(0, b - t);
      end;
      6: begin
        c.X := l + (Max(0, r - l) - c.W) div 2;
        c.Y := t + (Max(0, b - t) - c.H) div 2;
      end;
    end;
  end;
end;

procedure LayoutTree(N: TNode); forward;
procedure LayoutTree(N: TNode);
var
  i: Integer;
begin
  if N = nil then Exit;
  if N.Kind = nkPages then
    LayoutPages(N);
  LayoutAlignChildren(N);
  for i := 0 to N.Children.Count - 1 do
    LayoutTree(TNode(N.Children[i]));
  if N.Kind = nkFlow then
    LayoutFlow(N)
  else if N.Kind = nkMemo then
    LayoutMemo(N);
end;

procedure EnsureLayouts;
begin
  if not LayoutDirty then Exit;
  LayoutDirty := False;
  if RootNode <> nil then
    LayoutTree(RootNode);
end;

function ListRowHeight(N: TNode): Integer; inline;
begin
  Result := Max(N.FontHeight + 8, 20);
end;

function ListLineCount(N: TNode): Integer; inline;
begin
  if N.Lines = nil then Result := 0 else Result := N.Lines.Count;
end;

function ListInnerHeight(N: TNode): Integer; inline;
begin
  if N.Border then Result := Max(0, N.H - 2) else Result := Max(0, N.H);
end;

function ListMaxScroll(N: TNode): Integer;
begin
  Result := Max(0, ListLineCount(N) * ListRowHeight(N) - ListInnerHeight(N));
end;

function ListScrollbarWidth(N: TNode): Integer; inline;
begin
  if ListMaxScroll(N) > 0 then Result := 12 else Result := 0;
end;

procedure ClampListScroll(N: TNode);
var
  mx: Integer;
begin
  if (N = nil) or (N.Kind <> nkListBox) then Exit;
  mx := ListMaxScroll(N);
  if N.ListScrollY < 0 then N.ListScrollY := 0;
  if N.ListScrollY > mx then N.ListScrollY := mx;
end;

function ListRowAt(N: TNode; LX, LY: Integer): Integer;
var
  top, innerH, rr: Integer;
begin
  Result := -1;
  if (N = nil) or (N.Kind <> nkListBox) then Exit;
  ClampListScroll(N);
  top := Ord(N.Border);
  innerH := ListInnerHeight(N);
  if innerH <= 0 then Exit;
  if (ListMaxScroll(N) > 0) and (LX >= N.W - ListScrollbarWidth(N)) then Exit;
  if (LY < top) or (LY >= top + innerH) then Exit;
  rr := LY - top + N.ListScrollY;
  if rr < 0 then Exit;
  rr := rr div ListRowHeight(N);
  if rr < ListLineCount(N) then Result := rr;
end;

procedure ListScrollIntoView(N: TNode; Row: Integer);
var
  innerH, top, bottom: Integer;
begin
  if (N = nil) or (N.Kind <> nkListBox) or (Row < 0) then Exit;
  innerH := ListInnerHeight(N);
  top := Row * ListRowHeight(N);
  bottom := top + ListRowHeight(N);
  if top < N.ListScrollY then N.ListScrollY := top;
  if bottom > N.ListScrollY + innerH then N.ListScrollY := bottom - innerH;
  ClampListScroll(N);
end;

function GetSkinPart(N: TNode; Part: Integer): TImageSlice;
begin
  Result.ImageId := -1;
  Result.L := 0; Result.T := 0; Result.R := 0; Result.B := 0;
  Result.Scale := 1;
  if (N = nil) or (Part < 0) or (Part >= Length(N.Skin)) then Exit;
  Result := N.Skin[Part];
end;

procedure SetSkinPart(N: TNode; Part, ImageId, L, T, R, B: Integer; Scale: Single);
var
  i: Integer;
begin
  if (N = nil) or (Part < 0) or (Part >= NGL_PART_MAX) then Exit;
  if Part >= Length(N.Skin) then
  begin
    i := Length(N.Skin);
    SetLength(N.Skin, Part + 1);
    while i <= Part do
    begin
      N.Skin[i].ImageId := -1;
      N.Skin[i].L := 0; N.Skin[i].T := 0; N.Skin[i].R := 0; N.Skin[i].B := 0;
      N.Skin[i].Scale := 1;
      Inc(i);
    end;
  end;
  N.Skin[Part].ImageId := ImageId;
  N.Skin[Part].L := Max(0, L);
  N.Skin[Part].T := Max(0, T);
  N.Skin[Part].R := Max(0, R);
  N.Skin[Part].B := Max(0, B);
  if Scale <= 0 then Scale := 1;
  N.Skin[Part].Scale := Scale;
end;

procedure SetFocusNode(E: TNode);
begin
  if FocusEdit = E then
    Exit;
  EditDragNode := nil;
  if FocusEdit <> nil then
  begin
    FocusEdit.Focused := False;
    if FocusEdit.Kind = nkEdit then
      FocusEdit.SelAnchor := -1;
  end;
  FocusEdit := E;
  CaretEpoch := GetTickCount64;
  if E <> nil then
  begin
    E.Focused := True;
    if E.Cursor < 0 then E.Cursor := 0;
    if E.Cursor > Length(E.Text) then E.Cursor := Length(E.Text);
    if E.Kind = nkEdit then
      E.Cursor := Utf8ClampByte(E.Text, E.Cursor);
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
  if (SliderDragNode <> nil) and IsInside(SliderDragNode, N) then SliderDragNode := nil;
  if (ScrollHoverNode <> nil) and IsInside(ScrollHoverNode, N) then ScrollHoverNode := nil;
  if (HoveredListNode <> nil) and IsInside(HoveredListNode, N) then
  begin
    HoveredListNode := nil;
    HoveredListRow := -1;
  end;
  if (HoveredTreeNode <> nil) and IsInside(HoveredTreeNode, N) then
  begin
    HoveredTreeNode := nil;
    HoveredTreeId := -1;
  end;
  if (MemoDragNode <> nil) and IsInside(MemoDragNode, N) then MemoDragNode := nil;
  if (EditDragNode <> nil) and IsInside(EditDragNode, N) then EditDragNode := nil;
  if (OpenCombo <> nil) and IsInside(OpenCombo, N) then CloseCombo;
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
  LayoutDirty := True;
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

procedure EmitValueChange(N: TNode; Value: Integer);
begin
  if N <> nil then
    QueueEvent(NGL_EVT_CHANGE, N, 0, 0, Value, 0, 0, 0, 0);
end;

procedure ListSelect(N: TNode; Row: Integer; Notify: Boolean);
var
  old: Integer;
begin
  if (N = nil) or (N.Kind <> nkListBox) then Exit;
  old := N.Index;
  if (Row < -1) or (Row >= ListLineCount(N)) then Row := -1;
  N.Index := Row;
  if Row >= 0 then ListScrollIntoView(N, Row);
  if Notify and (old <> N.Index) then
    EmitValueChange(N, N.Index);
end;

procedure TreeEnsure(N: TNode);
begin
  if (N = nil) or (N.Kind <> nkTree) then Exit;
  if N.Tree = nil then N.Tree := TTreeState.Create;
  N.Tree.Rebuild;
end;

function TreeRowHeight(N: TNode): Integer; inline;
begin
  Result := ListRowHeight(N);
end;

function TreeVisibleCount(N: TNode): Integer; inline;
begin
  if (N = nil) or (N.Tree = nil) then Result := 0
  else Result := Length(N.Tree.Rows);
end;

function TreeMaxScroll(N: TNode): Integer;
begin
  Result := Max(0, TreeVisibleCount(N) * TreeRowHeight(N) - ListInnerHeight(N));
end;

function TreeScrollbarWidth(N: TNode): Integer; inline;
begin
  if TreeMaxScroll(N) > 0 then Result := 12 else Result := 0;
end;

procedure ClampTreeScroll(N: TNode);
var
  mx: Integer;
begin
  if (N = nil) or (N.Kind <> nkTree) then Exit;
  TreeEnsure(N);
  mx := TreeMaxScroll(N);
  if N.Tree.ScrollY < 0 then N.Tree.ScrollY := 0;
  if N.Tree.ScrollY > mx then N.Tree.ScrollY := mx;
end;

procedure TreeResetHover(N: TNode);
begin
  if HoveredTreeNode = N then
  begin
    HoveredTreeNode := nil;
    HoveredTreeId := -1;
  end;
end;

function TreeRowAt(N: TNode; LX, LY: Integer): Integer;
var
  top, innerH, rr: Integer;
begin
  Result := -1;
  if (N = nil) or (N.Kind <> nkTree) then Exit;
  TreeEnsure(N);
  ClampTreeScroll(N);
  top := Ord(N.Border);
  innerH := ListInnerHeight(N);
  if innerH <= 0 then Exit;
  if (TreeMaxScroll(N) > 0) and (LX >= N.W - TreeScrollbarWidth(N)) then Exit;
  if (LY < top) or (LY >= top + innerH) then Exit;
  rr := LY - top + N.Tree.ScrollY;
  if rr < 0 then Exit;
  rr := rr div TreeRowHeight(N);
  if rr < TreeVisibleCount(N) then Result := rr;
end;

function TreeRowId(N: TNode; Row: Integer): Integer;
begin
  Result := -1;
  if (N = nil) or (N.Tree = nil) or (Row < 0) or
     (Row >= Length(N.Tree.Rows)) then Exit;
  Result := N.Tree.Nodes[N.Tree.Rows[Row].NodeIndex].Id;
end;

function TreeRowHasChildren(N: TNode; Row: Integer): Boolean;
var
  idx: Integer;
begin
  Result := False;
  if (N = nil) or (N.Tree = nil) or (Row < 0) or
     (Row >= Length(N.Tree.Rows)) then Exit;
  idx := N.Tree.Rows[Row].NodeIndex;
  Result := N.Tree.HasChildren(N.Tree.Nodes[idx].Id);
end;

function TreeDisclosureAt(N: TNode; Row, LX: Integer): Boolean;
var
  left: Integer;
begin
  Result := False;
  if (N = nil) or (N.Tree = nil) or (Row < 0) or
     (Row >= Length(N.Tree.Rows)) then Exit;
  if not TreeRowHasChildren(N, Row) then Exit;
  left := Ord(N.Border) + 6 + N.Tree.Rows[Row].Depth * 16;
  Result := (LX >= left) and (LX < left + 16);
end;

procedure TreeScrollRowIntoView(N: TNode; Row: Integer);
var
  innerH, top, bottom: Integer;
begin
  if (N = nil) or (N.Kind <> nkTree) or (Row < 0) or
     (N.Tree = nil) or (Row >= Length(N.Tree.Rows)) then Exit;
  innerH := ListInnerHeight(N);
  top := Row * TreeRowHeight(N);
  bottom := top + TreeRowHeight(N);
  if top < N.Tree.ScrollY then N.Tree.ScrollY := top;
  if bottom > N.Tree.ScrollY + innerH then N.Tree.ScrollY := bottom - innerH;
  ClampTreeScroll(N);
end;

procedure TreeSetExpanded(N: TNode; Id: Integer; Value, Notify: Boolean);
var
  idx: Integer;
begin
  if (N = nil) or (N.Kind <> nkTree) then Exit;
  TreeEnsure(N);
  idx := N.Tree.FindIndex(Id);
  if idx < 0 then Exit;
  if N.Tree.Nodes[idx].Expanded = Value then Exit;
  N.Tree.Nodes[idx].Expanded := Value;
  N.Tree.Invalidate;
  TreeEnsure(N);
  ClampTreeScroll(N);
  TreeResetHover(N);
  if Notify then
    QueueEvent(NGL_EVT_TOGGLE, N, 0, 0, Id, Ord(Value), 0, 0, 0);
end;

procedure TreeExpandAncestors(N: TNode; Id: Integer);
var
  cur, idx, guard: Integer;
  changed: Boolean;
begin
  changed := False;
  cur := Id;
  guard := 0;
  while (cur >= 0) and (guard <= Length(N.Tree.Nodes)) do
  begin
    Inc(guard);
    idx := N.Tree.FindIndex(cur);
    if idx < 0 then Break;
    cur := N.Tree.Nodes[idx].ParentId;
    if cur < 0 then Break;
    idx := N.Tree.FindIndex(cur);
    if idx < 0 then Break;
    if not N.Tree.Nodes[idx].Expanded then
    begin
      N.Tree.Nodes[idx].Expanded := True;
      changed := True;
    end;
  end;
  if changed then
  begin
    N.Tree.Invalidate;
    TreeEnsure(N);
    TreeResetHover(N);
  end;
end;

procedure TreeSelect(N: TNode; Id: Integer; Notify: Boolean);
var
  old, idx, row, oldScroll: Integer;
begin
  if (N = nil) or (N.Kind <> nkTree) then Exit;
  TreeEnsure(N);
  old := N.Index;
  oldScroll := N.Tree.ScrollY;
  idx := N.Tree.FindIndex(Id);
  if idx < 0 then
    N.Index := -1
  else
  begin
    TreeExpandAncestors(N, Id);
    N.Index := Id;
    row := 0;
    while (row < Length(N.Tree.Rows)) and
          (N.Tree.Rows[row].NodeIndex <> idx) do Inc(row);
    if row < Length(N.Tree.Rows) then TreeScrollRowIntoView(N, row);
    if N.Tree.ScrollY <> oldScroll then TreeResetHover(N);
  end;
  if Notify and (old <> N.Index) then EmitValueChange(N, N.Index);
end;

procedure MarkTreeRemoved(TS: TTreeState; Id: Integer);
var
  I: Integer;
begin
  for I := 0 to High(TS.Nodes) do
    if (not TS.Nodes[I].Removed) and (TS.Nodes[I].ParentId = Id) then
    begin
      TS.Nodes[I].Removed := True;
      MarkTreeRemoved(TS, TS.Nodes[I].Id);
    end;
end;

procedure TreeRemoveSubtree(N: TNode; Id: Integer);
var
  idx, i, j: Integer;
begin
  if (N = nil) or (N.Kind <> nkTree) then Exit;
  TreeEnsure(N);
  idx := N.Tree.FindIndex(Id);
  if idx < 0 then Exit;
  N.Tree.Nodes[idx].Removed := True;
  MarkTreeRemoved(N.Tree, Id);
  j := 0;
  for i := 0 to High(N.Tree.Nodes) do
    if not N.Tree.Nodes[i].Removed then
    begin
      if i <> j then N.Tree.Nodes[j] := N.Tree.Nodes[i];
      Inc(j);
    end;
  SetLength(N.Tree.Nodes, j);
  N.Tree.Invalidate;
  TreeEnsure(N);
  if N.Index >= 0 then
    if N.Tree.FindIndex(N.Index) < 0 then N.Index := -1;
  ClampTreeScroll(N);
  TreeResetHover(N);
end;

procedure TreeClear(N: TNode);
begin
  if (N = nil) or (N.Kind <> nkTree) then Exit;
  if N.Tree = nil then N.Tree := TTreeState.Create;
  SetLength(N.Tree.Nodes, 0);
  SetLength(N.Tree.Rows, 0);
  N.Tree.NextId := 0;
  N.Tree.ScrollY := 0;
  N.Tree.Dirty := False;
  N.Index := -1;
  TreeResetHover(N);
end;

procedure TreeSetNodeText(N: TNode; Id: Integer; const Text: string);
var
  idx: Integer;
begin
  if (N = nil) or (N.Kind <> nkTree) then Exit;
  TreeEnsure(N);
  idx := N.Tree.FindIndex(Id);
  if idx >= 0 then N.Tree.Nodes[idx].Text := Text;
end;

function ClampInt(V, L, H: Integer): Integer; inline;
begin
  if V < L then Result := L
  else if V > H then Result := H
  else Result := V;
end;

function MinF(A, B: Single): Single; inline;
begin
  if A < B then Result := A else Result := B;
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
  EnsureLayouts;
  GX := 0; GY := 0;
  q := N;
  while q <> nil do
  begin
    Inc(GX, q.X);
    Inc(GY, q.Y);
    if (q.Parent <> nil) and IsScrollNode(q.Parent) then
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
  EnsureLayouts;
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
  if (N = nil) or (not IsScrollNode(N)) then Exit;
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
  Result := (N <> nil) and IsScrollNode(N) and (N.ScrollWidth > 0) and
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
  Result := N.ClipChildren or (IsScrollNode(N) and
    ((N.ScrollVMode = NGL_SCROLL_AUTO) or (N.ScrollHMode = NGL_SCROLL_AUTO)));
end;

procedure ClampScroll(N: TNode);
var
  mx, my: Integer;
begin
  if (N = nil) or (not IsScrollNode(N)) then Exit;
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
  if (N = nil) or (not IsScrollNode(N)) then Exit;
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
  if (N.Kind = nkPage) and (not PageIsActive(N)) then Exit;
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
  if IsScrollNode(N) and N.Enabled and N.ScrollInteractive then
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
  if (N.Kind = nkPage) and (not PageIsActive(N)) then Exit;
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

function Utf8ClampByte(const S: string; Pos: Integer): Integer;
begin
  if Pos < 0 then Pos := 0;
  if Pos > Length(S) then Pos := Length(S);
  while (Pos > 0) and (Pos < Length(S)) and
        ((Ord(S[Pos + 1]) and $C0) = $80) do
    Dec(Pos);
  Result := Pos;
end;

function Utf8IndexToByte(const S: string; Index: Integer): Integer;
var
  i, count: Integer;
begin
  if Index <= 0 then
    Exit(0);
  count := 0;
  Result := Length(S);
  for i := 1 to Length(S) do
    if (Ord(S[i]) and $C0) <> $80 then
    begin
      if count = Index then
        Exit(i - 1);
      Inc(count);
    end;
end;

function Utf8ByteToIndex(const S: string; BytePos: Integer): Integer;
var
  i, p: Integer;
begin
  p := Utf8ClampByte(S, BytePos);
  Result := 0;
  for i := 1 to p do
    if (Ord(S[i]) and $C0) <> $80 then Inc(Result);
end;

function Utf8TruncateBytes(const S: string; MaxBytes: Integer): string;
var
  n: Integer;
begin
  if MaxBytes <= 0 then
    Exit('');
  if Length(S) <= MaxBytes then
    Exit(S);
  n := MaxBytes;
  while (n > 0) and ((Ord(S[n + 1]) and $C0) = $80) do
    Dec(n);
  Result := Copy(S, 1, n);
end;

function ControlFontIndex(N: TNode): Integer; inline;
begin
  if HeadlessMode or (not ContextReady) then
    Result := -1
  else
    Result := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
end;

function MeasureControlText(N: TNode; Idx: Integer; const S: string): Single;
var
  factor: Single;
begin
  if Idx >= 0 then
    Result := TextWidth(Idx, S)
  else
  begin
    if (N.FontStyle and 1) <> 0 then factor := 0.60 else factor := 0.55;
    Result := Utf8Count(S) * Max(1, N.FontHeight) * factor;
  end;
end;

{ ---------- Memo: многострочная раскладка и прокрутка ---------- }

const
  MEMO_PAD = 6;
  MEMO_BAR = 12;

function MemoRowHeight(N: TNode; Idx: Integer): Integer;
begin
  if Idx >= 0 then
    Result := Max(Max(1, N.FontHeight) + 6, FontHeight(Idx) + 4)
  else
    Result := Max(1, N.FontHeight) + 6;
  if Result < 18 then Result := 18;
end;

procedure MemoBuildLines(N: TNode; Idx, WrapW: Integer; Wrap: Boolean;
  out ContentW: Integer);
var
  src: TStringList;
  s, line, cur: string;
  i, k: Integer;
  w: Single;

  procedure AddLine(const Value: string);
  begin
    N.MemoLines.Add(Value);
  end;

  procedure WrapOne(const TextLine: string);
  var
    p, q, brk: Integer;
    ch, candidate, tail: string;
  begin
    if (not Wrap) or (WrapW <= 0) or (TextLine = '') then
    begin
      AddLine(TextLine);
      Exit;
    end;
    cur := '';
    brk := 0;
    p := 1;
    while p <= Length(TextLine) do
    begin
      q := p + 1;
      while (q <= Length(TextLine)) and
            ((Ord(TextLine[q]) and $C0) = $80) do
        Inc(q);
      ch := Copy(TextLine, p, q - p);
      candidate := cur + ch;
      if (cur <> '') and (MeasureControlText(N, Idx, candidate) > WrapW) then
      begin
        if brk > 0 then
        begin
          AddLine(TrimRight(Copy(cur, 1, brk - 1)));
          tail := Copy(cur, brk + 1, MaxInt);
          cur := tail;
          brk := 0;
          Continue;
        end;
        AddLine(cur);
        cur := '';
        brk := 0;
        Continue;
      end;
      cur := candidate;
      if ch = ' ' then brk := Length(cur);
      p := q;
    end;
    AddLine(cur);
  end;

begin
  if N.MemoLines = nil then N.MemoLines := TStringList.Create;
  N.MemoLines.Clear;
  src := TStringList.Create;
  try
    if N.Text <> '' then
    begin
      s := N.Text;
      line := '';
      for i := 1 to Length(s) do
      begin
        if s[i] = #10 then
        begin
          if (Length(line) > 0) and (line[Length(line)] = #13) then
            Delete(line, Length(line), 1);
          src.Add(line);
          line := '';
        end
        else
          line := line + s[i];
      end;
      if (Length(line) > 0) and (line[Length(line)] = #13) then
        Delete(line, Length(line), 1);
      src.Add(line);
    end
    else
      src.Add('');
    for k := 0 to src.Count - 1 do
      WrapOne(src[k]);
  finally
    src.Free;
  end;
  ContentW := 0;
  for k := 0 to N.MemoLines.Count - 1 do
  begin
    w := MeasureControlText(N, Idx, N.MemoLines[k]);
    if w > ContentW then ContentW := Ceil(w);
  end;
end;

function MemoMaxX(N: TNode): Integer; inline;
begin
  if (N <> nil) and (N.Kind = nkMemo) and N.MemoBarH then
    Result := Max(0, N.MemoContentW - N.MemoViewW)
  else
    Result := 0;
end;

function MemoMaxY(N: TNode): Integer; inline;
begin
  if (N <> nil) and (N.Kind = nkMemo) and N.MemoBarV then
    Result := Max(0, N.MemoContentH - N.MemoViewH)
  else
    Result := 0;
end;

procedure ClampMemoScroll(N: TNode);
var
  mx, my: Integer;
begin
  if (N = nil) or (N.Kind <> nkMemo) then Exit;
  mx := MemoMaxX(N);
  my := MemoMaxY(N);
  if N.MemoScrollX < 0 then N.MemoScrollX := 0;
  if N.MemoScrollX > mx then N.MemoScrollX := mx;
  if N.MemoScrollY < 0 then N.MemoScrollY := 0;
  if N.MemoScrollY > my then N.MemoScrollY := my;
end;

procedure LayoutMemo(N: TNode);
var
  idx, innerW, innerH, availW, viewH, contentW, lineCount: Integer;
  wrap: Boolean;
begin
  if (N = nil) or (N.Kind <> nkMemo) or (not N.MemoDirty) then Exit;
  N.MemoDirty := False;
  if N.MemoLines = nil then N.MemoLines := TStringList.Create;
  idx := ControlFontIndex(N);
  innerW := Max(0, N.W - 2 * MEMO_PAD);
  innerH := Max(0, N.H - 2 * MEMO_PAD);
  wrap := N.FlowAutowrap;
  N.MemoBarV := False;
  N.MemoBarH := False;
  availW := innerW;
  viewH := innerH;
  MemoBuildLines(N, idx, availW, wrap, contentW);
  lineCount := N.MemoLines.Count;
  if (N.ScrollVMode = NGL_SCROLL_AUTO) and (lineCount * MemoRowHeight(N, idx) > innerH) then
  begin
    N.MemoBarV := True;
    availW := Max(0, innerW - MEMO_BAR);
    MemoBuildLines(N, idx, availW, wrap, contentW);
    lineCount := N.MemoLines.Count;
  end;
  if (not wrap) and (N.ScrollHMode = NGL_SCROLL_AUTO) and (contentW > availW) then
    N.MemoBarH := True;
  if N.MemoBarH then
    viewH := Max(0, innerH - MEMO_BAR);
  if (N.ScrollVMode = NGL_SCROLL_AUTO) and (not N.MemoBarV) and
     (lineCount * MemoRowHeight(N, idx) > viewH) then
  begin
    N.MemoBarV := True;
    availW := Max(0, innerW - MEMO_BAR);
    MemoBuildLines(N, idx, availW, wrap, contentW);
    lineCount := N.MemoLines.Count;
  end;
  N.MemoViewW := availW;
  N.MemoViewH := viewH;
  N.MemoContentW := Max(contentW, availW);
  N.MemoContentH := lineCount * MemoRowHeight(N, idx);
  ClampMemoScroll(N);
end;

{ ---------- Pages ---------- }

function PageOrdinal(N: TNode): Integer;
var
  i: Integer;
begin
  Result := -1;
  if (N = nil) or (N.Parent = nil) then Exit;
  for i := 0 to N.Parent.Children.Count - 1 do
    if TNode(N.Parent.Children[i]) = N then Exit(i);
end;

function PageIsActive(N: TNode): Boolean;
begin
  Result := True;
  if (N = nil) or (N.Kind <> nkPage) or (N.Parent = nil) or
     (N.Parent.Kind <> nkPages) then Exit;
  Result := N.Parent.Index = PageOrdinal(N);
end;

function PagesTabHeight(N: TNode): Integer;
begin
  Result := Max(Max(1, N.FontHeight) + 12, 28);
end;

function PagesTabWidth(N: TNode; Page: TNode; Idx: Integer): Integer;
begin
  Result := Ceil(MeasureControlText(N, Idx, Page.Text)) + 24;
  if Result < 48 then Result := 48;
  if Result > 240 then Result := 240;
end;

procedure NormalizePages(N: TNode);
var
  i, count, from: Integer;
  c: TNode;
  found: Boolean;
begin
  if (N = nil) or (N.Kind <> nkPages) then Exit;
  count := N.Children.Count;
  if count = 0 then begin N.Index := -1; Exit; end;
  if (N.Index >= 0) and (N.Index < count) then
  begin
    c := TNode(N.Children[N.Index]);
    if (c.Kind = nkPage) and c.Visible then Exit;
  end;
  found := False;
  if N.Index < 0 then from := 0 else from := N.Index;
  for i := from to count - 1 do
  begin
    c := TNode(N.Children[i]);
    if (c.Kind = nkPage) and c.Visible then
    begin
      N.Index := i;
      found := True;
      Break;
    end;
  end;
  if not found then
  begin
    if from > count - 1 then from := count - 1;
    for i := from downto 0 do
    begin
      c := TNode(N.Children[i]);
      if (c.Kind = nkPage) and c.Visible then
      begin
        N.Index := i;
        found := True;
        Break;
      end;
    end;
  end;
  if not found then N.Index := -1;
end;

procedure LayoutPages(N: TNode);
var
  i, tabH: Integer;
  c: TNode;
begin
  if (N = nil) or (N.Kind <> nkPages) then Exit;
  NormalizePages(N);
  if N.TabsVisible then tabH := PagesTabHeight(N) else tabH := 0;
  for i := 0 to N.Children.Count - 1 do
  begin
    c := TNode(N.Children[i]);
    if c.Kind <> nkPage then Continue;
    c.X := 0;
    c.Y := tabH;
    c.W := N.W;
    c.H := Max(0, N.H - tabH);
  end;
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

function EditDisplayText(E: TNode): string;
begin
  if E.PasswordChar <> 0 then
    Result := MakeBullets(Utf8Count(E.Text))
  else
    Result := E.Text;
end;

function EditPrefixText(E: TNode; BytePos: Integer): string;
var
  p: Integer;
begin
  p := Utf8ClampByte(E.Text, BytePos);
  if E.PasswordChar <> 0 then
    Result := MakeBullets(Utf8Count(Copy(E.Text, 1, p)))
  else
    Result := Copy(E.Text, 1, p);
end;

function EditFontIndex(E: TNode): Integer; inline;
begin
  Result := ControlFontIndex(E);
end;

function EditMeasure(E: TNode; Idx: Integer; const S: string): Single;
begin
  Result := MeasureControlText(E, Idx, S);
end;

function EditStartX(E: TNode; Idx, AX: Integer): Integer;
var
  tw: Integer;
begin
  tw := Round(EditMeasure(E, Idx, EditDisplayText(E)));
  case E.Align of
    1: Result := AX + (E.W - tw) div 2;
    2: Result := AX + E.W - 4 - tw;
  else
    Result := AX + 4;
  end;
end;

function EditPrefixX(E: TNode; Idx, AX, BytePos: Integer): Integer;
begin
  Result := EditStartX(E, Idx, AX) +
    Round(EditMeasure(E, Idx, EditPrefixText(E, BytePos)));
end;

function EditHitPos(N: TNode; LocalX: Integer): Integer;
var
  idx, p, q, startX, x0, x1: Integer;
begin
  Result := 0;
  if (N = nil) or (N.Kind <> nkEdit) then Exit;
  if Length(N.Text) = 0 then Exit;
  idx := EditFontIndex(N);
  startX := EditStartX(N, idx, 0);
  if LocalX <= startX then Exit(0);
  p := 0;
  x0 := startX + Round(EditMeasure(N, idx, EditPrefixText(N, 0)));
  while p < Length(N.Text) do
  begin
    q := Utf8Next(N.Text, p);
    x1 := startX + Round(EditMeasure(N, idx, EditPrefixText(N, q)));
    if LocalX * 2 < x0 + x1 then
      Exit(p);
    p := q;
    x0 := x1;
  end;
  Result := Length(N.Text);
end;

function NglClipboardGetText: string;
begin
  if HeadlessMode then
    Result := HeadlessClipboard
  else
    Result := ClipboardGetText;
end;

function NglClipboardSetText(const S: string): Boolean;
begin
  if HeadlessMode then
  begin
    HeadlessClipboard := S;
    Result := True;
  end
  else
    Result := ClipboardSetText(S);
end;

function EditSelBounds(E: TNode; out AByte, BByte: Integer): Boolean;
var
  a, b: Integer;
begin
  Result := False;
  AByte := 0; BByte := 0;
  if (E = nil) or (E.Kind <> nkEdit) or (E.SelAnchor < 0) then Exit;
  a := Utf8ClampByte(E.Text, E.SelAnchor);
  b := Utf8ClampByte(E.Text, E.Cursor);
  if a = b then Exit;
  if a < b then
  begin
    AByte := a; BByte := b;
  end
  else
  begin
    AByte := b; BByte := a;
  end;
  Result := True;
end;

procedure EditClearSel(E: TNode);
begin
  if E <> nil then E.SelAnchor := -1;
end;

function EditReplaceRange(E: TNode; AByte, BByte: Integer;
  const Ins: string): Boolean;
var
  oldText, prefix, suffix, insPart, newText: string;
  a, b, room, newCursor, tmp: Integer;
begin
  Result := False;
  if (E = nil) or (E.Kind <> nkEdit) then Exit;
  oldText := E.Text;
  a := Utf8ClampByte(oldText, AByte);
  b := Utf8ClampByte(oldText, BByte);
  if a > b then
  begin
    tmp := a; a := b; b := tmp;
  end;
  prefix := Copy(oldText, 1, a);
  suffix := Copy(oldText, b + 1, MaxInt);
  room := 120 - (Length(oldText) - (b - a));
  if room < 0 then room := 0;
  insPart := Utf8TruncateBytes(Ins, room);
  newText := prefix + insPart + suffix;
  if Length(newText) > 120 then
    newText := Utf8TruncateBytes(newText, 120);
  newCursor := a + Length(insPart);
  if newCursor > Length(newText) then newCursor := Length(newText);
  newCursor := Utf8ClampByte(newText, newCursor);
  Result := newText <> oldText;
  E.Text := newText;
  E.Cursor := newCursor;
  E.SelAnchor := -1;
  CaretEpoch := GetTickCount64;
  RenderRequested := True;
  if Result then
    EmitChange(E);
end;

procedure EditInsert(E: TNode; const Ins: string);
var
  a, b: Integer;
begin
  if (E = nil) or (E.Kind <> nkEdit) then Exit;
  if not EditSelBounds(E, a, b) then
  begin
    a := Utf8ClampByte(E.Text, E.Cursor);
    b := a;
  end;
  EditReplaceRange(E, a, b, Ins);
end;

procedure EditMoveCaret(E: TNode; NewBytePos: Integer; Extend: Boolean);
var
  p: Integer;
begin
  if (E = nil) or (E.Kind <> nkEdit) then Exit;
  p := Utf8ClampByte(E.Text, NewBytePos);
  if Extend then
  begin
    if E.SelAnchor < 0 then
      E.SelAnchor := Utf8ClampByte(E.Text, E.Cursor);
    E.Cursor := p;
  end
  else
  begin
    E.Cursor := p;
    E.SelAnchor := -1;
  end;
  CaretEpoch := GetTickCount64;
  RenderRequested := True;
end;

procedure EditSelectAll(E: TNode);
begin
  if (E = nil) or (E.Kind <> nkEdit) then Exit;
  E.SelAnchor := 0;
  E.Cursor := Length(E.Text);
  CaretEpoch := GetTickCount64;
  RenderRequested := True;
end;

function SanitizeEditInsert(const S: string): string;
var
  i, n, b, b2, b3, b4: Integer;
begin
  Result := '';
  n := Length(S);
  i := 1;
  while i <= n do
  begin
    if Length(Result) >= 120 then
      Break;
    b := Ord(S[i]);
    if b < $80 then
    begin
      if b = 13 then
      begin
        Result := Result + ' ';
        if (i < n) and (Ord(S[i + 1]) = 10) then Inc(i);
      end
      else if (b = 10) or (b = 9) then
        Result := Result + ' '
      else if (b >= 32) and (b <> 127) then
        Result := Result + S[i];
      Inc(i);
    end
    else if (b >= $C2) and (b <= $DF) then
    begin
      if (i + 1 <= n) and ((Ord(S[i + 1]) and $C0) = $80) then
      begin
        Result := Result + Copy(S, i, 2);
        Inc(i, 2);
      end
      else
        Inc(i);
    end
    else if (b >= $E0) and (b <= $EF) then
    begin
      if i + 2 <= n then
      begin
        b2 := Ord(S[i + 1]);
        b3 := Ord(S[i + 2]);
        if ((b2 and $C0) = $80) and ((b3 and $C0) = $80) and
           not ((b = $E0) and (b2 < $A0)) and
           not ((b = $ED) and (b2 >= $A0)) then
        begin
          Result := Result + Copy(S, i, 3);
          Inc(i, 3);
          Continue;
        end;
      end;
      Inc(i);
    end
    else if (b >= $F0) and (b <= $F4) then
    begin
      if i + 3 <= n then
      begin
        b2 := Ord(S[i + 1]);
        b3 := Ord(S[i + 2]);
        b4 := Ord(S[i + 3]);
        if ((b2 and $C0) = $80) and ((b3 and $C0) = $80) and
           ((b4 and $C0) = $80) and
           not ((b = $F0) and (b2 < $90)) and
           not ((b = $F4) and (b2 >= $90)) then
        begin
          { non-BMP (4 байта) пропускается, как и при вводе }
          Inc(i, 4);
          Continue;
        end;
      end;
      Inc(i);
    end
    else
      Inc(i);
  end;
  Result := Utf8TruncateBytes(Result, 120);
end;

function EditCopy(E: TNode): Boolean;
var
  a, b: Integer;
  s: string;
begin
  Result := False;
  if (E = nil) or (E.Kind <> nkEdit) then Exit;
  if E.PasswordChar <> 0 then Exit;
  if not EditSelBounds(E, a, b) then Exit;
  s := Copy(E.Text, a + 1, b - a);
  if s = '' then Exit;
  Result := NglClipboardSetText(s);
end;

function EditCut(E: TNode): Boolean;
var
  a, b: Integer;
begin
  Result := False;
  if (E = nil) or (E.Kind <> nkEdit) then Exit;
  if E.PasswordChar <> 0 then Exit;
  if not EditSelBounds(E, a, b) then Exit;
  if not EditCopy(E) then Exit;
  Result := EditReplaceRange(E, a, b, '');
end;

function EditPaste(E: TNode): Boolean;
var
  raw, s: string;
  a, b: Integer;
begin
  Result := False;
  if (E = nil) or (E.Kind <> nkEdit) then Exit;
  raw := NglClipboardGetText;
  s := SanitizeEditInsert(raw);
  if s = '' then Exit;
  if not EditSelBounds(E, a, b) then
  begin
    a := Utf8ClampByte(E.Text, E.Cursor);
    b := a;
  end;
  Result := EditReplaceRange(E, a, b, s);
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
  c, len, a, b: Integer;
  shiftDown, ctrlDown, altDown: Boolean;
begin
  if (E = nil) or (E.Kind <> nkEdit) or (not E.Enabled) then Exit;
  shiftDown := (Shift and 1) <> 0;
  ctrlDown := (Shift and 2) <> 0;
  altDown := (Shift and 4) <> 0;
  if altDown then Exit;
  if ctrlDown then
  begin
    case VK of
      65: EditSelectAll(E);  // Ctrl+A
      67: EditCopy(E);       // Ctrl+C
      88: EditCut(E);        // Ctrl+X
      86: EditPaste(E);      // Ctrl+V
    end;
    Exit;
  end;
  c := Utf8ClampByte(E.Text, E.Cursor);
  len := Length(E.Text);
  case VK of
    8: begin // Backspace
      if EditSelBounds(E, a, b) then
        EditReplaceRange(E, a, b, '')
      else if c > 0 then
        EditReplaceRange(E, Utf8Prev(E.Text, c), c, '');
    end;
    46: begin // Delete
      if EditSelBounds(E, a, b) then
        EditReplaceRange(E, a, b, '')
      else if c < len then
        EditReplaceRange(E, c, Utf8Next(E.Text, c), '');
    end;
    37: EditMoveCaret(E, Utf8Prev(E.Text, c), shiftDown); // Left
    39: EditMoveCaret(E, Utf8Next(E.Text, c), shiftDown); // Right
    36: EditMoveCaret(E, 0, shiftDown);                   // Home
    35: EditMoveCaret(E, len, shiftDown);                 // End
  end;
end;

procedure SliderSetFromPointer(N: TNode; GX, GY: Integer);
var
  nx, ny, lx, ly, v, old, denom: Integer;
begin
  if (N = nil) or (N.Kind <> nkSlider) or (not N.Enabled) then Exit;
  GlobalTopLeft(N, nx, ny);
  lx := GX - nx; ly := GY - ny;
  if N.Vertical then
  begin
    denom := Max(1, N.H - 1);
    v := Round((denom - ClampInt(ly, 0, denom)) * 100 / denom);
  end
  else
  begin
    denom := Max(1, N.W - 1);
    v := Round(ClampInt(lx, 0, denom) * 100 / denom);
  end;
  if v < 0 then v := 0;
  if v > 100 then v := 100;
  old := N.Value;
  N.Value := v;
  if old <> v then
    EmitValueChange(N, v);
end;

procedure MemoSetScroll(N: TNode; AX, AY: Integer);
begin
  if (N = nil) or (N.Kind <> nkMemo) then Exit;
  N.MemoScrollX := AX;
  N.MemoScrollY := AY;
  ClampMemoScroll(N);
end;

procedure CloseCombo;
begin
  OpenCombo := nil;
  ComboHoverRow := -1;
  ComboScroll := 0;
  ComboDrag := False;
end;

procedure ComboPopupRect(N: TNode; out R: TRectI);
var
  gx, gy, winW, winH, w, maxH, contentH, rowH, count: Integer;
  below, above, h, y, x: Integer;
begin
  R := RectMake(0, 0, 0, 0);
  if (N = nil) or (WindowNode = nil) then Exit;
  winW := WindowNode.W;
  winH := WindowNode.H;
  if (winW <= 0) or (winH <= 0) then Exit;
  GlobalTopLeft(N, gx, gy);
  count := 0;
  if N.Lines <> nil then count := N.Lines.Count;
  if count <= 0 then Exit;
  rowH := ListRowHeight(N);
  w := Max(120, N.W);
  if w > winW then w := winW;
  x := ClampInt(gx, 0, Max(0, winW - w));
  contentH := count * rowH + 2;
  maxH := Min(contentH, 240);
  below := winH - (gy + N.H) - 2;
  above := gy - 2;
  if (maxH > below) and (above > below) then
  begin
    h := Min(maxH, Max(above, rowH + 2));
    y := gy - h - 2;
  end
  else
  begin
    h := Min(maxH, Max(below, rowH + 2));
    y := gy + N.H + 2;
  end;
  if h > winH then h := winH;
  if h < 1 then h := 1;
  if y < 0 then y := 0;
  if y + h > winH then y := Max(0, winH - h);
  R := RectMake(x, y, x + w, y + h);
end;

function ComboMaxScroll(N: TNode): Integer;
var
  r: TRectI;
  iH: Integer;
begin
  Result := 0;
  if (N = nil) or (N.Lines = nil) then Exit;
  ComboPopupRect(N, r);
  iH := Max(0, r.B - r.T - 2);
  Result := Max(0, N.Lines.Count * ListRowHeight(N) - iH);
end;

procedure ComboEnsureVisible(N: TNode; Row: Integer);
var
  r: TRectI;
  iH, top, bottom: Integer;
begin
  if (N = nil) or (Row < 0) then Exit;
  ComboPopupRect(N, r);
  iH := Max(0, r.B - r.T - 2);
  top := Row * ListRowHeight(N);
  bottom := top + ListRowHeight(N);
  if top < ComboScroll then ComboScroll := top;
  if bottom > ComboScroll + iH then ComboScroll := bottom - iH;
  ComboScroll := ClampInt(ComboScroll, 0, ComboMaxScroll(N));
end;

procedure ComboOpenFor(N: TNode);
begin
  if (N = nil) or (N.Kind <> nkComboBox) or (not N.Enabled) or
     (N.Lines = nil) or (N.Lines.Count = 0) then Exit;
  CloseCombo;
  OpenCombo := N;
  ComboHoverRow := -1;
  ComboScroll := 0;
  if N.Index >= 0 then ComboEnsureVisible(N, N.Index);
end;

procedure ComboSyncText(N: TNode);
begin
  if (N = nil) or (N.Kind <> nkComboBox) then Exit;
  if (N.Lines <> nil) and (N.Index >= 0) and (N.Index < N.Lines.Count) then
    N.Text := N.Lines[N.Index]
  else
    N.Text := '';
end;

procedure ComboSetIndex(N: TNode; Value: Integer; Notify: Boolean);
var
  old: Integer;
begin
  if (N = nil) or (N.Kind <> nkComboBox) then Exit;
  old := N.Index;
  if N.Lines = nil then
    N.Index := -1
  else
    N.Index := ClampInt(Value, -1, N.Lines.Count - 1);
  ComboSyncText(N);
  if (OpenCombo = N) and (N.Index >= 0) then
    ComboEnsureVisible(N, N.Index);
  if Notify and (old <> N.Index) then
    EmitValueChange(N, N.Index);
end;

procedure ComboSetText(N: TNode; const Value: string);
var
  i, found: Integer;
begin
  if (N = nil) or (N.Kind <> nkComboBox) then Exit;
  found := -1;
  if N.Lines <> nil then
    for i := 0 to N.Lines.Count - 1 do
      if N.Lines[i] = Value then begin found := i; Break; end;
  ComboSetIndex(N, found, False);
end;

function ComboRowAt(N: TNode; PX, PY: Integer; out Row: Integer): Boolean;
var
  r: TRectI;
  lx, ly, contentRight: Integer;
begin
  Result := False;
  Row := -1;
  if N = nil then Exit;
  ComboPopupRect(N, r);
  if not PointInRect(r, PX, PY) then Exit;
  lx := PX - r.L;
  ly := PY - r.T;
  contentRight := r.R - r.L - 1;
  if ComboMaxScroll(N) > 0 then Dec(contentRight, 10);
  if (lx < 1) or (lx >= contentRight) or (ly < 1) or (ly >= r.B - r.T - 1) then Exit;
  Row := (ly - 1 + ComboScroll) div ListRowHeight(N);
  if (Row >= 0) and (N.Lines <> nil) and (Row < N.Lines.Count) then
    Result := True
  else
    Row := -1;
end;

function ComboBarAt(N: TNode; PX, PY: Integer): Boolean;
var
  r: TRectI;
  lx, ly: Integer;
begin
  Result := False;
  if (N = nil) or (ComboMaxScroll(N) <= 0) then Exit;
  ComboPopupRect(N, r);
  if not PointInRect(r, PX, PY) then Exit;
  lx := PX - r.L;
  ly := PY - r.T;
  Result := (lx >= r.R - r.L - 11) and (lx < r.R - r.L - 1) and
    (ly >= 1) and (ly < r.B - r.T - 1);
end;

procedure ComboDragScroll(N: TNode; PX, PY: Integer);
var
  r: TRectI;
  iH, thumbLen, travel, localY: Integer;
begin
  if (N = nil) or (not ComboDrag) then Exit;
  ComboPopupRect(N, r);
  iH := Max(1, r.B - r.T - 2);
  thumbLen := Round(Int64(iH) * iH / Max(1, N.Lines.Count * ListRowHeight(N)));
  if thumbLen < 20 then thumbLen := 20;
  if thumbLen > iH then thumbLen := iH;
  travel := Max(1, iH - thumbLen);
  localY := PY - (r.T + 1) - ComboDragGrab;
  ComboScroll := Round(Int64(ClampInt(localY, 0, travel)) *
    ComboMaxScroll(N) / travel);
  ComboScroll := ClampInt(ComboScroll, 0, ComboMaxScroll(N));
end;

function PagesTabAt(N: TNode; PX, PY: Integer): Integer;
var
  nr: TRectI;
  lx, ly, tabH, i, x, w, rem, idx: Integer;
  c: TNode;
begin
  Result := -1;
  if (N = nil) or (N.Kind <> nkPages) then Exit;
  if not N.TabsVisible then Exit;
  nr := NodeGlobalRect(N);
  lx := PX - nr.L;
  ly := PY - nr.T;
  tabH := PagesTabHeight(N);
  if (ly < 0) or (ly >= tabH) or (lx < 1) or (lx >= N.W) then Exit;
  idx := ControlFontIndex(N);
  x := 1;
  for i := 0 to N.Children.Count - 1 do
  begin
    c := TNode(N.Children[i]);
    if (c.Kind <> nkPage) or (not c.Visible) then Continue;
    rem := N.W - x;
    if rem <= 0 then Break;
    w := PagesTabWidth(N, c, idx);
    if w > rem then w := rem;
    if (lx >= x) and (lx < x + w) then Exit(i);
    x := x + w;
  end;
end;

procedure PagesSelect(N: TNode; Idx: Integer; Notify: Boolean);
var
  old: Integer;
  c: TNode;
begin
  if (N = nil) or (N.Kind <> nkPages) then Exit;
  if (OpenCombo <> nil) and IsInside(OpenCombo, N) then CloseCombo;
  old := N.Index;
  if (Idx >= 0) and (Idx < N.Children.Count) then
  begin
    c := TNode(N.Children[Idx]);
    if (c.Kind = nkPage) and c.Visible then N.Index := Idx;
  end;
  if (N.Index < 0) or (N.Index >= N.Children.Count) then N.Index := -1;
  LayoutDirty := True;
  if Notify and (old <> N.Index) then
  begin
    EmitValueChange(N, N.Index);
    if (N.Index >= 0) and (N.Index < N.Children.Count) then
    begin
      c := TNode(N.Children[N.Index]);
      if c.Kind = nkPage then EmitValueChange(c, N.Index);
    end;
  end;
end;

function MemoBarAt(N: TNode; PX, PY: Integer; out Axis: Integer): Boolean;
var
  nr: TRectI;
  lx, ly: Integer;
begin
  Result := False; Axis := -1;
  if (N = nil) or (N.Kind <> nkMemo) then Exit;
  nr := NodeGlobalRect(N);
  lx := PX - nr.L;
  ly := PY - nr.T;
  if N.MemoBarV and (lx >= N.W - MEMO_PAD - MEMO_BAR) and (lx < N.W - MEMO_PAD) and
     (ly >= MEMO_PAD) and (ly < MEMO_PAD + N.MemoViewH) then
  begin
    Result := True; Axis := NGL_SCROLL_VERTICAL; Exit;
  end;
  if N.MemoBarH and (ly >= N.H - MEMO_PAD - MEMO_BAR) and (ly < N.H - MEMO_PAD) and
     (lx >= MEMO_PAD) and (lx < MEMO_PAD + N.MemoViewW) then
  begin
    Result := True; Axis := NGL_SCROLL_HORIZONTAL;
  end;
end;

procedure MemoDragTo(N: TNode; PX, PY: Integer);
var
  nr: TRectI;
  len, travel, pos: Integer;
  mx, my: Integer;
begin
  if (N = nil) or (MemoDragNode <> N) then Exit;
  nr := NodeGlobalRect(N);
  if MemoDragAxis = NGL_SCROLL_VERTICAL then
  begin
    len := N.MemoViewH;
    if len <= 0 then Exit;
    my := MemoMaxY(N);
    travel := Max(1, len - MemoDragLen);
    pos := (PY - nr.T - MEMO_PAD) - MemoDragGrab;
    N.MemoScrollY := Round(Int64(ClampInt(pos, 0, travel)) * my / travel);
    ClampMemoScroll(N);
  end
  else
  begin
    len := N.MemoViewW;
    if len <= 0 then Exit;
    mx := MemoMaxX(N);
    travel := Max(1, len - MemoDragLen);
    pos := (PX - nr.L - MEMO_PAD) - MemoDragGrab;
    N.MemoScrollX := Round(Int64(ClampInt(pos, 0, travel)) * mx / travel);
    ClampMemoScroll(N);
  end;
end;

procedure MemoBeginDrag(N: TNode; Axis, PX, PY: Integer);
var
  nr: TRectI;
  len, thumbLen: Integer;
begin
  if (N = nil) or (N.Kind <> nkMemo) then Exit;
  nr := NodeGlobalRect(N);
  if Axis = NGL_SCROLL_VERTICAL then
  begin
    len := N.MemoViewH;
    thumbLen := Round(Int64(len) * len / Max(1, N.MemoContentH));
  end
  else
  begin
    len := N.MemoViewW;
    thumbLen := Round(Int64(len) * len / Max(1, N.MemoContentW));
  end;
  if thumbLen < 24 then thumbLen := 24;
  if thumbLen > len then thumbLen := len;
  MemoDragNode := N;
  MemoDragAxis := Axis;
  MemoDragLen := Max(1, thumbLen);
  if Axis = NGL_SCROLL_VERTICAL then
  begin
    len := Max(1, len - MemoDragLen);
    if MemoMaxY(N) > 0 then
      thumbLen := Round(Int64(len) * N.MemoScrollY / MemoMaxY(N))
    else thumbLen := 0;
    MemoDragGrab := (PY - nr.T - MEMO_PAD) - thumbLen;
  end
  else
  begin
    len := Max(1, len - MemoDragLen);
    if MemoMaxX(N) > 0 then
      thumbLen := Round(Int64(len) * N.MemoScrollX / MemoMaxX(N))
    else thumbLen := 0;
    MemoDragGrab := (PX - nr.L - MEMO_PAD) - thumbLen;
  end;
end;

procedure ValidateComboOverlay;
begin
  if OpenCombo = nil then Exit;
  if (OpenCombo.Kind <> nkComboBox) or (not OpenCombo.Enabled) or
     (not OpenCombo.Visible) or (OpenCombo.Lines = nil) or
     (OpenCombo.Lines.Count = 0) then
    CloseCombo;
end;

procedure ProcessRawEvents;
var
  raw: TInputEvent;
  gpX, gpY, nx, ny, btn, code, row, editPos: Integer;
  target: TNode;
  saxis, thumbPos, thumbLen, travel, lx, ly, step: Integer;
  same, consumed: Boolean;
  wt, cur: TNode;
  pr: TRectI;
begin
  EnsureLayouts;
  ValidateComboOverlay;
  while PollEvent(raw) do
  begin
    case raw.Kind of
      evMouseMove:
        begin
          gpX := raw.X; gpY := raw.Y;
          if OpenCombo <> nil then
          begin
            if ComboDrag then
              ComboDragScroll(OpenCombo, gpX, gpY);
            if ComboRowAt(OpenCombo, gpX, gpY, row) then
              ComboHoverRow := row
            else
              ComboHoverRow := -1;
            Continue;
          end;
          if EditDragNode <> nil then
          begin
            GlobalTopLeft(EditDragNode, nx, ny);
            EditMoveCaret(EditDragNode, EditHitPos(EditDragNode, gpX - nx), True);
            if PressedNode = EditDragNode then
            begin
              if Abs(gpX - PressX) + Abs(gpY - PressY) > 4 then Moved := True;
              QueueEvent(NGL_EVT_MOUSE_MOVE, EditDragNode, gpX - nx, gpY - ny, 0, 0, 0, raw.Shift, 0);
            end;
            Continue;
          end;
          if MemoDragNode <> nil then
          begin
            MemoDragTo(MemoDragNode, gpX, gpY);
            Continue;
          end;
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
          else if SliderDragNode <> nil then
          begin
            SliderSetFromPointer(SliderDragNode, gpX, gpY);
            GlobalTopLeft(SliderDragNode, nx, ny);
            QueueEvent(NGL_EVT_MOUSE_MOVE, SliderDragNode, gpX - nx, gpY - ny, 0, 0, 0, raw.Shift, 0);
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
              if target.Kind = nkListBox then
              begin
                HoveredTreeNode := nil;
                HoveredTreeId := -1;
                HoveredListNode := target;
                HoveredListRow := ListRowAt(target, gpX - nx, gpY - ny);
              end
              else if target.Kind = nkTree then
              begin
                HoveredListNode := nil;
                HoveredListRow := -1;
                HoveredTreeNode := target;
                HoveredTreeId := -1;
                if TreeRowAt(target, gpX - nx, gpY - ny) >= 0 then
                  HoveredTreeId := TreeRowId(target,
                    TreeRowAt(target, gpX - nx, gpY - ny));
              end
              else begin
                HoveredListNode := nil;
                HoveredListRow := -1;
                HoveredTreeNode := nil;
                HoveredTreeId := -1;
              end;
              QueueEvent(NGL_EVT_MOUSE_MOVE, target, gpX - nx, gpY - ny, 0, 0, 0, raw.Shift, 0);
            end
            else begin
              HoveredListNode := nil;
              HoveredListRow := -1;
              HoveredTreeNode := nil;
              HoveredTreeId := -1;
            end;
          end;
        end;
      evMouseDown:
        begin
          gpX := raw.X; gpY := raw.Y;
          if OpenCombo <> nil then
          begin
            if PointInRect(NodeGlobalRect(OpenCombo), gpX, gpY) then
            begin
              CloseCombo;
              Continue;
            end;
            if ComboBarAt(OpenCombo, gpX, gpY) then
            begin
              ComboDrag := True;
              ComboDragGrab := 8;
              ComboDragScroll(OpenCombo, gpX, gpY);
              Continue;
            end;
            if ComboRowAt(OpenCombo, gpX, gpY, row) then
            begin
              ComboSetIndex(OpenCombo, row, True);
              CloseCombo;
              Continue;
            end;
            CloseCombo;
            Continue;
          end;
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
            if (target <> nil) and (target.Kind = nkMemo) and
               MemoBarAt(target, gpX, gpY, saxis) then
            begin
              MemoBeginDrag(target, saxis, gpX, gpY);
              Continue;
            end;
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
              GlobalTopLeft(target, nx, ny);
              editPos := EditHitPos(target, gpX - nx);
              if (raw.Shift and 1) <> 0 then
                EditMoveCaret(target, editPos, True)
              else
              begin
                target.SelAnchor := editPos;
                target.Cursor := editPos;
                CaretEpoch := GetTickCount64;
                RenderRequested := True;
              end;
              EditDragNode := target;
            end
            else
              SetFocusNode(nil);
            if target <> nil then
            begin
              if target.Kind = nkSlider then
              begin
                SliderDragNode := target;
                SliderSetFromPointer(target, gpX, gpY);
              end
              else if target.Kind = nkListBox then
              begin
                GlobalTopLeft(target, nx, ny);
                row := ListRowAt(target, gpX - nx, gpY - ny);
                if row >= 0 then
                  ListSelect(target, row, True);
              end
              else if target.Kind = nkTree then
              begin
                GlobalTopLeft(target, nx, ny);
                row := TreeRowAt(target, gpX - nx, gpY - ny);
                if row >= 0 then
                begin
                  if TreeDisclosureAt(target, row, gpX - nx) then
                    TreeSetExpanded(target, TreeRowId(target, row),
                      not target.Tree.Nodes[target.Tree.Rows[row].NodeIndex].Expanded, True)
                  else
                    TreeSelect(target, TreeRowId(target, row), True);
                end;
              end
              else if target.Kind = nkPages then
              begin
                row := PagesTabAt(target, gpX, gpY);
                if row >= 0 then
                  PagesSelect(target, row, True);
              end;
            end;
          end;
        end;
      evMouseUp:
        begin
          gpX := raw.X; gpY := raw.Y;
          if ComboDrag then
          begin
            ComboDrag := False;
            Continue;
          end;
          if MemoDragNode <> nil then
          begin
            MemoDragNode := nil;
            Continue;
          end;
          if EditDragNode <> nil then
            EditDragNode := nil;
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
            if SliderDragNode <> nil then
            begin
              SliderSetFromPointer(SliderDragNode, gpX, gpY);
              SliderDragNode := nil;
            end;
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
              begin
                if target.Kind = nkCheckBox then
                begin
                  target.Checked := not target.Checked;
                  if target.Checked then EmitValueChange(target, 1)
                  else EmitValueChange(target, 0);
                end
                else if target.Kind = nkComboBox then
                  ComboOpenFor(target);
                QueueEvent(NGL_EVT_CLICK, target, gpX - nx, gpY - ny, btn, 0, 0, raw.Shift, 0);
              end;
            end;
            PressedNode := nil;
            Moved := False;
            UpdateHover(HitTest(gpX, gpY), gpX, gpY);
          end;
        end;
      evWheel:
        begin
          gpX := raw.X; gpY := raw.Y;
          if (OpenCombo <> nil) and (raw.Wheel <> 0) then
          begin
            ComboPopupRect(OpenCombo, pr);
            if PointInRect(pr, gpX, gpY) then
            begin
              step := -Round(raw.Wheel * 60 / 120);
              ComboScroll := ClampInt(ComboScroll + step, 0, ComboMaxScroll(OpenCombo));
              if ComboRowAt(OpenCombo, gpX, gpY, row) then
                ComboHoverRow := row
              else
                ComboHoverRow := -1;
              Continue;
            end;
          end;
          wt := HitTest(gpX, gpY);
          consumed := False;
          if raw.Wheel <> 0 then
          begin
            step := -Round(raw.Wheel * 60 / 120);
            cur := HitScrollbar(gpX, gpY, saxis);
            if cur = nil then cur := wt;
            while (cur <> nil) and (cur.Kind <> nkWindow) and (not consumed) do
            begin
              if cur.Kind = nkListBox then
              begin
                ly := cur.ListScrollY;
                cur.ListScrollY := ClampInt(ly + step, 0, ListMaxScroll(cur));
                consumed := cur.ListScrollY <> ly;
              end
              else if cur.Kind = nkTree then
              begin
                TreeEnsure(cur);
                ly := cur.Tree.ScrollY;
                cur.Tree.ScrollY := ClampInt(ly + step, 0, TreeMaxScroll(cur));
                consumed := cur.Tree.ScrollY <> ly;
                if consumed then TreeResetHover(cur);
              end
              else if cur.Kind = nkMemo then
              begin
                if (raw.Shift and 1) <> 0 then
                begin
                  lx := cur.MemoScrollX;
                  MemoSetScroll(cur, cur.MemoScrollX + step, cur.MemoScrollY);
                  consumed := cur.MemoScrollX <> lx;
                end
                else
                begin
                  ly := cur.MemoScrollY;
                  MemoSetScroll(cur, cur.MemoScrollX, cur.MemoScrollY + step);
                  consumed := cur.MemoScrollY <> ly;
                end;
              end
              else if IsScrollNode(cur) then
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
        begin
          HoveredListNode := nil;
          HoveredListRow := -1;
          HoveredTreeNode := nil;
          HoveredTreeId := -1;
          ComboHoverRow := -1;
          UpdateHover(nil, -1, -1);
        end;
      evKeyDown:
        begin
          if (raw.Key = 27) and (OpenCombo <> nil) then
            CloseCombo;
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
          SliderDragNode := nil;
          MemoDragNode := nil;
          EditDragNode := nil;
          CloseCombo;
          HoveredListNode := nil;
          HoveredListRow := -1;
          HoveredTreeNode := nil;
          HoveredTreeId := -1;
          Moved := False;
        end;
      evResize:
        begin
          CloseCombo;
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
  idx, startX, baseline, lineTop, lineH, caretY, caretH: Integer;
  display: string;
  r: TRectI;
  caretOn: Boolean;
  cx, selA, selB, x1, x2: Integer;
begin
  if not N.Transparent then
    R_Quad(AX, AY, N.W, N.H, N.Color);
  if N.EditBorder then
    R_Frame(AX, AY, N.W, N.H, 1, C(128, 128, 128, 255));
  idx := EditFontIndex(N);
  if idx < 0 then Exit;
  display := EditDisplayText(N);
  startX := EditStartX(N, idx, AX);
  lineH := Max(1, FontHeight(idx));
  lineTop := AY + (N.H - lineH) div 2;
  baseline := lineTop + FontAscent(idx);
  r := RectIntersect(Clip, MapScreenRect(AX, AY, N.W, N.H));
  if (r.R > r.L) and (r.B > r.T) then
  begin
    R_SetClip(r.L, r.T, r.R - r.L, r.B - r.T);
    if EditSelBounds(N, selA, selB) then
    begin
      x1 := EditPrefixX(N, idx, AX, selA);
      x2 := EditPrefixX(N, idx, AX, selB);
      if x2 > x1 then
        R_Quad(x1, lineTop, x2 - x1, lineH, C(84, 132, 224, 140));
    end;
    TextOutAt(idx, startX, baseline, display, N.FontColor);
    if N.Focused and CaretEnabled then
    begin
      caretOn := ((GetTickCount64 - CaretEpoch) mod 1000) < 600;
      if caretOn then
      begin
        cx := EditPrefixX(N, idx, AX, N.Cursor);
        caretH := Max(1, N.H - 18);
        caretY := AY + 9;
        R_Quad(cx, caretY, 1, caretH, C(255, 255, 255, 255));
      end;
    end;
    R_SetClip(Clip.L, Clip.T, Clip.R - Clip.L, Clip.B - Clip.T);
  end;
end;

function NormalizeAngleDeg(A: Single): Single;
begin
  if (A <> A) or IsInfinite(A) then Exit(0);
  A := A - Floor(A / 360.0) * 360.0;
  if A < 0 then A := A + 360.0;
  if A >= 360.0 then A := 0;
  Result := A;
end;

function Cross2(const A, B, C: TShapePoint): Single; inline;
begin
  Result := (B.X - A.X) * (C.Y - A.Y) - (B.Y - A.Y) * (C.X - A.X);
end;

function SamePoint(const A, B: TShapePoint): Boolean; inline;
begin
  Result := (Abs(A.X - B.X) <= 1e-7) and (Abs(A.Y - B.Y) <= 1e-7);
end;

function MinS(A, B: Single): Single; inline;
begin
  if A < B then Result := A else Result := B;
end;

function MaxS(A, B: Single): Single; inline;
begin
  if A > B then Result := A else Result := B;
end;

function OnSegment(const A, B, P: TShapePoint): Boolean;
begin
  Result := (P.X >= MinS(A.X, B.X) - 1e-6) and
            (P.X <= MaxS(A.X, B.X) + 1e-6) and
            (P.Y >= MinS(A.Y, B.Y) - 1e-6) and
            (P.Y <= MaxS(A.Y, B.Y) + 1e-6);
end;

function SegmentsIntersect(const A, B, C, D: TShapePoint): Boolean;
var
  o1, o2, o3, o4: Single;
begin
  o1 := Cross2(A, B, C);
  o2 := Cross2(A, B, D);
  o3 := Cross2(C, D, A);
  o4 := Cross2(C, D, B);
  if (((o1 > 1e-7) and (o2 < -1e-7)) or ((o1 < -1e-7) and (o2 > 1e-7))) and
     (((o3 > 1e-7) and (o4 < -1e-7)) or ((o3 < -1e-7) and (o4 > 1e-7))) then
    Exit(True);
  if (Abs(o1) <= 1e-7) and OnSegment(A, B, C) then Exit(True);
  if (Abs(o2) <= 1e-7) and OnSegment(A, B, D) then Exit(True);
  if (Abs(o3) <= 1e-7) and OnSegment(C, D, A) then Exit(True);
  if (Abs(o4) <= 1e-7) and OnSegment(C, D, B) then Exit(True);
  Result := False;
end;

function PointInTri(const P, A, B, C: TShapePoint): Boolean;
var
  c1, c2, c3: Single;
begin
  c1 := Cross2(A, B, P);
  c2 := Cross2(B, C, P);
  c3 := Cross2(C, A, P);
  Result := (c1 >= -1e-7) and (c2 >= -1e-7) and (c3 >= -1e-7);
end;

procedure TriangulateShape(const Pts: TShapePointArray; out Tris: TShapeTriArray);
var
  rem: array of Integer;
  n, m, i, j, k, prev, cur, nxt, tmp: Integer;
  area: Single;
  ok, ear: Boolean;
begin
  SetLength(Tris, 0);
  n := Length(Pts);
  if n < 3 then Exit;
  SetLength(rem, 0);
  for i := 0 to n - 1 do
  begin
    if (Length(rem) = 0) or not SamePoint(Pts[rem[High(rem)]], Pts[i]) then
    begin
      SetLength(rem, Length(rem) + 1);
      rem[High(rem)] := i;
    end;
  end;
  if (Length(rem) > 1) and SamePoint(Pts[rem[0]], Pts[rem[High(rem)]]) then
    SetLength(rem, Length(rem) - 1);
  n := Length(rem);
  if n < 3 then Exit;
  area := 0;
  for i := 0 to n - 1 do
  begin
    k := (i + 1) mod n;
    area := area + Pts[rem[i]].X * Pts[rem[k]].Y -
      Pts[rem[k]].X * Pts[rem[i]].Y;
  end;
  if Abs(area) < 1e-9 then Exit;
  if area < 0 then
  begin
    for i := 0 to (n div 2) - 1 do
    begin
      tmp := rem[i];
      rem[i] := rem[n - 1 - i];
      rem[n - 1 - i] := tmp;
    end;
  end;
  for i := 0 to n - 1 do
  begin
    k := (i + 1) mod n;
    for j := i + 1 to n - 1 do
    begin
      if (j = k) or (((j + 1) mod n) = i) then Continue;
      if SegmentsIntersect(Pts[rem[i]], Pts[rem[k]],
        Pts[rem[j]], Pts[rem[(j + 1) mod n]]) then Exit;
    end;
  end;
  m := n;
  while m > 3 do
  begin
    ear := False;
    for i := 0 to m - 1 do
    begin
      prev := rem[(i + m - 1) mod m];
      cur := rem[i];
      nxt := rem[(i + 1) mod m];
      if Cross2(Pts[prev], Pts[cur], Pts[nxt]) <= 1e-9 then Continue;
      ok := True;
      for j := 0 to m - 1 do
      begin
        k := rem[j];
        if (k = prev) or (k = cur) or (k = nxt) then Continue;
        if PointInTri(Pts[k], Pts[prev], Pts[cur], Pts[nxt]) then
        begin
          ok := False;
          Break;
        end;
      end;
      if ok then
      begin
        SetLength(Tris, Length(Tris) + 3);
        Tris[High(Tris) - 2] := prev;
        Tris[High(Tris) - 1] := cur;
        Tris[High(Tris)] := nxt;
        for j := i to m - 2 do rem[j] := rem[j + 1];
        Dec(m);
        SetLength(rem, m);
        ear := True;
        Break;
      end;
    end;
    if not ear then
    begin
      SetLength(Tris, 0);
      Exit;
    end;
  end;
  if m = 3 then
  begin
    prev := rem[0];
    cur := rem[1];
    nxt := rem[2];
    if Abs(Cross2(Pts[prev], Pts[cur], Pts[nxt])) > 1e-9 then
    begin
      SetLength(Tris, Length(Tris) + 3);
      Tris[High(Tris) - 2] := prev;
      Tris[High(Tris) - 1] := cur;
      Tris[High(Tris)] := nxt;
    end;
  end;
end;

procedure AddContourPt(var Arr: TShapePointArray; X, Y: Single);
begin
  SetLength(Arr, Length(Arr) + 1);
  Arr[High(Arr)].X := X;
  Arr[High(Arr)].Y := Y;
end;

procedure BuildShapeContour(N: TNode; out Pts: TShapePointArray;
  out Closed, Convex: Boolean);
var
  i, segs: Integer;
  a, r, cx, cy, rx, ry: Single;
begin
  SetLength(Pts, 0);
  Closed := True;
  Convex := True;
  case N.Shape of
    NGL_SHAPE_RECT:
      begin
        AddContourPt(Pts, 0, 0);
        AddContourPt(Pts, 1, 0);
        AddContourPt(Pts, 1, 1);
        AddContourPt(Pts, 0, 1);
      end;
    NGL_SHAPE_DIAMOND:
      begin
        AddContourPt(Pts, 0.5, 0);
        AddContourPt(Pts, 1, 0.5);
        AddContourPt(Pts, 0.5, 1);
        AddContourPt(Pts, 0, 0.5);
      end;
    NGL_SHAPE_TRIA_UP:
      begin
        AddContourPt(Pts, 0.5, 0);
        AddContourPt(Pts, 1, 1);
        AddContourPt(Pts, 0, 1);
      end;
    NGL_SHAPE_ELLIPSE:
      begin
        segs := 48;
        for i := 0 to segs - 1 do
        begin
          a := 2 * Pi * i / segs;
          AddContourPt(Pts, 0.5 + 0.5 * Cos(a), 0.5 + 0.5 * Sin(a));
        end;
      end;
    NGL_SHAPE_ROUND_RECT:
      begin
        if (N.W <= 0) or (N.H <= 0) then Exit;
        segs := 20;
        if N.W >= N.H then
        begin
          r := N.H / 2;
          cx := r / N.W;
          cy := 0.5;
          rx := r / N.W;
          ry := 0.5;
          for i := 0 to segs do
          begin
            a := Pi / 2 + Pi * i / segs;
            AddContourPt(Pts, cx + rx * Cos(a), cy + ry * Sin(a));
          end;
          cx := (N.W - r) / N.W;
          for i := 0 to segs do
          begin
            a := 3 * Pi / 2 + Pi * i / segs;
            AddContourPt(Pts, cx + rx * Cos(a), cy + ry * Sin(a));
          end;
        end
        else
        begin
          r := N.W / 2;
          cx := 0.5;
          cy := r / N.H;
          rx := 0.5;
          ry := r / N.H;
          for i := 0 to segs do
          begin
            a := Pi + Pi * i / segs;
            AddContourPt(Pts, cx + rx * Cos(a), cy + ry * Sin(a));
          end;
          cy := (N.H - r) / N.H;
          for i := 0 to segs do
          begin
            a := Pi * i / segs;
            AddContourPt(Pts, cx + rx * Cos(a), cy + ry * Sin(a));
          end;
        end;
      end;
    NGL_SHAPE_LINE:
      begin
        Closed := False;
        Convex := False;
        AddContourPt(Pts, 0.5, 0);
        AddContourPt(Pts, 0.5, 1);
      end;
    NGL_SHAPE_BRACKET:
      begin
        Closed := False;
        Convex := False;
        AddContourPt(Pts, 0, 1);
        AddContourPt(Pts, 0, 0);
        AddContourPt(Pts, 1, 0);
        AddContourPt(Pts, 1, 1);
      end;
    NGL_SHAPE_ARC:
      begin
        Closed := False;
        Convex := False;
        segs := 24;
        for i := 0 to segs do
        begin
          a := Pi * i / segs;
          AddContourPt(Pts, 0.5 + 0.5 * Cos(a), 0.5 - 0.5 * Sin(a));
        end;
      end;
    NGL_SHAPE_CUSTOM:
      begin
        Convex := False;
        if Length(N.ShapePoints) < 3 then Exit;
        SetLength(Pts, Length(N.ShapePoints));
        for i := 0 to High(N.ShapePoints) do
          Pts[i] := N.ShapePoints[i];
      end;
  end;
end;

procedure DrawShape(N: TNode; AX, AY: Integer);
var
  pts, screen: TShapePointArray;
  closed, convex, doFill, doStroke: Boolean;
  i, j, cnt: Integer;
  angleRad, cosA, sinA, dx, dy, w, h, pw: Single;
  br, pe, strokeColor: TColor32;
begin
  w := N.W;
  h := N.H;
  if (w <= 0) or (h <= 0) then Exit;
  BuildShapeContour(N, pts, closed, convex);
  cnt := Length(pts);
  if cnt < 2 then Exit;
  SetLength(screen, cnt);
  angleRad := NormalizeAngleDeg(N.ShapeAngle) * Pi / 180.0;
  cosA := Cos(angleRad);
  sinA := Sin(angleRad);
  for i := 0 to cnt - 1 do
  begin
    dx := pts[i].X - 0.5;
    dy := pts[i].Y - 0.5;
    screen[i].X := AX + (0.5 + dx * cosA - dy * sinA) * w;
    screen[i].Y := AY + (0.5 + dx * sinA + dy * cosA) * h;
  end;
  br := N.Brush;
  pe := N.Pen;
  doFill := closed and (not N.BrushNone) and (AlphaOf(br) > 0) and (cnt >= 3);
  doStroke := (not N.PenNone) and (N.PenWidth > 0) and (AlphaOf(pe) > 0);
  if not closed then
  begin
    if doStroke then
    begin
      strokeColor := pe;
      pw := N.PenWidth;
    end
    else if AlphaOf(br) > 0 then
    begin
      strokeColor := br;
      pw := N.PenWidth;
      if pw < 1 then pw := 1;
    end
    else
      Exit;
    for i := 0 to cnt - 2 do
      R_Line(screen[i].X, screen[i].Y, screen[i + 1].X, screen[i + 1].Y,
        pw, strokeColor);
    Exit;
  end;
  if doFill then
  begin
    if N.Shape = NGL_SHAPE_CUSTOM then
    begin
      j := Length(N.ShapeTris);
      i := 0;
      while i + 2 < j do
      begin
        R_Triangle(
          screen[N.ShapeTris[i]].X, screen[N.ShapeTris[i]].Y,
          screen[N.ShapeTris[i + 1]].X, screen[N.ShapeTris[i + 1]].Y,
          screen[N.ShapeTris[i + 2]].X, screen[N.ShapeTris[i + 2]].Y, br);
        Inc(i, 3);
      end;
    end
    else
    begin
      for i := 1 to cnt - 2 do
        R_Triangle(screen[0].X, screen[0].Y,
          screen[i].X, screen[i].Y,
          screen[i + 1].X, screen[i + 1].Y, br);
    end;
  end;
  if doStroke then
  begin
    for i := 0 to cnt - 1 do
    begin
      j := (i + 1) mod cnt;
      R_Line(screen[i].X, screen[i].Y, screen[j].X, screen[j].Y,
        N.PenWidth, pe);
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
  sr := MinF(N.NineR, img.W - sl);
  if sr < 0 then sr := 0;
  st := Max(0, Min(N.NineT, img.H));
  sb := MinF(N.NineB, img.H - st);
  if sb < 0 then sb := 0;
  cwL := MinF(N.W, sl * N.NineScale);
  cwR := MinF(N.W - cwL, sr * N.NineScale);
  cwT := MinF(N.H, st * N.NineScale);
  cwB := MinF(N.H - cwT, sb * N.NineScale);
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
  sr := MinF(Part.R, img.W - sl);
  if sr < 0 then sr := 0;
  st := Max(0, Min(Part.T, img.H));
  sb := MinF(Part.B, img.H - st);
  if sb < 0 then sb := 0;
  cwL := MinF(W, sl * Part.Scale);
  cwR := MinF(W - cwL, sr * Part.Scale);
  cwT := MinF(H, st * Part.Scale);
  cwB := MinF(H - cwT, sb * Part.Scale);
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

function DrawNodePart(N: TNode; Part: Integer; AX, AY, W, H: Integer): Boolean;
var
  p: TImageSlice;
begin
  if N = nil then Exit(False);
  p := GetSkinPart(N, Part);
  Result := DrawScrollPartAsset(p, AX, AY, W, H);
end;

function DrawNodePartList(N: TNode; const Parts: array of Integer;
  AX, AY, W, H: Integer): Boolean;
var
  i: Integer;
begin
  for i := 0 to High(Parts) do
    if DrawNodePart(N, Parts[i], AX, AY, W, H) then Exit(True);
  Result := False;
end;

function PickSkinPart(N: TNode; const Parts: array of Integer): Integer;
var
  i: Integer;
  p: TImageSlice;
begin
  if N <> nil then
    for i := 0 to High(Parts) do
    begin
      p := GetSkinPart(N, Parts[i]);
      if (p.ImageId >= 0) and (p.ImageId < Length(Images)) and
         (Images[p.ImageId].Tex <> 0) then
        Exit(Parts[i]);
    end;
  Result := -1;
end;

function DrawOrientationPart(N: TNode; BasePart, VPart: Integer;
  Vertical: Boolean; AX, AY, W, H: Integer): Boolean;
begin
  if Vertical then
    Result := DrawNodePartList(N, [VPart, BasePart], AX, AY, W, H)
  else
    Result := DrawNodePart(N, BasePart, AX, AY, W, H);
end;

procedure DrawButton(N: TNode; AX, AY: Integer);
var
  idx, tw, tx, baseline: Integer;
  drawn: Boolean;
begin
  drawn := False;
  if not N.Enabled then
    drawn := DrawNodePartList(N, [NGL_BUTTON_PART_DISABLED,
      NGL_BUTTON_PART_NORMAL], AX, AY, N.W, N.H)
  else if (PressedNode = N) or N.ButtonPressed then
    drawn := DrawNodePartList(N, [NGL_BUTTON_PART_PRESSED,
      NGL_BUTTON_PART_HOVER, NGL_BUTTON_PART_NORMAL], AX, AY, N.W, N.H)
  else if HoveredNode = N then
    drawn := DrawNodePartList(N, [NGL_BUTTON_PART_HOVER,
      NGL_BUTTON_PART_NORMAL], AX, AY, N.W, N.H)
  else
    drawn := DrawNodePart(N, NGL_BUTTON_PART_NORMAL, AX, AY, N.W, N.H);
  if not drawn then
  begin
    if (not N.Transparent) and (AlphaOf(N.Color) > 0) then
      R_Quad(AX, AY, N.W, N.H, N.Color);
    if N.Border then
      R_Frame(AX, AY, N.W, N.H, 1, C(78, 83, 76, 255));
  end;
  if N.Text <> '' then
  begin
    idx := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
    tw := Round(TextWidth(idx, N.Text));
    tx := AX + (N.W - tw) div 2;
    baseline := AY + (N.H - FontHeight(idx)) div 2 + FontAscent(idx);
    TextOutAt(idx, tx, baseline, N.Text, N.FontColor);
  end;
end;

procedure DrawCheckBox(N: TNode; AX, AY: Integer);
var
  idx, side, bx, by, tx, baseline: Integer;
  chosen: Integer;
  overlay: Boolean;
begin
  side := ClampInt(N.H - 8, 12, 22);
  if side > N.W then side := Max(1, N.W);
  bx := AX + 2;
  by := AY + (N.H - side) div 2;
  chosen := -1;
  if not N.Enabled then
  begin
    if N.Checked then
    begin
      if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_CHECKED_DISABLED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_CHECKED_DISABLED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_DISABLED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_DISABLED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_CHECKED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_CHECKED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX;
    end
    else
    begin
      if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_DISABLED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_DISABLED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX;
    end;
  end
  else if N.Checked then
  begin
    if PressedNode = N then
    begin
      if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_CHECKED_PRESSED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_CHECKED_PRESSED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_CHECKED_HOVER, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_CHECKED_HOVER
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_CHECKED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_CHECKED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_PRESSED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_PRESSED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_HOVER, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_HOVER
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX;
    end
    else if HoveredNode = N then
    begin
      if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_CHECKED_HOVER, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_CHECKED_HOVER
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_CHECKED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_CHECKED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_HOVER, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_HOVER
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX;
    end
    else
    begin
      if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_CHECKED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_CHECKED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX;
    end;
  end
  else
  begin
    if PressedNode = N then
    begin
      if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_PRESSED, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_PRESSED
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_HOVER, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_HOVER
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX;
    end
    else if HoveredNode = N then
    begin
      if DrawNodePart(N, NGL_CHECKBOX_PART_BOX_HOVER, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX_HOVER
      else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX, bx, by, side, side) then chosen := NGL_CHECKBOX_PART_BOX;
    end
    else if DrawNodePart(N, NGL_CHECKBOX_PART_BOX, bx, by, side, side) then
      chosen := NGL_CHECKBOX_PART_BOX;
  end;
  if chosen < 0 then
  begin
    R_Quad(bx, by, side, side, N.Color);
    R_Frame(bx, by, side, side, 1, C(128, 128, 128, 255));
  end;
  overlay := DrawNodePart(N, NGL_CHECKBOX_PART_CHECK, bx, by, side, side);
  if N.Checked and (not overlay) and not ((chosen = NGL_CHECKBOX_PART_BOX_CHECKED) or
     (chosen = NGL_CHECKBOX_PART_BOX_CHECKED_HOVER) or
     (chosen = NGL_CHECKBOX_PART_BOX_CHECKED_PRESSED) or
     (chosen = NGL_CHECKBOX_PART_BOX_CHECKED_DISABLED)) then
  begin
    R_Line(bx + side * 0.22, by + side * 0.52, bx + side * 0.43, by + side * 0.74, 2, N.FontColor);
    R_Line(bx + side * 0.43, by + side * 0.74, bx + side * 0.80, by + side * 0.24, 2, N.FontColor);
  end;
  if N.Text <> '' then
  begin
    idx := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
    tx := bx + side + 6;
    baseline := AY + (N.H - FontHeight(idx)) div 2 + FontAscent(idx);
    if tx < AX + N.W then
      TextOutAt(idx, tx, baseline, N.Text, N.FontColor);
  end;
end;

procedure DrawListBox(N: TNode; AX, AY: Integer; const Clip: TRectI);
var
  idx, rowH, count, first, last, i, ry, innerX, innerW, top, innerH: Integer;
  sbW, sbX, maxScroll, thumbLen, travel, thumbPos: Integer;
  tx, baseline: Integer;
  rowRect, clipR: TRectI;
  drawn: Boolean;
begin
  if not DrawNodePart(N, NGL_LISTBOX_PART_BACKGROUND, AX, AY, N.W, N.H) then
  begin
    if (not N.Transparent) and (AlphaOf(N.Color) > 0) then
      R_Quad(AX, AY, N.W, N.H, N.Color);
    if N.Border then
      R_Frame(AX, AY, N.W, N.H, 1, C(78, 83, 76, 255));
  end;
  ClampListScroll(N);
  top := Ord(N.Border);
  innerH := ListInnerHeight(N);
  innerX := AX + top;
  innerW := N.W - 2 * top - ListScrollbarWidth(N);
  if innerW < 0 then innerW := 0;
  rowH := ListRowHeight(N);
  count := ListLineCount(N);
  idx := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
  if (count > 0) and (innerH > 0) and (innerW > 0) then
  begin
    first := N.ListScrollY div rowH;
    last := (N.ListScrollY + innerH - 1) div rowH;
    if last >= count then last := count - 1;
    for i := first to last do
    begin
      ry := AY + top + i * rowH - N.ListScrollY;
      rowRect := MapScreenRect(innerX, ry, innerW, rowH);
      clipR := RectIntersect(rowRect, Clip);
      if RectEmpty(clipR) then Continue;
      R_SetClip(clipR.L, clipR.T, clipR.R - clipR.L, clipR.B - clipR.T);
      drawn := False;
      if not N.Enabled then
        drawn := DrawNodePartList(N, [NGL_LISTBOX_PART_ROW_DISABLED,
          NGL_LISTBOX_PART_ROW], innerX, ry, innerW, rowH)
      else if i = N.Index then
      begin
        if (HoveredListNode = N) and (HoveredListRow = i) then
          drawn := DrawNodePartList(N, [NGL_LISTBOX_PART_ROW_SELECTED_HOVER,
            NGL_LISTBOX_PART_ROW_SELECTED, NGL_LISTBOX_PART_ROW_HOVER,
            NGL_LISTBOX_PART_ROW], innerX, ry, innerW, rowH)
        else
          drawn := DrawNodePartList(N, [NGL_LISTBOX_PART_ROW_SELECTED,
            NGL_LISTBOX_PART_ROW], innerX, ry, innerW, rowH);
      end
      else if (HoveredListNode = N) and (HoveredListRow = i) then
        drawn := DrawNodePartList(N, [NGL_LISTBOX_PART_ROW_HOVER,
          NGL_LISTBOX_PART_ROW], innerX, ry, innerW, rowH)
      else
        drawn := DrawNodePart(N, NGL_LISTBOX_PART_ROW, innerX, ry, innerW, rowH);
      if not drawn then
      begin
        if i = N.Index then
          R_Quad(innerX, ry, innerW, rowH, C(52, 84, 132, 255))
        else if (HoveredListNode = N) and (HoveredListRow = i) then
          R_Quad(innerX, ry, innerW, rowH, C(48, 58, 56, 255));
      end;
      if (N.Lines <> nil) and (i < N.Lines.Count) and (N.Lines[i] <> '') then
      begin
        tx := innerX + 6;
        baseline := ry + (rowH - FontHeight(idx)) div 2 + FontAscent(idx);
        TextOutAt(idx, tx, baseline, N.Lines[i], N.FontColor);
      end;
    end;
    R_SetClip(Clip.L, Clip.T, Clip.R - Clip.L, Clip.B - Clip.T);
  end;
  maxScroll := ListMaxScroll(N);
  if maxScroll > 0 then
  begin
    sbW := ListScrollbarWidth(N);
    sbX := AX + N.W - sbW;
    R_Quad(sbX, AY, sbW, N.H, C(16, 18, 22, 140));
    thumbLen := Round(Int64(N.H) * ListInnerHeight(N) /
      Max(1, count * rowH));
    if thumbLen < 24 then thumbLen := 24;
    if thumbLen > N.H then thumbLen := N.H;
    travel := N.H - thumbLen;
    thumbPos := 0;
    if maxScroll > 0 then
      thumbPos := Round(Int64(travel) * N.ListScrollY / maxScroll);
    R_RoundRectFill(sbX + 3, AY + thumbPos + 2, Max(1, sbW - 6),
      Max(1, thumbLen - 4), C(150, 158, 170, 230));
  end;
end;

procedure DrawTree(N: TNode; AX, AY: Integer; const Clip: TRectI);
var
  idx, rowH, count, first, last, i, ry, innerX, innerW, top, innerH: Integer;
  sbW, sbX, maxScroll, thumbLen, travel, thumbPos: Integer;
  tx, baseline, depth, left, cx, cy, nodeId: Integer;
  rowRect, clipR: TRectI;
  drawn, hasKids, selected, hovered: Boolean;
  arrowColor: TColor32;
begin
  if not DrawNodePart(N, NGL_TREE_PART_BACKGROUND, AX, AY, N.W, N.H) then
  begin
    if (not N.Transparent) and (AlphaOf(N.Color) > 0) then
      R_Quad(AX, AY, N.W, N.H, N.Color);
    if N.Border then
      R_Frame(AX, AY, N.W, N.H, 1, C(78, 83, 76, 255));
  end;
  TreeEnsure(N);
  ClampTreeScroll(N);
  top := Ord(N.Border);
  innerH := ListInnerHeight(N);
  innerX := AX + top;
  innerW := N.W - 2 * top - TreeScrollbarWidth(N);
  if innerW < 0 then innerW := 0;
  rowH := TreeRowHeight(N);
  count := TreeVisibleCount(N);
  idx := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
  if (count > 0) and (innerH > 0) and (innerW > 0) then
  begin
    first := N.Tree.ScrollY div rowH;
    last := (N.Tree.ScrollY + innerH - 1) div rowH;
    if last >= count then last := count - 1;
    for i := first to last do
    begin
      ry := AY + top + i * rowH - N.Tree.ScrollY;
      nodeId := N.Tree.Nodes[N.Tree.Rows[i].NodeIndex].Id;
      depth := N.Tree.Rows[i].Depth;
      selected := nodeId = N.Index;
      hovered := (HoveredTreeNode = N) and (HoveredTreeId = nodeId);
      hasKids := TreeRowHasChildren(N, i);
      rowRect := MapScreenRect(innerX, ry, innerW, rowH);
      clipR := RectIntersect(rowRect, Clip);
      if RectEmpty(clipR) then Continue;
      R_SetClip(clipR.L, clipR.T, clipR.R - clipR.L, clipR.B - clipR.T);
      drawn := False;
      if not N.Enabled then
        drawn := DrawNodePartList(N, [NGL_TREE_PART_ROW_DISABLED,
          NGL_TREE_PART_ROW], innerX, ry, innerW, rowH)
      else if selected then
      begin
        if hovered then
          drawn := DrawNodePartList(N, [NGL_TREE_PART_ROW_SELECTED_HOVER,
            NGL_TREE_PART_ROW_SELECTED, NGL_TREE_PART_ROW_HOVER,
            NGL_TREE_PART_ROW], innerX, ry, innerW, rowH)
        else
          drawn := DrawNodePartList(N, [NGL_TREE_PART_ROW_SELECTED,
            NGL_TREE_PART_ROW], innerX, ry, innerW, rowH);
      end
      else if hovered then
        drawn := DrawNodePartList(N, [NGL_TREE_PART_ROW_HOVER,
          NGL_TREE_PART_ROW], innerX, ry, innerW, rowH)
      else
        drawn := DrawNodePart(N, NGL_TREE_PART_ROW, innerX, ry, innerW, rowH);
      if not drawn then
      begin
        if selected then
          R_Quad(innerX, ry, innerW, rowH, C(52, 84, 132, 255))
        else if hovered then
          R_Quad(innerX, ry, innerW, rowH, C(48, 58, 56, 255));
      end;
      left := innerX + 6 + depth * 16;
      if hasKids then
      begin
        if N.Enabled then
          arrowColor := C(190, 198, 208, 255)
        else
          arrowColor := C(110, 116, 122, 255);
        cx := left + 6;
        cy := ry + rowH div 2;
        if N.Tree.Nodes[N.Tree.Rows[i].NodeIndex].Expanded then
          R_Triangle(cx - 3, cy - 2, cx + 3, cy - 2, cx, cy + 3, arrowColor)
        else
          R_Triangle(cx - 2, cy - 3, cx - 2, cy + 3, cx + 3, cy, arrowColor);
      end;
      if N.Tree.Nodes[N.Tree.Rows[i].NodeIndex].Text <> '' then
      begin
        tx := left + 18;
        baseline := ry + (rowH - FontHeight(idx)) div 2 + FontAscent(idx);
        TextOutAt(idx, tx, baseline,
          N.Tree.Nodes[N.Tree.Rows[i].NodeIndex].Text, N.FontColor);
      end;
    end;
    R_SetClip(Clip.L, Clip.T, Clip.R - Clip.L, Clip.B - Clip.T);
  end;
  maxScroll := TreeMaxScroll(N);
  if maxScroll > 0 then
  begin
    sbW := TreeScrollbarWidth(N);
    sbX := AX + N.W - sbW;
    R_Quad(sbX, AY, sbW, N.H, C(16, 18, 22, 140));
    thumbLen := Round(Int64(N.H) * ListInnerHeight(N) /
      Max(1, count * rowH));
    if thumbLen < 24 then thumbLen := 24;
    if thumbLen > N.H then thumbLen := N.H;
    travel := N.H - thumbLen;
    thumbPos := 0;
    if maxScroll > 0 then
      thumbPos := Round(Int64(travel) * N.Tree.ScrollY / maxScroll);
    R_RoundRectFill(sbX + 3, AY + thumbPos + 2, Max(1, sbW - 6),
      Max(1, thumbLen - 4), C(150, 158, 170, 230));
  end;
end;

procedure DrawMemo(N: TNode; AX, AY: Integer; const Clip: TRectI);
var
  idx, rowH, first, last, i, ry, left, top, tx, baseline: Integer;
  textClip: TRectI;
  sbX, sbY, sbW, sbH, thumbLen, travel, thumbPos, mx, my: Integer;
begin
  if (not N.Transparent) and (AlphaOf(N.Color) > 0) then
    R_Quad(AX, AY, N.W, N.H, N.Color);
  if N.Border then
    R_Frame(AX, AY, N.W, N.H, 1, C(78, 83, 76, 255));
  idx := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
  rowH := MemoRowHeight(N, idx);
  left := AX + MEMO_PAD;
  top := AY + MEMO_PAD;
  textClip := RectIntersect(MapScreenRect(left, top, N.MemoViewW, N.MemoViewH), Clip);
  if not RectEmpty(textClip) and (N.MemoLines <> nil) and (N.MemoLines.Count > 0) then
  begin
    R_SetClip(textClip.L, textClip.T, textClip.R - textClip.L, textClip.B - textClip.T);
    first := N.MemoScrollY div rowH;
    last := (N.MemoScrollY + N.MemoViewH - 1) div rowH;
    if last >= N.MemoLines.Count then last := N.MemoLines.Count - 1;
    for i := first to last do
    begin
      ry := top + i * rowH - N.MemoScrollY;
      baseline := ry + (rowH - FontHeight(idx)) div 2 + FontAscent(idx);
      tx := left - N.MemoScrollX;
      if N.MemoLines[i] <> '' then
        TextOutAt(idx, tx, baseline, N.MemoLines[i], N.FontColor);
    end;
    R_SetClip(Clip.L, Clip.T, Clip.R - Clip.L, Clip.B - Clip.T);
  end;

  if N.MemoBarV then
  begin
    sbX := AX + N.W - MEMO_PAD - MEMO_BAR;
    sbY := top;
    sbW := MEMO_BAR;
    sbH := N.MemoViewH;
    if (sbW > 0) and (sbH > 0) then
    begin
      R_Quad(sbX, sbY, sbW, sbH, C(16, 18, 22, 140));
      my := MemoMaxY(N);
      thumbLen := Round(Int64(sbH) * N.MemoViewH / Max(1, N.MemoContentH));
      if thumbLen < 24 then thumbLen := 24;
      if thumbLen > sbH then thumbLen := sbH;
      travel := sbH - thumbLen;
      thumbPos := 0;
      if my > 0 then thumbPos := Round(Int64(travel) * N.MemoScrollY / my);
      R_RoundRectFill(sbX + 3, sbY + thumbPos + 2, Max(1, sbW - 6),
        Max(1, thumbLen - 4), C(150, 158, 170, 230));
    end;
  end;
  if N.MemoBarH then
  begin
    sbX := left;
    sbY := AY + N.H - MEMO_PAD - MEMO_BAR;
    sbW := N.MemoViewW;
    sbH := MEMO_BAR;
    if (sbW > 0) and (sbH > 0) then
    begin
      R_Quad(sbX, sbY, sbW, sbH, C(16, 18, 22, 140));
      mx := MemoMaxX(N);
      thumbLen := Round(Int64(sbW) * N.MemoViewW / Max(1, N.MemoContentW));
      if thumbLen < 24 then thumbLen := 24;
      if thumbLen > sbW then thumbLen := sbW;
      travel := sbW - thumbLen;
      thumbPos := 0;
      if mx > 0 then thumbPos := Round(Int64(travel) * N.MemoScrollX / mx);
      R_RoundRectFill(sbX + thumbPos + 2, sbY + 3,
        Max(1, thumbLen - 4), Max(1, sbH - 6), C(150, 158, 170, 230));
    end;
  end;
end;

procedure DrawComboBox(N: TNode; AX, AY: Integer; const Clip: TRectI);
var
  idx, tx, baseY, arrowX: Integer;
  r: TRectI;
  col: TColor32;
begin
  if (not N.Transparent) and (AlphaOf(N.Color) > 0) then
    R_Quad(AX, AY, N.W, N.H, N.Color);
  if (OpenCombo = N) then
    R_Frame(AX, AY, N.W, N.H, 2, C(76, 141, 255, 255))
  else if (HoveredNode = N) and N.Enabled then
    R_Frame(AX, AY, N.W, N.H, 1, C(112, 126, 142, 255))
  else if N.Border then
    R_Frame(AX, AY, N.W, N.H, 1, C(78, 83, 76, 255));
  idx := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
  arrowX := AX + N.W - 16;
  if N.W > 24 then
  begin
    r := RectIntersect(Clip, RectMake(AX + 6, AY + 1, arrowX - 2, AY + N.H - 1));
    if not RectEmpty(r) then
    begin
      R_SetClip(r.L, r.T, r.R - r.L, r.B - r.T);
      tx := AX + 6;
      baseY := AY + (N.H - FontHeight(idx)) div 2 + FontAscent(idx);
      if (N.Text <> '') then
      begin
        if N.Enabled then
          TextOutAt(idx, tx, baseY, N.Text, N.FontColor)
        else
          TextOutAt(idx, tx, baseY, N.Text, C(120, 126, 134, 220));
      end;
      R_SetClip(Clip.L, Clip.T, Clip.R - Clip.L, Clip.B - Clip.T);
    end;
    if N.Enabled then col := C(180, 188, 198, 255)
    else col := C(120, 126, 134, 220);
    R_Triangle(arrowX, AY + N.H div 2 - 3,
      arrowX + 8, AY + N.H div 2 - 3,
      arrowX + 4, AY + N.H div 2 + 3, col);
  end;
end;

procedure DrawPages(N: TNode; AX, AY: Integer; const Clip: TRectI);
var
  idx, tabH, i, x, w, rem, baseline: Integer;
  pg: TNode;
  r: TRectI;
  selected: Boolean;
begin
  if (not N.Transparent) and (AlphaOf(N.Color) > 0) then
    R_Quad(AX, AY, N.W, N.H, N.Color);
  if N.TabsVisible then
  begin
    tabH := PagesTabHeight(N);
    if tabH > N.H then tabH := N.H;
    R_Quad(AX + 1, AY + 1, Max(0, N.W - 2), Max(0, tabH - 1),
      C(24, 27, 26, 255));
    idx := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
    x := AX + 1;
    for i := 0 to N.Children.Count - 1 do
    begin
      pg := TNode(N.Children[i]);
      if (pg.Kind <> nkPage) or (not pg.Visible) then Continue;
      rem := AX + N.W - 1 - x;
      if rem <= 0 then Break;
      w := PagesTabWidth(N, pg, idx);
      if w > rem then w := rem;
      selected := N.Index = i;
      if selected then
      begin
        R_Quad(x, AY + 1, w, Max(0, tabH - 1), N.Color);
        R_Quad(x, AY + 1, w, 2, C(76, 141, 255, 255));
      end
      else
        R_Quad(x, AY + 1, w, Max(0, tabH - 1), C(30, 34, 32, 255));
      r := RectMake(x + 6, AY + 2, x + w - 6, AY + tabH);
      if not RectEmpty(r) then
      begin
        R_SetClip(r.L, r.T, r.R - r.L, r.B - r.T);
        baseline := AY + (tabH - FontHeight(idx)) div 2 + FontAscent(idx);
        if selected then
          TextOutAt(idx, x + 10, baseline, FitText(idx, pg.Text, Max(0, w - 16)),
            C(235, 238, 242, 255))
        else
          TextOutAt(idx, x + 10, baseline, FitText(idx, pg.Text, Max(0, w - 16)),
            N.FontColor);
        R_SetClip(Clip.L, Clip.T, Clip.R - Clip.L, Clip.B - Clip.T);
      end;
      x := x + w;
    end;
  end;
  if N.Border then
    R_Frame(AX, AY, N.W, N.H, 1, C(78, 83, 76, 255));
end;

procedure DrawComboPopup(N: TNode);
var
  pr, rr: TRectI;
  idx, rowH, count, first, last, i, ry, baseline, innerW, innerH: Integer;
  maxScroll, sbW, thumbLen, travel, thumbPos: Integer;
  clipR: TRectI;
begin
  if N = nil then Exit;
  if (not N.Visible) or (not N.Enabled) or (N.Lines = nil) or (N.Lines.Count = 0) then Exit;
  ComboPopupRect(N, pr);
  if RectEmpty(pr) then Exit;
  R_SetClip(pr.L, pr.T, pr.R - pr.L, pr.B - pr.T);
  R_Quad(pr.L, pr.T, pr.R - pr.L, pr.B - pr.T, C(27, 31, 29, 255));
  R_Frame(pr.L, pr.T, pr.R - pr.L, pr.B - pr.T, 1, C(96, 108, 122, 255));
  rowH := ListRowHeight(N);
  count := N.Lines.Count;
  innerW := pr.R - pr.L - 2;
  innerH := pr.B - pr.T - 2;
  maxScroll := ComboMaxScroll(N);
  sbW := 0;
  if maxScroll > 0 then
  begin
    sbW := 10;
    innerW := Max(0, innerW - sbW);
  end;
  idx := FontGet(N.FontName, Max(1, N.FontHeight), WeightOf(N));
  first := ComboScroll div rowH;
  last := (ComboScroll + innerH - 1) div rowH;
  if last >= count then last := count - 1;
  if innerH > 0 then
  begin
    for i := first to last do
    begin
      ry := pr.T + 1 + i * rowH - ComboScroll;
      rr := RectMake(pr.L + 1, ry, pr.L + 1 + innerW, ry + rowH);
      clipR := RectIntersect(rr, pr);
      if RectEmpty(clipR) then Continue;
      R_SetClip(clipR.L, clipR.T, clipR.R - clipR.L, clipR.B - clipR.T);
      if i = N.Index then
        R_Quad(pr.L + 1, ry, innerW, rowH, C(52, 84, 132, 255))
      else if i = ComboHoverRow then
        R_Quad(pr.L + 1, ry, innerW, rowH, C(48, 58, 56, 255));
      if N.Lines[i] <> '' then
      begin
        baseline := ry + (rowH - FontHeight(idx)) div 2 + FontAscent(idx);
        TextOutAt(idx, pr.L + 7, baseline, N.Lines[i], N.FontColor);
      end;
    end;
  end;
  R_SetClip(pr.L, pr.T, pr.R - pr.L, pr.B - pr.T);
  if maxScroll > 0 then
  begin
    R_Quad(pr.R - 11, pr.T + 1, 10, Max(0, pr.B - pr.T - 2), C(16, 18, 22, 140));
    thumbLen := Round(Int64(innerH) * innerH / Max(1, count * rowH));
    if thumbLen < 20 then thumbLen := 20;
    if thumbLen > innerH then thumbLen := innerH;
    travel := innerH - thumbLen;
    thumbPos := 0;
    if maxScroll > 0 then thumbPos := Round(Int64(travel) * ComboScroll / maxScroll);
    R_RoundRectFill(pr.R - 9, pr.T + 1 + thumbPos + 2, 6,
      Max(1, thumbLen - 4), C(150, 158, 170, 230));
  end;
  R_SetClip(0, 0, WindowNode.W, WindowNode.H);
end;

procedure DrawSlider(N: TNode; AX, AY: Integer; const Clip: TRectI);
var
  baseThumb, vThumb, tp, fp: Integer;
  p: TImageSlice;
  img: TImageRec;
  tw, th, tx, ty, cx, cy, fx, fy, fw, fh: Integer;
  f: Single;
  clipR: TRectI;
  col: TColor32;
begin
  if N.Vertical then
  begin
    fp := PickSkinPart(N, [NGL_SLIDER_PART_FILL_V, NGL_SLIDER_PART_FILL]);
    if not DrawOrientationPart(N, NGL_SLIDER_PART_TRACK, NGL_SLIDER_PART_TRACK_V,
       True, AX, AY, N.W, N.H) then
    begin
      th := Min(6, N.W);
      R_RoundRectFill(AX + (N.W - th) div 2, AY, th, N.H, C(26, 26, 26, 255));
    end;
  end
  else
  begin
    fp := PickSkinPart(N, [NGL_SLIDER_PART_FILL]);
    if not DrawNodePart(N, NGL_SLIDER_PART_TRACK, AX, AY, N.W, N.H) then
    begin
      th := Min(6, N.H);
      R_RoundRectFill(AX, AY + (N.H - th) div 2, N.W, th, C(26, 26, 26, 255));
    end;
  end;
  if not N.Enabled then
  begin
    baseThumb := NGL_SLIDER_PART_THUMB_DISABLED;
    vThumb := NGL_SLIDER_PART_THUMB_DISABLED_V;
  end
  else if SliderDragNode = N then
  begin
    baseThumb := NGL_SLIDER_PART_THUMB_PRESSED;
    vThumb := NGL_SLIDER_PART_THUMB_PRESSED_V;
  end
  else if HoveredNode = N then
  begin
    baseThumb := NGL_SLIDER_PART_THUMB_HOVER;
    vThumb := NGL_SLIDER_PART_THUMB_HOVER_V;
  end
  else
  begin
    baseThumb := NGL_SLIDER_PART_THUMB;
    vThumb := NGL_SLIDER_PART_THUMB_V;
  end;
  if N.Vertical then
    tp := PickSkinPart(N, [vThumb, baseThumb, NGL_SLIDER_PART_THUMB_V,
      NGL_SLIDER_PART_THUMB])
  else
    tp := PickSkinPart(N, [baseThumb, NGL_SLIDER_PART_THUMB]);
  if tp >= 0 then
  begin
    p := GetSkinPart(N, tp);
    img := Images[p.ImageId];
    if p.Scale <= 0 then p.Scale := 1;
    tw := ClampInt(Round(img.W * p.Scale), 1, Max(1, N.W));
    th := ClampInt(Round(img.H * p.Scale), 1, Max(1, N.H));
  end
  else if N.Vertical then
  begin
    tw := Min(24, Max(8, N.W));
    th := 16;
    if th > N.H then th := Max(1, N.H);
    if tw > N.W then tw := Max(1, N.W);
  end
  else
  begin
    tw := 16;
    th := Min(24, Max(8, N.H));
    if tw > N.W then tw := Max(1, N.W);
    if th > N.H then th := Max(1, N.H);
  end;
  f := N.Value / 100.0;
  if N.Vertical then
  begin
    cy := AY + N.H - Round(N.H * f);
    fy := cy;
    fh := AY + N.H - cy;
    fx := AX;
    fw := N.W;
    ty := ClampInt(cy - th div 2, AY, AY + N.H - th);
    tx := AX + (N.W - tw) div 2;
  end
  else
  begin
    cx := AX + Round(N.W * f);
    fx := AX;
    fw := cx - AX;
    fy := AY;
    fh := N.H;
    tx := ClampInt(cx - tw div 2, AX, AX + N.W - tw);
    ty := AY + (N.H - th) div 2;
  end;
  if (fw > 0) and (fh > 0) then
  begin
    if fp >= 0 then
    begin
      clipR := RectIntersect(MapScreenRect(fx, fy, fw, fh), Clip);
      if not RectEmpty(clipR) then
      begin
        R_SetClip(clipR.L, clipR.T, clipR.R - clipR.L, clipR.B - clipR.T);
        DrawNodePart(N, fp, AX, AY, N.W, N.H);
        R_SetClip(Clip.L, Clip.T, Clip.R - Clip.L, Clip.B - Clip.T);
      end;
    end
    else
      R_Quad(fx, fy, fw, fh, C(76, 141, 255, 255));
  end;
  if tp >= 0 then
    DrawNodePart(N, tp, tx, ty, tw, th)
  else
  begin
    if not N.Enabled then col := C(120, 126, 134, 230)
    else if SliderDragNode = N then col := C(210, 216, 225, 255)
    else if HoveredNode = N then col := C(190, 198, 210, 250)
    else col := C(150, 158, 170, 230);
    R_RoundRectFill(tx, ty, tw, th, col);
  end;
end;

procedure DrawProgressBar(N: TNode; AX, AY: Integer; const Clip: TRectI);
var
  tp, fp: Integer;
  f: Single;
  fx, fy, fw, fh: Integer;
  clipR: TRectI;
begin
  if N.Vertical then
  begin
    tp := PickSkinPart(N, [NGL_PROGRESSBAR_PART_TRACK_V,
      NGL_PROGRESSBAR_PART_TRACK]);
    fp := PickSkinPart(N, [NGL_PROGRESSBAR_PART_FILL_V,
      NGL_PROGRESSBAR_PART_FILL]);
  end
  else
  begin
    tp := PickSkinPart(N, [NGL_PROGRESSBAR_PART_TRACK]);
    fp := PickSkinPart(N, [NGL_PROGRESSBAR_PART_FILL]);
  end;
  if tp >= 0 then
    DrawNodePart(N, tp, AX, AY, N.W, N.H)
  else
  begin
    R_Quad(AX, AY, N.W, N.H, C(26, 26, 26, 255));
    R_Frame(AX, AY, N.W, N.H, 1, C(64, 68, 72, 255));
  end;
  f := N.Value / 100.0;
  if f <= 0 then Exit;
  if N.Vertical then
  begin
    fh := Round(N.H * f);
    if fh <= 0 then Exit;
    fx := AX;
    fy := AY + N.H - fh;
    fw := N.W;
  end
  else
  begin
    fw := Round(N.W * f);
    if fw <= 0 then Exit;
    fx := AX;
    fy := AY;
    fh := N.H;
  end;
  if fp >= 0 then
  begin
    clipR := RectIntersect(MapScreenRect(fx, fy, fw, fh), Clip);
    if not RectEmpty(clipR) then
    begin
      R_SetClip(clipR.L, clipR.T, clipR.R - clipR.L, clipR.B - clipR.T);
      DrawNodePart(N, fp, AX, AY, N.W, N.H);
      R_SetClip(Clip.L, Clip.T, Clip.R - Clip.L, Clip.B - Clip.T);
    end;
  end
  else
    R_Quad(fx, fy, fw, fh, C(76, 141, 255, 255));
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
  if (N.Kind = nkPage) and (not PageIsActive(N)) then Exit;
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
    nkPanel, nkScroll:
      begin
        if (not N.Transparent) and (AlphaOf(N.Color) > 0) then
          R_Quad(ax, ay, N.W, N.H, N.Color);
        if N.Border then
          R_Frame(ax, ay, N.W, N.H, 1, C(78, 83, 76, 255));
      end;
    nkFlow:
      begin
        if not DrawNodePart(N, NGL_FLOW_PART_BACKGROUND, ax, ay, N.W, N.H) then
        begin
          if (not N.Transparent) and (AlphaOf(N.Color) > 0) then
            R_Quad(ax, ay, N.W, N.H, N.Color);
          if N.Border then
            R_Frame(ax, ay, N.W, N.H, 1, C(78, 83, 76, 255));
        end;
      end;
    nkLabel:
      DrawLabel(N, ax, ay);
    nkEdit:
      DrawEdit(N, ax, ay, drawClip);
    nkPicture:
      DrawPicture(N, ax, ay);
    nkShape:
      DrawShape(N, ax, ay);
    nkButton:
      DrawButton(N, ax, ay);
    nkCheckBox:
      DrawCheckBox(N, ax, ay);
    nkListBox:
      DrawListBox(N, ax, ay, drawClip);
    nkTree:
      DrawTree(N, ax, ay, drawClip);
    nkMemo:
      DrawMemo(N, ax, ay, drawClip);
    nkComboBox:
      DrawComboBox(N, ax, ay, drawClip);
    nkPages:
      DrawPages(N, ax, ay, drawClip);
    nkPage:
      ;
    nkSlider:
      DrawSlider(N, ax, ay, drawClip);
    nkProgressBar:
      DrawProgressBar(N, ax, ay, drawClip);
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
          if IsScrollNode(N) then
            RenderNode(child, ax - N.ScrollX, ay - N.ScrollY, childClip)
          else
            RenderNode(child, ax, ay, childClip);
        end;
      end;
    end;
  end;
  if IsScrollNode(N) then
  begin
    ClampScroll(N);
    R_SetClip(drawClip.L, drawClip.T, drawClip.R - drawClip.L, drawClip.B - drawClip.T);
    DrawScrollBars(N, ax, ay);
  end;
end;

procedure RenderFrame;
begin
  if WindowNode = nil then Exit;
  EnsureLayouts;
  R_Begin;
  R_ResetView;
  if RootNode <> nil then
    RenderNode(RootNode, 0, 0, RectMake(0, 0, WindowNode.W, WindowNode.H));
  if (OpenCombo <> nil) and (WindowNode <> nil) then
    DrawComboPopup(OpenCombo);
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
    SysUtils.FindClose(sr);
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
  if title <> nil then t := string(AnsiString(title)) else t := 'iugl';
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
  v := PlatformGetEnv('IUGL_HEADLESS');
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
  if n <> nil then
  begin
    case shape of
      NGL_SHAPE_TRIA_DOWN:
        begin
          n.Shape := NGL_SHAPE_TRIA_UP;
          n.ShapeAngle := 180;
        end;
      NGL_SHAPE_TRIA_LEFT:
        begin
          n.Shape := NGL_SHAPE_TRIA_UP;
          n.ShapeAngle := 270;
        end;
      NGL_SHAPE_TRIA_RIGHT:
        begin
          n.Shape := NGL_SHAPE_TRIA_UP;
          n.ShapeAngle := 90;
        end;
    else
      n.Shape := shape;
    end;
  end;
end;

procedure ngl_set_shape_angle(node: TNodeHandle; degrees: Single); cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkShape) then Exit;
  if (degrees <> degrees) or IsInfinite(degrees) then Exit;
  n.ShapeAngle := NormalizeAngleDeg(degrees);
end;

function ngl_get_shape_angle(node: TNodeHandle): Single; cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkShape) then
    Result := n.ShapeAngle
  else
    Result := 0;
end;

procedure ngl_set_shape_points(node: TNodeHandle; points: PSingle;
  point_count: Int32); cdecl;
var
  n: TNode;
  i: Integer;
  v, x, y: Single;
  tmp: TShapePointArray;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkShape) then Exit;
  if point_count < 0 then
  begin
    LastError := 'shape point count must be non-negative';
    Exit;
  end;
  if point_count > 1024 then
  begin
    LastError := 'shape point count exceeds 1024';
    Exit;
  end;
  if point_count = 0 then
  begin
    SetLength(n.ShapePoints, 0);
    SetLength(n.ShapeTris, 0);
    Exit;
  end;
  if points = nil then
  begin
    LastError := 'shape points pointer is nil';
    Exit;
  end;
  for i := 0 to point_count * 2 - 1 do
  begin
    v := points[i];
    if (v <> v) or IsInfinite(v) then
    begin
      LastError := 'shape points contain non-finite value';
      Exit;
    end;
  end;
  SetLength(tmp, point_count);
  for i := 0 to point_count - 1 do
  begin
    x := points[i * 2];
    y := points[i * 2 + 1];
    if x < 0 then x := 0 else if x > 1 then x := 1;
    if y < 0 then y := 0 else if y > 1 then y := 1;
    tmp[i].X := x;
    tmp[i].Y := y;
  end;
  n.ShapePoints := tmp;
  TriangulateShape(n.ShapePoints, n.ShapeTris);
  LastError := '';
end;

function ngl_get_shape_point_count(node: TNodeHandle): Int32; cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkShape) then
    Result := Length(n.ShapePoints)
  else
    Result := 0;
end;

function ngl_get_shape(node: TNodeHandle): Int32; cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkShape) then
    Result := n.Shape
  else
    Result := 0;
end;

function ngl_create_edit(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkEdit); end;

function ngl_create_button(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkButton); end;

function ngl_create_checkbox(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkCheckBox); end;

function ngl_create_listbox(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkListBox); end;

function ngl_create_tree(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkTree); end;

function ngl_create_flow(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkFlow); end;

function ngl_create_slider(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkSlider); end;

function ngl_create_progressbar(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkProgressBar); end;

function ngl_create_scroll(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkScroll); end;

function ngl_create_memo(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkMemo); end;

function ngl_create_combobox(parent: TNodeHandle): TNodeHandle; cdecl;
begin Result := NewChild(parent, nkComboBox); end;

function ngl_create_pages(parent: TNodeHandle): TNodeHandle; cdecl;
var n: TNode;
begin
  Result := NewChild(parent, nkPages);
  n := FindNode(Result);
  if n <> nil then
  begin
    n.Index := -1;
    NormalizePages(n);
  end;
end;

function ngl_pages_add_page(parent: TNodeHandle; caption: PAnsiChar): TNodeHandle; cdecl;
var n: TNode; s: string;
begin
  Result := 0;
  n := FindNode(parent);
  if (n = nil) or (n.Kind <> nkPages) then Exit;
  Result := NewChild(parent, nkPage);
  n := FindNode(Result);
  if n = nil then Exit;
  if caption <> nil then s := string(AnsiString(caption)) else s := '';
  n.Text := s;
  NormalizePages(n.Parent);
  LayoutDirty := True;
end;

procedure ngl_set_x(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.X := value; end;

procedure ngl_set_y(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.Y := value; end;

procedure ngl_set_w(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then begin if n.Kind = nkWindow then n.W := Max(1, value) else n.W := Max(0, value); if n.Kind = nkFlow then n.FlowLimitW := n.W; LayoutDirty := True; end; end;

procedure ngl_set_h(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then begin if n.Kind = nkWindow then n.H := Max(1, value) else n.H := Max(0, value); if n.Kind = nkFlow then n.FlowLimitH := n.H; LayoutDirty := True; end; end;

function ngl_get_x(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin EnsureLayouts; n := FindNode(node); if n <> nil then Result := n.X else Result := 0; end;

function ngl_get_y(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin EnsureLayouts; n := FindNode(node); if n <> nil then Result := n.Y else Result := 0; end;

function ngl_get_w(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin EnsureLayouts; n := FindNode(node); if n <> nil then Result := n.W else Result := 0; end;

function ngl_get_h(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin EnsureLayouts; n := FindNode(node); if n <> nil then Result := n.H else Result := 0; end;

procedure ngl_set_visible(node: TNodeHandle; value: Boolean); cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind = nkWindow) then Exit;
  n.Visible := value;
  LayoutDirty := True;
  if not value then
  begin
    if (OpenCombo <> nil) and IsInside(OpenCombo, n) then CloseCombo;
    if (FocusEdit <> nil) and IsInside(FocusEdit, n) then SetFocusNode(nil);
    if (PressedNode <> nil) and IsInside(PressedNode, n) then PressedNode := nil;
    if (HoveredNode <> nil) and IsInside(HoveredNode, n) then HoveredNode := nil;
    if (MemoDragNode <> nil) and IsInside(MemoDragNode, n) then MemoDragNode := nil;
    if (SliderDragNode <> nil) and IsInside(SliderDragNode, n) then SliderDragNode := nil;
  end;
end;

function ngl_get_visible(node: TNodeHandle): Int32; cdecl;
var n: TNode; begin n := FindNode(node); if (n <> nil) and n.Visible then Result := 1 else Result := 0; end;

procedure ngl_set_enabled(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n <> nil then
  begin
    n.Enabled := value;
    if (not value) and (OpenCombo <> nil) and IsInside(OpenCombo, n) then CloseCombo;
  end;
end;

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
  LayoutDirty := True;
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
  LayoutDirty := True;
end;

procedure ngl_raise(node: TNodeHandle); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Parent = nil) then Exit;
  n.Parent.Children.Remove(n);
  n.Parent.Children.Add(n);
  LayoutDirty := True;
end;

procedure ngl_set_text(node: TNodeHandle; value: PAnsiChar); cdecl;
var
  n: TNode;
  s: string;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if value = nil then s := '' else s := string(AnsiString(value));
  if n.Kind = nkComboBox then
  begin
    ComboSetText(n, s);
    Exit;
  end;
  n.Text := s;
  if n.Kind = nkMemo then
  begin
    n.MemoDirty := True;
    LayoutDirty := True;
  end
  else if n.Kind = nkPage then
    LayoutDirty := True;
  if n.Kind = nkEdit then
  begin
    n.SelAnchor := -1;
    if n.Cursor < 0 then n.Cursor := 0;
    if n.Cursor > Length(n.Text) then n.Cursor := Length(n.Text);
    n.Cursor := Utf8ClampByte(n.Text, n.Cursor);
    CaretEpoch := GetTickCount64;
    RenderRequested := True;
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

procedure ngl_set_layout_align(node: TNodeHandle; value: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n <> nil then
  begin
    n.LayoutAlign := value;
    LayoutDirty := True;
  end;
end;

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
  if string(AnsiString(name)) <> '' then
  begin
    n.FontName := string(AnsiString(name));
    if n.Kind = nkMemo then begin n.MemoDirty := True; LayoutDirty := True; end
    else if n.Kind = nkPages then LayoutDirty := True;
  end;
end;

procedure ngl_set_font_size(node: TNodeHandle; value: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n <> nil then
  begin
    n.FontHeight := Max(1, value);
    if n.Kind = nkMemo then begin n.MemoDirty := True; LayoutDirty := True; end
    else if n.Kind = nkPages then LayoutDirty := True;
  end;
end;

procedure ngl_set_font_height(node: TNodeHandle; value: Int32); cdecl;
begin ngl_set_font_size(node, value); end;

procedure ngl_set_font_color(node: TNodeHandle; rgba: LongWord); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.FontColor := CR(rgba); end;

procedure ngl_set_font_style(node: TNodeHandle; style: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n <> nil then
  begin
    n.FontStyle := style;
    if n.Kind = nkMemo then begin n.MemoDirty := True; LayoutDirty := True; end
    else if n.Kind = nkPages then LayoutDirty := True;
  end;
end;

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

{ shape setters/getters live near ngl_create_shape above }

procedure ngl_set_autosize(node: TNodeHandle; value: Boolean); cdecl;
begin if value then ; end;

procedure ngl_set_autowrap(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if n.Kind = nkFlow then
  begin
    n.FlowAutowrap := value;
    LayoutDirty := True;
  end
  else if n.Kind = nkMemo then
  begin
    n.FlowAutowrap := value;
    n.MemoDirty := True;
    LayoutDirty := True;
  end;
end;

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
    n.SelAnchor := -1;
    CaretEpoch := GetTickCount64;
    RenderRequested := True;
  end;
end;

function ngl_edit_get_cursor(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkEdit) then Exit(-1);
  Result := Utf8ByteToIndex(n.Text, n.Cursor);
end;

procedure ngl_edit_set_cursor(node: TNodeHandle; pos: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkEdit) then Exit;
  n.Cursor := Utf8IndexToByte(n.Text, pos);
  n.SelAnchor := -1;
  CaretEpoch := GetTickCount64;
  RenderRequested := True;
end;

function ngl_edit_get_sel_start(node: TNodeHandle): Int32; cdecl;
var n: TNode; a, b: Integer;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkEdit) then Exit(-1);
  if not EditSelBounds(n, a, b) then Exit(-1);
  Result := Utf8ByteToIndex(n.Text, a);
end;

function ngl_edit_get_sel_end(node: TNodeHandle): Int32; cdecl;
var n: TNode; a, b: Integer;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkEdit) then Exit(-1);
  if not EditSelBounds(n, a, b) then Exit(-1);
  Result := Utf8ByteToIndex(n.Text, b);
end;

procedure ngl_edit_set_selection(node: TNodeHandle; start_pos, end_pos: Int32); cdecl;
var n: TNode; a, b, t, total: Integer;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkEdit) then Exit;
  total := Utf8Count(n.Text);
  if start_pos < 0 then start_pos := 0;
  if start_pos > total then start_pos := total;
  if end_pos < 0 then end_pos := 0;
  if end_pos > total then end_pos := total;
  a := Utf8IndexToByte(n.Text, start_pos);
  b := Utf8IndexToByte(n.Text, end_pos);
  if a = b then
  begin
    n.SelAnchor := -1;
    n.Cursor := a;
  end
  else
  begin
    if a > b then
    begin
      t := a; a := b; b := t;
    end;
    n.SelAnchor := a;
    n.Cursor := b;
  end;
  CaretEpoch := GetTickCount64;
  RenderRequested := True;
end;

procedure ngl_edit_select_all(node: TNodeHandle); cdecl;
begin
  EditSelectAll(FindNode(node));
end;

function ngl_edit_copy(node: TNodeHandle): Int32; cdecl;
begin
  if EditCopy(FindNode(node)) then Result := 1 else Result := 0;
end;

function ngl_edit_cut(node: TNodeHandle): Int32; cdecl;
begin
  if EditCut(FindNode(node)) then Result := 1 else Result := 0;
end;

function ngl_edit_paste(node: TNodeHandle): Int32; cdecl;
begin
  if EditPaste(FindNode(node)) then Result := 1 else Result := 0;
end;

function ngl_clipboard_set_text(text: PAnsiChar): Int32; cdecl;
var s: string;
begin
  if text = nil then s := '' else s := string(AnsiString(text));
  if NglClipboardSetText(s) then Result := 1 else Result := 0;
end;

function ngl_clipboard_get_text: PAnsiChar; cdecl;
begin
  ClipboardCache := NglClipboardGetText;
  if ClipboardCache = '' then
    Result := PAnsiChar('')
  else
    Result := PAnsiChar(ClipboardCache);
end;

procedure ngl_set_image(node: TNodeHandle; image_id: LongWord); cdecl;
var n: TNode; begin n := FindNode(node); if n <> nil then n.ImageId := Integer(image_id); end;

procedure ngl_set_margin(node: TNodeHandle; value: Int32); cdecl;
begin if (node = 0) and (value = 0) then ; end;

procedure ngl_set_childmargin(node: TNodeHandle; value: Int32); cdecl;
begin if (node = 0) and (value = 0) then ; end;

procedure ngl_set_value(node: TNodeHandle; value: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and ((n.Kind = nkSlider) or (n.Kind = nkProgressBar)) then
    n.Value := ClampInt(value, 0, 100);
end;

procedure ngl_set_button_pressed(node: TNodeHandle; value: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkButton) then
    n.ButtonPressed := value <> 0;
end;

procedure ngl_set_checked(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkCheckBox) then
    n.Checked := value;
end;

procedure ngl_set_tabs_visible(node: TNodeHandle; value: Boolean); cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkPages) then Exit;
  n.TabsVisible := value;
  LayoutDirty := True;
end;

procedure ngl_set_index(node: TNodeHandle; value: Int32); cdecl;
var n: TNode; r, count: Integer;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if n.Kind = nkListBox then
  begin
    r := value;
    count := ListLineCount(n);
    if r < -1 then r := -1;
    if r > count - 1 then r := count - 1;
    ListSelect(n, r, False);
  end
  else if n.Kind = nkTree then
    TreeSelect(n, value, False)
  else if n.Kind = nkComboBox then
    ComboSetIndex(n, value, False)
  else if n.Kind = nkPages then
  begin
    r := value;
    if r < -1 then r := -1;
    if r > n.Children.Count - 1 then r := n.Children.Count - 1;
    PagesSelect(n, r, False);
  end;
end;

procedure ngl_set_lines_count(node: TNodeHandle; value: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or ((n.Kind <> nkListBox) and (n.Kind <> nkComboBox)) then Exit;
  if value < 0 then value := 0;
  if n.Lines = nil then n.Lines := TStringList.Create;
  while n.Lines.Count < value do n.Lines.Add('');
  while n.Lines.Count > value do n.Lines.Delete(n.Lines.Count - 1);
  if n.Index >= n.Lines.Count then n.Index := n.Lines.Count - 1;
  if n.Kind = nkListBox then
    ClampListScroll(n)
  else
  begin
    ComboSyncText(n);
    if (OpenCombo = n) and ((n.Lines.Count = 0) or (n.Index >= n.Lines.Count)) then
      ComboEnsureVisible(n, Max(0, n.Index));
    if n.Lines.Count = 0 then CloseCombo;
  end;
end;

procedure ngl_set_line(node: TNodeHandle; index: Int32; value: PAnsiChar); cdecl;
var n: TNode; s: string;
begin
  n := FindNode(node);
  if (n = nil) or ((n.Kind <> nkListBox) and (n.Kind <> nkComboBox)) or (index < 0) then Exit;
  if n.Lines = nil then n.Lines := TStringList.Create;
  while n.Lines.Count <= index do n.Lines.Add('');
  if value = nil then s := '' else s := string(AnsiString(value));
  n.Lines[index] := s;
  if n.Kind = nkListBox then
    ClampListScroll(n)
  else if index = n.Index then
    ComboSyncText(n);
end;

procedure ngl_set_all_lines(node: TNodeHandle; value: PAnsiChar); cdecl;
var
  n: TNode;
  s, cur: string;
  i: Integer;
begin
  n := FindNode(node);
  if (n = nil) or ((n.Kind <> nkListBox) and (n.Kind <> nkComboBox)) then Exit;
  if n.Lines = nil then n.Lines := TStringList.Create;
  n.Lines.Clear;
  if value <> nil then s := string(AnsiString(value)) else s := '';
  cur := '';
  for i := 1 to Length(s) do
  begin
    if s[i] = #10 then
    begin
      if (Length(cur) > 0) and (cur[Length(cur)] = #13) then
        Delete(cur, Length(cur), 1);
      n.Lines.Add(cur);
      cur := '';
    end
    else
      cur := cur + s[i];
  end;
  if cur <> '' then
  begin
    if (Length(cur) > 0) and (cur[Length(cur)] = #13) then
      Delete(cur, Length(cur), 1);
    n.Lines.Add(cur);
  end;
  if n.Index >= n.Lines.Count then n.Index := n.Lines.Count - 1;
  if n.Kind = nkListBox then
  begin
    n.ListScrollY := 0;
    ClampListScroll(n);
  end
  else
  begin
    ComboSyncText(n);
    ComboScroll := 0;
    if n.Lines.Count = 0 then CloseCombo
    else if OpenCombo = n then ComboEnsureVisible(n, Max(0, n.Index));
  end;
end;

procedure ngl_set_vertical(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if (n.Kind = nkFlow) or (n.Kind = nkSlider) or (n.Kind = nkProgressBar) then
  begin
    n.Vertical := value;
    if n.Kind = nkFlow then LayoutDirty := True;
  end;
end;

procedure ngl_set_flow_scrollable(node: TNodeHandle; value: Boolean); cdecl;
begin
  { Legacy ABI no-op: only Scroll can own a viewport now. }
  if (node = 0) and value then ;
end;

procedure ngl_set_horiz_scroll(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if IsScrollNode(n) then
  begin
    if value then n.ScrollHMode := NGL_SCROLL_AUTO else n.ScrollHMode := NGL_SCROLL_OFF;
    ClampScroll(n);
  end
  else if n.Kind = nkMemo then
  begin
    if value then n.ScrollHMode := NGL_SCROLL_AUTO else n.ScrollHMode := NGL_SCROLL_OFF;
    n.MemoDirty := True;
    LayoutDirty := True;
  end;
end;

procedure ngl_set_vert_scroll(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if IsScrollNode(n) then
  begin
    if value then n.ScrollVMode := NGL_SCROLL_AUTO else n.ScrollVMode := NGL_SCROLL_OFF;
    ClampScroll(n);
  end
  else if n.Kind = nkMemo then
  begin
    if value then n.ScrollVMode := NGL_SCROLL_AUTO else n.ScrollVMode := NGL_SCROLL_OFF;
    n.MemoDirty := True;
    LayoutDirty := True;
  end;
end;

function ngl_get_value(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and ((n.Kind = nkSlider) or (n.Kind = nkProgressBar)) then
    Result := n.Value
  else
    Result := 0;
end;

function ngl_get_button_pressed(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkButton) and n.ButtonPressed then Result := 1 else Result := 0;
end;

function ngl_get_index(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  EnsureLayouts;
  n := FindNode(node);
  if (n <> nil) and ((n.Kind = nkListBox) or (n.Kind = nkTree) or
     (n.Kind = nkComboBox) or (n.Kind = nkPages)) then
    Result := n.Index
  else
    Result := 0;
end;

function ngl_get_tabs_visible(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkPages) and n.TabsVisible then Result := 1 else Result := 0;
end;

function ngl_get_checked(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkCheckBox) and n.Checked then Result := 1 else Result := 0;
end;

function ngl_tree_add_node(node: TNodeHandle; parent_id: Int32;
  text: PAnsiChar; expanded: Int32): Int32; cdecl;
var
  n: TNode;
  s: string;
  k: Integer;
begin
  Result := -1;
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkTree) then Exit;
  TreeEnsure(n);
  if parent_id >= 0 then
    if n.Tree.FindIndex(parent_id) < 0 then Exit;
  if text <> nil then s := string(AnsiString(text)) else s := '';
  k := Length(n.Tree.Nodes);
  SetLength(n.Tree.Nodes, k + 1);
  Result := n.Tree.NextId;
  Inc(n.Tree.NextId);
  n.Tree.Nodes[k].Id := Result;
  n.Tree.Nodes[k].ParentId := parent_id;
  n.Tree.Nodes[k].Text := s;
  n.Tree.Nodes[k].Expanded := expanded <> 0;
  n.Tree.Nodes[k].Removed := False;
  n.Tree.Invalidate;
  TreeResetHover(n);
end;

procedure ngl_tree_remove_node(node: TNodeHandle; node_id: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and (n.Kind = nkTree) then
    TreeRemoveSubtree(n, node_id);
end;

procedure ngl_tree_clear(node: TNodeHandle); cdecl;
begin
  TreeClear(FindNode(node));
end;

procedure ngl_tree_set_node_text(node: TNodeHandle; node_id: Int32; text: PAnsiChar); cdecl;
var
  n: TNode;
  s: string;
begin
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkTree) then Exit;
  if text <> nil then s := string(AnsiString(text)) else s := '';
  TreeSetNodeText(n, node_id, s);
end;

procedure ngl_tree_set_expanded(node: TNodeHandle; node_id, expanded: Int32); cdecl;
begin
  TreeSetExpanded(FindNode(node), node_id, expanded <> 0, False);
end;

function ngl_tree_get_expanded(node: TNodeHandle; node_id: Int32): Int32; cdecl;
var
  n: TNode;
  k: Integer;
begin
  Result := 0;
  n := FindNode(node);
  if (n = nil) or (n.Kind <> nkTree) then Exit;
  TreeEnsure(n);
  k := n.Tree.FindIndex(node_id);
  if (k >= 0) and n.Tree.Nodes[k].Expanded then Result := 1;
end;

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

function ngl_pick_folder(title, initial: PAnsiChar): PAnsiChar; cdecl;
begin
  Result := PickDialog(pdkFolder, title, initial);
  if DialogLastError <> '' then LastError := DialogLastError;
end;

function ngl_pick_project(title, initial: PAnsiChar): PAnsiChar; cdecl;
begin
  Result := PickDialog(pdkProject, title, initial);
  if DialogLastError <> '' then LastError := DialogLastError;
end;

function ngl_pick_png(title, initial: PAnsiChar): PAnsiChar; cdecl;
begin
  Result := PickDialog(pdkPng, title, initial);
  if DialogLastError <> '' then LastError := DialogLastError;
end;

function ngl_pick_color(title: PAnsiChar; initial_rgba: LongWord; out_rgba: PLongWord): Int32; cdecl;
begin
  Result := 0;
  try
    Result := PickColor(title, initial_rgba, out_rgba);
  except
    on E: Exception do
    begin
      LastError := E.Message;
      Result := 0;
    end;
  end;
  if DialogLastError <> '' then LastError := DialogLastError;
end;

procedure ngl_set_scroll_mode(node: TNodeHandle; axis, mode: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if mode <> NGL_SCROLL_AUTO then mode := NGL_SCROLL_OFF;
  if IsScrollNode(n) then
  begin
    if axis = NGL_SCROLL_VERTICAL then n.ScrollVMode := mode
    else if axis = NGL_SCROLL_HORIZONTAL then n.ScrollHMode := mode;
    ClampScroll(n);
  end
  else if n.Kind = nkMemo then
  begin
    if axis = NGL_SCROLL_VERTICAL then n.ScrollVMode := mode
    else if axis = NGL_SCROLL_HORIZONTAL then n.ScrollHMode := mode;
    n.MemoDirty := True;
    LayoutDirty := True;
  end;
end;

function ngl_get_scroll_mode(node: TNodeHandle; axis: Int32): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  Result := NGL_SCROLL_OFF;
  if n = nil then Exit;
  if not (IsScrollNode(n) or (n.Kind = nkMemo)) then Exit;
  if axis = NGL_SCROLL_VERTICAL then Result := n.ScrollVMode
  else if axis = NGL_SCROLL_HORIZONTAL then Result := n.ScrollHMode;
end;

procedure ngl_set_scrollbar_width(node: TNodeHandle; value: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (not IsScrollNode(n)) then Exit;
  n.ScrollWidth := Max(1, Min(256, value));
  ClampScroll(n);
end;

function ngl_get_scrollbar_width(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n <> nil) and IsScrollNode(n) then Result := n.ScrollWidth else Result := 0;
end;

procedure ngl_set_scroll_content_size(node: TNodeHandle; w, h: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if (n = nil) or (not IsScrollNode(n)) then Exit;
  if w > 0 then n.ScrollContentW := w else n.ScrollContentW := 0;
  if h > 0 then n.ScrollContentH := h else n.ScrollContentH := 0;
  ClampScroll(n);
end;

procedure ngl_set_scroll_pos(node: TNodeHandle; x, y: Int32); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  EnsureLayouts;
  if IsScrollNode(n) then
    ScrollSet(n, x, y, False)
  else if n.Kind = nkMemo then
    MemoSetScroll(n, x, y);
end;

function ngl_get_scroll_x(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit(0);
  EnsureLayouts;
  if IsScrollNode(n) then begin ClampScroll(n); Result := n.ScrollX; end
  else if n.Kind = nkMemo then begin ClampMemoScroll(n); Result := n.MemoScrollX; end
  else Result := 0;
end;

function ngl_get_scroll_y(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit(0);
  EnsureLayouts;
  if IsScrollNode(n) then begin ClampScroll(n); Result := n.ScrollY; end
  else if n.Kind = nkMemo then begin ClampMemoScroll(n); Result := n.MemoScrollY; end
  else Result := 0;
end;

function ngl_get_scroll_max_x(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  EnsureLayouts;
  n := FindNode(node);
  if n = nil then Exit(0);
  if IsScrollNode(n) then Result := ScrollMax(n, NGL_SCROLL_HORIZONTAL)
  else if n.Kind = nkMemo then Result := MemoMaxX(n)
  else Result := 0;
end;

function ngl_get_scroll_max_y(node: TNodeHandle): Int32; cdecl;
var n: TNode;
begin
  EnsureLayouts;
  n := FindNode(node);
  if n = nil then Exit(0);
  if IsScrollNode(n) then Result := ScrollMax(n, NGL_SCROLL_VERTICAL)
  else if n.Kind = nkMemo then Result := MemoMaxY(n)
  else Result := 0;
end;

procedure ngl_scroll_into_view(node: TNodeHandle; child: TNodeHandle); cdecl;
var
  n, c, q: TNode;
  nx, ny, cx, cy, rx, ry, sx, sy: Integer;
begin
  n := FindNode(node);
  c := FindNode(child);
  if (n = nil) or (c = nil) or (not IsScrollNode(n)) then Exit;
  EnsureLayouts;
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
  if (n <> nil) and IsScrollNode(n) then n.ScrollInteractive := value;
end;

procedure ngl_set_scroll_v(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if IsScrollNode(n) then
  begin
    if value then n.ScrollVMode := NGL_SCROLL_AUTO else n.ScrollVMode := NGL_SCROLL_OFF;
    ClampScroll(n);
  end
  else if n.Kind = nkMemo then ngl_set_vert_scroll(node, value);
end;

procedure ngl_set_scroll_h(node: TNodeHandle; value: Boolean); cdecl;
var n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  if IsScrollNode(n) then
  begin
    if value then n.ScrollHMode := NGL_SCROLL_AUTO else n.ScrollHMode := NGL_SCROLL_OFF;
    ClampScroll(n);
  end
  else if n.Kind = nkMemo then ngl_set_horiz_scroll(node, value);
end;

function ngl_get_scroll_v(node: TNodeHandle): Boolean; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  Result := (n <> nil) and (IsScrollNode(n) or (n.Kind = nkMemo)) and
    (n.ScrollVMode = NGL_SCROLL_AUTO);
end;

function ngl_get_scroll_h(node: TNodeHandle): Boolean; cdecl;
var n: TNode;
begin
  n := FindNode(node);
  Result := (n <> nil) and (IsScrollNode(n) or (n.Kind = nkMemo)) and
    (n.ScrollHMode = NGL_SCROLL_AUTO);
end;

procedure ngl_set_scrollbar_image(node: TNodeHandle; axis, part, image_id: Int32;
  l, t, r, b: Int32; scale: Single); cdecl;
var n: TNode; p: TScrollPart;
begin
  n := FindNode(node);
  if (n = nil) or (not IsScrollNode(n)) then Exit;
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

procedure ngl_set_part_image(node: TNodeHandle; part, image_id: Int32;
  l, t, r, b: Int32; scale: Single); cdecl;
var
  n: TNode;
begin
  n := FindNode(node);
  if n = nil then Exit;
  SetSkinPart(n, part, image_id, l, t, r, b, scale);
end;

function ngl_get_part_image(node: TNodeHandle; part: Int32): Int32; cdecl;
var
  n: TNode;
  p: TImageSlice;
begin
  n := FindNode(node);
  if (n = nil) or (part < 0) or (part >= Length(n.Skin)) then
    Result := -1
  else
  begin
    p := n.Skin[part];
    Result := p.ImageId;
  end;
end;

end.
