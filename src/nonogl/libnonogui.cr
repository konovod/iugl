# Crystal-side semantic API and the raw C binding of the nonogl library.
# The C library is linked as "nonogl" (nonogl.lib / nonogl.dll).
module NONOGUI
  alias MyComponent = UInt64
  alias MyWindow = UInt64

  enum Align
    None
    Client
    Top
    Bottom
    Left
    Right
    Center
  end

  enum EventType
    Quitting
    Click
    Change
    MouseButton
    MouseMove
    MouseBorder
    Keyboard
    Wheel
    Scroll
  end

  @[Flags]
  enum EventTypes
    Quitting
    Click
    Change
    MouseButton
    MouseMove
    MouseBorder
    Keyboard
    Wheel
    Scroll
  end

  enum TextAlign
    Left
    Center
    Right
  end

  enum TextLayout
    Top
    Center
    Bottom
  end

  enum ShapeType
    Ellipse
    Rect
    TriaUp
    TriaDown
    TriaLeft
    TriaRight
    Diamond
    RoundRect
  end

  @[Flags]
  enum FontStyle : Int32
    Bold      = 1
    Italic    = 2
    Underline = 4
    Strikeout = 8
  end

  alias Color = UInt32

  enum RawEventType
    None        = 0
    Click       = 1
    Change      = 2
    MouseButton = 3
    MouseMove   = 4
    MouseBorder = 5
    Keyboard    = 6
    Wheel       = 7
    Resize      = 8
    CloseRequest = 9
    Scroll      = 10
  end

  # Skin part ids (see native/nonogl/include/nonogl.h).
  BUTTON_PART_NORMAL                = 0
  BUTTON_PART_HOVER                 = 1
  BUTTON_PART_PRESSED               = 2
  BUTTON_PART_DISABLED              = 3

  CHECKBOX_PART_BOX                 = 0
  CHECKBOX_PART_BOX_HOVER           = 1
  CHECKBOX_PART_BOX_PRESSED         = 2
  CHECKBOX_PART_BOX_CHECKED         = 3
  CHECKBOX_PART_BOX_CHECKED_HOVER   = 4
  CHECKBOX_PART_BOX_CHECKED_PRESSED = 5
  CHECKBOX_PART_BOX_DISABLED        = 6
  CHECKBOX_PART_BOX_CHECKED_DISABLED = 7
  CHECKBOX_PART_CHECK               = 8

  LISTBOX_PART_BACKGROUND           = 0
  LISTBOX_PART_ROW                  = 1
  LISTBOX_PART_ROW_HOVER            = 2
  LISTBOX_PART_ROW_SELECTED         = 3
  LISTBOX_PART_ROW_SELECTED_HOVER   = 4
  LISTBOX_PART_ROW_DISABLED         = 5

  FLOW_PART_BACKGROUND              = 0

  SLIDER_PART_TRACK                 = 0
  SLIDER_PART_TRACK_V               = 1
  SLIDER_PART_FILL                  = 2
  SLIDER_PART_FILL_V                = 3
  SLIDER_PART_THUMB                 = 4
  SLIDER_PART_THUMB_V               = 5
  SLIDER_PART_THUMB_HOVER           = 6
  SLIDER_PART_THUMB_HOVER_V         = 7
  SLIDER_PART_THUMB_PRESSED         = 8
  SLIDER_PART_THUMB_PRESSED_V       = 9
  SLIDER_PART_THUMB_DISABLED        = 10
  SLIDER_PART_THUMB_DISABLED_V      = 11

  PROGRESSBAR_PART_TRACK            = 0
  PROGRESSBAR_PART_TRACK_V          = 1
  PROGRESSBAR_PART_FILL             = 2
  PROGRESSBAR_PART_FILL_V           = 3

  struct ScrollEvent
    getter typ : Int32
    getter x : Int32
    getter y : Int32
    getter max_x : Int32
    getter max_y : Int32

    def initialize(@typ : Int32, @x : Int32, @y : Int32, @max_x : Int32, @max_y : Int32)
    end
  end

  struct ClickEvent
    getter typ : Int32

    def initialize(@typ : Int32)
    end
  end

  struct MouseButtonEvent
    getter typ : Int32
    getter x : Int32
    getter y : Int32
    getter button : Int32
    getter down : Bool

    def initialize(@typ : Int32, @x : Int32, @y : Int32, @button : Int32, @down : Bool)
    end
  end

  struct MouseMoveEvent
    getter typ : Int32
    getter x : Int32
    getter y : Int32
    getter shift : Int32

    def initialize(@typ : Int32, @x : Int32, @y : Int32, @shift : Int32)
    end
  end

  struct ChangeEvent
    getter typ : Int32
    getter value : Int32
    getter text : String

    def initialize(@typ : Int32, @value : Int32, @text : String)
    end
  end

  struct MouseBorderEvent
    getter typ : Int32
    getter entered : Bool

    def initialize(@typ : Int32, @entered : Bool)
    end
  end

  struct KeyboardEvent
    getter typ : Int32
    getter scancode : Int32
    getter down : Bool

    def initialize(@typ : Int32, @scancode : Int32, @down : Bool)
    end
  end

  struct WheelEvent
    getter typ : Int32
    getter x : Int32
    getter y : Int32
    getter delta : Int32
    getter shift : Int32

    def initialize(@typ : Int32, @x : Int32, @y : Int32, @delta : Int32, @shift : Int32)
    end
  end
end

# Layout mirrors ngl_event in native/nonogl/include/nonogl.h.
@[Extern]
struct RawEvent
  property type : Int32 = 0
  property x : Int32 = 0
  property y : Int32 = 0
  property button : Int32 = 0
  property down : Int32 = 0
  property delta : Int32 = 0
  property shift : Int32 = 0
  property key : Int32 = 0
  property text_len : Int32 = 0
  property node : UInt64 = 0_u64
  property text : UInt8[128] = StaticArray(UInt8, 128).new(0_u8)
end

@[Link("nonogl")]
lib NONOGL
  alias MyComponent = UInt64
  alias MyWindow = UInt64

  fun version = ngl_version : UInt8*
  fun last_error = ngl_last_error : UInt8*
  fun app_init = ngl_app_init : Int32
  fun app_init_windowed = ngl_app_init_windowed(title : UInt8*, w : Int32, h : Int32, minw : Int32, minh : Int32) : Int32
  fun process = ngl_process
  fun quitting = ngl_quitting : Int32
  fun quit = ngl_quit
  fun destroy = ngl_destroy(c : MyComponent)
  fun create_window = ngl_create_window : MyWindow
  fun show_window = ngl_show_window(c : MyWindow)
  fun set_fullscreen = ngl_set_fullscreen(c : MyComponent, value : Bool)

  fun poll_event = ngl_poll_event(ev : Void*) : Int32
  fun capture_png = ngl_capture_png(path : UInt8*) : Int32
  fun paint_count = ngl_paint_count : Int32
  fun pending_events = ngl_pending_events : Int32

  fun set_visible = ngl_set_visible(c : MyComponent, value : Bool)
  fun get_visible = ngl_get_visible(c : MyComponent) : Bool
  fun set_x = ngl_set_x(c : MyComponent, value : Int32)
  fun set_y = ngl_set_y(c : MyComponent, value : Int32)
  fun set_w = ngl_set_w(c : MyComponent, value : Int32)
  fun set_h = ngl_set_h(c : MyComponent, value : Int32)
  fun get_x = ngl_get_x(c : MyComponent) : Int32
  fun get_y = ngl_get_y(c : MyComponent) : Int32
  fun get_w = ngl_get_w(c : MyComponent) : Int32
  fun get_h = ngl_get_h(c : MyComponent) : Int32

  fun set_text = ngl_set_text(c : MyComponent, value : UInt8*)
  fun get_text = ngl_get_text(c : MyComponent) : UInt8*
  fun set_enabled = ngl_set_enabled(c : MyComponent, value : Bool)
  fun set_align = ngl_set_align(c : MyComponent, value : NONOGUI::Align)
  fun set_layout_align = ngl_set_layout_align(c : MyComponent, value : NONOGUI::Align)
  fun set_parent = ngl_set_parent(c : MyComponent, value : MyComponent)
  fun move_node = ngl_move_node(c : MyComponent, parent : MyComponent, index : Int32)
  fun bring_to_front = ngl_raise(c : MyComponent)

  fun set_value = ngl_set_value(c : MyComponent, value : Int32)
  fun set_button_pressed = ngl_set_button_pressed(c : MyComponent, value : Bool)
  fun set_checked = ngl_set_checked(c : MyComponent, value : Bool)
  fun set_index = ngl_set_index(c : MyComponent, value : Int32)
  fun set_lines_count = ngl_set_lines_count(c : MyComponent, value : Int32)
  fun set_line = ngl_set_line(c : MyComponent, index : Int32, value : UInt8*)
  fun set_all_lines = ngl_set_all_lines(c : MyComponent, value : UInt8*)
  fun set_vertical = ngl_set_vertical(c : MyComponent, value : Bool)
  fun set_flow_scrollable = ngl_set_flow_scrollable(c : MyComponent, value : Bool)
  fun set_horiz_scroll = ngl_set_horiz_scroll(c : MyComponent, value : Bool)
  fun set_vert_scroll = ngl_set_vert_scroll(c : MyComponent, value : Bool)
  fun set_autowrap = ngl_set_autowrap(c : MyComponent, value : Bool)
  fun set_border = ngl_set_border(c : MyComponent, value : Bool)
  fun set_pencolor = ngl_set_pencolor(c : MyComponent, color : NONOGUI::Color)
  fun set_brushcolor = ngl_set_brushcolor(c : MyComponent, color : NONOGUI::Color)
  fun set_margin = ngl_set_margin(c : MyComponent, value : Int32)
  fun set_childmargin = ngl_set_childmargin(c : MyComponent, value : Int32)
  fun set_font_name = ngl_set_font_name(c : MyComponent, name : UInt8*)
  fun set_font_size = ngl_set_font_size(c : MyComponent, size : Int32)
  fun set_font_color = ngl_set_font_color(c : MyComponent, color : NONOGUI::Color)
  fun set_font_style = ngl_set_font_style(c : MyComponent, style : NONOGUI::FontStyle)

  fun set_color = ngl_set_color(c : MyComponent, color : NONOGUI::Color)
  fun set_transparent = ngl_set_transparent(c : MyComponent, value : Bool)
  fun set_font_height = ngl_set_font_height(c : MyComponent, value : Int32)
  fun set_text_align = ngl_set_text_align(c : MyComponent, value : NONOGUI::TextAlign)
  fun set_text_layout = ngl_set_text_layout(c : MyComponent, value : NONOGUI::TextLayout)
  fun set_pen_width = ngl_set_pen_width(c : MyComponent, value : Int32)
  fun set_pen_none = ngl_set_pen_none(c : MyComponent, value : Bool)
  fun set_brush_none = ngl_set_brush_none(c : MyComponent, value : Bool)
  fun set_autosize = ngl_set_autosize(c : MyComponent, value : Bool)
  fun set_password_char = ngl_set_password_char(c : MyComponent, value : Int32)
  fun set_edit_border = ngl_set_edit_border(c : MyComponent, value : Bool)
  fun set_stretch = ngl_set_stretch(c : MyComponent, value : Bool)
  fun set_double_buffered = ngl_set_double_buffered(c : MyComponent, value : Bool)
  fun set_click_through = ngl_set_click_through(c : MyComponent, value : Bool)
  fun set_clip_children = ngl_set_clip_children(c : MyComponent, value : Bool)
  fun set_focus = ngl_set_focus(c : MyComponent)
  fun measure_text = ngl_measure_text(name : UInt8*, height : Int32, bold : Bool, text : UInt8*) : Int32
  fun set_font_mode = ngl_set_font_mode(mode : Int32)
  fun set_caret_enabled = ngl_set_caret_enabled(value : Bool)

  fun get_value = ngl_get_value(c : MyComponent) : Int32
  fun get_button_pressed = ngl_get_button_pressed(c : MyComponent) : Bool
  fun get_index = ngl_get_index(c : MyComponent) : Int32
  fun get_checked = ngl_get_checked(c : MyComponent) : Bool

  fun load_images = ngl_load_images(images_dir : UInt8*, checksum : UInt8*) : Int32
  fun set_image = ngl_set_image(c : MyComponent, img : UInt32)

  fun set_scroll_mode = ngl_set_scroll_mode(c : MyComponent, axis : Int32, mode : Int32)
  fun get_scroll_mode = ngl_get_scroll_mode(c : MyComponent, axis : Int32) : Int32
  fun set_scrollbar_width = ngl_set_scrollbar_width(c : MyComponent, value : Int32)
  fun get_scrollbar_width = ngl_get_scrollbar_width(c : MyComponent) : Int32
  fun set_scroll_content_size = ngl_set_scroll_content_size(c : MyComponent, w : Int32, h : Int32)
  fun set_scroll_pos = ngl_set_scroll_pos(c : MyComponent, x : Int32, y : Int32)
  fun get_scroll_x = ngl_get_scroll_x(c : MyComponent) : Int32
  fun get_scroll_y = ngl_get_scroll_y(c : MyComponent) : Int32
  fun get_scroll_max_x = ngl_get_scroll_max_x(c : MyComponent) : Int32
  fun get_scroll_max_y = ngl_get_scroll_max_y(c : MyComponent) : Int32
  fun scroll_into_view = ngl_scroll_into_view(c : MyComponent, child : MyComponent)
  fun set_scroll_interactive = ngl_set_scroll_interactive(c : MyComponent, value : Bool)
  fun set_scroll_v = ngl_set_scroll_v(c : MyComponent, value : Bool)
  fun set_scroll_h = ngl_set_scroll_h(c : MyComponent, value : Bool)
  fun get_scroll_v = ngl_get_scroll_v(c : MyComponent) : Bool
  fun get_scroll_h = ngl_get_scroll_h(c : MyComponent) : Bool
  fun set_scrollbar_image = ngl_set_scrollbar_image(c : MyComponent, axis : Int32, part : Int32, image_id : Int32, l : Int32, t : Int32, r : Int32, b : Int32, scale : Float32)
  fun set_part_image = ngl_set_part_image(c : MyComponent, part : Int32, image_id : Int32, l : Int32, t : Int32, r : Int32, b : Int32, scale : Float32)
  fun get_part_image = ngl_get_part_image(c : MyComponent, part : Int32) : Int32

  fun create_label = ngl_create_label(w : MyWindow) : MyComponent
  fun create_edit = ngl_create_edit(w : MyWindow) : MyComponent
  fun create_panel = ngl_create_panel(w : MyWindow) : MyComponent
  fun create_picture = ngl_create_picture(w : MyWindow) : MyComponent
  fun create_shape = ngl_create_shape(w : MyWindow, typ : NONOGUI::ShapeType) : MyComponent
  fun create_button = ngl_create_button(w : MyWindow) : MyComponent
  fun create_checkbox = ngl_create_checkbox(w : MyWindow) : MyComponent
  fun create_listbox = ngl_create_listbox(w : MyWindow) : MyComponent
  fun create_flow = ngl_create_flow(w : MyWindow) : MyComponent
  fun create_slider = ngl_create_slider(w : MyWindow) : MyComponent
  fun create_progressbar = ngl_create_progressbar(w : MyWindow) : MyComponent
  fun create_scroll = ngl_create_scroll(w : MyWindow) : MyComponent
  fun create_memo = ngl_create_memo(w : MyWindow) : MyComponent
  fun create_combobox = ngl_create_combobox(w : MyWindow) : MyComponent
  fun create_pages = ngl_create_pages(w : MyWindow) : MyComponent
  fun pages_add_page = ngl_pages_add_page(w : MyWindow, caption : UInt8*) : MyComponent

  # Editor extensions
  fun load_texture = ngl_load_texture(path : UInt8*) : Int32
  fun free_texture = ngl_free_texture(image_id : Int32)
  fun set_nine_slice = ngl_set_nine_slice(c : MyComponent, l : Int32, t : Int32, r : Int32, b : Int32, scale : Float32)
  fun set_viewport = ngl_set_viewport(c : MyComponent, enabled : Bool, scale : Float32, offx : Float32, offy : Float32)
  fun set_cursor = ngl_set_cursor(kind : Int32)
  fun get_focus = ngl_get_focus : MyComponent
  fun pick_folder = ngl_pick_folder(title : UInt8*, initial : UInt8*) : UInt8*
  fun pick_project = ngl_pick_project(title : UInt8*, initial : UInt8*) : UInt8*
  fun pick_png = ngl_pick_png(title : UInt8*, initial : UInt8*) : UInt8*
  fun node_valid = ngl_node_valid(c : MyComponent) : Int32
  fun wait_process = ngl_wait_process(timeout_ms : Int32) : Int32
  fun request_render = ngl_request_render
end
