require "spec"
require "nonogl"

# Headless checks for Scroll viewport state and its Crystal API.
class ScrollSpecForm < GUI::Form
  getter host : GUI::Scroll?

  def gui
    @host = scroll(x: 0, y: 0, width: 200, height: 150, border: false)
  end

  def boot
    actual_init
  end
end

describe "scroll widget" do
  it "measures content, clamps offsets and disables axes" do
    form = ScrollSpecForm.new
    form.boot
    host = form.host.not_nil!
    child = GUI::Panel.new(host, x: 0, y: 0, width: 500, height: 500)
    GUI.apply_updates

    host.scroll_max_x.should eq(300)
    host.scroll_max_y.should eq(350)
    host.scroll_to(1000, 1000)
    host.scroll_x.should eq(300)
    host.scroll_y.should eq(350)

    host.vertical_scroll = false
    GUI.apply_updates
    host.scroll_y.should eq(0)
    host.scroll_max_y.should eq(0)
    host.scroll_x.should eq(300)

    host.vertical_scroll = true
    GUI.apply_updates
    host.scroll_content_size = {700, 400}
    host.scroll_max_x.should eq(500)
    host.scroll_max_y.should eq(250)
    host.scrollbar_width = 20
    GUI.apply_updates
    host.scrollbar_width.should eq(20)
  end

  it "supports legacy vert_scroll/horiz_scroll aliases and constructor args" do
    form = ScrollSpecForm.new
    form.boot
    host = form.host.not_nil!
    host.vert_scroll.should be_true
    host.horiz_scroll.should be_true

    host = GUI::Scroll.new(form, vert_scroll: false, horiz_scroll: false)
    GUI.apply_updates
    host.vertical_scroll.should be_false
    host.horizontal_scroll.should be_false
  end

  it "keeps Panel non-scrollable and Scroll legacy aliases usable" do
    form = ScrollSpecForm.new
    form.boot
    p = GUI::Panel.new(form, width: 100, height: 100)
    GUI::Panel.new(p, x: 0, y: 0, width: 500, height: 500)
    GUI.apply_updates
    NONOGL.get_scroll_max_x(p.handle).should eq(0)
    NONOGL.get_scroll_max_y(p.handle).should eq(0)
  end

  it "scrolls an auto-sized Flow inside Scroll" do
    form = ScrollSpecForm.new
    form.boot
    host = form.host.not_nil!
    flow = GUI::Flow.new(host, x: 0, y: 0, width: 180, autowrap: true)
    20.times { GUI::Panel.new(flow, width: 80, height: 20) }
    GUI.apply_updates
    NONOGL.get_w(flow.handle).should eq(160)
    NONOGL.get_h(flow.handle).should eq(200)
    host.scroll_max_x.should eq(0)
    host.scroll_max_y.should eq(50)
    NONOGL.get_scroll_max_x(flow.handle).should eq(0)
    NONOGL.get_scroll_max_y(flow.handle).should eq(0)
  end
end
