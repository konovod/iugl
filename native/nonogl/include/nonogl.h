#pragma once
#include <stdint.h>

/* nonogl - retained-mode UI backend over OpenGL 3.3 (Free Pascal DLL).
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
    NGL_SHAPE_ROUND_RECT = 7
};

enum ngl_align { NGL_ALIGN_LEFT = 0, NGL_ALIGN_CENTER = 1, NGL_ALIGN_RIGHT = 2 };
enum ngl_valign { NGL_VALIGN_TOP = 0, NGL_VALIGN_CENTER = 1, NGL_VALIGN_BOTTOM = 2 };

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
    NGL_EVT_SCROLL = 10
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
NGL_API ngl_node ngl_create_edit(ngl_node parent);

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
NGL_API void ngl_set_image(ngl_node node, uint32_t image_id);
NGL_API void ngl_set_margin(ngl_node node, int32_t value);
NGL_API void ngl_set_childmargin(ngl_node node, int32_t value);

NGL_API void ngl_set_value(ngl_node node, int32_t value);
NGL_API void ngl_set_checked(ngl_node node, int value);
NGL_API void ngl_set_index(ngl_node node, int32_t value);
NGL_API void ngl_set_lines_count(ngl_node node, int32_t value);
NGL_API void ngl_set_line(ngl_node node, int32_t index, const char* value);
NGL_API void ngl_set_all_lines(ngl_node node, const char* value);
NGL_API void ngl_set_vertical(ngl_node node, int value);
NGL_API void ngl_set_flow_scrollable(ngl_node node, int value);
NGL_API void ngl_set_horiz_scroll(ngl_node node, int value);
NGL_API void ngl_set_vert_scroll(ngl_node node, int value);
NGL_API int32_t ngl_get_value(ngl_node node);
NGL_API int32_t ngl_get_index(ngl_node node);
NGL_API int32_t ngl_get_checked(ngl_node node);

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
NGL_API int32_t ngl_node_valid(ngl_node node);
NGL_API int32_t ngl_wait_process(int32_t timeout_ms);
NGL_API void ngl_request_render(void);

/* Panel scrolling. Content coordinates stay unchanged; the offset is applied
 * by the viewport. Event NGL_EVT_SCROLL carries x/y = offsets and
 * delta/key = maximum offsets. */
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

#ifdef __cplusplus
}
#endif
