#pragma once
#include <stdint.h>

/* iugl - retained-mode UI backend over OpenGL 3.3 (Free Pascal DLL).
 * C ABI, __cdecl, UTF-8 strings, colors 0xRRGGBBAA. */

#ifdef _WIN32
#  define NGL_API __declspec(dllexport)
#else
#  define NGL_API
#endif

#ifdef __cplusplus
extern "C" {
#endif

typedef uint64_t ngl_node;

enum ngl_shape {
    NGL_SHAPE_ELLIPSE = 0,
    NGL_SHAPE_RECT = 1,
    NGL_SHAPE_TRIA_UP = 2,
    NGL_SHAPE_TRIA_DOWN = 3,
    NGL_SHAPE_TRIA_LEFT = 4,
    NGL_SHAPE_TRIA_RIGHT = 5,
    NGL_SHAPE_DIAMOND = 6,
    NGL_SHAPE_ROUND_RECT = 7,
    NGL_SHAPE_LINE = 8,
    NGL_SHAPE_BRACKET = 9,
    NGL_SHAPE_ARC = 10,
    NGL_SHAPE_CUSTOM = 11
};

enum ngl_align { NGL_ALIGN_LEFT = 0, NGL_ALIGN_CENTER = 1, NGL_ALIGN_RIGHT = 2 };
enum ngl_valign { NGL_VALIGN_TOP = 0, NGL_VALIGN_CENTER = 1, NGL_VALIGN_BOTTOM = 2 };
/* Legacy container alignment inside a non-Flow parent. */
enum ngl_layout_align {
    NGL_LAYOUT_NONE = 0,
    NGL_LAYOUT_CLIENT = 1,
    NGL_LAYOUT_TOP = 2,
    NGL_LAYOUT_BOTTOM = 3,
    NGL_LAYOUT_LEFT = 4,
    NGL_LAYOUT_RIGHT = 5,
    NGL_LAYOUT_CENTER = 6
};

enum ngl_event_type {
    NGL_EVT_NONE = 0,
    NGL_EVT_CLICK = 1,
    NGL_EVT_CHANGE = 2,
    NGL_EVT_MOUSE_BUTTON = 3,
    NGL_EVT_MOUSE_MOVE = 4,
    NGL_EVT_MOUSE_BORDER = 5,
    NGL_EVT_KEYBOARD = 6,
    NGL_EVT_WHEEL = 7,
    NGL_EVT_RESIZE = 8,
    NGL_EVT_CLOSE_REQUEST = 9,
    NGL_EVT_SCROLL = 10,
    NGL_EVT_TOGGLE = 11
};

enum ngl_scroll_axis { NGL_SCROLL_VERTICAL = 0, NGL_SCROLL_HORIZONTAL = 1 };
enum ngl_scroll_mode { NGL_SCROLL_OFF = 0, NGL_SCROLL_AUTO = 1 };
enum ngl_scroll_part {
    NGL_SCROLL_PART_TRACK = 0,
    NGL_SCROLL_PART_THUMB = 1,
    NGL_SCROLL_PART_HOVER = 2,
    NGL_SCROLL_PART_ACTIVE = 3,
    NGL_SCROLL_PART_CORNER = 4
};

/* Skin image parts; part numbers are local to the node kind. */
enum ngl_button_part {
    NGL_BUTTON_PART_NORMAL = 0,
    NGL_BUTTON_PART_HOVER = 1,
    NGL_BUTTON_PART_PRESSED = 2,
    NGL_BUTTON_PART_DISABLED = 3
};

enum ngl_checkbox_part {
    NGL_CHECKBOX_PART_BOX = 0,
    NGL_CHECKBOX_PART_BOX_HOVER = 1,
    NGL_CHECKBOX_PART_BOX_PRESSED = 2,
    NGL_CHECKBOX_PART_BOX_CHECKED = 3,
    NGL_CHECKBOX_PART_BOX_CHECKED_HOVER = 4,
    NGL_CHECKBOX_PART_BOX_CHECKED_PRESSED = 5,
    NGL_CHECKBOX_PART_BOX_DISABLED = 6,
    NGL_CHECKBOX_PART_BOX_CHECKED_DISABLED = 7,
    NGL_CHECKBOX_PART_CHECK = 8
};

enum ngl_listbox_part {
    NGL_LISTBOX_PART_BACKGROUND = 0,
    NGL_LISTBOX_PART_ROW = 1,
    NGL_LISTBOX_PART_ROW_HOVER = 2,
    NGL_LISTBOX_PART_ROW_SELECTED = 3,
    NGL_LISTBOX_PART_ROW_SELECTED_HOVER = 4,
    NGL_LISTBOX_PART_ROW_DISABLED = 5
};

enum ngl_tree_part {
    NGL_TREE_PART_BACKGROUND = 0,
    NGL_TREE_PART_ROW = 1,
    NGL_TREE_PART_ROW_HOVER = 2,
    NGL_TREE_PART_ROW_SELECTED = 3,
    NGL_TREE_PART_ROW_SELECTED_HOVER = 4,
    NGL_TREE_PART_ROW_DISABLED = 5
};

enum ngl_flow_part {
    NGL_FLOW_PART_BACKGROUND = 0
};

enum ngl_slider_part {
    NGL_SLIDER_PART_TRACK = 0,
    NGL_SLIDER_PART_TRACK_V = 1,
    NGL_SLIDER_PART_FILL = 2,
    NGL_SLIDER_PART_FILL_V = 3,
    NGL_SLIDER_PART_THUMB = 4,
    NGL_SLIDER_PART_THUMB_V = 5,
    NGL_SLIDER_PART_THUMB_HOVER = 6,
    NGL_SLIDER_PART_THUMB_HOVER_V = 7,
    NGL_SLIDER_PART_THUMB_PRESSED = 8,
    NGL_SLIDER_PART_THUMB_PRESSED_V = 9,
    NGL_SLIDER_PART_THUMB_DISABLED = 10,
    NGL_SLIDER_PART_THUMB_DISABLED_V = 11
};

enum ngl_progressbar_part {
    NGL_PROGRESSBAR_PART_TRACK = 0,
    NGL_PROGRESSBAR_PART_TRACK_V = 1,
    NGL_PROGRESSBAR_PART_FILL = 2,
    NGL_PROGRESSBAR_PART_FILL_V = 3
};

#define NGL_PART_MAX 64

#define NGL_EVENT_TEXT_MAX 128

typedef struct ngl_event {
    int32_t type;
    int32_t x;
    int32_t y;
    int32_t button;
    int32_t down;
    int32_t delta;
    int32_t shift;
    int32_t key;
    int32_t text_len;
    uint64_t node;
    uint8_t text[NGL_EVENT_TEXT_MAX];
} ngl_event;

NGL_API const char* ngl_version(void);
NGL_API const char* ngl_last_error(void);

NGL_API int32_t ngl_app_init(void);
NGL_API int32_t ngl_app_init_windowed(const char* title, int32_t w, int32_t h,
                                      int32_t minw, int32_t minh);
NGL_API ngl_node ngl_create_window(void);
NGL_API void ngl_destroy(ngl_node node);
NGL_API void ngl_set_fullscreen(ngl_node window, int value);
NGL_API void ngl_show_window(ngl_node window);
NGL_API void ngl_quit(void);
NGL_API int32_t ngl_quitting(void);
NGL_API void ngl_process(void);

NGL_API ngl_node ngl_create_panel(ngl_node parent);
NGL_API ngl_node ngl_create_label(ngl_node parent);
NGL_API ngl_node ngl_create_picture(ngl_node parent);
NGL_API ngl_node ngl_create_shape(ngl_node parent, int32_t shape);
/* Shape geometry: angle in degrees, normalized points in [0,1]^2 for custom. */
NGL_API void ngl_set_shape_angle(ngl_node node, float degrees);
NGL_API float ngl_get_shape_angle(ngl_node node);
NGL_API void ngl_set_shape_points(ngl_node node, const float* points,
                                  int32_t point_count);
NGL_API int32_t ngl_get_shape_point_count(ngl_node node);
NGL_API int32_t ngl_get_shape(ngl_node node);
NGL_API ngl_node ngl_create_edit(ngl_node parent);
NGL_API ngl_node ngl_create_button(ngl_node parent);
NGL_API ngl_node ngl_create_checkbox(ngl_node parent);
NGL_API ngl_node ngl_create_listbox(ngl_node parent);
NGL_API ngl_node ngl_create_tree(ngl_node parent);
NGL_API ngl_node ngl_create_flow(ngl_node parent);
NGL_API ngl_node ngl_create_slider(ngl_node parent);
NGL_API ngl_node ngl_create_progressbar(ngl_node parent);
NGL_API ngl_node ngl_create_scroll(ngl_node parent);
NGL_API ngl_node ngl_create_memo(ngl_node parent);
NGL_API ngl_node ngl_create_combobox(ngl_node parent);
NGL_API ngl_node ngl_create_pages(ngl_node parent);
NGL_API ngl_node ngl_pages_add_page(ngl_node parent, const char* caption);

NGL_API void ngl_set_x(ngl_node node, int32_t value);
NGL_API void ngl_set_y(ngl_node node, int32_t value);
NGL_API void ngl_set_w(ngl_node node, int32_t value);
NGL_API void ngl_set_h(ngl_node node, int32_t value);
NGL_API int32_t ngl_get_x(ngl_node node);
NGL_API int32_t ngl_get_y(ngl_node node);
NGL_API int32_t ngl_get_w(ngl_node node);
NGL_API int32_t ngl_get_h(ngl_node node);
NGL_API void ngl_set_visible(ngl_node node, int value);
NGL_API int32_t ngl_get_visible(ngl_node node);
NGL_API void ngl_set_enabled(ngl_node node, int value);
NGL_API void ngl_set_parent(ngl_node node, ngl_node parent);
NGL_API void ngl_move_node(ngl_node node, ngl_node parent, int32_t index);
NGL_API void ngl_raise(ngl_node node);

NGL_API void ngl_set_text(ngl_node node, const char* value);
NGL_API const char* ngl_get_text(ngl_node node);
NGL_API void ngl_set_align(ngl_node node, int32_t value);
NGL_API void ngl_set_layout_align(ngl_node node, int32_t value);
NGL_API void ngl_set_color(ngl_node node, uint32_t rgba);
NGL_API void ngl_set_transparent(ngl_node node, int value);
NGL_API void ngl_set_border(ngl_node node, int value);
NGL_API void ngl_set_font_name(ngl_node node, const char* name);
NGL_API void ngl_set_font_size(ngl_node node, int32_t value);
NGL_API void ngl_set_font_height(ngl_node node, int32_t value);
NGL_API void ngl_set_font_color(ngl_node node, uint32_t rgba);
NGL_API void ngl_set_font_style(ngl_node node, int32_t style);
NGL_API void ngl_set_text_align(ngl_node node, int32_t value);
NGL_API void ngl_set_text_layout(ngl_node node, int32_t value);
NGL_API void ngl_set_pencolor(ngl_node node, uint32_t rgba);
NGL_API void ngl_set_brushcolor(ngl_node node, uint32_t rgba);
NGL_API void ngl_set_pen_width(ngl_node node, int32_t value);
NGL_API void ngl_set_pen_none(ngl_node node, int value);
NGL_API void ngl_set_brush_none(ngl_node node, int value);
NGL_API void ngl_set_autosize(ngl_node node, int value);
NGL_API void ngl_set_autowrap(ngl_node node, int value);
NGL_API void ngl_set_password_char(ngl_node node, int32_t codepoint);
NGL_API void ngl_set_edit_border(ngl_node node, int value);
NGL_API void ngl_set_stretch(ngl_node node, int value);
NGL_API void ngl_set_double_buffered(ngl_node node, int value);
NGL_API void ngl_set_click_through(ngl_node node, int value);
NGL_API void ngl_set_clip_children(ngl_node node, int value);
NGL_API void ngl_set_focus(ngl_node node);
/* Edit: positions are Unicode code point indices (0..length of text).
 * Non-Edit getters return -1, actions return 0/no-op. */
NGL_API int32_t ngl_edit_get_cursor(ngl_node node);
NGL_API void ngl_edit_set_cursor(ngl_node node, int32_t pos);
NGL_API int32_t ngl_edit_get_sel_start(ngl_node node);
NGL_API int32_t ngl_edit_get_sel_end(ngl_node node);
NGL_API void ngl_edit_set_selection(ngl_node node, int32_t start, int32_t end);
NGL_API void ngl_edit_select_all(ngl_node node);
NGL_API int32_t ngl_edit_copy(ngl_node node);
NGL_API int32_t ngl_edit_cut(ngl_node node);
NGL_API int32_t ngl_edit_paste(ngl_node node);
/* Shared UTF-8 clipboard (system clipboard in windowed mode, process-local
 * buffer in headless mode). */
NGL_API int32_t ngl_clipboard_set_text(const char* text);
NGL_API const char* ngl_clipboard_get_text(void);
NGL_API void ngl_set_image(ngl_node node, uint32_t image_id);
NGL_API void ngl_set_margin(ngl_node node, int32_t value);
NGL_API void ngl_set_childmargin(ngl_node node, int32_t value);

NGL_API void ngl_set_value(ngl_node node, int32_t value);
NGL_API void ngl_set_button_pressed(ngl_node node, int32_t value);
NGL_API void ngl_set_checked(ngl_node node, int value);
NGL_API void ngl_set_index(ngl_node node, int32_t value);
NGL_API void ngl_set_tabs_visible(ngl_node node, int value);
NGL_API void ngl_set_lines_count(ngl_node node, int32_t value);
NGL_API void ngl_set_line(ngl_node node, int32_t index, const char* value);
NGL_API void ngl_set_all_lines(ngl_node node, const char* value);
NGL_API void ngl_set_vertical(ngl_node node, int value);
NGL_API void ngl_set_flow_scrollable(ngl_node node, int value);
NGL_API void ngl_set_horiz_scroll(ngl_node node, int value);
NGL_API void ngl_set_vert_scroll(ngl_node node, int value);
NGL_API int32_t ngl_get_value(ngl_node node);
NGL_API int32_t ngl_get_button_pressed(ngl_node node);
NGL_API int32_t ngl_get_index(ngl_node node);
NGL_API int32_t ngl_get_tabs_visible(ngl_node node);
NGL_API int32_t ngl_get_checked(ngl_node node);

/* Tree nodes: ids remain stable until removed/cleared; -1 is none/no parent.
 * Toggle event: node = tree, button = node id, down = 1 expanded / 0 collapsed. */
NGL_API int32_t ngl_tree_add_node(ngl_node node, int32_t parent_id,
                                  const char* text, int32_t expanded);
NGL_API void ngl_tree_remove_node(ngl_node node, int32_t node_id);
NGL_API void ngl_tree_clear(ngl_node node);
NGL_API void ngl_tree_set_node_text(ngl_node node, int32_t node_id, const char* text);
NGL_API void ngl_tree_set_expanded(ngl_node node, int32_t node_id, int32_t expanded);
NGL_API int32_t ngl_tree_get_expanded(ngl_node node, int32_t node_id);

NGL_API int32_t ngl_load_images(const char* directory, const char* checksum_ignored);
NGL_API int32_t ngl_measure_text(const char* font_name, int32_t height, int bold, const char* text);
NGL_API void ngl_set_font_mode(int32_t mode); /* 0 = ClearType, 1 = grayscale */
NGL_API void ngl_set_caret_enabled(int value);
NGL_API int32_t ngl_poll_event(ngl_event* out);
NGL_API int32_t ngl_capture_png(const char* path);
NGL_API int32_t ngl_paint_count(void);
NGL_API int32_t ngl_pending_events(void);

/* Editor extensions: dynamic textures, 9-slice, zoomed viewports, dialogs. */
NGL_API int32_t ngl_load_texture(const char* path);
NGL_API void ngl_free_texture(int32_t image_id);
NGL_API void ngl_set_nine_slice(ngl_node node, int32_t l, int32_t t,
                                int32_t r, int32_t b, float scale);
NGL_API void ngl_set_viewport(ngl_node node, int enabled, float scale,
                              float offx, float offy);
NGL_API void ngl_set_cursor(int32_t kind);
NGL_API ngl_node ngl_get_focus(void);
NGL_API const char* ngl_pick_folder(const char* title, const char* initial);
NGL_API const char* ngl_pick_project(const char* title, const char* initial);
NGL_API const char* ngl_pick_png(const char* title, const char* initial);
NGL_API int32_t ngl_pick_color(const char* title, uint32_t initial_rgba,
                               uint32_t* out_rgba);
NGL_API int32_t ngl_node_valid(ngl_node node);
NGL_API int32_t ngl_wait_process(int32_t timeout_ms);
NGL_API void ngl_request_render(void);

/* Scrollable containers: nkScroll (and nkMemo for position/max getters).
 * Content coordinates stay unchanged; the offset is applied by the viewport.
 * ngl_set_flow_scrollable is a legacy no-op. Event NGL_EVT_SCROLL carries
 * x/y = offsets and delta/key = maxima for nkScroll. */
NGL_API void ngl_set_scroll_mode(ngl_node node, int32_t axis, int32_t mode);
NGL_API int32_t ngl_get_scroll_mode(ngl_node node, int32_t axis);
NGL_API void ngl_set_scrollbar_width(ngl_node node, int32_t value);
NGL_API int32_t ngl_get_scrollbar_width(ngl_node node);
NGL_API void ngl_set_scroll_content_size(ngl_node node, int32_t w, int32_t h);
NGL_API void ngl_set_scroll_pos(ngl_node node, int32_t x, int32_t y);
NGL_API int32_t ngl_get_scroll_x(ngl_node node);
NGL_API int32_t ngl_get_scroll_y(ngl_node node);
NGL_API int32_t ngl_get_scroll_max_x(ngl_node node);
NGL_API int32_t ngl_get_scroll_max_y(ngl_node node);
NGL_API void ngl_scroll_into_view(ngl_node node, ngl_node child);
NGL_API void ngl_set_scroll_interactive(ngl_node node, int value);
NGL_API void ngl_set_scroll_v(ngl_node node, int value);
NGL_API void ngl_set_scroll_h(ngl_node node, int value);
NGL_API int32_t ngl_get_scroll_v(ngl_node node);
NGL_API int32_t ngl_get_scroll_h(ngl_node node);
NGL_API void ngl_set_scrollbar_image(ngl_node node, int32_t axis, int32_t part,
                                     int32_t image_id, int32_t l, int32_t t,
                                     int32_t r, int32_t b, float scale);

/* Skin images for the new controls (PNG texture ids from load_images/load_texture).
 * image_id < 0 clears the part. */
NGL_API void ngl_set_part_image(ngl_node node, int32_t part, int32_t image_id,
                                int32_t l, int32_t t, int32_t r, int32_t b,
                                float scale);
NGL_API int32_t ngl_get_part_image(ngl_node node, int32_t part);

#ifdef __cplusplus
}
#endif
