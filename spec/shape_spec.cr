require "spec"
require "iugl"

class ShapeSpecForm < GUI::Form
  getter host : GUI::Panel?

  def gui
    @host = panel(x: 0, y: 0, width: 800, height: 600, border: false)
  end

  def boot
    actual_init
  end
end

def shape_form
  form = ShapeSpecForm.new(width: 800, height: 600)
  form.boot
  form
end

describe "shape rotation and new kinds" do
  it "keeps enum numeric values stable and appends new kinds" do
    IUGL::ShapeType::Ellipse.value.should eq(0)
    IUGL::ShapeType::Rect.value.should eq(1)
    IUGL::ShapeType::TriaUp.value.should eq(2)
    IUGL::ShapeType::TriaDown.value.should eq(3)
    IUGL::ShapeType::TriaLeft.value.should eq(4)
    IUGL::ShapeType::TriaRight.value.should eq(5)
    IUGL::ShapeType::Diamond.value.should eq(6)
    IUGL::ShapeType::RoundRect.value.should eq(7)
    IUGL::ShapeType::Line.value.should eq(8)
    IUGL::ShapeType::Bracket.value.should eq(9)
    IUGL::ShapeType::Arc.value.should eq(10)
    IUGL::ShapeType::Custom.value.should eq(11)
  end

  it "creates built-in and new shape kinds through the DSL" do
    form = shape_form
    host = form.host.not_nil!

    rect = GUI::Rect.new(host, width: 80, height: 60)
    line = GUI::Line.new(host, width: 80, height: 60)
    bracket = GUI::Bracket.new(host, width: 80, height: 60)
    arc = GUI::Arc.new(host, width: 80, height: 60)
    custom = GUI::Custom.new(host, width: 80, height: 60)
    GUI.apply_updates

    IUGL.get_shape(rect.handle).should eq(IUGL::ShapeType::Rect.value)
    IUGL.get_shape(line.handle).should eq(IUGL::ShapeType::Line.value)
    IUGL.get_shape(bracket.handle).should eq(IUGL::ShapeType::Bracket.value)
    IUGL.get_shape(arc.handle).should eq(IUGL::ShapeType::Arc.value)
    IUGL.get_shape(custom.handle).should eq(IUGL::ShapeType::Custom.value)
  end

  it "normalizes angle and sends it to native" do
    form = shape_form
    host = form.host.not_nil!

    rot = GUI::Rect.new(host, width: 100, height: 50, angle: 45)
    GUI.apply_updates
    IUGL.get_shape_angle(rot.handle).should eq(45.0_f32)

    rot.angle = -90
    GUI.apply_updates
    IUGL.get_shape_angle(rot.handle).should eq(270.0_f32)

    rot.angle = 450.0_f32
    GUI.apply_updates
    IUGL.get_shape_angle(rot.handle).should eq(90.0_f32)

    rot.angle = 360.0_f32
    GUI.apply_updates
    IUGL.get_shape_angle(rot.handle).should eq(0.0_f32)
  end

  it "canonicalizes legacy triangle kinds to tria-up with an angle" do
    form = shape_form
    host = form.host.not_nil!

    down = GUI::TriaDown.new(host, width: 60, height: 40)
    left = GUI::TriaLeft.new(host, width: 60, height: 40)
    right = GUI::TriaRight.new(host, width: 60, height: 40)

    IUGL.get_shape(down.handle).should eq(IUGL::ShapeType::TriaUp.value)
    IUGL.get_shape_angle(down.handle).should eq(180.0_f32)
    IUGL.get_shape(left.handle).should eq(IUGL::ShapeType::TriaUp.value)
    IUGL.get_shape_angle(left.handle).should eq(270.0_f32)
    IUGL.get_shape(right.handle).should eq(IUGL::ShapeType::TriaUp.value)
    IUGL.get_shape_angle(right.handle).should eq(90.0_f32)
  end

  it "sets custom points, clamps coordinates and clears them" do
    form = shape_form
    host = form.host.not_nil!

    custom = GUI::Custom.new(host, width: 100, height: 100)
    custom.set_points([{0.5, 0.0}, {1.0, 1.0}, {0.0, 1.0}])
    IUGL.get_shape_point_count(custom.handle).should eq(3)

    # Coordinates outside [0,1] are clamped, not rejected.
    IUGL.set_shape_points(custom.handle, [-1.0_f32, 2.0_f32, 0.5_f32, 0.5_f32, 0.0_f32, 0.0_f32])
    IUGL.get_shape_point_count(custom.handle).should eq(3)

    IUGL.set_shape_points(custom.handle, [] of Float32)
    IUGL.get_shape_point_count(custom.handle).should eq(0)

    custom.set_points([{0.2_f32, 0.2_f32}, {0.8_f32, 0.2_f32}, {0.5_f32, 0.8_f32}])
    IUGL.get_shape_point_count(custom.handle).should eq(3)
    custom.clear_points
    IUGL.get_shape_point_count(custom.handle).should eq(0)
  end

  it "rejects invalid point updates and keeps old points" do
    form = shape_form
    host = form.host.not_nil!

    custom = GUI::Custom.new(host, width: 100, height: 100)
    custom.set_points([{0.5_f32, 0.0_f32}, {1.0_f32, 1.0_f32}, {0.0_f32, 1.0_f32}])
    IUGL.get_shape_point_count(custom.handle).should eq(3)

    bad = [0.5_f32, Float32::NAN, 0.0_f32, 0.0_f32, 1.0_f32, 1.0_f32]
    LibIUGL.set_shape_points(custom.handle, bad.to_unsafe, 3)
    String.new(IUGL.last_error).should contain("non-finite")
    IUGL.get_shape_point_count(custom.handle).should eq(3)

    big = Array(Float32).new(2050, 0.5_f32)
    LibIUGL.set_shape_points(custom.handle, big.to_unsafe, 1025)
    String.new(IUGL.last_error).should contain("1024")
    IUGL.get_shape_point_count(custom.handle).should eq(3)
  end

  it "ignores shape setters on non-shape nodes and returns zeros" do
    form = shape_form
    host = form.host.not_nil!

    panel = GUI::Panel.new(host, width: 50, height: 50)
    IUGL.set_shape_angle(panel.handle, 45.0_f32)
    IUGL.set_shape_points(panel.handle, [0.0_f32, 0.0_f32, 1.0_f32, 0.0_f32, 0.0_f32, 1.0_f32])
    IUGL.get_shape_angle(panel.handle).should eq(0.0_f32)
    IUGL.get_shape_point_count(panel.handle).should eq(0)
    IUGL.get_shape(panel.handle).should eq(0)
  end
end
