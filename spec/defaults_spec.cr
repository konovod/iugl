require "spec"
require "nonogl"

class DefaultsForm < GUI::Form
  def boot
    actual_init
  end
end

class RootPanelForm < GUI::Form
  getter root : GUI::Panel?

  def gui
    on_render do
      @root = panel(color: 0x20252BFF_u32)
    end
  end

  def boot
    actual_init
  end
end

def native_x(component : GUI::Component) : Int32
  NONOGL.get_x(component.handle)
end

def native_y(component : GUI::Component) : Int32
  NONOGL.get_y(component.handle)
end

def native_w(component : GUI::Component) : Int32
  NONOGL.get_w(component.handle)
end

def native_h(component : GUI::Component) : Int32
  NONOGL.get_h(component.handle)
end

describe "Crystal wrapper defaults" do
  it "gives a root panel the initial form size even before form properties flush" do
    form = RootPanelForm.new(width: 640, height: 480)
    form.boot
    panel = form.root.not_nil!

    panel.width.should eq(640)
    panel.height.should eq(480)
    panel.x.should eq(0)
    panel.y.should eq(0)
    panel.border.should be_true
    native_w(panel).should eq(640)
    native_h(panel).should eq(480)
  end

  it "sizes panels from the parent and respects explicit axes" do
    form = DefaultsForm.new(width: 800, height: 600)
    form.boot

    outer = GUI::Panel.new(form)
    GUI.apply_updates
    native_w(outer).should eq(800)
    native_h(outer).should eq(600)

    inner = GUI::Panel.new(outer)
    GUI.apply_updates
    native_w(inner).should eq(800)
    native_h(inner).should eq(600)

    partial = GUI::Panel.new(form, width: 300)
    GUI.apply_updates
    native_w(partial).should eq(300)
    native_h(partial).should eq(600)

    explicit_zero = GUI::Panel.new(form, width: 0, height: 0)
    GUI.apply_updates
    native_w(explicit_zero).should eq(0)
    native_h(explicit_zero).should eq(0)
  end

  it "falls back to a visible size when the parent has no usable size" do
    form = DefaultsForm.new(width: 800, height: 600)
    form.boot

    zero_parent = GUI::Panel.new(form, width: 0, height: 0)
    GUI.apply_updates
    child = GUI::Panel.new(zero_parent)
    GUI.apply_updates

    child.width.should eq(GUI::DEFAULT_PANEL_WIDTH)
    child.height.should eq(GUI::DEFAULT_PANEL_HEIGHT)
  end

  it "measures labels, updates their size with text and honors explicit sizes" do
    form = DefaultsForm.new(width: 800, height: 600)
    form.boot

    label = GUI::Label.new(form, text: "Hello")
    GUI.apply_updates
    initial_w = native_w(label)
    initial_h = native_h(label)

    label.x.should eq(0)
    label.y.should eq(0)
    initial_w.should be > GUI::LABEL_PAD_X
    initial_h.should eq(GUI::DEFAULT_FONT_HEIGHT + GUI::LABEL_PAD_Y)

    label.text = "Hello from iugl with a much longer caption"
    GUI.apply_updates
    native_w(label).should be > initial_w
    native_h(label).should eq(initial_h)

    label.font_size = 28
    GUI.apply_updates
    native_w(label).should be > initial_w
    native_h(label).should eq(28 + GUI::LABEL_PAD_Y)

    label.font_height = 32
    label.font_size.should eq(32)
    label.font_height.should eq(32)
    GUI.apply_updates
    native_h(label).should eq(32 + GUI::LABEL_PAD_Y)

    fixed_w = GUI::Label.new(form, text: "Fixed", width: 50)
    GUI.apply_updates
    native_w(fixed_w).should eq(50)
    fixed_w.text = "This text is much longer than fifty pixels"
    GUI.apply_updates
    native_w(fixed_w).should eq(50)
    native_h(fixed_w).should eq(GUI::DEFAULT_FONT_HEIGHT + GUI::LABEL_PAD_Y)

    fixed_h = GUI::Label.new(form, text: "Fixed", height: 20)
    GUI.apply_updates
    long_h = fixed_h
    native_h(fixed_h).should eq(20)
    old_w = native_w(fixed_h)
    long_h.text = "A much longer caption for width"
    GUI.apply_updates
    native_h(long_h).should eq(20)
    native_w(long_h).should be > old_w

    fixed_w.width = 77
    fixed_w.text = "Again a much longer caption"
    GUI.apply_updates
    native_w(fixed_w).should eq(77)
  end

  it "re-measures labels when bold style is applied" do
    form = DefaultsForm.new(width: 800, height: 600)
    form.boot

    label = GUI::Label.new(form, text: "Hello from iugl")
    GUI.apply_updates
    regular_w = native_w(label)

    label.font_style = NONOGUI::FontStyle::Bold
    GUI.apply_updates
    native_w(label).should be > regular_w
  end

  it "applies font_height as an alias in constructor arguments (wins over font_size)" do
    form = DefaultsForm.new(width: 800, height: 600)
    form.boot

    label = GUI::Label.new(form, text: "Alias", font_size: 22, font_height: 30)
    GUI.apply_updates

    label.font_size.should eq(30)
    label.height.should eq(30 + GUI::LABEL_PAD_Y)
  end

  it "gives other native controls non-zero defaults and keeps explicit sizes" do
    form = DefaultsForm.new(width: 800, height: 600)
    form.boot

    edit = GUI::Edit.new(form, text: "input")
    GUI.apply_updates
    native_w(edit).should eq(800)
    native_h(edit).should eq(GUI::DEFAULT_CONTROL_HEIGHT)
    edit.font_height.should eq(GUI::DEFAULT_FONT_HEIGHT)

    picture = GUI::Picture.new(form)
    GUI.apply_updates
    native_w(picture).should eq(100)
    native_h(picture).should eq(100)

    shape = GUI::Rect.new(form)
    GUI.apply_updates
    native_w(shape).should eq(64)
    native_h(shape).should eq(64)

    explicit = GUI::Edit.new(form, width: 123, height: 45)
    GUI.apply_updates
    native_w(explicit).should eq(123)
    native_h(explicit).should eq(45)
  end

  it "lays out aligned children in non-Flow containers" do
    form = DefaultsForm.new(width: 400, height: 300)
    form.boot

    top = GUI::Panel.new(form, align: NONOGUI::Align::Top, height: 30)
    bottom = GUI::Panel.new(form, align: NONOGUI::Align::Bottom, height: 20)
    left = GUI::Panel.new(form, align: NONOGUI::Align::Left, width: 50)
    right = GUI::Panel.new(form, align: NONOGUI::Align::Right, width: 60)
    client = GUI::Panel.new(form, align: NONOGUI::Align::Client)
    center = GUI::Panel.new(form, align: NONOGUI::Align::Center, width: 100, height: 40)
    GUI.apply_updates

    {native_x(top), native_y(top), native_w(top), native_h(top)}.should eq({0, 0, 400, 30})
    {native_x(bottom), native_y(bottom), native_w(bottom), native_h(bottom)}.should eq({0, 280, 400, 20})
    {native_x(left), native_y(left), native_w(left), native_h(left)}.should eq({0, 30, 50, 250})
    {native_x(right), native_y(right), native_w(right), native_h(right)}.should eq({340, 30, 60, 250})
    {native_x(client), native_y(client), native_w(client), native_h(client)}.should eq({50, 30, 290, 250})
    {native_x(center), native_y(center), native_w(center), native_h(center)}.should eq({145, 135, 100, 40})
  end

  it "keeps auto sizes across declarative re-renders" do
    form = DefaultsForm.new(width: 800, height: 600)
    form.boot
    host = GUI::Panel.new(form, width: 400, height: 300)
    label_ref : GUI::Label? = nil

    host.on_render do
      label_ref = form.label(text: "short", x: 5)
    end
    label = label_ref.not_nil!
    initial_w = native_w(label)
    handle = label.handle

    GUI.apply_updates
    host.invalidate
    GUI.apply_updates

    label_ref.not_nil!.handle.should eq(handle)
    native_w(label_ref.not_nil!).should eq(initial_w)

    label.text = "a considerably longer caption"
    GUI.apply_updates
    native_w(label).should be > initial_w
    native_h(label).should eq(GUI::DEFAULT_FONT_HEIGHT + GUI::LABEL_PAD_Y)
  end
end
