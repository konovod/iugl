unit iugl_api;
{$mode objfpc}{$H+}
{$codepage utf8}

interface

const
  {$IFDEF MSWINDOWS}
  NGL_LIB = 'iugl.dll';
  {$ELSE}
  NGL_LIB = 'iugl';
  {$ENDIF}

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
  NGL_EVT_SCROLL = 10;
  NGL_EVT_TOGGLE = 11;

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

function ngl_version: PAnsiChar; cdecl; external NGL_LIB;
function ngl_last_error: PAnsiChar; cdecl; external NGL_LIB;

function ngl_app_init: Int32; cdecl; external NGL_LIB;
function ngl_app_init_windowed(title: PAnsiChar; w, h, minw, minh: Int32): Int32; cdecl; external NGL_LIB;
function ngl_create_window: TnglNode; cdecl; external NGL_LIB;
procedure ngl_destroy(node: TnglNode); cdecl; external NGL_LIB;
procedure ngl_set_fullscreen(window: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_show_window(window: TnglNode); cdecl; external NGL_LIB;
procedure ngl_quit; cdecl; external NGL_LIB;
function ngl_quitting: Int32; cdecl; external NGL_LIB;
procedure ngl_process; cdecl; external NGL_LIB;

function ngl_create_panel(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_label(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_picture(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_shape(parent: TnglNode; shape: Int32): TnglNode; cdecl; external NGL_LIB;
procedure ngl_set_shape_angle(node: TnglNode; degrees: Single); cdecl; external NGL_LIB;
function ngl_get_shape_angle(node: TnglNode): Single; cdecl; external NGL_LIB;
procedure ngl_set_shape_points(node: TnglNode; points: PSingle; point_count: Int32); cdecl; external NGL_LIB;
function ngl_get_shape_point_count(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_shape(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_create_edit(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_button(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_checkbox(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_listbox(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_tree(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_flow(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_slider(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_progressbar(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_scroll(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_memo(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_combobox(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_create_pages(parent: TnglNode): TnglNode; cdecl; external NGL_LIB;
function ngl_pages_add_page(parent: TnglNode; caption: PAnsiChar): TnglNode; cdecl; external NGL_LIB;

procedure ngl_set_x(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_y(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_w(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_h(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
function ngl_tree_add_node(node: TnglNode; parent_id: Int32; text: PAnsiChar;
  expanded: Int32): Int32; cdecl; external NGL_LIB;
procedure ngl_tree_remove_node(node: TnglNode; node_id: Int32); cdecl; external NGL_LIB;
procedure ngl_tree_clear(node: TnglNode); cdecl; external NGL_LIB;
procedure ngl_tree_set_node_text(node: TnglNode; node_id: Int32;
  text: PAnsiChar); cdecl; external NGL_LIB;
procedure ngl_tree_set_expanded(node: TnglNode; node_id, expanded: Int32); cdecl; external NGL_LIB;
function ngl_tree_get_expanded(node: TnglNode; node_id: Int32): Int32; cdecl; external NGL_LIB;
function ngl_get_x(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_y(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_w(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_h(node: TnglNode): Int32; cdecl; external NGL_LIB;
procedure ngl_set_visible(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
function ngl_get_visible(node: TnglNode): Int32; cdecl; external NGL_LIB;
procedure ngl_set_enabled(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_parent(node, parent: TnglNode); cdecl; external NGL_LIB;
procedure ngl_move_node(node, parent: TnglNode; index: Int32); cdecl; external NGL_LIB;
procedure ngl_raise(node: TnglNode); cdecl; external NGL_LIB;

procedure ngl_set_text(node: TnglNode; value: PAnsiChar); cdecl; external NGL_LIB;
function ngl_get_text(node: TnglNode): PAnsiChar; cdecl; external NGL_LIB;
procedure ngl_set_align(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_layout_align(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_color(node: TnglNode; rgba: LongWord); cdecl; external NGL_LIB;
procedure ngl_set_transparent(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_border(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_font_name(node: TnglNode; name: PAnsiChar); cdecl; external NGL_LIB;
procedure ngl_set_font_size(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_font_height(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_font_color(node: TnglNode; rgba: LongWord); cdecl; external NGL_LIB;
procedure ngl_set_font_style(node: TnglNode; style: Int32); cdecl; external NGL_LIB;
procedure ngl_set_text_align(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_text_layout(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_pencolor(node: TnglNode; rgba: LongWord); cdecl; external NGL_LIB;
procedure ngl_set_brushcolor(node: TnglNode; rgba: LongWord); cdecl; external NGL_LIB;
procedure ngl_set_pen_width(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_pen_none(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_brush_none(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_autosize(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_autowrap(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_password_char(node: TnglNode; codepoint: Int32); cdecl; external NGL_LIB;
procedure ngl_set_edit_border(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_stretch(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_double_buffered(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_click_through(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_clip_children(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_focus(node: TnglNode); cdecl; external NGL_LIB;
function ngl_edit_get_cursor(node: TnglNode): Int32; cdecl; external NGL_LIB;
procedure ngl_edit_set_cursor(node: TnglNode; pos: Int32); cdecl; external NGL_LIB;
function ngl_edit_get_sel_start(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_edit_get_sel_end(node: TnglNode): Int32; cdecl; external NGL_LIB;
procedure ngl_edit_set_selection(node: TnglNode; start_pos, end_pos: Int32); cdecl; external NGL_LIB;
procedure ngl_edit_select_all(node: TnglNode); cdecl; external NGL_LIB;
function ngl_edit_copy(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_edit_cut(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_edit_paste(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_clipboard_set_text(text: PAnsiChar): Int32; cdecl; external NGL_LIB;
function ngl_clipboard_get_text: PAnsiChar; cdecl; external NGL_LIB;
procedure ngl_set_image(node: TnglNode; image_id: LongWord); cdecl; external NGL_LIB;
procedure ngl_set_margin(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_childmargin(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_value(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_button_pressed(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_checked(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_index(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_tabs_visible(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_lines_count(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_line(node: TnglNode; index: Int32; value: PAnsiChar); cdecl; external NGL_LIB;
procedure ngl_set_all_lines(node: TnglNode; value: PAnsiChar); cdecl; external NGL_LIB;
procedure ngl_set_vertical(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_flow_scrollable(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
function ngl_get_value(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_button_pressed(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_index(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_tabs_visible(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_checked(node: TnglNode): Int32; cdecl; external NGL_LIB;

function ngl_load_images(directory, checksum_ignored: PAnsiChar): Int32; cdecl; external NGL_LIB;
function ngl_measure_text(font_name: PAnsiChar; height, bold: Int32; text: PAnsiChar): Int32; cdecl; external NGL_LIB;
procedure ngl_set_font_mode(mode: Int32); cdecl; external NGL_LIB;
procedure ngl_set_caret_enabled(value: Int32); cdecl; external NGL_LIB;
function ngl_poll_event(out_event: Pointer): Int32; cdecl; external NGL_LIB;
function ngl_capture_png(path: PAnsiChar): Int32; cdecl; external NGL_LIB;
function ngl_paint_count: Int32; cdecl; external NGL_LIB;
function ngl_pending_events: Int32; cdecl; external NGL_LIB;

function ngl_load_texture(path: PAnsiChar): Int32; cdecl; external NGL_LIB;
procedure ngl_free_texture(image_id: Int32); cdecl; external NGL_LIB;
procedure ngl_set_nine_slice(node: TnglNode; l, t, r, b: Int32; scale: Single); cdecl; external NGL_LIB;
procedure ngl_set_viewport(node: TnglNode; enabled: Int32; scale, offx, offy: Single); cdecl; external NGL_LIB;
procedure ngl_set_cursor(kind: Int32); cdecl; external NGL_LIB;
function ngl_get_focus: TnglNode; cdecl; external NGL_LIB;
function ngl_node_valid(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_wait_process(timeout_ms: Int32): Int32; cdecl; external NGL_LIB;
procedure ngl_request_render; cdecl; external NGL_LIB;
procedure ngl_set_scroll_mode(node: TnglNode; axis, mode: Int32); cdecl; external NGL_LIB;
function ngl_get_scroll_mode(node: TnglNode; axis: Int32): Int32; cdecl; external NGL_LIB;
procedure ngl_set_scrollbar_width(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
function ngl_get_scrollbar_width(node: TnglNode): Int32; cdecl; external NGL_LIB;
procedure ngl_set_scroll_content_size(node: TnglNode; w, h: Int32); cdecl; external NGL_LIB;
procedure ngl_set_scroll_pos(node: TnglNode; x, y: Int32); cdecl; external NGL_LIB;
function ngl_get_scroll_x(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_scroll_y(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_scroll_max_x(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_scroll_max_y(node: TnglNode): Int32; cdecl; external NGL_LIB;
procedure ngl_scroll_into_view(node, child: TnglNode); cdecl; external NGL_LIB;
procedure ngl_set_scroll_interactive(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_scroll_v(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
procedure ngl_set_scroll_h(node: TnglNode; value: Int32); cdecl; external NGL_LIB;
function ngl_get_scroll_v(node: TnglNode): Int32; cdecl; external NGL_LIB;
function ngl_get_scroll_h(node: TnglNode): Int32; cdecl; external NGL_LIB;
procedure ngl_set_scrollbar_image(node: TnglNode; axis, part, image_id: Int32;
  l, t, r, b: Int32; scale: Single); cdecl; external NGL_LIB;
procedure ngl_set_part_image(node: TnglNode; part, image_id: Int32;
  l, t, r, b: Int32; scale: Single); cdecl; external NGL_LIB;
function ngl_get_part_image(node: TnglNode; part: Int32): Int32; cdecl; external NGL_LIB;

implementation

end.
