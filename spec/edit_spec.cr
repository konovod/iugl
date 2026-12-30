require "spec"
require "iugl"

class EditSpecForm < GUI::Form
  getter host : GUI::Panel?

  def gui
    @host = panel(x: 0, y: 0, width: 800, height: 600, border: false)
  end

  def boot
    actual_init
  end
end

def edit_form
  form = EditSpecForm.new(width: 800, height: 600)
  form.boot
  form
end

def clear_events
  raw = RawEvent.new
  while IUGL.poll_event(pointerof(raw).as(Void*)) != 0
  end
end

def change_count(handle : UInt64) : Int32
  count = 0
  raw = RawEvent.new
  while IUGL.poll_event(pointerof(raw).as(Void*)) != 0
    if raw.type == IUGL::RawEventType::Change.value && raw.node == handle
      count += 1
    end
  end
  count
end

describe "Edit selection, caret and clipboard" do
  it "uses code point indices, clamps and normalizes selections" do
    form = edit_form
    host = form.host.not_nil!
    edit = GUI::Edit.new(host, text: "абв")
    GUI.apply_updates
    clear_events

    edit.cursor = 1
    edit.cursor.should eq(1)
    edit.cursor = -5
    edit.cursor.should eq(0)
    edit.cursor = 99
    edit.cursor.should eq(3)

    edit.select(2, 0)
    edit.selection_start.should eq(0)
    edit.selection_end.should eq(2)
    edit.cursor.should eq(2)
    edit.selected_text.should eq("аб")

    edit.select(1, 2)
    edit.selection_start.should eq(1)
    edit.selection_end.should eq(2)
    edit.cursor.should eq(2)
    edit.selected_text.should eq("б")

    edit.select(-10, 99)
    edit.selection_start.should eq(0)
    edit.selection_end.should eq(3)
    edit.selected_text.should eq("абв")

    edit.select(1, 1)
    edit.selection_start.should eq(-1)
    edit.selection_end.should eq(-1)
    edit.cursor.should eq(1)
    edit.selected_text.should eq("")

    edit.select_all
    edit.selection_start.should eq(0)
    edit.selection_end.should eq(3)
    edit.cursor.should eq(3)
    edit.selected_text.should eq("абв")

    count = change_count(edit.handle)
    count.should eq(0)
  end

  it "resets selection on set_text and clamps the caret" do
    form = edit_form
    host = form.host.not_nil!
    edit = GUI::Edit.new(host, text: "абвгд")
    GUI.apply_updates
    edit.cursor = 3
    edit.select_all
    edit.selection_start.should eq(0)
    edit.selection_end.should eq(5)

    IUGL.set_text(edit.handle, "аб")
    edit.selection_start.should eq(-1)
    edit.selection_end.should eq(-1)
    edit.cursor.should eq(2)
    edit.current_text.should eq("аб")

    IUGL.set_text(edit.handle, "яя")
    edit.cursor.should eq(2)
    edit.current_text.should eq("яя")
  end

  it "sanitizes pasted text and respects the 120-byte limit" do
    form = edit_form
    host = form.host.not_nil!
    edit = GUI::Edit.new(host, text: "abcdef")
    GUI.apply_updates

    invalid = String.new(Bytes[0xFF, 0x80])
    raw = "A\r\nB\tC\nD\rE\x01\x7F" + invalid + "T" + "😀" + "F"
    IUGL.clipboard_set_text(raw).should be_true
    edit.select(1, 4)
    edit.paste.should be_true
    edit.current_text.should eq("aA B C D ETFef")
    edit.selection_start.should eq(-1)
    edit.cursor.should eq(12)

    IUGL.clipboard_set_text("").should be_true
    edit.select(0, 2)
    edit.paste.should be_false
    edit.current_text.should eq("aA B C D ETFef")
    edit.selection_start.should eq(0)
    edit.selection_end.should eq(2)

    IUGL.clipboard_set_text("abc").should be_true
    IUGL.set_text(edit.handle, "abc")
    edit.select_all
    edit.paste.should be_false
    edit.current_text.should eq("abc")

    IUGL.clipboard_set_text("я" * 70).should be_true
    IUGL.set_text(edit.handle, "")
    edit.paste.should be_true
    edit.current_text.should eq("я" * 60)
    edit.current_text.bytesize.should eq(120)
    edit.cursor.should eq(60)
  end

  it "copies, cuts and pastes through the headless clipboard with Change events" do
    form = edit_form
    host = form.host.not_nil!
    edit = GUI::Edit.new(host, text: "hello")
    GUI.apply_updates

    IUGL.clipboard_set_text("").should be_true
    edit.select(1, 4)
    clear_events
    edit.copy.should be_true
    IUGL.clipboard_get_text.should eq("ell")
    change_count(edit.handle).should eq(0)
    edit.selection_start.should eq(1)
    edit.selection_end.should eq(4)

    IUGL.clipboard_set_text("X").should be_true
    edit.select(4, 4)
    clear_events
    edit.paste.should be_true
    edit.current_text.should eq("hellXo")
    edit.cursor.should eq(5)
    change_count(edit.handle).should eq(1)

    edit.select(0, 0)
    clear_events
    edit.copy.should be_false
    edit.cut.should be_false
    edit.current_text.should eq("hellXo")
    change_count(edit.handle).should eq(0)

    edit.select_all
    clear_events
    edit.cut.should be_true
    edit.current_text.should eq("")
    edit.selection_start.should eq(-1)
    edit.cursor.should eq(0)
    IUGL.clipboard_get_text.should eq("hellXo")
    change_count(edit.handle).should eq(1)

    IUGL.clipboard_set_text("abc")
    edit.paste.should be_true
    edit.current_text.should eq("abc")
    IUGL.clipboard_set_text("zz")
    edit.select_all
    edit.paste.should be_true
    edit.current_text.should eq("zz")
  end

  it "forbids copying and cutting passwords but allows pasting" do
    form = edit_form
    host = form.host.not_nil!
    edit = GUI::Edit.new(host, text: "secret")
    IUGL.set_password_char(edit.handle, 42)
    GUI.apply_updates

    IUGL.clipboard_set_text("old").should be_true
    edit.select_all
    clear_events
    edit.copy.should be_false
    edit.cut.should be_false
    edit.current_text.should eq("secret")
    IUGL.clipboard_get_text.should eq("old")
    change_count(edit.handle).should eq(0)

    IUGL.clipboard_set_text("new").should be_true
    edit.select_all
    clear_events
    edit.paste.should be_true
    edit.current_text.should eq("new")
    change_count(edit.handle).should eq(1)
  end

  it "returns -1/0 for non-Edit nodes and round-trips the clipboard" do
    form = edit_form
    host = form.host.not_nil!
    label = GUI::Label.new(host, text: "label")
    GUI.apply_updates

    IUGL.edit_get_cursor(label.handle).should eq(-1)
    IUGL.edit_set_cursor(label.handle, 1)
    IUGL.edit_get_sel_start(label.handle).should eq(-1)
    IUGL.edit_get_sel_end(label.handle).should eq(-1)
    IUGL.edit_set_selection(label.handle, 0, 1)
    IUGL.edit_select_all(label.handle)
    IUGL.edit_copy(label.handle).should be_false
    IUGL.edit_cut(label.handle).should be_false
    IUGL.edit_paste(label.handle).should be_false

    IUGL.edit_get_cursor(0_u64).should eq(-1)
    IUGL.edit_copy(0_u64).should be_false

    IUGL.clipboard_set_text("тест").should be_true
    IUGL.clipboard_get_text.should eq("тест")
    IUGL.clipboard_set_text("").should be_true
    IUGL.clipboard_get_text.should eq("")
  end
end
