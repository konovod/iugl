require "nonogl"

class HelloForm < GUI::Form
  def gui
    on_render do
      panel(x: 0, y: 0, width: 640, height: 480, color: 0x20252BFF_u32, border: false, key: "root") do
        label(text: "Hello from iugl", x: 20, y: 20, width: 600, height: 40,
          font_height: 22, font_color: 0xE6EAF0FF_u32, key: "title")
        close = label(text: "Click to close", x: 20, y: 80, width: 200, height: 36,
          font_height: 16, font_color: 0x4C8DFFFF_u32, key: "close")
        close.on_click { |_| NONOGL.quit }
      end
    end
  end
end

GUI.run(HelloForm.new(text: "iugl hello", width: 640, height: 480))
