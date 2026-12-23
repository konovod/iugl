program smoke_dialog_linux;
{$mode objfpc}{$H+}
{$codepage utf8}

{ Проверка GTK3-диалогов: каждый тип диалога открывается и отменяется по Esc,
  функция возвращает пустую строку. Управляется xdotool под Xvfb. }

uses
  SysUtils, nonogl_api;

function ngl_pick_folder(title, initial: PAnsiChar): PAnsiChar; cdecl; external NGL_LIB;
function ngl_pick_png(title, initial: PAnsiChar): PAnsiChar; cdecl; external NGL_LIB;
function ngl_pick_project(title, initial: PAnsiChar): PAnsiChar; cdecl; external NGL_LIB;

function EmptyPick(p: PAnsiChar): Boolean;
begin
  Result := (p = nil) or (p^ = #0);
end;

var
  Window: TnglNode;
  P: PAnsiChar;
  Fail: Integer;

begin
  if ngl_app_init_windowed('iugl dialog smoke', 480, 320, 320, 240) <> 0 then
    Halt(1);
  Window := ngl_create_window;
  if Window = 0 then
    Halt(1);
  ngl_show_window(Window);
  Sleep(300);

  Fail := 0;
  P := ngl_pick_folder(nil, nil);
  if not EmptyPick(P) then
  begin
    WriteLn(ErrOutput, 'folder dialog returned: ', P);
    Fail := 10;
  end;

  Sleep(200);
  P := ngl_pick_png(nil, nil);
  if not EmptyPick(P) then
  begin
    WriteLn(ErrOutput, 'png dialog returned: ', P);
    Fail := 11;
  end;

  Sleep(200);
  P := ngl_pick_project(nil, nil);
  if not EmptyPick(P) then
  begin
    WriteLn(ErrOutput, 'project dialog returned: ', P);
    Fail := 12;
  end;

  ngl_quit;
  if Fail = 0 then
    WriteLn('linux dialog smoke ok');
  Halt(Fail);
end.
