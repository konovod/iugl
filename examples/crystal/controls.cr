require "iugl"

# Shows the added controls and the PNG skin API. Run from the repository root:
#   crystal run examples/crystal/controls.cr
class ControlsForm < GUI::Form
  def gui
    tree_built = false
    on_render do
      panel(x: 0, y: 0, width: 1100, height: 760, color: 0x20252BFF_u32, border: false) do
        button(text: "Button", x: 30, y: 30, width: 140, height: 40)
        checkbox(text: "CheckBox", x: 30, y: 90, width: 180, height: 28)
        listbox(items: "One\nTwo\nThree", index: 1, x: 30, y: 140, width: 220, height: 120)
        slider(value: 65, x: 300, y: 40, width: 220, height: 32)
        progressbar(value: 40, x: 300, y: 100, width: 220, height: 24)
        tree(x: 780, y: 30, width: 280, height: 190) do |tree|
          unless tree_built
            root = tree.add_node("Проект", expanded: true)
            src = tree.add_node("src", parent: root, expanded: true)
            tree.add_node("main.cr", parent: src)
            tree.add_node("ui.cr", parent: src)
            tree.add_node("README.md", parent: root)
            tree.selected = src
            tree_built = true
          end
        end

        scroll(x: 30, y: 300, width: 400, height: 120, border: true) do
          flow(border: true) do
            panel(width: 150, height: 80, color: 0xE06C75FF_u32)
            panel(width: 150, height: 80, color: 0x98C379FF_u32)
            panel(width: 150, height: 80, color: 0xE5C07BFF_u32)
            panel(width: 150, height: 80, color: 0x61AFEFFF_u32)
          end
        end

        scroll(x: 480, y: 300, width: 300, height: 160, border: true) do
          panel(width: 500, height: 400, color: 0x5A4A2AFF_u32)
        end

        # Skins are optional PNG textures (RES::* or IUGL.load_texture).
        tex = IUGL.load_texture("spec/fixtures/test.png".to_unsafe)
        if tex >= 0
          img = GUI::Image.new(tex.to_u32)
          btn = button(text: "Skinned", x: 560, y: 40, width: 140, height: 40)
          btn.set_skin_image(:normal, img, 4, 4, 4, 4, 1.0_f32)
          slider(value: 50, x: 560, y: 100, width: 180, height: 32)
            .set_skin_image(:thumb, img, 2, 2, 2, 2, 0.5_f32)
        end

        memo(
          x: 30, y: 490, width: 300, height: 180,
          text: "Memo показывает многострочный текст.\n\n" \
                "Длинная строка переносится по словам, когда включён autowrap. " \
                "Колесо и полосы прокручивают содержимое.",
          vert_scroll: true, autowrap: true,
        )

        combobox(
          items: "Первый\nВторой\nТретий\nЧетвёртый",
          index: 1,
          x: 360, y: 490, width: 220, height: 32,
        )

        pages(x: 620, y: 490, width: 430, height: 220) do |pages|
          pages.page(text: "Обзор") do |page|
            label(text: "Выбранная вкладка показывает своё содержимое.",
              x: 20, y: 20, width: 380, height: 24)
            button(text: "Действие", x: 20, y: 60, width: 140, height: 36)
          end
          pages.page(text: "Настройки") do |page|
            checkbox(text: "Флажок на второй странице", x: 20, y: 24, width: 260, height: 24)
            progressbar(value: 70, x: 20, y: 70, width: 220, height: 24)
          end
        end
      end
    end
  end
end

GUI.run(ControlsForm.new(text: "iugl controls", width: 1100, height: 760))
