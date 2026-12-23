unit nonogl_api;
{$mode objfpc}{$H+}
{$codepage utf8}

interface

const
  NGL_SHAPE_ELLIPSE = 0;
  NGL_SHAPE_RECT = 1;
  NGL_SHAPE_TRIA_UP = 2;
  NGL_SHAPE_TRIA_DOWN = 3;
  NGL_SHAPE_TRIA_LEFT = 4;
  NGL_SHAPE_TRIA_RIGHT = 5;
  NGL_SHAPE_DIAMOND = 6;
  NGL_SHAPE_ROUND_RECT = 7;

  NGL_ALIGN_LEFT = 0;
  NGL_ALIGN_CENTER = 1;
  NGL_ALIGN_RIGHT = 2;

  NGL_VALIGN_TOP = 0;
  NGL_VALIGN_CENTER = 1;
  NGL_VALIGN_BOTTOM = 2;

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

  NGL_EVENT_TEXT_MAX = 128;

type
  TnglNode = QWord;

  TnglEvent = record
    Typ: Int32;
    X: Int32;
    Y: Int32;
    Button: Int32;
    Down: Int32;
    Delta: Int32;
    Shift: Int32;
    Key: Int32;
    TextLen: Int32;
    Node: TnglNode;
    Text: array[0..NGL_EVENT_TEXT_MAX - 1] of Byte;
  end;

function ngl_version: PAnsiChar; cdecl; external 'nonogl.dll';
function ngl_last_error: PAnsiChar; cdecl; external 'nonogl.dll';

function ngl_app_init: Int32; cdecl; external 'nonogl.dll';
function ngl_app_init_windowed(title: PAnsiChar; w, h, minw, minh: Int32): Int32; cdecl; external 'nonogl.dll';
function ngl_create_window: TnglNode; cdecl; external 'nonogl.dll';
procedure ngl_destroy(node: TnglNode); cdecl; external 'nonogl.dll';
procedure ngl_set_fullscreen(window: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_show_window(window: TnglNode); cdecl; external 'nonogl.dll';
procedure ngl_quit; cdecl; external 'nonogl.dll';
function ngl_quitting: Int32; cdecl; external 'nonogl.dll';
procedure ngl_process; cdecl; external 'nonogl.dll';

function ngl_create_panel(parent: TnglNode): TnglNode; cdecl; external 'nonogl.dll';
function ngl_create_label(parent: TnglNode): TnglNode; cdecl; external 'nonogl.dll';
function ngl_create_picture(parent: TnglNode): TnglNode; cdecl; external 'nonogl.dll';
function ngl_create_shape(parent: TnglNode; shape: Int32): TnglNode; cdecl; external 'nonogl.dll';
function ngl_create_edit(parent: TnglNode): TnglNode; cdecl; external 'nonogl.dll';

procedure ngl_set_x(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_y(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_w(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_h(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
function ngl_get_x(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
function ngl_get_y(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
function ngl_get_w(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
function ngl_get_h(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
procedure ngl_set_visible(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
function ngl_get_visible(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
procedure ngl_set_enabled(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_parent(node, parent: TnglNode); cdecl; external 'nonogl.dll';
procedure ngl_move_node(node, parent: TnglNode; index: Int32); cdecl; external 'nonogl.dll';
procedure ngl_raise(node: TnglNode); cdecl; external 'nonogl.dll';

procedure ngl_set_text(node: TnglNode; value: PAnsiChar); cdecl; external 'nonogl.dll';
function ngl_get_text(node: TnglNode): PAnsiChar; cdecl; external 'nonogl.dll';
procedure ngl_set_align(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_color(node: TnglNode; rgba: LongWord); cdecl; external 'nonogl.dll';
procedure ngl_set_transparent(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_border(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_font_name(node: TnglNode; name: PAnsiChar); cdecl; external 'nonogl.dll';
procedure ngl_set_font_size(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_font_height(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_font_color(node: TnglNode; rgba: LongWord); cdecl; external 'nonogl.dll';
procedure ngl_set_font_style(node: TnglNode; style: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_text_align(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_text_layout(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_pencolor(node: TnglNode; rgba: LongWord); cdecl; external 'nonogl.dll';
procedure ngl_set_brushcolor(node: TnglNode; rgba: LongWord); cdecl; external 'nonogl.dll';
procedure ngl_set_pen_width(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_pen_none(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_brush_none(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_autosize(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_autowrap(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_password_char(node: TnglNode; codepoint: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_edit_border(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_stretch(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_double_buffered(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_click_through(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_clip_children(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_focus(node: TnglNode); cdecl; external 'nonogl.dll';
procedure ngl_set_image(node: TnglNode; image_id: LongWord); cdecl; external 'nonogl.dll';
procedure ngl_set_margin(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_childmargin(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';

function ngl_load_images(directory, checksum_ignored: PAnsiChar): Int32; cdecl; external 'nonogl.dll';
function ngl_measure_text(font_name: PAnsiChar; height, bold: Int32; text: PAnsiChar): Int32; cdecl; external 'nonogl.dll';
procedure ngl_set_font_mode(mode: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_caret_enabled(value: Int32); cdecl; external 'nonogl.dll';
function ngl_poll_event(out_event: Pointer): Int32; cdecl; external 'nonogl.dll';
function ngl_capture_png(path: PAnsiChar): Int32; cdecl; external 'nonogl.dll';
function ngl_paint_count: Int32; cdecl; external 'nonogl.dll';
function ngl_pending_events: Int32; cdecl; external 'nonogl.dll';

function ngl_load_texture(path: PAnsiChar): Int32; cdecl; external 'nonogl.dll';
procedure ngl_free_texture(image_id: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_nine_slice(node: TnglNode; l, t, r, b: Int32; scale: Single); cdecl; external 'nonogl.dll';
procedure ngl_set_viewport(node: TnglNode; enabled: Int32; scale, offx, offy: Single); cdecl; external 'nonogl.dll';
procedure ngl_set_cursor(kind: Int32); cdecl; external 'nonogl.dll';
function ngl_get_focus: TnglNode; cdecl; external 'nonogl.dll';
function ngl_node_valid(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
function ngl_wait_process(timeout_ms: Int32): Int32; cdecl; external 'nonogl.dll';
procedure ngl_request_render; cdecl; external 'nonogl.dll';
procedure ngl_set_scroll_mode(node: TnglNode; axis, mode: Int32); cdecl; external 'nonogl.dll';
function ngl_get_scroll_mode(node: TnglNode; axis: Int32): Int32; cdecl; external 'nonogl.dll';
procedure ngl_set_scrollbar_width(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
function ngl_get_scrollbar_width(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
procedure ngl_set_scroll_content_size(node: TnglNode; w, h: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_scroll_pos(node: TnglNode; x, y: Int32); cdecl; external 'nonogl.dll';
function ngl_get_scroll_x(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
function ngl_get_scroll_y(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
function ngl_get_scroll_max_x(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
function ngl_get_scroll_max_y(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
procedure ngl_scroll_into_view(node, child: TnglNode); cdecl; external 'nonogl.dll';
procedure ngl_set_scroll_interactive(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_scroll_v(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
procedure ngl_set_scroll_h(node: TnglNode; value: Int32); cdecl; external 'nonogl.dll';
function ngl_get_scroll_v(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
function ngl_get_scroll_h(node: TnglNode): Int32; cdecl; external 'nonogl.dll';
procedure ngl_set_scrollbar_image(node: TnglNode; axis, part, image_id: Int32;
  l, t, r, b: Int32; scale: Single); cdecl; external 'nonogl.dll';

implementation

end.
