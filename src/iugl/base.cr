require "./ffi"

module GUI
  private enum ShowingMode
    Initialization
    Build
    Rebuild
  end

  private record GlobalState, mode : ShowingMode, cur_window : Form?, cur_component : Array(Component), cur_index : Array(Int32), active_forms : Array(Form), forms_to_init : Array(Form), redraw_all : Bool do
    setter mode
    setter redraw_all
    setter cur_window
  end

  STATE = GlobalState.new(ShowingMode::Initialization, nil, Array(Component).new, Array(Int32).new, Array(Form).new, Array(Form).new, false)

  # All live components indexed by their native node handle. Events from the
  # native queue carry node handles; the dispatcher resolves them here.
  BY_HANDLE = {} of UInt64 => Component

  def self.native_error : String
    msg = String.new(IUGL.last_error)
    msg.empty? ? "unknown native error" : msg
  end

  FRAME_TIME = 1.0 / 60.0

  # Matches the native/Pascal default text height (Segoe UI, 16 px).
  DEFAULT_FONT_HEIGHT    =  16
  DEFAULT_CONTROL_WIDTH  = 100
  DEFAULT_CONTROL_HEIGHT =  32
  DEFAULT_PANEL_WIDTH    = 200
  DEFAULT_PANEL_HEIGHT   = 120
  DEFAULT_FIELD_WIDTH    = 200
  DEFAULT_BAR_WIDTH      = 160
  DEFAULT_MEMO_HEIGHT    =  96
  DEFAULT_SHAPE_SIZE     =  64
  DEFAULT_PICTURE_SIZE   = 100
  LABEL_PAD_X            =   4
  LABEL_PAD_Y            =   8

  annotation GuiProperty
  end
  annotation GuiActiveProperty
  end
  annotation GuiEvent
  end
  annotation IndirectGuiProperty
  end

  alias Key = String | Int64

  abstract class Component
    macro gui_property(item, *, active = false, internal = false, track_size = false)
      @[GuiProperty(name: {{internal || item.var}})]
      {% if active %} @[GuiActiveProperty] {% end %}
      @{{item}}
      @{{item.var.id}}_changed = false
      {% if active %} @{{item.var.id}}_actual = false {% end %}

      def {{item.var.id}}=(value : {{item.type}})
        @changed = true
        @{{item.var.id}}_changed = true
        @{{item.var.id}} = value
        {% if track_size %}
          @{{item.var.id}}_explicit = true
        {% end %}
        property_changed(:{{item.var.id}})
        GUI.mark_property_dirty(self)
      end

      {% if active %}
      def {{item.var.id}} : {{item.type}}
        unless @{{item.var.id}}_actual
          @{{item.var.id}}_actual = true
          @{{item.var.id}} = {{item.type}}.new(IUGL.get_{{internal || item.var}}(@handle))
        end
        @{{item.var.id}}
      end
      {% else %}
      def {{item.var.id}} : {{item.type}}
        @{{item.var.id}}
      end
      {% end %}

      private def fetch_{{item.var.id}} : {{item.type}}
        @{{item.var.id}}_changed = false
        @{{item.var.id}}
      end

      def {{item.var.id}} (value : {{item.type}})
        self.{{item.var.id}} = value
      end
    end

    macro gui_event(typ, item)
      property {{item.id}} : Proc(IUGL::{{typ.id}}Event, Nil)? = nil

      def {{item.id}}(&block : IUGL::{{typ.id}}Event -> Nil)
        self.{{item.id}} = block
      end
    end

    gui_property x : Int32 = 0, active: true
    gui_property y : Int32 = 0, active: true
    gui_property width : Int32 = 0, internal: w, active: true, track_size: true
    gui_property height : Int32 = 0, internal: h, active: true, track_size: true
    gui_property enabled : Bool = true
    gui_property visible : Bool = true, active: true
    gui_property margin : Int32 = 0
    gui_property childmargin : Int32 = 0
    gui_property align : IUGL::Align = IUGL::Align::None, internal: layout_align

    gui_event MouseMove, on_mouse_move
    gui_event MouseBorder, on_mouse_border
    gui_event MouseButton, on_mouse_button
    gui_event Keyboard, on_keyboard
    gui_event Click, on_click
    gui_event Change, on_change
    gui_event Wheel, on_wheel
    gui_event Scroll, on_scroll

    property changed : Bool = true
    property handle : IUGL::MyComponent = 0_u64
    property gui_key : GUI::Key? = nil
    getter parent : Component? = nil

    getter children = [] of Component

    @alive = true
    @render_block : Proc(Nil)? = nil
    @width_explicit = false
    @height_explicit = false
    @initializing = false

    protected def property_changed(name : Symbol)
    end

    def alive?
      @alive
    end

    abstract def create_handle(parent) : IUGL::MyComponent

    private def reset_active_properties
      {% for ivar in @type.instance_vars.select &.annotation(GuiActiveProperty) %}
        @{{ivar}}_actual = false
      {% end %}
    end

    def update_properties
      return if @handle == 0
      unless @alive
        @changed = false
        {% for ivar in @type.instance_vars.select(&.annotation(GuiProperty)) %}
          @{{ivar}}_changed = false
        {% end %}
        reset_active_properties
        GUI.unmark_property_dirty(self)
        return
      end
      if @changed
        @changed = false
        {% for ivar in @type.instance_vars.select(&.annotation(GuiProperty)) %}
          {% int_name = ivar.annotation(GuiProperty)[:name] %}
          if @{{ivar}}_changed
            {% if ivar.type == String %}
              ptr = fetch_{{ivar}}.to_unsafe
              IUGL.set_{{int_name.id}}(@handle, ptr)
            {% else %}
              IUGL.set_{{int_name.id}}(@handle, fetch_{{ivar}})
            {% end %}
          end
        {% end %}
      end
      reset_active_properties
      GUI.unmark_property_dirty(self)
    end

    private def apply_args(**args)
      {% for ivar in @type.instance_vars.select(&.annotation(IndirectGuiProperty)) %}
        if args.has_key?(:{{ivar}})
          self.{{ivar}} = args[:{{ivar}}]?.not_nil!
        end
      {% end %}
      {% for ivar in @type.instance_vars.select(&.annotation(GuiProperty)) %}
        if args.has_key?(:{{ivar}})
          self.{{ivar}} = args[:{{ivar}}]?.not_nil!
        end
      {% end %}
      apply_extra_args(**args)
    end

    private def apply_extra_args(**args)
    end

    def initialize(@parent : Component?, **args)
      @initializing = true
      apply_args(**args)
      apply_default_sizes
      @handle = create_handle(@parent)
      if @handle == 0
        raise "failed to create native #{self.class}: #{GUI.native_error}"
      end
      if par = @parent
        IUGL.set_parent(handle, par.handle)
      end
      GUI::BY_HANDLE[@handle] = self
      IUGL.set_visible(@handle, @visible)
      @initializing = false
    end

    # Applies default dimensions to every axis that was not set explicitly by
    # the caller. Explicit zeros stay explicit.
    protected def apply_default_sizes
      set_default_width(default_width) unless @width_explicit
      set_default_height(default_height) unless @height_explicit
    end

    protected def default_width : Int32
      DEFAULT_CONTROL_WIDTH
    end

    protected def default_height : Int32
      DEFAULT_CONTROL_HEIGHT
    end

    protected def set_default_width(value : Int32)
      return if @width == value
      @width = value
      @width_changed = true
      @changed = true
      GUI.mark_property_dirty(self)
    end

    protected def set_default_height(value : Int32)
      return if @height == value
      @height = value
      @height_changed = true
      @changed = true
      GUI.mark_property_dirty(self)
    end

    protected def parent_size : Tuple(Int32, Int32)
      par = @parent
      return {0, 0} unless par
      # Form width/height are active properties set before its first gui call;
      # flush pending values so children see the real initial parent size.
      par.update_properties if par.alive? && par.handle != 0
      width = par.width
      height = par.height
      {width > 0 ? width : 0, height > 0 ? height : 0}
    end

    protected def parent_width_or(fallback : Int32) : Int32
      (value = parent_size[0]) > 0 ? value : fallback
    end

    protected def parent_height_or(fallback : Int32) : Int32
      (value = parent_size[1]) > 0 ? value : fallback
    end

    def self.show(**args)
      show(**args) { }
    end

    macro default_gui_property(item)
      def self.show(def_value, **args)
        show(**args, {{item}}: def_value)
      end
      def self.show(def_value, **args, &)
        show(**args, {{item}}: def_value) { |x| yield(x) }
      end
    end

    private def self.add_element(parent, **args)
      item = new(parent, **args)
      parent.children << item
      item
    end

    def self.show(**args, &block)
      if pass = GUI.render_pass
        frame = pass.current_frame
        key = GUI.key_from_args(args)
        frame.check_key!(key)
        item = frame.match(self, key)
        if item.nil?
          item = add_element(frame.owner, **args)
          item.gui_key = key
        end
        frame.accept(item)
        pass.enter_child(item) do
          yield(item)
        end
        item.update_properties
        return item
      end

      parent = STATE.cur_component[-1]?
      existing_id = STATE.cur_index[-1]? || 0
      if parent && existing_id == 0
        parent.update_properties
      end
      case STATE.mode
      when .build?
        item = add_element(parent.not_nil!, **args)
      else
        if parent.nil? || parent.not_nil!.children.size <= existing_id
          item = add_element(parent.not_nil!, **args)
        else
          old = parent.not_nil!.children[existing_id]
          if old.class == self
            item = old
          else
            item = add_element(parent.not_nil!, **args)
          end
        end
      end
      STATE.cur_component.push(item)
      STATE.cur_index.push(0)
      begin
        yield(item)
        item.truncate_children(STATE.cur_index[-1])
        item.update_properties
      ensure
        STATE.cur_index.pop
        STATE.cur_component.pop
      end
      STATE.cur_index[-1] = STATE.cur_index[-1] + 1
      item
    end

    protected def truncate_children(new_count)
      (@children.size - new_count).times { @children[-1].destroy } if @children.size > new_count
    end

    # Makes this component the stable host of a declarative region. The block
    # is executed now and again on every invalidate; existing children are
    # reused by class/key and their blocks are executed again.
    def on_render(&block : ->)
      raise "declarative render cannot be mounted from another render pass" if GUI.render_pass
      raise "component is destroyed" unless @alive
      @render_block = block
      GUI.register_region(self)
      render_now
    end

    def has_render_block?
      !@render_block.nil?
    end

    # Requests one structural pass in the next frame. Cheap and idempotent;
    # changes made through property setters do not need it.
    def invalidate
      return unless @alive && @render_block
      GUI.invalidate_region(self)
    end

    # Runs the declarative block immediately. Normal application code should
    # use #invalidate instead so several invalidation points coalesce.
    def render_now
      block = @render_block
      raise "no declarative render block" unless block
      raise "component is destroyed" unless @alive
      raise "nested render pass is not supported" if GUI.render_pass
      GUI.render_region(self, block)
    end

    def destroy
      return unless @alive
      @alive = false
      GUI.unmark_property_dirty(self)
      GUI.unregister_region(self)
      @children.dup.each &.destroy
      @children.clear
      old_handle = @handle
      @handle = 0_u64
      if old_handle != 0
        IUGL.destroy(old_handle)
        GUI::BY_HANDLE.delete(old_handle)
      end
      if par = @parent
        par.children.delete(self)
        @parent = nil
      end
    end

    def focus
      IUGL.set_focus(@handle) if @alive && @handle != 0
    end

    # Z-order in iugl is the node creation order: views, chrome, overlays,
    # auth dialog. Raising would move an overlay above the auth dialog, so the
    # old LCL workaround is intentionally a no-op here.
    def bring_to_front
    end

    def reparent_to(component : Component)
      IUGL.set_parent(@handle, component.handle)
      @parent = component
    end

    # Kept only for source compatibility with the LCL binding.
    def lcl_parent_handle : UInt64
      0_u64
    end
  end

  # Components with native property changes not yet sent to the backend.
  DIRTY_PROPERTIES = Set(Component).new
  REGIONS          = Set(Component).new
  INVALID_REGIONS  = Set(Component).new

  def self.mark_property_dirty(component : Component)
    DIRTY_PROPERTIES.add(component) if component.alive?
  end

  def self.unmark_property_dirty(component : Component)
    DIRTY_PROPERTIES.delete(component)
  end

  def self.flush_property_updates
    pending = DIRTY_PROPERTIES.to_a
    DIRTY_PROPERTIES.clear
    pending.each do |component|
      next unless component.alive?
      if component.handle == 0
        # Keep window properties until the Form window has been created.
        DIRTY_PROPERTIES.add(component) if component.is_a?(Form)
      else
        component.update_properties
      end
    end
  end

  def self.register_region(component : Component)
    REGIONS.add(component)
  end

  def self.unregister_region(component : Component)
    REGIONS.delete(component)
    INVALID_REGIONS.delete(component)
  end

  def self.invalidate_region(component : Component)
    INVALID_REGIONS.add(component)
  end

  def self.key_from_args(args) : Key?
    value = args[:key]?
    case value
    when Nil    then nil
    when String then value
    when Int64  then value
    when Int32  then value.to_i64
    else             raise ArgumentError.new("key must be a String or an integer")
    end
  end

  abstract class Customizable < Component
  end

  class Form < Customizable
    property should_hide = false
    getter was_shown = false
    gui_property text : String = "", active: false
    gui_property fullscreen : Bool = false

    def initialize(**args)
      @handle = 0_u64
      @parent = nil
      @changed = true
      @alive = true
      @text = ""
      @fullscreen = false
      @text_changed = false
      @fullscreen_changed = false
      @widget_visible = false
      apply_args(**args)
      STATE.forms_to_init << self
    end

    def gui
    end

    def show
      @widget_visible = true
      @should_hide = false
      if @handle != 0
        self.update_properties
        IUGL.show_window(@handle)
        STATE.active_forms << self unless STATE.active_forms.includes?(self)
      end
    end

    protected def actual_init
      @handle = create_handle(@parent)
      if @handle == 0
        raise "failed to create native window: #{GUI.native_error}"
      end
      GUI::BY_HANDLE[@handle] = self
      call_gui(ShowingMode::Build)
    end

    def hide
      @widget_visible = false
      @should_hide = true
    end

    protected def call_gui(mode)
      STATE.mode = mode
      STATE.cur_window = self
      STATE.cur_component.push(self)
      STATE.cur_index.push(0)
      gui
      update_properties
      STATE.cur_index.pop
      STATE.cur_component.pop
      STATE.cur_window = nil
    end

    def create_handle(parent) : IUGL::MyComponent
      IUGL.create_window
    end

    # Window-specific properties are not regular node properties.
    def update_properties
      return if @alive && @handle == 0
      unless @alive
        @changed = false
        @text_changed = false
        @fullscreen_changed = false
        GUI.unmark_property_dirty(self)
        return
      end
      if @text_changed
        @text_changed = false
        IUGL.set_text(@handle, @text.to_unsafe)
      end
      if @fullscreen_changed
        @fullscreen_changed = false
        IUGL.set_fullscreen(@handle, @fullscreen)
      end
      super
    end

    def text=(value : String)
      @changed = true
      @text_changed = true
      @text = value
      GUI.mark_property_dirty(self)
    end

    def fullscreen=(value : Bool)
      @changed = true
      @fullscreen_changed = true
      @fullscreen = value
      GUI.mark_property_dirty(self)
    end
  end

  def self.redraw
    STATE.redraw_all = true
  end

  # Convert a raw native event into the semantic events of the iugl API and
  # call the declarative handlers registered on the target components.
  # Optional application-level event hook. It receives every raw native event
  # before semantic dispatch and returns true when the event has been consumed.
  # This is the single owner of the native queue: screens use it for shortcuts,
  # window resize and raw surfaces without polling IUGL themselves.
  @@raw_event_filter : Proc(RawEvent, Bool)? = nil

  def self.raw_event_filter=(handler : Proc(RawEvent, Bool)?)
    @@raw_event_filter = handler
  end

  def self.focused_component : Component?
    handle = IUGL.get_focus
    return nil if handle == 0
    BY_HANDLE[handle]?
  end

  def self.blur
    IUGL.set_focus(0_u64)
  end

  def self.dispatch_events
    raw = RawEvent.new
    while IUGL.poll_event(pointerof(raw).as(Void*)) != 0
      if filter = @@raw_event_filter
        next if filter.call(raw)
      end
      comp = BY_HANDLE[raw.node]?
      next unless comp
      case IUGL::RawEventType.new(raw.type)
      when IUGL::RawEventType::Click
        if h = comp.on_click
          h.call(IUGL::ClickEvent.new(raw.type))
        end
      when IUGL::RawEventType::Change
        if h = comp.on_change
          len = raw.text_len.clamp(0, 127)
          text = String.new(raw.text.to_unsafe, len)
          h.call(IUGL::ChangeEvent.new(raw.type, raw.button, text))
        end
      when IUGL::RawEventType::Toggle
        if comp.is_a?(Tree) && (h = comp.on_toggle)
          h.call(IUGL::ToggleEvent.new(raw.type, raw.button, raw.down != 0))
        end
      when IUGL::RawEventType::MouseButton
        if h = comp.on_mouse_button
          h.call(IUGL::MouseButtonEvent.new(raw.type, raw.x, raw.y, raw.button, raw.down != 0))
        end
      when IUGL::RawEventType::MouseMove
        if h = comp.on_mouse_move
          h.call(IUGL::MouseMoveEvent.new(raw.type, raw.x, raw.y, raw.shift))
        end
      when IUGL::RawEventType::MouseBorder
        if h = comp.on_mouse_border
          h.call(IUGL::MouseBorderEvent.new(raw.type, raw.down != 0))
        end
      when IUGL::RawEventType::Keyboard
        if h = comp.on_keyboard
          h.call(IUGL::KeyboardEvent.new(raw.type, raw.key, raw.down != 0))
        end
      when IUGL::RawEventType::Wheel
        ev = IUGL::WheelEvent.new(raw.type, raw.x, raw.y, raw.delta, raw.shift)
        cur = comp
        loop do
          if h = cur.on_wheel
            h.call(ev)
            break
          end
          cur = cur.parent
          break unless cur
        end
      when IUGL::RawEventType::Scroll
        if h = comp.on_scroll
          h.call(IUGL::ScrollEvent.new(raw.type, raw.x, raw.y, raw.delta, raw.key))
        end
      end
    end
  end

  def self.run(mainform, &tick : Float64 -> Nil)
    IUGL.app_init
    run_loop(mainform, &tick)
  end

  def self.run(mainform)
    run(mainform) { |_dt| }
  end

  # Same frame loop, but opens the normal resizable editor window instead of
  # the native fullscreen application window.
  def self.run_windowed(mainform, title : String, width : Int32, height : Int32,
                        min_width : Int32, min_height : Int32, &tick : Float64 -> Nil)
    code = IUGL.app_init_windowed(title, width, height, min_width, min_height)
    raise "iugl initialization failed (#{code})" if code != 0
    run_loop(mainform, &tick)
  end

  def self.run_windowed(mainform, title : String, width : Int32, height : Int32,
                        min_width : Int32, min_height : Int32)
    run_windowed(mainform, title, width, height, min_width, min_height) { |_dt| }
  end

  private def self.run_loop(mainform, &tick : Float64 -> Nil)
    mainform.actual_init
    STATE.forms_to_init.each { |f| f.actual_init unless f == mainform }
    STATE.forms_to_init.clear
    mainform.show
    last = Time.instant
    frame_no = 0
    loop do
      now = Time.instant
      dt = (now - last).total_seconds
      last = now
      dt = 0.1 if dt > 0.1

      tick.call(dt)

      GUI.apply_updates
      IUGL.process
      dispatch_events
      break if IUGL.quitting != 0
      STATE.active_forms.reject! &.should_hide
      STATE.forms_to_init.each { |f| f.actual_init }
      STATE.forms_to_init.clear

      frame_no += 1
      spent = (Time.instant - now).total_seconds
      budget = FRAME_TIME - spent
      sleep budget.seconds if budget > 0.0005
    end
  end
end
