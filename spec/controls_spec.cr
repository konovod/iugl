require "spec"
require "iugl"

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

    String.new(IUGL.get_text(button.handle)).should eq("OK")
    String.new(IUGL.get_text(checkbox.handle)).should eq("Flag")
    checkbox.checked.should be_false
    checkbox.checked = true
    GUI.apply_updates
    checkbox.checked.should be_true
    IUGL.get_checked(checkbox.handle).should be_true

    list.index.should eq(1)
    IUGL.get_index(list.handle).should eq(1)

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
    IUGL.get_value(slider.handle).should eq(0)

    IUGL.get_value(bar.handle).should eq(100)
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

    {IUGL.get_x(a.handle), IUGL.get_y(a.handle),
     IUGL.get_x(b.handle), IUGL.get_y(b.handle),
     IUGL.get_x(c.handle), IUGL.get_y(c.handle)}.should eq({0, 0, 80, 0, 160, 0})
    {IUGL.get_w(flow.handle), IUGL.get_h(flow.handle)}.should eq({240, 40})

    flow.autowrap = true
    GUI.apply_updates
    {IUGL.get_x(a.handle), IUGL.get_y(a.handle),
     IUGL.get_x(b.handle), IUGL.get_y(b.handle),
     IUGL.get_x(c.handle), IUGL.get_y(c.handle)}.should eq({0, 0, 80, 0, 0, 40})
    {IUGL.get_w(flow.handle), IUGL.get_h(flow.handle)}.should eq({160, 60})

    flow.vertical = true
    flow.autowrap = false
    GUI.apply_updates
    {IUGL.get_x(a.handle), IUGL.get_y(a.handle),
     IUGL.get_x(b.handle), IUGL.get_y(b.handle),
     IUGL.get_x(c.handle), IUGL.get_y(c.handle)}.should eq({0, 0, 0, 20, 0, 60})
    {IUGL.get_w(flow.handle), IUGL.get_h(flow.handle)}.should eq({80, 80})

    flow.autowrap = true
    GUI.apply_updates
    # Height limit is 100: a (20) + b (40) + c (20) = 80, no wrap yet.
    IUGL.get_y(c.handle).should eq(60)

    d = GUI::Panel.new(flow, width: 30, height: 30)
    GUI.apply_updates
    # d does not fit into the first column (80 + 30 > 100), so it starts column 2.
    IUGL.get_x(d.handle).should eq(80)
    IUGL.get_y(d.handle).should eq(0)
    {IUGL.get_w(flow.handle), IUGL.get_h(flow.handle)}.should eq({110, 80})
    a.visible = false
    GUI.apply_updates
    {IUGL.get_w(flow.handle), IUGL.get_h(flow.handle)}.should eq({80, 90})
    IUGL.get_scroll_max_x(flow.handle).should eq(0)
    IUGL.get_scroll_max_y(flow.handle).should eq(0)
  end

  it "exposes skin image slots with symbols, clearing and validation" do
    form = controls_form
    host = form.host.not_nil!
    img = GUI::Image.new(7)

    button = GUI::Button.new(host)
    button.set_skin_image(:pressed, img, 2, 3, 4, 5, 2.0_f32)
    IUGL.get_part_image(button.handle, IUGL::BUTTON_PART_PRESSED).should eq(7)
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
    IUGL.get_button_pressed(button.handle).should be_true
    button.pressed.should be_true
    button.pressed = false
    GUI.apply_updates
    IUGL.get_button_pressed(button.handle).should be_false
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
    IUGL.get_x(second.not_nil!.handle).should eq(120)
    IUGL.get_y(second.not_nil!.handle).should eq(0)

    flow_ref.not_nil!.width = 100
    GUI.apply_updates
    IUGL.get_x(second.not_nil!.handle).should eq(0)
    IUGL.get_y(second.not_nil!.handle).should eq(30)

    host.invalidate
    GUI.apply_updates
    kept_button.not_nil!.handle.should eq(handle)
  end
end

describe "Tree" do
  it "stores hierarchy, expands hidden selections and keeps node ids stable" do
    form = controls_form
    host = form.host.not_nil!
    tree = GUI::Tree.new(host, width: 240, height: 180)

    root = tree.add_node("Root")
    child = tree.add_node("Child", parent: root)
    sibling = tree.add_node("Sibling", parent: root)
    other = tree.add_node("Other")
    root.should eq(0)
    child.should eq(1)
    sibling.should eq(2)
    other.should eq(3)
    tree.expanded?(root).should be_false

    tree.set_expanded(root, true)
    tree.expanded?(root).should be_true
    tree.selected = child
    GUI.apply_updates
    tree.selected.should eq(child)
    IUGL.get_index(tree.handle).should eq(child)

    tree.set_expanded(root, false)
    tree.selected = sibling
    GUI.apply_updates
    tree.expanded?(root).should be_true
    tree.selected.should eq(sibling)

    tree.remove_node(child)
    tree.remove_node(child)
    tree.selected.should eq(sibling)
    tree.add_node("New").should eq(4)

    tree.selected = 999
    GUI.apply_updates
    tree.selected.should eq(-1)

    tree.selected = sibling
    GUI.apply_updates
    tree.remove_node(root)
    tree.selected.should eq(-1)
    tree.add_node("After").should eq(5)

    tree.clear_nodes
    tree.selected.should eq(-1)
    tree.expanded?(root).should be_false
    tree.add_node("Fresh").should eq(0)
  end

  it "exposes Tree skin parts" do
    form = controls_form
    host = form.host.not_nil!
    img = GUI::Image.new(11)
    tree = GUI::Tree.new(host)
    tree.set_skin_image(:row_selected, img)
    tree.skin_image_id(:row_selected).should eq(11)
    expect_raises(ArgumentError) { tree.set_skin_image(:nope, img) }
  end
end

describe "Memo, ComboBox and Pages" do
  it "creates Memo and scrolls long multiline text" do
    form = controls_form
    host = form.host.not_nil!
    lines = (1..30).map { |i| "line #{i}" }.join("\n")
    memo = GUI::Memo.new(host, text: lines, width: 180, height: 90,
      vert_scroll: true, horiz_scroll: true)
    GUI.apply_updates
    String.new(IUGL.get_text(memo.handle)).should eq(lines)
    IUGL.get_scroll_max_y(memo.handle).should be > 0
    memo.scroll_to(0, 10_000)
    memo.scroll_y.should eq(memo.scroll_max_y)
    memo.text = "short"
    GUI.apply_updates
    memo.scroll_y.should eq(0)
    IUGL.get_focus.should eq(0)
  end

  it "creates ComboBox with items, selection and clamping" do
    form = controls_form
    host = form.host.not_nil!
    combo = GUI::ComboBox.new(host, items: ["one", "two", "three"], index: 1)
    GUI.apply_updates
    combo.index.should eq(1)
    combo.current_text.should eq("two")
    combo.items = "a\nb"
    GUI.apply_updates
    IUGL.get_index(combo.handle).should eq(1)
    combo.index = 99
    GUI.apply_updates
    combo.index.should eq(1)
    combo.text = "a"
    GUI.apply_updates
    combo.index.should eq(0)
    combo.current_text.should eq("a")
    String.new(IUGL.get_text(combo.handle)).should eq("a")
  end

  it "creates Pages, lays out pages below tabs and normalizes hidden selection" do
    form = controls_form
    host = form.host.not_nil!
    pages = GUI::Pages.new(host, width: 300, height: 200)
    first = GUI::Page.new(pages, text: "First")
    GUI::Label.new(first, text: "one")
    second = GUI::Page.new(pages, text: "Second")
    GUI::Label.new(second, text: "two")
    GUI.apply_updates
    pages.index.should eq(0)
    IUGL.get_index(pages.handle).should eq(0)
    IUGL.get_y(first.handle).should eq(IUGL.get_y(second.handle))
    IUGL.get_y(first.handle).should be > 0
    pages.index = 1
    GUI.apply_updates
    IUGL.get_index(pages.handle).should eq(1)
    second.visible = false
    pages.index = 0
    GUI.apply_updates
    first.visible = false
    GUI.apply_updates
    IUGL.get_index(pages.handle).should eq(-1)
  end

  it "hides Pages tabs without changing selection or normalizing early" do
    form = controls_form
    host = form.host.not_nil!
    pages = GUI::Pages.new(host, width: 300, height: 200)
    first = GUI::Page.new(pages, text: "First")
    GUI::Label.new(first, text: "one")
    second = GUI::Page.new(pages, text: "Second")
    GUI::Label.new(second, text: "two")
    changed = 0
    pages.on_change { |_e| changed += 1 }
    GUI.apply_updates

    pages.tabs_visible.should be_true
    IUGL.get_tabs_visible(pages.handle).should be_true
    IUGL.get_index(pages.handle).should eq(0)
    visible_y = IUGL.get_y(first.handle)
    visible_h = IUGL.get_h(first.handle)
    visible_y.should be > 0
    visible_h.should eq(200 - visible_y)

    pages.index = 1
    GUI.apply_updates
    IUGL.get_index(pages.handle).should eq(1)
    IUGL.pending_events.should eq(0)

    pages.tabs_visible = false
    GUI.apply_updates
    pages.tabs_visible.should be_false
    IUGL.get_tabs_visible(pages.handle).should be_false
    IUGL.get_index(pages.handle).should eq(1)
    {IUGL.get_y(first.handle), IUGL.get_y(second.handle)}.should eq({0, 0})
    {IUGL.get_h(first.handle), IUGL.get_h(second.handle)}.should eq({200, 200})
    IUGL.pending_events.should eq(0)
    GUI.dispatch_events
    changed.should eq(0)

    pages.index = 0
    GUI.apply_updates
    IUGL.get_index(pages.handle).should eq(0)
    IUGL.pending_events.should eq(0)
    GUI.dispatch_events
    changed.should eq(0)

    pages.tabs_visible = true
    GUI.apply_updates
    pages.tabs_visible.should be_true
    IUGL.get_index(pages.handle).should eq(0)
    IUGL.get_y(first.handle).should eq(visible_y)
    IUGL.get_h(first.handle).should eq(visible_h)
    IUGL.pending_events.should eq(0)
  end

  it "applies tabs_visible from constructor args and normalizes hidden Pages" do
    form = controls_form
    host = form.host.not_nil!
    pages = GUI::Pages.new(host, width: 120, height: 80, tabs_visible: false)
    first = GUI::Page.new(pages, text: "First")
    second = GUI::Page.new(pages, text: "Second")
    GUI.apply_updates

    IUGL.get_tabs_visible(pages.handle).should be_false
    pages.tabs_visible.should be_false
    IUGL.get_y(first.handle).should eq(0)
    IUGL.get_h(first.handle).should eq(80)

    pages.index = 1
    GUI.apply_updates
    IUGL.get_index(pages.handle).should eq(1)
    second.visible = false
    GUI.apply_updates
    IUGL.get_index(pages.handle).should eq(0)
    first.visible = false
    GUI.apply_updates
    IUGL.get_index(pages.handle).should eq(-1)

    empty = GUI::Pages.new(host, width: 100, height: 60, tabs_visible: false)
    GUI.apply_updates
    IUGL.get_tabs_visible(empty.handle).should be_false
    IUGL.get_index(empty.handle).should eq(-1)
  end
end
