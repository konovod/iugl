# Crystal-side semantic API and the raw C binding of the iugl library.
# The C library is linked as "iugl" (iugl.lib / iugl.dll).
# Public semantic API: types, constants and events.
module IUGL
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
    Line
    Bracket
    Arc
    Custom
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
    None         =  0
    Click        =  1
    Change       =  2
    MouseButton  =  3
    MouseMove    =  4
    MouseBorder  =  5
    Keyboard     =  6
    Wheel        =  7
    Resize       =  8
    CloseRequest =  9
    Scroll       = 10
    Toggle       = 11
  end

  # Skin part ids (see native/iugl/include/iugl.h).
  BUTTON_PART_NORMAL   = 0
  BUTTON_PART_HOVER    = 1
  BUTTON_PART_PRESSED  = 2
  BUTTON_PART_DISABLED = 3

  CHECKBOX_PART_BOX                  = 0
  CHECKBOX_PART_BOX_HOVER            = 1
  CHECKBOX_PART_BOX_PRESSED          = 2
  CHECKBOX_PART_BOX_CHECKED          = 3
  CHECKBOX_PART_BOX_CHECKED_HOVER    = 4
  CHECKBOX_PART_BOX_CHECKED_PRESSED  = 5
  CHECKBOX_PART_BOX_DISABLED         = 6
  CHECKBOX_PART_BOX_CHECKED_DISABLED = 7
  CHECKBOX_PART_CHECK                = 8

  LISTBOX_PART_BACKGROUND         = 0
  LISTBOX_PART_ROW                = 1
  LISTBOX_PART_ROW_HOVER          = 2
  LISTBOX_PART_ROW_SELECTED       = 3
  LISTBOX_PART_ROW_SELECTED_HOVER = 4
  LISTBOX_PART_ROW_DISABLED       = 5

  TREE_PART_BACKGROUND         = 0
  TREE_PART_ROW                = 1
  TREE_PART_ROW_HOVER          = 2
  TREE_PART_ROW_SELECTED       = 3
  TREE_PART_ROW_SELECTED_HOVER = 4
  TREE_PART_ROW_DISABLED       = 5

  FLOW_PART_BACKGROUND = 0

  SLIDER_PART_TRACK            =  0
  SLIDER_PART_TRACK_V          =  1
  SLIDER_PART_FILL             =  2
  SLIDER_PART_FILL_V           =  3
  SLIDER_PART_THUMB            =  4
  SLIDER_PART_THUMB_V          =  5
  SLIDER_PART_THUMB_HOVER      =  6
  SLIDER_PART_THUMB_HOVER_V    =  7
  SLIDER_PART_THUMB_PRESSED    =  8
  SLIDER_PART_THUMB_PRESSED_V  =  9
  SLIDER_PART_THUMB_DISABLED   = 10
  SLIDER_PART_THUMB_DISABLED_V = 11

  PROGRESSBAR_PART_TRACK   = 0
  PROGRESSBAR_PART_TRACK_V = 1
  PROGRESSBAR_PART_FILL    = 2
  PROGRESSBAR_PART_FILL_V  = 3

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

  struct ToggleEvent
    getter typ : Int32
    getter value : Int32
    getter expanded : Bool

    def initialize(@typ : Int32, @value : Int32, @expanded : Bool)
    end

    def expanded? : Bool
      @expanded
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

# Layout mirrors ngl_event in native/iugl/include/iugl.h.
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

@[Link("iugl")]
lib LibIUGL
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
  fun set_align = ngl_set_align(c : MyComponent, value : IUGL::Align)
  fun set_layout_align = ngl_set_layout_align(c : MyComponent, value : IUGL::Align)
  fun set_parent = ngl_set_parent(c : MyComponent, value : MyComponent)
  fun move_node = ngl_move_node(c : MyComponent, parent : MyComponent, index : Int32)
  fun bring_to_front = ngl_raise(c : MyComponent)

  fun set_value = ngl_set_value(c : MyComponent, value : Int32)
  fun set_button_pressed = ngl_set_button_pressed(c : MyComponent, value : Bool)
  fun set_checked = ngl_set_checked(c : MyComponent, value : Bool)
  fun set_index = ngl_set_index(c : MyComponent, value : Int32)
  fun set_tabs_visible = ngl_set_tabs_visible(c : MyComponent, value : Bool)
  fun set_lines_count = ngl_set_lines_count(c : MyComponent, value : Int32)
  fun set_line = ngl_set_line(c : MyComponent, index : Int32, value : UInt8*)
  fun set_all_lines = ngl_set_all_lines(c : MyComponent, value : UInt8*)
  fun set_vertical = ngl_set_vertical(c : MyComponent, value : Bool)
  fun set_flow_scrollable = ngl_set_flow_scrollable(c : MyComponent, value : Bool)
  fun set_horiz_scroll = ngl_set_horiz_scroll(c : MyComponent, value : Bool)
  fun set_vert_scroll = ngl_set_vert_scroll(c : MyComponent, value : Bool)
  fun set_autowrap = ngl_set_autowrap(c : MyComponent, value : Bool)
  fun set_border = ngl_set_border(c : MyComponent, value : Bool)
  fun set_pencolor = ngl_set_pencolor(c : MyComponent, color : IUGL::Color)
  fun set_brushcolor = ngl_set_brushcolor(c : MyComponent, color : IUGL::Color)
  fun set_margin = ngl_set_margin(c : MyComponent, value : Int32)
  fun set_childmargin = ngl_set_childmargin(c : MyComponent, value : Int32)
  fun set_font_name = ngl_set_font_name(c : MyComponent, name : UInt8*)
  fun set_font_size = ngl_set_font_size(c : MyComponent, size : Int32)
  fun set_font_color = ngl_set_font_color(c : MyComponent, color : IUGL::Color)
  fun set_font_style = ngl_set_font_style(c : MyComponent, style : IUGL::FontStyle)

  fun set_color = ngl_set_color(c : MyComponent, color : IUGL::Color)
  fun set_transparent = ngl_set_transparent(c : MyComponent, value : Bool)
  fun set_font_height = ngl_set_font_height(c : MyComponent, value : Int32)
  fun set_text_align = ngl_set_text_align(c : MyComponent, value : IUGL::TextAlign)
  fun set_text_layout = ngl_set_text_layout(c : MyComponent, value : IUGL::TextLayout)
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
  fun edit_get_cursor = ngl_edit_get_cursor(c : MyComponent) : Int32
  fun edit_set_cursor = ngl_edit_set_cursor(c : MyComponent, pos : Int32)
  fun edit_get_sel_start = ngl_edit_get_sel_start(c : MyComponent) : Int32
  fun edit_get_sel_end = ngl_edit_get_sel_end(c : MyComponent) : Int32
  fun edit_set_selection = ngl_edit_set_selection(c : MyComponent, start_pos : Int32, end_pos : Int32)
  fun edit_select_all = ngl_edit_select_all(c : MyComponent)
  fun edit_copy = ngl_edit_copy(c : MyComponent) : Int32
  fun edit_cut = ngl_edit_cut(c : MyComponent) : Int32
  fun edit_paste = ngl_edit_paste(c : MyComponent) : Int32
  fun clipboard_set_text = ngl_clipboard_set_text(text : UInt8*) : Int32
  fun clipboard_get_text = ngl_clipboard_get_text : UInt8*
  fun measure_text = ngl_measure_text(name : UInt8*, height : Int32, bold : Bool, text : UInt8*) : Int32
  fun set_font_mode = ngl_set_font_mode(mode : Int32)
  fun set_caret_enabled = ngl_set_caret_enabled(value : Bool)

  fun get_value = ngl_get_value(c : MyComponent) : Int32
  fun get_button_pressed = ngl_get_button_pressed(c : MyComponent) : Bool
  fun get_index = ngl_get_index(c : MyComponent) : Int32
  fun get_tabs_visible = ngl_get_tabs_visible(c : MyComponent) : Bool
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

  fun tree_add_node = ngl_tree_add_node(c : MyComponent, parent_id : Int32, text : UInt8*, expanded : Int32) : Int32
  fun tree_remove_node = ngl_tree_remove_node(c : MyComponent, node_id : Int32)
  fun tree_clear = ngl_tree_clear(c : MyComponent)
  fun tree_set_node_text = ngl_tree_set_node_text(c : MyComponent, node_id : Int32, text : UInt8*)
  fun tree_set_expanded = ngl_tree_set_expanded(c : MyComponent, node_id : Int32, expanded : Int32)
  fun tree_get_expanded = ngl_tree_get_expanded(c : MyComponent, node_id : Int32) : Int32

  fun create_label = ngl_create_label(w : MyWindow) : MyComponent
  fun create_edit = ngl_create_edit(w : MyWindow) : MyComponent
  fun create_panel = ngl_create_panel(w : MyWindow) : MyComponent
  fun create_picture = ngl_create_picture(w : MyWindow) : MyComponent
  fun create_shape = ngl_create_shape(w : MyWindow, typ : IUGL::ShapeType) : MyComponent
  fun set_shape_angle = ngl_set_shape_angle(c : MyComponent, degrees : Float32)
  fun get_shape_angle = ngl_get_shape_angle(c : MyComponent) : Float32
  fun set_shape_points = ngl_set_shape_points(c : MyComponent, points : Float32*, point_count : Int32)
  fun get_shape_point_count = ngl_get_shape_point_count(c : MyComponent) : Int32
  fun get_shape = ngl_get_shape(c : MyComponent) : Int32
  fun create_button = ngl_create_button(w : MyWindow) : MyComponent
  fun create_checkbox = ngl_create_checkbox(w : MyWindow) : MyComponent
  fun create_listbox = ngl_create_listbox(w : MyWindow) : MyComponent
  fun create_tree = ngl_create_tree(w : MyWindow) : MyComponent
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
  fun pick_color = ngl_pick_color(title : UInt8*, initial_rgba : UInt32, out_rgba : UInt32*) : Int32
  fun node_valid = ngl_node_valid(c : MyComponent) : Int32
  fun wait_process = ngl_wait_process(timeout_ms : Int32) : Int32
  fun request_render = ngl_request_render
end

# Public thin wrappers over the C ABI. The prefix ngl_ is unchanged.
module IUGL
  def self.version : UInt8*
    LibIUGL.version
  end

  def self.last_error : UInt8*
    LibIUGL.last_error
  end

  def self.app_init : Int32
    LibIUGL.app_init
  end

  def self.app_init_windowed(title : String | UInt8*, w : Int32, h : Int32, minw : Int32, minh : Int32) : Int32
    LibIUGL.app_init_windowed((title.is_a?(String) ? title.to_unsafe : title), w, h, minw, minh)
  end

  def self.process
    LibIUGL.process
  end

  def self.quitting : Int32
    LibIUGL.quitting
  end

  def self.quit
    LibIUGL.quit
  end

  def self.destroy(c : MyComponent)
    LibIUGL.destroy(c)
  end

  def self.create_window : MyWindow
    LibIUGL.create_window
  end

  def self.show_window(c : MyWindow)
    LibIUGL.show_window(c)
  end

  def self.set_fullscreen(c : MyComponent, value : Bool)
    LibIUGL.set_fullscreen(c, value)
  end

  def self.poll_event(ev : Void*) : Int32
    LibIUGL.poll_event(ev)
  end

  def self.capture_png(path : String | UInt8*) : Int32
    LibIUGL.capture_png((path.is_a?(String) ? path.to_unsafe : path))
  end

  def self.paint_count : Int32
    LibIUGL.paint_count
  end

  def self.pending_events : Int32
    LibIUGL.pending_events
  end

  def self.set_visible(c : MyComponent, value : Bool)
    LibIUGL.set_visible(c, value)
  end

  def self.get_visible(c : MyComponent) : Bool
    LibIUGL.get_visible(c)
  end

  def self.set_x(c : MyComponent, value : Int32)
    LibIUGL.set_x(c, value)
  end

  def self.set_y(c : MyComponent, value : Int32)
    LibIUGL.set_y(c, value)
  end

  def self.set_w(c : MyComponent, value : Int32)
    LibIUGL.set_w(c, value)
  end

  def self.set_h(c : MyComponent, value : Int32)
    LibIUGL.set_h(c, value)
  end

  def self.get_x(c : MyComponent) : Int32
    LibIUGL.get_x(c)
  end

  def self.get_y(c : MyComponent) : Int32
    LibIUGL.get_y(c)
  end

  def self.get_w(c : MyComponent) : Int32
    LibIUGL.get_w(c)
  end

  def self.get_h(c : MyComponent) : Int32
    LibIUGL.get_h(c)
  end

  def self.set_text(c : MyComponent, value : String | UInt8*)
    LibIUGL.set_text(c, (value.is_a?(String) ? value.to_unsafe : value))
  end

  def self.get_text(c : MyComponent) : UInt8*
    LibIUGL.get_text(c)
  end

  def self.set_enabled(c : MyComponent, value : Bool)
    LibIUGL.set_enabled(c, value)
  end

  def self.set_align(c : MyComponent, value : IUGL::Align)
    LibIUGL.set_align(c, value)
  end

  def self.set_layout_align(c : MyComponent, value : IUGL::Align)
    LibIUGL.set_layout_align(c, value)
  end

  def self.set_parent(c : MyComponent, value : MyComponent)
    LibIUGL.set_parent(c, value)
  end

  def self.move_node(c : MyComponent, parent : MyComponent, index : Int32)
    LibIUGL.move_node(c, parent, index)
  end

  def self.bring_to_front(c : MyComponent)
    LibIUGL.bring_to_front(c)
  end

  def self.set_value(c : MyComponent, value : Int32)
    LibIUGL.set_value(c, value)
  end

  def self.set_button_pressed(c : MyComponent, value : Bool)
    LibIUGL.set_button_pressed(c, value)
  end

  def self.set_checked(c : MyComponent, value : Bool)
    LibIUGL.set_checked(c, value)
  end

  def self.set_index(c : MyComponent, value : Int32)
    LibIUGL.set_index(c, value)
  end

  def self.set_tabs_visible(c : MyComponent, value : Bool)
    LibIUGL.set_tabs_visible(c, value)
  end

  def self.set_lines_count(c : MyComponent, value : Int32)
    LibIUGL.set_lines_count(c, value)
  end

  def self.set_line(c : MyComponent, index : Int32, value : String | UInt8*)
    LibIUGL.set_line(c, index, (value.is_a?(String) ? value.to_unsafe : value))
  end

  def self.set_all_lines(c : MyComponent, value : String | UInt8*)
    LibIUGL.set_all_lines(c, (value.is_a?(String) ? value.to_unsafe : value))
  end

  def self.set_vertical(c : MyComponent, value : Bool)
    LibIUGL.set_vertical(c, value)
  end

  def self.set_flow_scrollable(c : MyComponent, value : Bool)
    LibIUGL.set_flow_scrollable(c, value)
  end

  def self.set_horiz_scroll(c : MyComponent, value : Bool)
    LibIUGL.set_horiz_scroll(c, value)
  end

  def self.set_vert_scroll(c : MyComponent, value : Bool)
    LibIUGL.set_vert_scroll(c, value)
  end

  def self.set_autowrap(c : MyComponent, value : Bool)
    LibIUGL.set_autowrap(c, value)
  end

  def self.set_border(c : MyComponent, value : Bool)
    LibIUGL.set_border(c, value)
  end

  def self.set_pencolor(c : MyComponent, color : IUGL::Color)
    LibIUGL.set_pencolor(c, color)
  end

  def self.set_brushcolor(c : MyComponent, color : IUGL::Color)
    LibIUGL.set_brushcolor(c, color)
  end

  def self.set_margin(c : MyComponent, value : Int32)
    LibIUGL.set_margin(c, value)
  end

  def self.set_childmargin(c : MyComponent, value : Int32)
    LibIUGL.set_childmargin(c, value)
  end

  def self.set_font_name(c : MyComponent, name : String | UInt8*)
    LibIUGL.set_font_name(c, (name.is_a?(String) ? name.to_unsafe : name))
  end

  def self.set_font_size(c : MyComponent, size : Int32)
    LibIUGL.set_font_size(c, size)
  end

  def self.set_font_color(c : MyComponent, color : IUGL::Color)
    LibIUGL.set_font_color(c, color)
  end

  def self.set_font_style(c : MyComponent, style : IUGL::FontStyle)
    LibIUGL.set_font_style(c, style)
  end

  def self.set_color(c : MyComponent, color : IUGL::Color)
    LibIUGL.set_color(c, color)
  end

  def self.set_transparent(c : MyComponent, value : Bool)
    LibIUGL.set_transparent(c, value)
  end

  def self.set_font_height(c : MyComponent, value : Int32)
    LibIUGL.set_font_height(c, value)
  end

  def self.set_text_align(c : MyComponent, value : IUGL::TextAlign)
    LibIUGL.set_text_align(c, value)
  end

  def self.set_text_layout(c : MyComponent, value : IUGL::TextLayout)
    LibIUGL.set_text_layout(c, value)
  end

  def self.set_pen_width(c : MyComponent, value : Int32)
    LibIUGL.set_pen_width(c, value)
  end

  def self.set_pen_none(c : MyComponent, value : Bool)
    LibIUGL.set_pen_none(c, value)
  end

  def self.set_brush_none(c : MyComponent, value : Bool)
    LibIUGL.set_brush_none(c, value)
  end

  def self.set_autosize(c : MyComponent, value : Bool)
    LibIUGL.set_autosize(c, value)
  end

  def self.set_password_char(c : MyComponent, value : Int32)
    LibIUGL.set_password_char(c, value)
  end

  def self.set_edit_border(c : MyComponent, value : Bool)
    LibIUGL.set_edit_border(c, value)
  end

  def self.set_stretch(c : MyComponent, value : Bool)
    LibIUGL.set_stretch(c, value)
  end

  def self.set_double_buffered(c : MyComponent, value : Bool)
    LibIUGL.set_double_buffered(c, value)
  end

  def self.set_click_through(c : MyComponent, value : Bool)
    LibIUGL.set_click_through(c, value)
  end

  def self.set_clip_children(c : MyComponent, value : Bool)
    LibIUGL.set_clip_children(c, value)
  end

  def self.set_focus(c : MyComponent)
    LibIUGL.set_focus(c)
  end

  def self.edit_get_cursor(c : MyComponent) : Int32
    LibIUGL.edit_get_cursor(c)
  end

  def self.edit_set_cursor(c : MyComponent, pos : Int32)
    LibIUGL.edit_set_cursor(c, pos)
  end

  def self.edit_get_sel_start(c : MyComponent) : Int32
    LibIUGL.edit_get_sel_start(c)
  end

  def self.edit_get_sel_end(c : MyComponent) : Int32
    LibIUGL.edit_get_sel_end(c)
  end

  def self.edit_set_selection(c : MyComponent, start_pos : Int32, end_pos : Int32)
    LibIUGL.edit_set_selection(c, start_pos, end_pos)
  end

  def self.edit_select_all(c : MyComponent)
    LibIUGL.edit_select_all(c)
  end

  def self.edit_copy(c : MyComponent) : Bool
    LibIUGL.edit_copy(c) != 0
  end

  def self.edit_cut(c : MyComponent) : Bool
    LibIUGL.edit_cut(c) != 0
  end

  def self.edit_paste(c : MyComponent) : Bool
    LibIUGL.edit_paste(c) != 0
  end

  def self.clipboard_set_text(text : String | UInt8*) : Bool
    LibIUGL.clipboard_set_text((text.is_a?(String) ? text.to_unsafe : text)) != 0
  end

  def self.clipboard_get_text : String
    ptr = LibIUGL.clipboard_get_text
    ptr.null? ? "" : String.new(ptr)
  end

  def self.measure_text(name : String | UInt8*, height : Int32, bold : Bool, text : String | UInt8*) : Int32
    LibIUGL.measure_text((name.is_a?(String) ? name.to_unsafe : name), height, bold, (text.is_a?(String) ? text.to_unsafe : text))
  end

  def self.set_font_mode(mode : Int32)
    LibIUGL.set_font_mode(mode)
  end

  def self.set_caret_enabled(value : Bool)
    LibIUGL.set_caret_enabled(value)
  end

  def self.get_value(c : MyComponent) : Int32
    LibIUGL.get_value(c)
  end

  def self.get_button_pressed(c : MyComponent) : Bool
    LibIUGL.get_button_pressed(c)
  end

  def self.get_index(c : MyComponent) : Int32
    LibIUGL.get_index(c)
  end

  def self.get_tabs_visible(c : MyComponent) : Bool
    LibIUGL.get_tabs_visible(c)
  end

  def self.get_checked(c : MyComponent) : Bool
    LibIUGL.get_checked(c)
  end

  def self.load_images(images_dir : String | UInt8*, checksum : String | UInt8*) : Int32
    LibIUGL.load_images((images_dir.is_a?(String) ? images_dir.to_unsafe : images_dir), (checksum.is_a?(String) ? checksum.to_unsafe : checksum))
  end

  def self.set_image(c : MyComponent, img : UInt32)
    LibIUGL.set_image(c, img)
  end

  def self.set_scroll_mode(c : MyComponent, axis : Int32, mode : Int32)
    LibIUGL.set_scroll_mode(c, axis, mode)
  end

  def self.get_scroll_mode(c : MyComponent, axis : Int32) : Int32
    LibIUGL.get_scroll_mode(c, axis)
  end

  def self.set_scrollbar_width(c : MyComponent, value : Int32)
    LibIUGL.set_scrollbar_width(c, value)
  end

  def self.get_scrollbar_width(c : MyComponent) : Int32
    LibIUGL.get_scrollbar_width(c)
  end

  def self.set_scroll_content_size(c : MyComponent, w : Int32, h : Int32)
    LibIUGL.set_scroll_content_size(c, w, h)
  end

  def self.set_scroll_pos(c : MyComponent, x : Int32, y : Int32)
    LibIUGL.set_scroll_pos(c, x, y)
  end

  def self.get_scroll_x(c : MyComponent) : Int32
    LibIUGL.get_scroll_x(c)
  end

  def self.get_scroll_y(c : MyComponent) : Int32
    LibIUGL.get_scroll_y(c)
  end

  def self.get_scroll_max_x(c : MyComponent) : Int32
    LibIUGL.get_scroll_max_x(c)
  end

  def self.get_scroll_max_y(c : MyComponent) : Int32
    LibIUGL.get_scroll_max_y(c)
  end

  def self.scroll_into_view(c : MyComponent, child : MyComponent)
    LibIUGL.scroll_into_view(c, child)
  end

  def self.set_scroll_interactive(c : MyComponent, value : Bool)
    LibIUGL.set_scroll_interactive(c, value)
  end

  def self.set_scroll_v(c : MyComponent, value : Bool)
    LibIUGL.set_scroll_v(c, value)
  end

  def self.set_scroll_h(c : MyComponent, value : Bool)
    LibIUGL.set_scroll_h(c, value)
  end

  def self.get_scroll_v(c : MyComponent) : Bool
    LibIUGL.get_scroll_v(c)
  end

  def self.get_scroll_h(c : MyComponent) : Bool
    LibIUGL.get_scroll_h(c)
  end

  def self.set_scrollbar_image(c : MyComponent, axis : Int32, part : Int32, image_id : Int32, l : Int32, t : Int32, r : Int32, b : Int32, scale : Float32)
    LibIUGL.set_scrollbar_image(c, axis, part, image_id, l, t, r, b, scale)
  end

  def self.set_part_image(c : MyComponent, part : Int32, image_id : Int32, l : Int32, t : Int32, r : Int32, b : Int32, scale : Float32)
    LibIUGL.set_part_image(c, part, image_id, l, t, r, b, scale)
  end

  def self.get_part_image(c : MyComponent, part : Int32) : Int32
    LibIUGL.get_part_image(c, part)
  end

  def self.create_label(w : MyWindow) : MyComponent
    LibIUGL.create_label(w)
  end

  def self.create_edit(w : MyWindow) : MyComponent
    LibIUGL.create_edit(w)
  end

  def self.create_panel(w : MyWindow) : MyComponent
    LibIUGL.create_panel(w)
  end

  def self.create_picture(w : MyWindow) : MyComponent
    LibIUGL.create_picture(w)
  end

  def self.create_shape(w : MyWindow, typ : IUGL::ShapeType) : MyComponent
    LibIUGL.create_shape(w, typ)
  end

  def self.set_shape_angle(c : MyComponent, degrees : Float32)
    LibIUGL.set_shape_angle(c, degrees)
  end

  def self.get_shape_angle(c : MyComponent) : Float32
    LibIUGL.get_shape_angle(c)
  end

  def self.set_shape_points(c : MyComponent, points : Array(Float32))
    count = points.size // 2
    if count == 0
      LibIUGL.set_shape_points(c, Pointer(Float32).null, 0)
    else
      LibIUGL.set_shape_points(c, points.to_unsafe, count)
    end
  end

  def self.get_shape_point_count(c : MyComponent) : Int32
    LibIUGL.get_shape_point_count(c)
  end

  def self.get_shape(c : MyComponent) : Int32
    LibIUGL.get_shape(c)
  end

  def self.create_button(w : MyWindow) : MyComponent
    LibIUGL.create_button(w)
  end

  def self.create_checkbox(w : MyWindow) : MyComponent
    LibIUGL.create_checkbox(w)
  end

  def self.create_listbox(w : MyWindow) : MyComponent
    LibIUGL.create_listbox(w)
  end

  def self.create_tree(w : MyWindow) : MyComponent
    LibIUGL.create_tree(w)
  end

  def self.tree_add_node(c : MyComponent, text : String, parent_id : Int32 = -1,
                         expanded : Bool = false) : Int32
    LibIUGL.tree_add_node(c, parent_id, text.to_unsafe, expanded ? 1 : 0)
  end

  def self.tree_remove_node(c : MyComponent, node_id : Int32)
    LibIUGL.tree_remove_node(c, node_id)
  end

  def self.tree_clear(c : MyComponent)
    LibIUGL.tree_clear(c)
  end

  def self.tree_set_node_text(c : MyComponent, node_id : Int32, text : String)
    LibIUGL.tree_set_node_text(c, node_id, text.to_unsafe)
  end

  def self.tree_set_expanded(c : MyComponent, node_id : Int32, expanded : Bool)
    LibIUGL.tree_set_expanded(c, node_id, expanded ? 1 : 0)
  end

  def self.tree_get_expanded(c : MyComponent, node_id : Int32) : Bool
    LibIUGL.tree_get_expanded(c, node_id) != 0
  end

  def self.create_flow(w : MyWindow) : MyComponent
    LibIUGL.create_flow(w)
  end

  def self.create_slider(w : MyWindow) : MyComponent
    LibIUGL.create_slider(w)
  end

  def self.create_progressbar(w : MyWindow) : MyComponent
    LibIUGL.create_progressbar(w)
  end

  def self.create_scroll(w : MyWindow) : MyComponent
    LibIUGL.create_scroll(w)
  end

  def self.create_memo(w : MyWindow) : MyComponent
    LibIUGL.create_memo(w)
  end

  def self.create_combobox(w : MyWindow) : MyComponent
    LibIUGL.create_combobox(w)
  end

  def self.create_pages(w : MyWindow) : MyComponent
    LibIUGL.create_pages(w)
  end

  def self.pages_add_page(w : MyWindow, caption : String | UInt8*) : MyComponent
    LibIUGL.pages_add_page(w, (caption.is_a?(String) ? caption.to_unsafe : caption))
  end

  def self.load_texture(path : String | UInt8*) : Int32
    LibIUGL.load_texture((path.is_a?(String) ? path.to_unsafe : path))
  end

  def self.free_texture(image_id : Int32)
    LibIUGL.free_texture(image_id)
  end

  def self.set_nine_slice(c : MyComponent, l : Int32, t : Int32, r : Int32, b : Int32, scale : Float32)
    LibIUGL.set_nine_slice(c, l, t, r, b, scale)
  end

  def self.set_viewport(c : MyComponent, enabled : Bool, scale : Float32, offx : Float32, offy : Float32)
    LibIUGL.set_viewport(c, enabled, scale, offx, offy)
  end

  def self.set_cursor(kind : Int32)
    LibIUGL.set_cursor(kind)
  end

  def self.get_focus : MyComponent
    LibIUGL.get_focus
  end

  def self.pick_folder(title : String | UInt8*, initial : String | UInt8*) : UInt8*
    LibIUGL.pick_folder((title.is_a?(String) ? title.to_unsafe : title), (initial.is_a?(String) ? initial.to_unsafe : initial))
  end

  def self.pick_project(title : String | UInt8*, initial : String | UInt8*) : UInt8*
    LibIUGL.pick_project((title.is_a?(String) ? title.to_unsafe : title), (initial.is_a?(String) ? initial.to_unsafe : initial))
  end

  def self.pick_png(title : String | UInt8*, initial : String | UInt8*) : UInt8*
    LibIUGL.pick_png((title.is_a?(String) ? title.to_unsafe : title), (initial.is_a?(String) ? initial.to_unsafe : initial))
  end

  # Shows the system color dialog seeded with +initial_rgba+ (#RRGGBBAA as
  # UInt32). Returns the chosen color or nil on cancel/error.
  def self.pick_color(title : String | UInt8*, initial_rgba : UInt32) : UInt32?
    out_rgba = 0_u32
    ok = LibIUGL.pick_color((title.is_a?(String) ? title.to_unsafe : title), initial_rgba, pointerof(out_rgba))
    ok != 0 ? out_rgba : nil
  end

  def self.node_valid(c : MyComponent) : Int32
    LibIUGL.node_valid(c)
  end

  def self.wait_process(timeout_ms : Int32) : Int32
    LibIUGL.wait_process(timeout_ms)
  end

  def self.request_render
    LibIUGL.request_render
  end
end
