unit uDialogsGTK;
{$mode delphi}{$H+}
{$codepage utf8}

{ Системные диалоги Linux через GTK3 (GtkFileChooserDialog). }

interface

uses
  SysUtils;

type
  TPickDialogKind = (pdkFolder, pdkProject, pdkPng);

function PickDialog(kind: TPickDialogKind; title, initial: PAnsiChar): PAnsiChar;
function PickColor(title: PAnsiChar; initial: LongWord; outRGBA: PLongWord): Integer;
function DialogLastError: string;

implementation

const
  GTK_FILE_CHOOSER_ACTION_OPEN = 0;
  GTK_FILE_CHOOSER_ACTION_SELECT_FOLDER = 2;
  GTK_RESPONSE_ACCEPT = -3;
  GTK_RESPONSE_CANCEL = -6;
  GTK_WIN_POS_CENTER = 1;

type
  TGdkRGBA = record
    r, g, b, a: Single;
  end;

function gtk_init_check(argc: PInteger; argv: PPChar): Integer; cdecl; external 'gtk-3';
procedure gtk_disable_setlocale; cdecl; external 'gtk-3';
function gtk_file_chooser_dialog_new(title: PAnsiChar; parent: Pointer;
  action: Integer; first_button_text: PAnsiChar): Pointer; cdecl; varargs; external 'gtk-3';
function gtk_dialog_add_button(dialog: Pointer; button_text: PAnsiChar;
  response_id: Integer): Pointer; cdecl; external 'gtk-3';
function gtk_dialog_run(dialog: Pointer): Integer; cdecl; external 'gtk-3';
procedure gtk_widget_destroy(widget: Pointer); cdecl; external 'gtk-3';
procedure gtk_window_set_modal(window: Pointer; modal: Integer); cdecl; external 'gtk-3';
procedure gtk_window_set_keep_above(window: Pointer; setting: Integer); cdecl; external 'gtk-3';
procedure gtk_window_set_position(window: Pointer; position: Integer); cdecl; external 'gtk-3';
procedure gtk_window_set_default_size(window: Pointer; width, height: Integer); cdecl; external 'gtk-3';
procedure gtk_file_chooser_set_action(chooser: Pointer; action: Integer); cdecl; external 'gtk-3';
function gtk_file_chooser_set_current_folder(chooser: Pointer;
  filename: PAnsiChar): Integer; cdecl; external 'gtk-3';
function gtk_file_chooser_get_filename(chooser: Pointer): PAnsiChar; cdecl; external 'gtk-3';
function gtk_color_chooser_dialog_new(title: PAnsiChar; parent: Pointer): Pointer; cdecl; external 'gtk-3';
procedure gtk_color_chooser_set_use_alpha(chooser: Pointer; use_alpha: Integer); cdecl; external 'gtk-3';
procedure gtk_color_chooser_set_rgba(chooser: Pointer; color: Pointer); cdecl; external 'gtk-3';
procedure gtk_color_chooser_get_rgba(chooser: Pointer; color: Pointer); cdecl; external 'gtk-3';
procedure gtk_file_chooser_add_filter(chooser, filter: Pointer); cdecl; external 'gtk-3';
procedure gtk_file_chooser_set_filter(chooser, filter: Pointer); cdecl; external 'gtk-3';
function gtk_file_filter_new: Pointer; cdecl; external 'gtk-3';
procedure gtk_file_filter_set_name(filter: Pointer; name: PAnsiChar); cdecl; external 'gtk-3';
procedure gtk_file_filter_add_pattern(filter: Pointer; pattern: PAnsiChar); cdecl; external 'gtk-3';
function g_filename_from_utf8(utf8: PAnsiChar; len: NativeInt;
  bytes_read, bytes_written: PNativeInt; error: PPointer): PAnsiChar; cdecl; external 'glib-2.0';
function g_filename_to_utf8(filename: PAnsiChar; len: NativeInt;
  bytes_read, bytes_written: PNativeInt; error: PPointer): PAnsiChar; cdecl; external 'glib-2.0';
procedure g_free(mem: Pointer); cdecl; external 'glib-2.0';

var
  DialogBuf: AnsiString = '';
  LastErr: string = '';
  GTKReady: Boolean = False;
  GTKTried: Boolean = False;

function DialogLastError: string;
begin
  Result := LastErr;
end;

function EnsureGTK: Boolean;
var
  argc: Integer;
  argv: array[0..1] of PAnsiChar;
  argvPtr: PPChar;
  prog: AnsiString;
begin
  if GTKReady then
    Exit(True);
  if GTKTried then
  begin
    if LastErr = '' then
      LastErr := 'GTK3 initialization failed (no display?)';
    Exit(False);
  end;
  GTKTried := True;
  gtk_disable_setlocale;
  prog := AnsiString(ParamStr(0));
  argv[0] := PAnsiChar(prog);
  argv[1] := nil;
  argvPtr := @argv[0];
  argc := 1;
  GTKReady := gtk_init_check(@argc, @argvPtr) <> 0;
  if not GTKReady then
    LastErr := 'GTK3 initialization failed (no display?)';
  Result := GTKReady;
end;

function ToFilename(const Utf8Path: string): PAnsiChar;
begin
  Result := g_filename_from_utf8(PAnsiChar(AnsiString(Utf8Path)), -1, nil, nil, nil);
end;

function PickDialog(kind: TPickDialogKind; title, initial: PAnsiChar): PAnsiChar;
var
  titleW, initW: UnicodeString;
  titleU, initU, initDir: UTF8String;
  dialog: Pointer;
  action: Integer;
  response: Integer;
  filter: Pointer;
  fn, ut: PAnsiChar;
  initFs: PAnsiChar;
begin
  DialogBuf := '';
  LastErr := '';
  Result := nil;
  if not EnsureGTK then
  begin
    Result := PAnsiChar(DialogBuf);
    Exit;
  end;

  if title <> nil then
    titleW := UTF8Decode(string(AnsiString(title)))
  else
    titleW := '';
  if titleW = '' then
  begin
    case kind of
      pdkFolder: titleW := 'Выберите папку';
      pdkProject: titleW := 'Выберите project.xml';
    else
      titleW := 'Выберите изображение';
    end;
  end;
  if initial <> nil then
    initW := UTF8Decode(string(AnsiString(initial)))
  else
    initW := '';
  titleU := UTF8Encode(titleW);
  initU := UTF8Encode(initW);

  if kind = pdkFolder then
    action := GTK_FILE_CHOOSER_ACTION_SELECT_FOLDER
  else
    action := GTK_FILE_CHOOSER_ACTION_OPEN;

  dialog := gtk_file_chooser_dialog_new(PAnsiChar(titleU), nil,
    action, nil);
  if dialog = nil then
  begin
    LastErr := 'GTK3: cannot create file chooser dialog';
    Result := PAnsiChar(DialogBuf);
    Exit;
  end;
  try
    gtk_window_set_modal(dialog, 1);
    gtk_window_set_keep_above(dialog, 1);
    gtk_window_set_position(dialog, GTK_WIN_POS_CENTER);
    gtk_window_set_default_size(dialog, 760, 520);
    gtk_dialog_add_button(dialog, 'Cancel', -6);
    if kind = pdkFolder then
      gtk_dialog_add_button(dialog, 'Select', GTK_RESPONSE_ACCEPT)
    else
      gtk_dialog_add_button(dialog, 'Open', GTK_RESPONSE_ACCEPT);

    if initU <> '' then
    begin
      initDir := initU;
      if not DirectoryExists(initDir) then
        initDir := ExtractFileDir(initDir);
      if (initDir <> '') and DirectoryExists(initDir) then
      begin
        initFs := ToFilename(string(initDir));
        if initFs <> nil then
        begin
          gtk_file_chooser_set_current_folder(dialog, initFs);
          g_free(Pointer(initFs));
        end;
      end;
    end;

    if kind <> pdkFolder then
    begin
      filter := gtk_file_filter_new;
      if filter <> nil then
      begin
        if kind = pdkProject then
        begin
          gtk_file_filter_set_name(filter, PAnsiChar(AnsiString('Проект Form Studio (project.xml)')));
          gtk_file_filter_add_pattern(filter, 'project.xml');
        end
        else
        begin
          gtk_file_filter_set_name(filter, 'PNG (*.png)');
          gtk_file_filter_add_pattern(filter, '*.png');
        end;
        gtk_file_chooser_add_filter(dialog, filter);
      end;
    end;

    response := gtk_dialog_run(dialog);
    if response = GTK_RESPONSE_ACCEPT then
    begin
      fn := gtk_file_chooser_get_filename(dialog);
      if fn <> nil then
      begin
        ut := g_filename_to_utf8(fn, -1, nil, nil, nil);
        if ut <> nil then
        begin
          DialogBuf := AnsiString(ut);
          g_free(Pointer(ut));
        end
        else
          LastErr := 'GTK3: cannot convert selected path to UTF-8';
        g_free(Pointer(fn));
      end;
    end;
  finally
    gtk_widget_destroy(dialog);
  end;
  Result := PAnsiChar(DialogBuf);
end;

function ChannelToByte(v: Single): LongWord;
begin
  if v <= 0.0 then
    Result := 0
  else if v >= 1.0 then
    Result := 255
  else
    Result := LongWord(Round(v * 255.0));
  if Result > 255 then Result := 255;
end;

function PickColor(title: PAnsiChar; initial: LongWord; outRGBA: PLongWord): Integer;
var
  titleW: UnicodeString;
  titleU: UTF8String;
  dialog: Pointer;
  response: Integer;
  rgbaIn, rgbaOut: TGdkRGBA;
begin
  LastErr := '';
  Result := 0;
  if outRGBA = nil then
  begin
    LastErr := 'PickColor: output pointer is nil';
    Exit;
  end;
  if not EnsureGTK then Exit;

  if title <> nil then
    titleW := UTF8Decode(string(AnsiString(title)))
  else
    titleW := '';
  if titleW = '' then
    titleW := 'Выберите цвет';
  titleU := UTF8Encode(titleW);

  rgbaIn.r := ((initial shr 24) and $FF) / 255.0;
  rgbaIn.g := ((initial shr 16) and $FF) / 255.0;
  rgbaIn.b := ((initial shr 8) and $FF) / 255.0;
  rgbaIn.a := (initial and $FF) / 255.0;

  dialog := gtk_color_chooser_dialog_new(PAnsiChar(titleU), nil);
  if dialog = nil then
  begin
    LastErr := 'GTK3: cannot create color chooser dialog';
    Exit;
  end;
  try
    gtk_window_set_modal(dialog, 1);
    gtk_window_set_position(dialog, GTK_WIN_POS_CENTER);
    gtk_dialog_add_button(dialog, 'Cancel', GTK_RESPONSE_CANCEL);
    gtk_dialog_add_button(dialog, 'Select', GTK_RESPONSE_ACCEPT);
    gtk_color_chooser_set_use_alpha(dialog, 1);
    gtk_color_chooser_set_rgba(dialog, @rgbaIn);
    response := gtk_dialog_run(dialog);
    if response = GTK_RESPONSE_ACCEPT then
    begin
      FillChar(rgbaOut, SizeOf(rgbaOut), 0);
      gtk_color_chooser_get_rgba(dialog, @rgbaOut);
      outRGBA^ := (ChannelToByte(rgbaOut.r) shl 24) or
                  (ChannelToByte(rgbaOut.g) shl 16) or
                  (ChannelToByte(rgbaOut.b) shl 8) or
                  ChannelToByte(rgbaOut.a);
      Result := 1;
    end;
  finally
    gtk_widget_destroy(dialog);
  end;
end;

end.
