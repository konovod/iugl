require "./ffi"
require "./base"

module GUI
  # font_height is the historical name used by Label/Edit. Native has a single
  # font height field, so both spellings point at the canonical font_size.
  module FontHeightAlias
    def font_height : Int32
      font_size
    end

    def font_height=(value : Int32)
      self.font_size = value
    end

    private def apply_extra_args(**args)
      if value = args[:font_height]?
        self.font_size = value
      end
    end
  end

  module FillParentDefaults
    protected def default_width : Int32
      parent_width_or(DEFAULT_PANEL_WIDTH)
    end

    protected def default_height : Int32
      parent_height_or(DEFAULT_PANEL_HEIGHT)
    end
  end

  {% for typ in %i(Button Edit Label Panel CheckBox Memo ListBox ComboBox) %}
    class {{typ.id}} < Component
      gui_property font_name : String = "default"
      gui_property font_size : Int32 = DEFAULT_FONT_HEIGHT
      gui_property font_color : UInt32 = 0
      gui_property font_style : IUGL::FontStyle = IUGL::FontStyle::None
      gui_property text : String = "", active: {{typ == :Edit || typ == :Memo || typ == :ComboBox}}
      # :nodoc:
      def create_handle(parent) : IUGL::MyComponent
        IUGL.create_{{typ.downcase.id}} parent.not_nil!.handle
      end
    end
  {% end %}

  {% for typ in %i(GLPanel Pages Picture) %}
    class {{typ.id}} < Component
      # :nodoc:
      def create_handle(parent) : IUGL::MyComponent
        IUGL.create_{{typ.downcase.id}} parent.not_nil!.handle
      end
    end
  {% end %}

  {% for typ in %i(ImageButton ImageCheckBox) %}
    class {{typ.id}} < Component
      # :nodoc:
      def create_handle(parent) : IUGL::MyComponent
        IUGL.create_picture parent.not_nil!.handle
      end
    end
  {% end %}

  module ShapeProperties
    macro included
      gui_property pen : UInt32 = 0, internal: pencolor
      gui_property brush : UInt32 = 0xFFFFFFFF, internal: brushcolor
      # pult: outline control
      gui_property pen_width : Int32 = 1
      gui_property pen_none : Bool = false
      gui_property brush_none : Bool = false
      gui_property angle : Float32 = 0.0_f32, internal: shape_angle

      def angle=(value : Int)
        self.angle = value.to_f32
      end

      def angle(value : Int)
        self.angle = value.to_f32
      end
    end
  end

  {% for typ in %i(Ellipse Rect TriaUp TriaDown TriaLeft TriaRight Diamond RoundRect Line Bracket Arc Custom) %}
    class {{typ.id}} < Component
      include ShapeProperties

      protected def default_width : Int32
        DEFAULT_SHAPE_SIZE
      end

      protected def default_height : Int32
        DEFAULT_SHAPE_SIZE
      end

      # :nodoc:
      def create_handle(parent) : IUGL::MyComponent
        IUGL.create_shape parent.not_nil!.handle, IUGL::ShapeType::{{typ.id}}
      end
    end
  {% end %}

  class Custom
    # Accepts pairs (tuples or 2-element arrays) or a flat x,y list.
    def set_points(points : Enumerable(T)) forall T
      flat = Array(Float32).new
      points.each do |pt|
        if pt.is_a?(Tuple)
          flat << pt[0].to_f32
          flat << pt[1].to_f32
        elsif pt.is_a?(Array)
          flat << pt[0].to_f32
          flat << pt[1].to_f32
        elsif pt.is_a?(Number)
          flat << pt.to_f32
        end
      end
      IUGL.set_shape_points(@handle, flat)
      self
    end

    def points=(points : Enumerable(T)) forall T
      set_points(points)
    end

    def clear_points
      IUGL.set_shape_points(@handle, [] of Float32)
      self
    end
  end

  class FlowWrap < Component
    # :nodoc:
    def create_handle(parent) : IUGL::MyComponent
      IUGL.create_flow parent.not_nil!.handle
    end
  end

  {% for typ in %i(Button Edit Label Panel Scroll Flow Slider ProgressBar CheckBox Memo ListBox Tree ComboBox GLPanel Pages Ellipse Rect TriaUp TriaDown TriaLeft TriaRight Diamond RoundRect Line Bracket Arc Custom Picture ImageButton ImageCheckBox) %}
    class Customizable
      def {{typ.downcase.id}}(def_value, **args, &)
        {{typ.id}}.show(def_value, **args) do |x|
          with x.as({{typ.id}}) yield(x.as({{typ.id}}))
        end.as({{typ.id}})
      end

      def {{typ.downcase.id}}(def_value, **args)
        {{typ.id}}.show(def_value, **args).as({{typ.id}})
      end

      def {{typ.downcase.id}}(**args, &)
        {{typ.id}}.show(**args) do |x|
          with x.as({{typ.id}}) yield(x.as({{typ.id}}))
        end.as({{typ.id}})
      end

      def {{typ.downcase.id}}(**args)
        {{typ.id}}.show(**args).as({{typ.id}})
      end

    end
  {% end %}

  class Flow < Component
    include FillParentDefaults
    include Skinnable
    include FlowSkin

    gui_property vertical : Bool = false
    gui_property autowrap : Bool = false
    gui_property border : Bool = false

    # :nodoc:
    def create_handle(parent) : IUGL::MyComponent
      IUGL.create_flow parent.not_nil!.handle
    end

    def wrap
      FlowWrap.show
    end
  end

  class Label
    include FontHeightAlias

    default_gui_property text
    # pult: exact pixel font and text placement
    gui_property text_align : IUGL::TextAlign = IUGL::TextAlign::Left
    gui_property text_layout : IUGL::TextLayout = IUGL::TextLayout::Top
    # Composite controls keep labels/children from swallowing pointer clicks.
    gui_property click_through : Bool = false

    protected def default_width : Int32
      measured_text_width + LABEL_PAD_X
    end

    protected def default_height : Int32
      effective_font_height + LABEL_PAD_Y
    end

    protected def property_changed(name : Symbol)
      case name
      when :text, :font_name, :font_size, :font_style
        auto_resize unless @initializing
      end
    end

    private def effective_font_height : Int32
      size = @font_size
      size > 0 ? size : 1
    end

    private def measured_text_width : Int32
      return 0 if @text.empty?
      name = @font_name
      name = "Segoe UI" if name.empty? || name == "default"
      height = effective_font_height
      if (headless = ENV["IUGL_HEADLESS"]?) && headless != "0"
        # Headless specs do not initialize the OpenGL glyph atlas, so native
        # ngl_measure_text cannot rasterize glyphs there. Keep a deterministic
        # approximation for tree tests only; real apps use native metrics.
        chars = @text.each_char.size
        factor = @font_style.bold? ? 0.60 : 0.55
        return (chars * height * factor).ceil.to_i.clamp(1, Int32::MAX)
      end
      width = IUGL.measure_text(name.to_unsafe, height, @font_style.bold?, @text.to_unsafe)
      width > 0 ? width : 0
    end

    private def auto_resize
      set_default_width(default_width) unless @width_explicit
      set_default_height(default_height) unless @height_explicit
    end
  end

  class Button
    include Skinnable
    include ButtonSkin

    default_gui_property text
    gui_property color : UInt32 = 0x2C332F
    gui_property border : Bool = true
    gui_property pressed : Bool = false, active: true, internal: button_pressed

    protected def default_width : Int32
      parent_width_or(DEFAULT_FIELD_WIDTH)
    end
  end

  class Panel
    include FillParentDefaults

    gui_property border : Bool = true
    # pult: solid background and flicker-free repaint
    gui_property color : UInt32 = 0x2C332F
    gui_property double_buffered : Bool = true
    # pult: mouse-transparent overlay (F3 metrics, tooltip)
    gui_property click_through : Bool = false
  end

  class Scroll < Panel
    # Scroll viewport: auto shows a bar only when children overflow.
    gui_property vertical_scroll : Bool = true, internal: scroll_v, active: true
    gui_property horizontal_scroll : Bool = true, internal: scroll_h, active: true
    gui_property scrollbar_width : Int32 = 12, active: true

    # :nodoc:
    def create_handle(parent) : IUGL::MyComponent
      IUGL.create_scroll parent.not_nil!.handle
    end

    # Legacy aliases kept for the old Scroll DSL.
    def vert_scroll : Bool
      vertical_scroll
    end

    def vert_scroll=(value : Bool)
      self.vertical_scroll = value
    end

    def horiz_scroll : Bool
      horizontal_scroll
    end

    def horiz_scroll=(value : Bool)
      self.horizontal_scroll = value
    end

    private def apply_extra_args(**args)
      super(**args)
      v = args[:vert_scroll]?
      unless v.nil?
        self.vertical_scroll = v
      end
      v = args[:horiz_scroll]?
      unless v.nil?
        self.horizontal_scroll = v
      end
    end

    def scroll_x : Int32
      (h = handle) == 0 ? 0 : IUGL.get_scroll_x(h)
    end

    def scroll_y : Int32
      (h = handle) == 0 ? 0 : IUGL.get_scroll_y(h)
    end

    def scroll_max_x : Int32
      (h = handle) == 0 ? 0 : IUGL.get_scroll_max_x(h)
    end

    def scroll_max_y : Int32
      (h = handle) == 0 ? 0 : IUGL.get_scroll_max_y(h)
    end

    def scroll_to(x : Int32, y : Int32)
      return if handle == 0
      IUGL.set_scroll_pos(handle, x, y)
      GUI.mark_property_dirty(self)
    end

    # 0 in either dimension means "measure children automatically".
    def scroll_content_size=(size : Tuple(Int32, Int32))
      return if handle == 0
      IUGL.set_scroll_content_size(handle, size[0], size[1])
    end

    def ensure_visible(child : Component)
      return if handle == 0 || child.handle == 0
      IUGL.scroll_into_view(handle, child.handle)
    end

    def scroll_interactive=(value : Bool)
      IUGL.set_scroll_interactive(handle, value) if handle != 0
    end

    # axis: 0 vertical, 1 horizontal; part: 0 track, 1 thumb, 2 hover, 3 active, 4 corner.
    def set_scrollbar_image(axis : Int32, part : Int32, image_id : Int32,
                            l : Int32 = 0, t : Int32 = 0, r : Int32 = 0, b : Int32 = 0,
                            scale : Float32 = 1.0_f32)
      IUGL.set_scrollbar_image(handle, axis, part, image_id, l, t, r, b, scale) if handle != 0
    end
  end

  class ProgressBar < Component
    include Skinnable
    include ProgressBarSkin

    gui_property vertical : Bool = false
    gui_property value : Int32 = 50, active: true
    default_gui_property value

    protected def default_width : Int32
      parent_width_or(DEFAULT_BAR_WIDTH)
    end

    protected def default_height : Int32
      24
    end

    # :nodoc:
    def create_handle(parent) : IUGL::MyComponent
      IUGL.create_progressbar parent.not_nil!.handle
    end
  end

  class Edit
    include FontHeightAlias

    default_gui_property text
    # pult: pixel font, background and password masking
    gui_property color : UInt32 = 0x333333
    gui_property password_char : Int32 = 0
    gui_property text_align : IUGL::TextAlign = IUGL::TextAlign::Left
    gui_property border : Bool = true, internal: edit_border

    protected def default_width : Int32
      parent_width_or(DEFAULT_FIELD_WIDTH)
    end

    protected def default_height : Int32
      height = effective_font_height + 12
      height < DEFAULT_CONTROL_HEIGHT ? DEFAULT_CONTROL_HEIGHT : height
    end

    private def effective_font_height : Int32
      size = @font_size
      size > 0 ? size : 1
    end

    # pult: ChangeEvent#text cannot be trusted (the pointer arrives truncated in
    # the callback); read the native control instead. ui_component_get_text
    # returns a stable buffer and Crystal copies it immediately.
    def current_text : String
      String.new(IUGL.get_text(@handle))
    end

    # Retained caret/selection state; intentionally not gui_property so
    # declarative reconciliation never resets it.
    def cursor : Int32
      (h = handle) == 0 ? 0 : IUGL.edit_get_cursor(h)
    end

    def cursor=(pos : Int32)
      (h = handle)
      return if h == 0
      IUGL.edit_set_cursor(h, pos)
    end

    def selection_start : Int32
      (h = handle) == 0 ? -1 : IUGL.edit_get_sel_start(h)
    end

    def selection_end : Int32
      (h = handle) == 0 ? -1 : IUGL.edit_get_sel_end(h)
    end

    def select(start_pos : Int32, end_pos : Int32)
      (h = handle)
      return if h == 0
      IUGL.edit_set_selection(h, start_pos, end_pos)
    end

    def select_all
      (h = handle)
      IUGL.edit_select_all(h) if h != 0
    end

    def copy : Bool
      (h = handle) == 0 ? false : IUGL.edit_copy(h)
    end

    def cut : Bool
      (h = handle) == 0 ? false : IUGL.edit_cut(h)
    end

    def paste : Bool
      (h = handle) == 0 ? false : IUGL.edit_paste(h)
    end

    def selected_text : String
      start_pos = selection_start
      end_pos = selection_end
      return "" if start_pos < 0 || end_pos <= start_pos
      chars = current_text.chars
      return "" if start_pos >= chars.size
      chars[start_pos...Math.min(end_pos, chars.size)].join
    end
  end

  class Memo
    gui_property vert_scroll : Bool = false
    gui_property horiz_scroll : Bool = false
    gui_property autowrap : Bool = false
    gui_property border : Bool = true
    gui_property color : UInt32 = 0x2C332F

    protected def default_width : Int32
      parent_width_or(DEFAULT_FIELD_WIDTH)
    end

    protected def default_height : Int32
      DEFAULT_MEMO_HEIGHT
    end

    def scroll_x : Int32
      (h = handle) == 0 ? 0 : IUGL.get_scroll_x(h)
    end

    def scroll_y : Int32
      (h = handle) == 0 ? 0 : IUGL.get_scroll_y(h)
    end

    def scroll_max_x : Int32
      (h = handle) == 0 ? 0 : IUGL.get_scroll_max_x(h)
    end

    def scroll_max_y : Int32
      (h = handle) == 0 ? 0 : IUGL.get_scroll_max_y(h)
    end

    def scroll_to(x : Int32, y : Int32)
      return if handle == 0
      IUGL.set_scroll_pos(handle, x, y)
      GUI.mark_property_dirty(self)
    end
  end

  class Slider < Component
    include Skinnable
    include SliderSkin

    gui_property vertical : Bool = false
    gui_property value : Int32 = 50, active: true
    default_gui_property value

    protected def default_width : Int32
      parent_width_or(DEFAULT_BAR_WIDTH)
    end

    # :nodoc:
    def create_handle(parent) : IUGL::MyComponent
      IUGL.create_slider parent.not_nil!.handle
    end
  end

  class ListBox < Component
    include Skinnable
    include ListBoxSkin

    gui_property items : String = "", internal: all_lines
    gui_property index : Int32 = -1, active: true
    gui_property border : Bool = true
    gui_property color : UInt32 = 0x2C332F

    protected def default_width : Int32
      parent_width_or(DEFAULT_FIELD_WIDTH)
    end

    def items=(values : Array(String))
      self.items = values.join("\n")
    end
  end

  class Tree < Component
    include Skinnable
    include TreeSkin

    gui_property font_name : String = "default"
    gui_property font_size : Int32 = DEFAULT_FONT_HEIGHT
    gui_property font_color : UInt32 = 0
    gui_property font_style : IUGL::FontStyle = IUGL::FontStyle::None
    gui_property selected : Int32 = -1, active: true, internal: index
    gui_property border : Bool = true
    gui_property color : UInt32 = 0x2C332F

    gui_event Toggle, on_toggle

    # :nodoc:
    def create_handle(parent) : IUGL::MyComponent
      IUGL.create_tree parent.not_nil!.handle
    end

    protected def default_width : Int32
      parent_width_or(DEFAULT_FIELD_WIDTH)
    end

    protected def default_height : Int32
      160
    end

    def add_node(text : String, parent : Int32 = -1, expanded : Bool = false) : Int32
      return -1 if handle == 0
      IUGL.tree_add_node(handle, text, parent, expanded)
    end

    def remove_node(node_id : Int32)
      IUGL.tree_remove_node(handle, node_id) if handle != 0
    end

    def clear_nodes
      IUGL.tree_clear(handle) if handle != 0
    end

    def set_node_text(node_id : Int32, text : String)
      IUGL.tree_set_node_text(handle, node_id, text) if handle != 0
    end

    def set_expanded(node_id : Int32, expanded : Bool)
      IUGL.tree_set_expanded(handle, node_id, expanded) if handle != 0
    end

    def expanded?(node_id : Int32) : Bool
      handle != 0 && IUGL.tree_get_expanded(handle, node_id)
    end
  end

  class ComboBox
    gui_property items : String = "", internal: all_lines
    gui_property index : Int32 = -1, active: true
    gui_property color : UInt32 = 0x2C332F
    gui_property border : Bool = true

    protected def default_width : Int32
      parent_width_or(DEFAULT_FIELD_WIDTH)
    end

    protected def default_height : Int32
      height = effective_font_height + 12
      height < DEFAULT_CONTROL_HEIGHT ? DEFAULT_CONTROL_HEIGHT : height
    end

    private def effective_font_height : Int32
      size = @font_size
      size > 0 ? size : 1
    end

    def items=(values : Array(String))
      self.items = values.join("\n")
    end

    def current_text : String
      String.new(IUGL.get_text(@handle))
    end
  end

  class CheckBox
    include Skinnable
    include CheckBoxSkin

    gui_property checked : Bool = false, active: true
    gui_property color : UInt32 = 0x2C332F
    default_gui_property text
  end

  class Page < Component
    gui_event Change, on_select
    gui_property text : String = ""
    default_gui_property text

    def create_handle(parent) : IUGL::MyComponent
      IUGL.pages_add_page parent.not_nil!.handle, @text.to_unsafe
    end
  end

  class Pages
    include FillParentDefaults

    gui_property index : Int32 = 0, active: true
    gui_property tabs_visible : Bool = true, active: true
    gui_property font_name : String = "default"
    gui_property font_size : Int32 = DEFAULT_FONT_HEIGHT
    gui_property font_color : UInt32 = 0
    gui_property font_style : IUGL::FontStyle = IUGL::FontStyle::None
    gui_property color : UInt32 = 0x2C332F
    gui_property border : Bool = true

    def page(**args, &)
      Page.show(**args) do |x|
        with x.as(Page) yield(x.as(Page))
      end.as(Page)
    end

    def page(**args)
      Page.show(**args).as(Page)
    end

    def page(def_value, **args, &)
      Page.show(def_value, **args) do |x|
        with x.as(Page) yield(x.as(Page))
      end.as(Page)
    end

    def page(def_value, **args)
      Page.show(def_value, **args).as(Page)
    end
  end

  record Image, handle : UInt32 do
    def to_u32!
      @handle
    end
  end

  class Picture
    gui_property image : Image = Image.new(0)
    # pult: false draws 1:1 without StretchBlt (baked tiles and rows)
    gui_property stretch : Bool = true
    default_gui_property image

    protected def default_width : Int32
      DEFAULT_PICTURE_SIZE
    end

    protected def default_height : Int32
      DEFAULT_PICTURE_SIZE
    end
  end

  macro load_images(dir)
    {{ run "./generate", dir }}
    if IUGL.load_images(RES::IMAGES_DIR, RES::IMAGES_CHECKSUM) <= 0
      raise "Directory #{RES::IMAGES_DIR} does not exist or has no PNG images"
    end
  end

  class GLPanel
    @@current : GLPanel?

    def gl_handle
      IUGL.glpanel_get_handle @handle
    end

    def render(&block)
      unless @@current == self
        IUGL.glpanel_select @handle
        @@current = self
      end
      yield
      IUGL.glpanel_swap_buffers @handle
    end
  end
end

module IUGL
  def self.set_image(c : MyComponent, image : GUI::Image)
    LibIUGL.set_image(c, image.to_u32!)
  end
end
