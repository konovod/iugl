require "nonogl"

# Interactive gallery of the controls supported by iugl. Run from the repository root:
#   crystal run examples/crystal/gallery.cr
class BasicControls < GUI::Fragment
  def gui(owner, **args)
    flow(**args, vertical: true, childmargin: 10) do
      label(text: "Label UTF8(Привет)\ncan be multiline") do |l|
        l.on_click { owner.event "Label on_click" }
      end
      button(text: "Button") do |b|
        b.on_click { owner.event "Button on_click" }
      end
      edit(text: "Edit", width: 220) do |e|
        e.on_change do
          owner.event "Edit on_change: " + e.current_text
        end
        e.on_click { owner.event "Edit on_click" }
      end
      memo(text: "Memo\nwith multiline\npiece of text", width: 220) do |m|
        m.on_click { owner.event "Memo on_click" }
      end
      checkbox(text: "CheckBox") do |c|
        c.on_change do |evt|
          owner.event "CheckBox on_change: #{evt.value > 0}"
        end
        c.on_click { owner.event "CheckBox on_click" }
      end
      listbox(items: "ListBox\nwith several\nitems", width: 220, height: 84) do |l|
        l.on_change do |evt|
          owner.event "ListBox on_change #{evt.value}"
        end
        l.on_click { owner.event "ListBox on_click" }
      end
      combobox(items: "Item1\nItem2\nItem3", width: 220) do |c|
        c.on_change do |evt|
          owner.event "ComboBox on_change #{evt.value}, #{c.current_text}"
        end
        c.on_click { owner.event "ComboBox on_click" }
      end
      label(text: "Slider and ProgressBar:")
      s = slider(value: 25)
      p = progressbar(value: 25) do |pr|
        pr.on_click { owner.event "ProgressBar on_click" }
      end
      s.on_change do |evt|
        p.value = evt.value
        owner.event "Slider on_change #{evt.value}"
      end
      s.on_click { owner.event "Slider on_click" }
      flow(height: 140, childmargin: 10) do
        vs = slider(vertical: true, value: 25, width: 24, height: 100)
        vp = progressbar(value: 25, vertical: true, width: 20, height: 100) do |pr|
          pr.on_click { owner.event "ProgressBar on_click" }
        end
        vs.on_change do |evt|
          vp.value = evt.value
          owner.event "Slider on_change #{evt.value}"
        end
        vs.on_click { owner.event "Slider on_click" }
      end
    end
  end
end

class BasicEvents < GUI::Fragment
  def gui(owner, **args)
    flow(**args, vertical: true, childmargin: 10) do
      label(text: "on_mouse_move:")
      label(text: "on_mouse_button:")
      rect(width: 200, height: 70) do |r|
        r.on_mouse_move do |evt|
          owner.event "on_mouse_move x=#{evt.x} y=#{evt.y}"
        end
        r.on_mouse_button do |evt|
          owner.event "on_mouse_button down=#{evt.down}, x=#{evt.x} y=#{evt.y}"
        end
      end
      label(text: "on_mouse_border:")
      rect(width: 200, height: 70) do |r|
        r.on_mouse_border do |evt|
          if evt.entered
            owner.event "on_mouse_border entered"
          else
            owner.event "on_mouse_border left"
          end
        end
      end
      label(text: "on_keyboard:")
      edit(text: "press something", width: 200) do |e|
        e.on_keyboard do |evt|
          owner.event "on_keyboard: scancode=#{evt.scancode} down=#{evt.down}"
        end
      end
    end
  end
end

class Shapes < GUI::Fragment
  def gui(owner, **args)
    flow(**args, vertical: true, childmargin: 10) do
      label(text: "Shapes:")
      flow do
        ellipse(width: 50, height: 50)
        rect(width: 50, height: 50)
        triaup(width: 50, height: 50)
        triadown(width: 50, height: 50)
        trialeft(width: 50, height: 50)
      end
      flow do
        triaright(width: 50, height: 50)
        diamond(width: 50, height: 50)
      end
      flow do
        ellipse(width: 50, height: 50, pen: 0x0000FFFF_u32)
        ellipse(width: 50, height: 50, pen: 0x00FF00FF_u32)
        ellipse(width: 50, height: 50, pen: 0xFF0000FF_u32)
      end
      flow do
        ellipse(width: 50, height: 50, brush: 0x0000FFFF_u32)
        ellipse(width: 50, height: 50, brush: 0x00FF00FF_u32)
        ellipse(width: 50, height: 50, brush: 0xFF0000FF_u32)
      end
    end
  end
end

class GroupingControls < GUI::Fragment
  @horiz_scroll = true
  @vert_scroll = true
  @scroll : GUI::Scroll? = nil
  @scroll_label : GUI::Label? = nil

  def gui(owner, **args)
    flow(**args, childmargin: 10, vertical: true) do
      pages(width: 330, height: 140) do |p|
        p.on_change do |evt|
          owner.event "Pages on_change: #{evt.value}"
        end
        p.page(text: "Page1") do |page|
          page.on_select { owner.event "Page1 on_select" }
        end
        p.page(text: "Page2") do |page|
          page.on_select { owner.event "Page2 on_select" }
        end
        p.page(text: "Page3") do |page|
          page.on_select { owner.event "Page3 on_select" }
        end
      end
      label(text: "Scroll:")
      checkbox(text: "horiz__scroll", checked: true) do |c|
        c.on_change do |evt|
          @horiz_scroll = evt.value > 0
          update_scroll
        end
      end
      checkbox(text: "vert__scroll", checked: true) do |c|
        c.on_change do |evt|
          @vert_scroll = evt.value > 0
          update_scroll
        end
      end
      @scroll = scroll(width: 300, height: 180, horizontal_scroll: true, vertical_scroll: true) do
        @scroll_label = label(text: scroll_caption)
        ellipse(x: 50, y: 50, width: 300, height: 300, brush: 0x3366CCFF_u32)
      end
    end
  end

  private def scroll_caption
    "Scroll with horiz_scroll = #{@horiz_scroll}, vert_scroll = #{@vert_scroll}"
  end

  private def update_scroll
    if s = @scroll
      s.horizontal_scroll = @horiz_scroll
      s.vertical_scroll = @vert_scroll
    end
    if l = @scroll_label
      l.text = scroll_caption
    end
  end
end

class FlowFlavours < GUI::Fragment
  @scrollable = false
  @vertical = false
  @autowrap = false
  @scroll : GUI::Scroll? = nil
  @flow : GUI::Flow? = nil

  def gui(owner, **args)
    flow(**args, childmargin: 10, vertical: true) do
      label(text: "Flow:")
      checkbox(text: "scrollable") do |c|
        c.on_change do |evt|
          @scrollable = evt.value > 0
          update_demo
        end
      end
      checkbox(text: "vertical") do |c|
        c.on_change do |evt|
          @vertical = evt.value > 0
          update_demo
        end
      end
      checkbox(text: "autowrap") do |c|
        c.on_change do |evt|
          @autowrap = evt.value > 0
          update_demo
        end
      end
      @scroll = scroll(width: 350, height: 220, horizontal_scroll: false, vertical_scroll: false) do
        @flow = flow(width: 350, height: 180, border: true) do
          100.times { |i| button(text: i.to_s, width: 42, height: 26) }
        end
      end
    end
  end

  private def update_demo
    if f = @flow
      f.vertical = @vertical
      f.autowrap = @autowrap
    end
    if s = @scroll
      s.horizontal_scroll = @scrollable
      s.vertical_scroll = @scrollable
    end
  end
end

class AlignControls < GUI::Fragment
  def gui(owner)
    panel(x: 50, y: 50, width: 150, height: 32) do
      label(text: "align=:none")
    end

    panel(align: al(:top), height: 32) do
      label(text: "align=:top1")
    end
    panel(align: al(:left), width: 130) do
      label(text: "align=:left1")
    end
    panel(align: al(:right), width: 130) do
      label(text: "align=:right1")
    end

    panel(align: al(:top), height: 32) do
      label(text: "align=:top2")
    end
    panel(align: al(:bottom), height: 32) do
      label(text: "align=:bottom1")
    end
    panel(align: al(:bottom), height: 32) do
      label(text: "align=:bottom2")
    end

    panel(align: al(:left), width: 130) do
      label(text: "align=:left2")
    end
    panel(align: al(:right), width: 130) do
      label(text: "align=:right2")
    end

    panel(align: al(:client)) do
      label(text: "align=:client")
    end
    panel(align: al(:center), width: 160, height: 40) do
      label(text: "align=:center")
    end
  end
end

class MainForm < GUI::Form
  @events = [] of String
  @memo : GUI::Memo? = nil
  @basic_controls = BasicControls.new
  @basic_events = BasicEvents.new
  @shapes = Shapes.new
  @grouping_controls = GroupingControls.new
  @flow_flavours = FlowFlavours.new
  @align_controls = AlignControls.new

  def event(s : String)
    @events << s
    update_events
  end

  def gui
    pages(align: al(:client)) do |p|
      p.page(text: "Basic controls and events") do
        flow(align: al(:client), childmargin: 5) do
          @basic_controls.gui self, width: 300, height: 740, border: true
          flow(vertical: true, width: 300, height: 740) do
            @basic_events.gui self, width: 300, height: 400, border: true
            @shapes.gui self, width: 300, height: 300, border: true
          end
        end
      end
      p.page(text: "Grouping controls") do
        @grouping_controls.gui self, align: al(:left), width: 350, border: true
        @flow_flavours.gui self, align: al(:client), border: true
      end
      p.page(text: "Aligns system") do
        @align_controls.gui self
      end
    end
    @memo = memo(text: @events.join("\n"), align: al(:right), width: 300,
      border: false, vert_scroll: true) do |m|
      m.on_click do
        @events.clear
        m.text = ""
      end
    end
  end

  private def update_events
    @memo.try &.text = @events.join("\n")
  end
end

GUI.run(MainForm.new(text: "GUI controls gallery", height: 768, width: 1024))
