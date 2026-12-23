require "spec"
require "nonogl"

# Headless checks for panel scrolling state and its Crystal API.
class ScrollSpecForm < GUI::Form
  getter host : GUI::Panel?

  def gui
    @host = panel(x: 0, y: 0, width: 200, height: 150, border: false)
  end

  def boot
    actual_init
  end
end

describe "panel scrolling" do
  it "measures content, clamps offsets and disables axes" do
    form = ScrollSpecForm.new
    form.boot
    host = form.host.not_nil!
    child = GUI::Panel.new(host, x: 0, y: 0, width: 500, height: 500)
    child.vertical_scroll = false
    child.horizontal_scroll = false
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
end
