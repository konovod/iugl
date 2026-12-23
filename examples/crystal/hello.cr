require "nonogl"

class HelloForm < GUI::Form
  def gui
    on_render do
      panel(color: 0x20252BFF_u32) do
        label(text: "Hello from iugl", x: 20, y: 20)
        close = label(text: "Click to close", x: 20, y: 80, font_color: 0x4C8DFFFF_u32)
        close.on_click { |_| NONOGL.quit }
      end
    end
  end
end

GUI.run(HelloForm.new(text: "iugl hello", width: 640, height: 480))
