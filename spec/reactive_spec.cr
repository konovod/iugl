require "spec"
require "nonogl"

# Headless native checks for declarative reconciliation. A hidden window is
# created by the native library; no frame loop is run.
class SpecForm < GUI::Form
  getter host : GUI::Panel?

  def gui
    @host = panel(x: 0, y: 0, width: 800, height: 600, border: false)
  end

  def boot
    actual_init
  end
end

def native_text(component : GUI::Component) : String
  String.new(NONOGL.get_text(component.handle))
end

describe "declarative reconciliation" do
  form = SpecForm.new
  form.boot
  host = form.host.not_nil!

  before_each do
    host.on_render { }
    GUI.apply_updates
  end

  it "reuses nodes, ignores immutable call arguments and applies setters" do
    version = 1
    captured_panel : GUI::Panel? = nil
    captured_label : GUI::Label? = nil
    clicked_version = 0

    host.on_render do
      form.panel(x: version == 1 ? 7 : 999, key: "p") do |p|
        l = form.label(text: "static #{version}", key: "l")
        l.text = "dynamic #{version}"
        l.on_click { |_e| clicked_version = version }
        captured_label = l
        captured_panel = p
      end
    end

    panel1 = captured_panel.not_nil!
    label1 = captured_label.not_nil!

    version = 2
    host.invalidate
    host.invalidate
    host.invalidate
    GUI.apply_updates

    panel2 = captured_panel.not_nil!
    label2 = captured_label.not_nil!
    panel2.object_id.should eq(panel1.object_id)
    label2.object_id.should eq(label1.object_id)
    label2.handle.should eq(label1.handle)
    NONOGL.get_x(panel1.handle).should eq(7) # changed constructor arg is ignored
    native_text(label1).should eq("dynamic 2") # setter in the re-executed block won
    label2.on_click.not_nil!.call(NONOGUI::ClickEvent.new(1))
    clicked_version.should eq(2) # closure was replaced on the same node
  end

  it "keeps Edit text that is not reassigned by a setter" do
    edit_ref : GUI::Edit? = nil
    new_text : String? = nil

    host.on_render do
      e = form.edit(text: "initial", key: "e")
      if t = new_text
        e.text = t
      end
      edit_ref = e
    end

    edit = edit_ref.not_nil!
    native_text(edit).should eq("initial")
    handle = edit.handle

    NONOGL.set_text(handle, "typed by user")
    new_text = nil
    host.invalidate
    GUI.apply_updates
    edit_ref.not_nil!.handle.should eq(handle)
    native_text(edit_ref.not_nil!).should eq("typed by user")

    new_text = "from model"
    host.invalidate
    GUI.apply_updates
    native_text(edit_ref.not_nil!).should eq("from model")
    edit_ref.not_nil!.handle.should eq(handle)
  end

  it "reorders keyed children without recreating them" do
    order = ["a", "b", "c"]
    seen = {} of String => GUI::Label

    host.on_render do
      order.each do |key|
        seen[key] = form.label(text: "item #{key}", key: key)
      end
    end

    handles = seen.transform_values(&.handle)
    objects = seen.transform_values(&.object_id)

    order = ["c", "a", "b"]
    host.invalidate
    GUI.apply_updates

    seen["a"].handle.should eq(handles["a"])
    seen["b"].handle.should eq(handles["b"])
    seen["c"].handle.should eq(handles["c"])
    seen["c"].object_id.should eq(objects["c"])
    host.children.map(&.object_id).should eq([
      seen["c"].object_id, seen["a"].object_id, seen["b"].object_id,
    ])

    # Inserting a keyed node in the middle keeps the existing nodes.
    order = ["c", "x", "a", "b"]
    host.invalidate
    GUI.apply_updates
    seen["x"].handle.should_not eq(0)
    seen["a"].handle.should eq(handles["a"])
    host.children.map(&.object_id).should eq([
      seen["c"].object_id, seen["x"].object_id, seen["a"].object_id, seen["b"].object_id,
    ])
  end

  it "destroys a removed middle subtree and keeps its siblings" do
    keys = ["a", "b", "c"]
    nodes = {} of String => GUI::Panel
    child_labels = {} of String => GUI::Label

    host.on_render do
      keys.each do |key|
        nodes[key] = form.panel(width: 10, height: 10, key: key) do
          child_labels[key] = form.label(text: "child #{key}", key: "inner")
        end
        nodes[key].on_click { |_e| }
      end
    end

    old_a = nodes["a"]
    old_b = nodes["b"]
    old_c = nodes["c"]
    old_child = child_labels["b"]
    old_handle = old_b.handle
    old_child_handle = old_child.handle

    keys = ["a", "c"]
    host.invalidate
    GUI.apply_updates

    old_a.alive?.should be_true
    old_c.alive?.should be_true
    old_a.handle.should eq(nodes["a"].handle)
    old_c.handle.should eq(nodes["c"].handle)
    old_b.alive?.should be_false
    old_child.alive?.should be_false
    old_b.handle.should eq(0)
    GUI::BY_HANDLE.has_key?(old_handle).should be_false
    GUI::BY_HANDLE.has_key?(old_child_handle).should be_false
    host.children.map(&.object_id).should eq([old_a.object_id, old_c.object_id])

    # Setters and flushes on a dead component are harmless.
    old_b.x = 50
    old_b.update_properties
    old_child.text = "ignored"
    GUI.apply_updates
    old_b.alive?.should be_false
  end

  it "replaces only a mismatched unkeyed slot" do
    first_is_label = true
    first_ref : GUI::Component? = nil
    second_ref : GUI::Label? = nil

    host.on_render do
      if first_is_label
        first_ref = form.label(text: "first", key: "first")
      else
        first_ref = form.panel(width: 5, height: 5, key: "first")
      end
      second_ref = form.label(text: "second", key: "second")
    end

    second = second_ref.not_nil!
    second_handle = second.handle
    old_first = first_ref.not_nil!
    old_first_handle = old_first.handle

    first_is_label = false
    host.invalidate
    GUI.apply_updates

    old_first.alive?.should be_false
    GUI::BY_HANDLE.has_key?(old_first_handle).should be_false
    second_ref.not_nil!.object_id.should eq(second.object_id)
    second_ref.not_nil!.handle.should eq(second_handle)
  end

  it "rejects duplicate keys without tearing down the live tree" do
    duplicate = false
    count = 0

    host.on_render do
      form.label(text: "one", key: "one")
      if duplicate
        form.label(text: "dup a", key: "dup")
        form.label(text: "dup b", key: "dup")
      else
        form.label(text: "dup a", key: "dup")
      end
      count += 1
    end

    live = host.children.dup
    duplicate = true
    expect_raises(ArgumentError) { host.render_now }
    live.each &.alive?.should be_true
    host.children.size.should eq(live.size)

    duplicate = false
    host.render_now
    host.children.size.should eq(2)
  end

  it "flushes property setters once per frame and coalesces invalidates" do
    rendered = 0
    label_ref : GUI::Label? = nil

    host.on_render do
      rendered += 1
      label_ref = form.label(text: "x", key: "x")
    end

    rendered.should eq(1)
    label = label_ref.not_nil!
    label.x = 42
    NONOGL.get_x(label.handle).should eq(0)
    GUI.apply_updates
    NONOGL.get_x(label.handle).should eq(42)

    before = rendered
    host.invalidate
    host.invalidate
    host.invalidate
    rendered.should eq(before)
    GUI.apply_updates
    rendered.should eq(before + 1)
    GUI.apply_updates
    rendered.should eq(before + 1)
  end
end
