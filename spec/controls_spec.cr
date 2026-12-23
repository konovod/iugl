require "spec"
require "nonogl"

class ControlsSpecForm < GUI::Form
  getter host : GUI::Panel?

  def gui
    @host = panel(x: 0, y: 0, width: 800, height: 600, border: false)
  end

  def boot
    actual_init
  end
end

def controls_form
  form = ControlsSpecForm.new(width: 800, height: 600)
  form.boot
  form
end

describe "new controls" do
  it "creates Button, CheckBox, ListBox, Slider and ProgressBar with native state" do
    form = controls_form
    host = form.host.not_nil!

    button = GUI::Button.new(host, text: "OK", width: 100, height: 30)
    checkbox = GUI::CheckBox.new(host, text: "Flag", width: 120, height: 24)
    list = GUI::ListBox.new(host, items: "a\nb\nc", index: 1, width: 120, height: 90)
    slider = GUI::Slider.new(host, width: 160, value: 40)
    bar = GUI::ProgressBar.new(host, width: 160, value: 150, vertical: true)
    GUI.apply_updates

    String.new(NONOGL.get_text(button.handle)).should eq("OK")
    String.new(NONOGL.get_text(checkbox.handle)).should eq("Flag")
    checkbox.checked.should be_false
    checkbox.checked = true
    GUI.apply_updates
    checkbox.checked.should be_true
    NONOGL.get_checked(checkbox.handle).should be_true

    list.index.should eq(1)
    NONOGL.get_index(list.handle).should eq(1)

    list.items = ["one", "two", "three"]
    GUI.apply_updates
    list.index = 99
    GUI.apply_updates
    list.index.should eq(2)

    list.items = "only\nsecond"
    GUI.apply_updates
    list.index.should eq(1)

    slider.value.should eq(40)
    slider.value = 150
    GUI.apply_updates
    slider.value.should eq(100)
    slider.value = -20
    GUI.apply_updates
    slider.value.should eq(0)
    slider.vertical = true
    GUI.apply_updates
    NONOGL.get_value(slider.handle).should eq(0)

    NONOGL.get_value(bar.handle).should eq(100)
    bar.value.should eq(100)
    bar.vertical.should be_true
    bar.width.should eq(160)
    bar.height.should eq(24)
  end

  it "lays out Flow children and sizes the Flow from its content" do
    form = controls_form
    host = form.host.not_nil!

    flow = GUI::Flow.new(host, width: 200, height: 100)
    a = GUI::Panel.new(flow, width: 80, height: 20)
    b = GUI::Panel.new(flow, width: 80, height: 40)
    c = GUI::Panel.new(flow, width: 80, height: 20)
    GUI.apply_updates

    {NONOGL.get_x(a.handle), NONOGL.get_y(a.handle),
     NONOGL.get_x(b.handle), NONOGL.get_y(b.handle),
     NONOGL.get_x(c.handle), NONOGL.get_y(c.handle)}.should eq({0, 0, 80, 0, 160, 0})
    {NONOGL.get_w(flow.handle), NONOGL.get_h(flow.handle)}.should eq({240, 40})

    flow.autowrap = true
    GUI.apply_updates
    {NONOGL.get_x(a.handle), NONOGL.get_y(a.handle),
     NONOGL.get_x(b.handle), NONOGL.get_y(b.handle),
     NONOGL.get_x(c.handle), NONOGL.get_y(c.handle)}.should eq({0, 0, 80, 0, 0, 40})
    {NONOGL.get_w(flow.handle), NONOGL.get_h(flow.handle)}.should eq({160, 60})

    flow.vertical = true
    flow.autowrap = false
    GUI.apply_updates
    {NONOGL.get_x(a.handle), NONOGL.get_y(a.handle),
     NONOGL.get_x(b.handle), NONOGL.get_y(b.handle),
     NONOGL.get_x(c.handle), NONOGL.get_y(c.handle)}.should eq({0, 0, 0, 20, 0, 60})
    {NONOGL.get_w(flow.handle), NONOGL.get_h(flow.handle)}.should eq({80, 80})

    flow.autowrap = true
    GUI.apply_updates
    # Height limit is 100: a (20) + b (40) + c (20) = 80, no wrap yet.
    NONOGL.get_y(c.handle).should eq(60)

    d = GUI::Panel.new(flow, width: 30, height: 30)
    GUI.apply_updates
    # d does not fit into the first column (80 + 30 > 100), so it starts column 2.
    NONOGL.get_x(d.handle).should eq(80)
    NONOGL.get_y(d.handle).should eq(0)
    {NONOGL.get_w(flow.handle), NONOGL.get_h(flow.handle)}.should eq({110, 80})
    a.visible = false
    GUI.apply_updates
    {NONOGL.get_w(flow.handle), NONOGL.get_h(flow.handle)}.should eq({80, 90})
    NONOGL.get_scroll_max_x(flow.handle).should eq(0)
    NONOGL.get_scroll_max_y(flow.handle).should eq(0)
  end

  it "exposes skin image slots with symbols, clearing and validation" do
    form = controls_form
    host = form.host.not_nil!
    img = GUI::Image.new(7)

    button = GUI::Button.new(host)
    button.set_skin_image(:pressed, img, 2, 3, 4, 5, 2.0_f32)
    NONOGL.get_part_image(button.handle, NONOGUI::BUTTON_PART_PRESSED).should eq(7)
    button.skin_image_id(:pressed).should eq(7)
    button.clear_skin_image(:pressed)
    button.skin_image_id(:pressed).should eq(-1)
    expect_raises(ArgumentError) { button.set_skin_image(:nope, img) }

    checkbox = GUI::CheckBox.new(host)
    checkbox.set_skin_image(:box_checked, img)
    checkbox.set_skin_image(:check, img)
    checkbox.skin_image_id(:box_checked).should eq(7)
    checkbox.skin_image_id(:check).should eq(7)

    list = GUI::ListBox.new(host)
    list.set_skin_image(:row_selected, img)
    list.skin_image_id(:row_selected).should eq(7)

    flow = GUI::Flow.new(host, width: 100, height: 100)
    flow.set_skin_image(:background, img)
    flow.skin_image_id(:background).should eq(7)

    slider = GUI::Slider.new(host)
    slider.set_skin_image(:track_v, img)
    slider.set_skin_image(:thumb_pressed, img)
    slider.skin_image_id(:track_v).should eq(7)
    slider.skin_image_id(:thumb_pressed).should eq(7)

    bar = GUI::ProgressBar.new(host)
    bar.set_skin_image(:fill_v, img)
    bar.skin_image_id(:fill_v).should eq(7)

    button.pressed = true
    GUI.apply_updates
    NONOGL.get_button_pressed(button.handle).should be_true
    button.pressed.should be_true
    button.pressed = false
    GUI.apply_updates
    NONOGL.get_button_pressed(button.handle).should be_false
  end

  it "keeps keyed declarative controls and reflows Flow without invalidating" do
    form = controls_form
    host = form.host.not_nil!
    kept_button : GUI::Button? = nil
    first : GUI::Panel? = nil
    second : GUI::Panel? = nil
    flow_ref : GUI::Flow? = nil

    host.on_render do
      form.flow(width: 300, height: 100, autowrap: true, key: "flow") do |flow|
        flow_ref = flow
        first = form.panel(width: 120, height: 30, key: "one")
        second = form.panel(width: 120, height: 30, key: "two")
        kept_button = form.button(text: "keep", key: "btn", width: 80, height: 24)
      end
    end
    GUI.apply_updates
    handle = kept_button.not_nil!.handle
    NONOGL.get_x(second.not_nil!.handle).should eq(120)
    NONOGL.get_y(second.not_nil!.handle).should eq(0)

    flow_ref.not_nil!.width = 100
    GUI.apply_updates
    NONOGL.get_x(second.not_nil!.handle).should eq(0)
    NONOGL.get_y(second.not_nil!.handle).should eq(30)

    host.invalidate
    GUI.apply_updates
    kept_button.not_nil!.handle.should eq(handle)
  end
end
