require "./ffi"

module GUI
  # PNG skin support shared by the skinnable controls. Each class maps its
  # symbolic part names to the native per-kind part ids.
  module Skinnable
    abstract def skin_part(part : Symbol) : Int32

    def set_skin_image(part : Symbol, image : Image, l : Int32 = 0, t : Int32 = 0,
                       r : Int32 = 0, b : Int32 = 0, scale : Float32 = 1.0_f32)
      return if handle == 0
      IUGL.set_part_image(handle, skin_part(part), image.handle.to_i32, l, t, r, b, scale)
    end

    def clear_skin_image(part : Symbol)
      return if handle == 0
      IUGL.set_part_image(handle, skin_part(part), -1, 0, 0, 0, 0, 1.0_f32)
    end

    def set_part_image(part : Int32, image : Image, l : Int32 = 0, t : Int32 = 0,
                       r : Int32 = 0, b : Int32 = 0, scale : Float32 = 1.0_f32)
      return if handle == 0
      IUGL.set_part_image(handle, part, image.handle.to_i32, l, t, r, b, scale)
    end

    def skin_image_id(part : Symbol) : Int32
      return -1 if handle == 0
      IUGL.get_part_image(handle, skin_part(part))
    end
  end

  module ButtonSkin
    def skin_part(part : Symbol) : Int32
      case part
      when :normal   then IUGL::BUTTON_PART_NORMAL
      when :hover    then IUGL::BUTTON_PART_HOVER
      when :pressed  then IUGL::BUTTON_PART_PRESSED
      when :disabled then IUGL::BUTTON_PART_DISABLED
      else                raise ArgumentError.new("unknown Button skin part: #{part}")
      end
    end
  end

  module CheckBoxSkin
    def skin_part(part : Symbol) : Int32
      case part
      when :box                  then IUGL::CHECKBOX_PART_BOX
      when :box_hover            then IUGL::CHECKBOX_PART_BOX_HOVER
      when :box_pressed          then IUGL::CHECKBOX_PART_BOX_PRESSED
      when :box_checked          then IUGL::CHECKBOX_PART_BOX_CHECKED
      when :box_checked_hover    then IUGL::CHECKBOX_PART_BOX_CHECKED_HOVER
      when :box_checked_pressed  then IUGL::CHECKBOX_PART_BOX_CHECKED_PRESSED
      when :box_disabled         then IUGL::CHECKBOX_PART_BOX_DISABLED
      when :box_checked_disabled then IUGL::CHECKBOX_PART_BOX_CHECKED_DISABLED
      when :check                then IUGL::CHECKBOX_PART_CHECK
      else                            raise ArgumentError.new("unknown CheckBox skin part: #{part}")
      end
    end
  end

  module ListBoxSkin
    def skin_part(part : Symbol) : Int32
      case part
      when :background         then IUGL::LISTBOX_PART_BACKGROUND
      when :row                then IUGL::LISTBOX_PART_ROW
      when :row_hover          then IUGL::LISTBOX_PART_ROW_HOVER
      when :row_selected       then IUGL::LISTBOX_PART_ROW_SELECTED
      when :row_selected_hover then IUGL::LISTBOX_PART_ROW_SELECTED_HOVER
      when :row_disabled       then IUGL::LISTBOX_PART_ROW_DISABLED
      else                          raise ArgumentError.new("unknown ListBox skin part: #{part}")
      end
    end
  end

  module TreeSkin
    def skin_part(part : Symbol) : Int32
      case part
      when :background         then IUGL::TREE_PART_BACKGROUND
      when :row                then IUGL::TREE_PART_ROW
      when :row_hover          then IUGL::TREE_PART_ROW_HOVER
      when :row_selected       then IUGL::TREE_PART_ROW_SELECTED
      when :row_selected_hover then IUGL::TREE_PART_ROW_SELECTED_HOVER
      when :row_disabled       then IUGL::TREE_PART_ROW_DISABLED
      else                          raise ArgumentError.new("unknown Tree skin part: #{part}")
      end
    end
  end

  module FlowSkin
    def skin_part(part : Symbol) : Int32
      case part
      when :background then IUGL::FLOW_PART_BACKGROUND
      else                  raise ArgumentError.new("unknown Flow skin part: #{part}")
      end
    end
  end

  module SliderSkin
    def skin_part(part : Symbol) : Int32
      case part
      when :track            then IUGL::SLIDER_PART_TRACK
      when :track_v          then IUGL::SLIDER_PART_TRACK_V
      when :fill             then IUGL::SLIDER_PART_FILL
      when :fill_v           then IUGL::SLIDER_PART_FILL_V
      when :thumb            then IUGL::SLIDER_PART_THUMB
      when :thumb_v          then IUGL::SLIDER_PART_THUMB_V
      when :thumb_hover      then IUGL::SLIDER_PART_THUMB_HOVER
      when :thumb_hover_v    then IUGL::SLIDER_PART_THUMB_HOVER_V
      when :thumb_pressed    then IUGL::SLIDER_PART_THUMB_PRESSED
      when :thumb_pressed_v  then IUGL::SLIDER_PART_THUMB_PRESSED_V
      when :thumb_disabled   then IUGL::SLIDER_PART_THUMB_DISABLED
      when :thumb_disabled_v then IUGL::SLIDER_PART_THUMB_DISABLED_V
      else                        raise ArgumentError.new("unknown Slider skin part: #{part}")
      end
    end
  end

  module ProgressBarSkin
    def skin_part(part : Symbol) : Int32
      case part
      when :track   then IUGL::PROGRESSBAR_PART_TRACK
      when :track_v then IUGL::PROGRESSBAR_PART_TRACK_V
      when :fill    then IUGL::PROGRESSBAR_PART_FILL
      when :fill_v  then IUGL::PROGRESSBAR_PART_FILL_V
      else               raise ArgumentError.new("unknown ProgressBar skin part: #{part}")
      end
    end
  end
end
