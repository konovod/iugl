program smoke_linux;
{$mode objfpc}{$H+}
{$codepage utf8}

{ Интеграционная проверка Linux-бэкенда: ввод текста в Edit, стрелки,
  Backspace/Delete, колесо мыши, resize и close request в windowed-режиме.
  Управляется внешним скриптом через xdotool под Xvfb. }

uses
  SysUtils, nonogl_api;

const
  EVT_NONE = 0;
  EVT_RESIZE = 8;
  EVT_CLOSE_REQUEST = 9;

var
  Window, Scroll, Edit, Info: TnglNode;
  Ev: TnglEvent;
  ResizeSeen: Boolean = False;
  ResizeW, ResizeH: Integer;
  CloseSeen: Boolean = False;
  Started: QWord;
  TextNow: AnsiString;
  FailCode: Integer;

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
  ngl_set_text(Edit, '');
  ngl_set_focus(Edit);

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
  if TextNow <> 'xac' then
  begin
    WriteLn(ErrOutput, 'edit text mismatch: got "', TextNow, '", expected "xac"');
    FailCode := 10;
  end;
  if ngl_get_scroll_y(Scroll) <= 0 then
  begin
    WriteLn(ErrOutput, 'scroll did not move: ', ngl_get_scroll_y(Scroll));
    FailCode := 11;
  end;
  if (not ResizeSeen) or (ResizeW <> 800) or (ResizeH <> 600) then
  begin
    WriteLn(ErrOutput, 'resize not seen: ', ResizeSeen, ' ', ResizeW, 'x', ResizeH);
    FailCode := 12;
  end;
  if not CloseSeen then
  begin
    WriteLn(ErrOutput, 'close request not seen');
    FailCode := 13;
  end;
  ngl_quit;
  if FailCode = 0 then
    WriteLn('linux input smoke ok');
  Halt(FailCode);
end.
