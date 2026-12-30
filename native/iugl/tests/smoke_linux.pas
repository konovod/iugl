program smoke_linux;
{$mode objfpc}{$H+}
{$codepage utf8}

{ Интеграционная проверка Linux-бэкенда: Edit (API, ввод, выделение мышью,
  клавиатурные комбинации), колесо мыши, resize и close request в
  windowed-режиме. Управляется внешним скриптом через xdotool под Xvfb. }

uses
  SysUtils, iugl_api;

const
  EVT_RESIZE = 8;
  EVT_CLOSE_REQUEST = 9;
  LONG_TEXT = 'abcdefghij0123456789';

var
  Window, Scroll, Edit, Info: TnglNode;
  Ev: TnglEvent;
  ResizeSeen: Boolean = False;
  ResizeW, ResizeH: Integer;
  CloseSeen: Boolean = False;
  Started: QWord;
  TextNow: AnsiString;
  FailCode: Integer;
  QPos: Integer;

function NativeText(N: TnglNode): AnsiString;
var
  p: PAnsiChar;
begin
  p := ngl_get_text(N);
  if p = nil then
    Result := ''
  else
    Result := AnsiString(p);
end;

procedure Fail(ACode: Integer; const AMsg: string);
begin
  WriteLn(ErrOutput, AMsg);
  ngl_quit;
  Halt(ACode);
end;

procedure CheckApi;
var
  Clip: AnsiString;
begin
  if ngl_edit_get_cursor(Window) <> -1 then
    Fail(20, 'non-edit cursor getter must be -1');
  if (ngl_edit_get_sel_start(Window) <> -1) or
     (ngl_edit_get_sel_end(Window) <> -1) then
    Fail(21, 'non-edit selection getters must be -1');
  ngl_edit_set_cursor(Window, 1);
  ngl_edit_set_selection(Window, 0, 1);
  ngl_edit_select_all(Window);
  if (ngl_edit_copy(Window) <> 0) or (ngl_edit_cut(Window) <> 0) or
     (ngl_edit_paste(Window) <> 0) then
    Fail(22, 'non-edit clipboard actions must be 0');

  ngl_set_text(Edit, 'abc');
  ngl_edit_set_cursor(Edit, 1);
  if ngl_edit_get_cursor(Edit) <> 1 then
    Fail(23, 'edit cursor set/get failed');
  ngl_edit_set_cursor(Edit, -5);
  if ngl_edit_get_cursor(Edit) <> 0 then
    Fail(24, 'edit cursor negative clamp failed');
  ngl_edit_set_cursor(Edit, 99);
  if ngl_edit_get_cursor(Edit) <> 3 then
    Fail(25, 'edit cursor end clamp failed');
  ngl_edit_set_selection(Edit, 2, 0);
  if (ngl_edit_get_sel_start(Edit) <> 0) or
     (ngl_edit_get_sel_end(Edit) <> 2) or
     (ngl_edit_get_cursor(Edit) <> 2) then
    Fail(26, 'edit selection normalization failed');
  ngl_edit_set_selection(Edit, 1, 1);
  if (ngl_edit_get_sel_start(Edit) <> -1) or
     (ngl_edit_get_sel_end(Edit) <> -1) or
     (ngl_edit_get_cursor(Edit) <> 1) then
    Fail(27, 'edit selection collapse failed');
  ngl_edit_select_all(Edit);
  if (ngl_edit_get_sel_start(Edit) <> 0) or
     (ngl_edit_get_sel_end(Edit) <> 3) or
     (ngl_edit_get_cursor(Edit) <> 3) then
    Fail(28, 'edit select_all failed');

  if ngl_clipboard_set_text('clip') <> 1 then
    Fail(29, 'clipboard set failed');
  Clip := AnsiString(ngl_clipboard_get_text);
  if Clip <> 'clip' then
    Fail(30, 'clipboard round-trip failed: got "' + Clip + '"');

  ngl_edit_set_selection(Edit, 0, 2);
  if ngl_edit_copy(Edit) <> 1 then
    Fail(31, 'edit copy failed');
  Clip := AnsiString(ngl_clipboard_get_text);
  if Clip <> 'ab' then
    Fail(32, 'edit copy clipboard mismatch: got "' + Clip + '"');
  ngl_edit_set_cursor(Edit, 3);
  if ngl_edit_paste(Edit) <> 1 then
    Fail(33, 'edit paste failed');
  if NativeText(Edit) <> 'abcab' then
    Fail(34, 'edit paste text mismatch');
  if ngl_edit_get_cursor(Edit) <> 5 then
    Fail(35, 'edit paste cursor mismatch');
  ngl_edit_select_all(Edit);
  if ngl_edit_cut(Edit) <> 1 then
    Fail(36, 'edit cut failed');
  if NativeText(Edit) <> '' then
    Fail(37, 'edit cut text mismatch');
  if ngl_edit_get_cursor(Edit) <> 0 then
    Fail(38, 'edit cut cursor mismatch');

  ngl_set_text(Edit, '');
  ngl_set_focus(Edit);
  if ngl_edit_get_cursor(Edit) <> 0 then
    Fail(39, 'edit reset/focus failed');
end;

begin
  if ngl_app_init_windowed('iugl linux smoke', 640, 480, 400, 300) <> 0 then
  begin
    WriteLn(ErrOutput, 'app init failed: ', ngl_last_error);
    Halt(1);
  end;
  Window := ngl_create_window;
  if Window = 0 then
  begin
    WriteLn(ErrOutput, 'create window failed');
    Halt(2);
  end;

  Edit := ngl_create_edit(Window);
  ngl_set_x(Edit, 20);
  ngl_set_y(Edit, 20);
  ngl_set_w(Edit, 300);
  ngl_set_h(Edit, 32);
  ngl_set_font_height(Edit, 18);
  ngl_set_edit_border(Edit, 1);
  CheckApi;

  Info := ngl_create_label(Window);
  ngl_set_x(Info, 340);
  ngl_set_y(Info, 20);
  ngl_set_w(Info, 280);
  ngl_set_h(Info, 32);
  ngl_set_font_height(Info, 18);
  ngl_set_text(Info, 'Linux smoke');

  Scroll := ngl_create_scroll(Window);
  ngl_set_x(Scroll, 20);
  ngl_set_y(Scroll, 70);
  ngl_set_w(Scroll, 600);
  ngl_set_h(Scroll, 300);
  ngl_set_scroll_mode(Scroll, 0, 1); { vertical, auto }
  ngl_set_scroll_mode(Scroll, 1, 0); { horizontal, off }
  ngl_set_scroll_content_size(Scroll, 600, 1000);

  ngl_show_window(Window);
  Started := GetTickCount64;
  while (GetTickCount64 - Started) < 15000 do
  begin
    ngl_process;
    while ngl_poll_event(@Ev) <> 0 do
    begin
      if Ev.Typ = EVT_RESIZE then
      begin
        ResizeSeen := True;
        ResizeW := Ev.X;
        ResizeH := Ev.Y;
      end
      else if Ev.Typ = EVT_CLOSE_REQUEST then
        CloseSeen := True;
    end;
    if CloseSeen then
      Break;
    Sleep(5);
  end;

  TextNow := NativeText(Edit);
  FailCode := 0;
  if Length(TextNow) <> Length(LONG_TEXT) + 1 then
  begin
    WriteLn(ErrOutput, 'edit text length mismatch: got "', TextNow, '"');
    FailCode := 10;
  end
  else
  begin
    QPos := Pos('Q', TextNow);
    if (QPos < 2) or (QPos > Length(LONG_TEXT)) or
       (Copy(TextNow, 1, QPos - 1) + Copy(TextNow, QPos + 1, MaxInt) <> LONG_TEXT) then
    begin
      WriteLn(ErrOutput, 'edit click/paste text mismatch: got "', TextNow, '"');
      FailCode := 11;
    end;
  end;
  if (ngl_edit_get_sel_start(Edit) <> 0) or
     (ngl_edit_get_sel_end(Edit) <> Length(TextNow)) or
     (ngl_edit_get_cursor(Edit) <> Length(TextNow)) then
  begin
    WriteLn(ErrOutput, 'edit drag selection mismatch: ', ngl_edit_get_sel_start(Edit), '..',
      ngl_edit_get_sel_end(Edit), ' cursor=', ngl_edit_get_cursor(Edit));
    if FailCode = 0 then FailCode := 12;
  end;
  if ngl_get_scroll_y(Scroll) <= 0 then
  begin
    WriteLn(ErrOutput, 'scroll did not move: ', ngl_get_scroll_y(Scroll));
    if FailCode = 0 then FailCode := 13;
  end;
  if (not ResizeSeen) or (ResizeW <> 800) or (ResizeH <> 600) then
  begin
    WriteLn(ErrOutput, 'resize not seen: ', ResizeSeen, ' ', ResizeW, 'x', ResizeH);
    if FailCode = 0 then FailCode := 14;
  end;
  if not CloseSeen then
  begin
    WriteLn(ErrOutput, 'close request not seen');
    if FailCode = 0 then FailCode := 15;
  end;
  ngl_quit;
  if FailCode = 0 then
    WriteLn('linux input smoke ok');
  Halt(FailCode);
end.
