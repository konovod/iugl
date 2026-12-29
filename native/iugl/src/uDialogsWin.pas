unit uDialogsWin;
{$mode delphi}{$H+}

{ Системные диалоги Windows (IFileOpenDialog / OLE). }

interface

uses
  SysUtils;

type
  TPickDialogKind = (pdkFolder, pdkProject, pdkPng);

function PickDialog(kind: TPickDialogKind; title, initial: PAnsiChar): PAnsiChar;
function PickColor(title: PAnsiChar; initial: LongWord; outRGBA: PLongWord): Integer;
function DialogLastError: string;

implementation

uses
  Windows, ActiveX, ShlObj, CommDlg;

procedure CoTaskMemFree(pv: Pointer); stdcall; external 'ole32.dll' name 'CoTaskMemFree';
function CoInitializeEx(pvReserved: Pointer; coinit: LongWord): Integer; stdcall; external 'ole32.dll' name 'CoInitializeEx';
procedure CoUninitialize; stdcall; external 'ole32.dll' name 'CoUninitialize';

const
  CC_RGBINIT = $00000001;
  CC_FULLOPEN = $00000002;
  IID_IFileOpenDialog: TGUID = '{d57c7288-d4ad-4768-be02-9d969532d960}';
  IID_IShellItem: TGUID = '{43826d1e-e718-42ee-bc55-a1e261c37bfe}';
  { SIGDN_FILESYSPATH ($80058000) в shlobj объявлен беззнаковой константой,
    а SIGDN — знаковый LongInt; приводим явно, чтобы не было range warning. }
  SIGDN_FILESYSPATH_SIGNED: SIGDN = -2147123200;

function SHCreateItemFromParsingName(pszPath: LPCWSTR; pbc: Pointer;
  const riid: TGUID; out ppv): HRESULT; stdcall; external 'shell32.dll'
  name 'SHCreateItemFromParsingName';

var
  DialogBuf: AnsiString = '';
  LastErr: string = '';
  CustColors: array[0..15] of COLORREF;

function DialogLastError: string;
begin
  Result := LastErr;
end;

function PickUtf8(p: PAnsiChar): UnicodeString;
begin
  if p = nil then
    Result := ''
  else
    Result := UTF8Decode(string(AnsiString(p)));
end;

function PickDialogPath(kind: TPickDialogKind;
  const titleW, initialW: UnicodeString): UnicodeString;
var
  dialog: IFileOpenDialog;
  folder, item: IShellItem;
  options: FILEOPENDIALOGOPTIONS;
  hr: HRESULT;
  filterName, filterSpec: UnicodeString;
  filter: COMDLG_FILTERSPEC;
  namePtr: LPWSTR;
begin
  Result := '';
  hr := CoCreateInstance(CLSID_FileOpenDialog, nil, CLSCTX_INPROC_SERVER,
    IID_IFileOpenDialog, dialog);
  if Failed(hr) or (dialog = nil) then Exit;

  options := 0;
  hr := dialog.GetOptions(@options);
  if Failed(hr) then options := 0;
  options := options or FOS_FORCEFILESYSTEM or FOS_PATHMUSTEXIST or
    FOS_NOCHANGEDIR;
  if kind = pdkFolder then
    options := options or FOS_PICKFOLDERS
  else
    options := options or FOS_FILEMUSTEXIST;
  dialog.SetOptions(options);

  if titleW <> '' then
    dialog.SetTitle(PWideChar(titleW));
  if initialW <> '' then
  begin
    if Succeeded(SHCreateItemFromParsingName(PWideChar(initialW), nil,
      IID_IShellItem, folder)) and (folder <> nil) then
      dialog.SetFolder(folder);
  end;

  if kind = pdkProject then
  begin
    filterName := 'Проект Form Studio (project.xml)';
    filterSpec := 'project.xml';
    filter.pszName := PWideChar(filterName);
    filter.pszSpec := PWideChar(filterSpec);
    dialog.SetFileTypes(1, @filter);
  end
  else if kind = pdkPng then
  begin
    filterName := 'PNG (*.png)';
    filterSpec := '*.png';
    filter.pszName := PWideChar(filterName);
    filter.pszSpec := PWideChar(filterSpec);
    dialog.SetFileTypes(1, @filter);
  end;

  hr := dialog.Show(GetActiveWindow);
  if Failed(hr) then Exit;
  hr := dialog.GetResult(@item);
  if Failed(hr) or (item = nil) then Exit;
  namePtr := nil;
  hr := item.GetDisplayName(SIGDN_FILESYSPATH_SIGNED, LPWSTR(@namePtr));
  if Succeeded(hr) and (namePtr <> nil) then
  begin
    Result := UnicodeString(WideString(namePtr));
    CoTaskMemFree(namePtr);
  end;
end;

function PickDialog(kind: TPickDialogKind; title, initial: PAnsiChar): PAnsiChar;
var
  titleW, initialW, path: UnicodeString;
  hr: HRESULT;
  needUninit: Boolean;
begin
  DialogBuf := '';
  LastErr := '';
  titleW := PickUtf8(title);
  if titleW = '' then
  begin
    case kind of
      pdkFolder: titleW := 'Выберите папку';
      pdkProject: titleW := 'Выберите project.xml';
    else
      titleW := 'Выберите изображение';
    end;
  end;
  initialW := PickUtf8(initial);

  hr := CoInitializeEx(nil, COINIT_APARTMENTTHREADED or COINIT_DISABLE_OLE1DDE);
  needUninit := Succeeded(hr);
  if Failed(hr) and (hr <> RPC_E_CHANGED_MODE) then Exit;
  path := '';
  try
    path := PickDialogPath(kind, titleW, initialW);
  finally
    if needUninit then CoUninitialize;
  end;
  if path <> '' then
    DialogBuf := AnsiString(UTF8Encode(UnicodeString(path)));
  Result := PAnsiChar(DialogBuf);
end;

function RGBAtoColorRef(v: LongWord): COLORREF;
var
  r, g, b: LongWord;
begin
  r := (v shr 24) and $FF;
  g := (v shr 16) and $FF;
  b := (v shr 8) and $FF;
  Result := COLORREF(r or (g shl 8) or (b shl 16));
end;

function ColorRefToRGBA(c: COLORREF; alpha: LongWord): LongWord;
var
  r, g, b: LongWord;
begin
  r := LongWord(c) and $FF;
  g := (LongWord(c) shr 8) and $FF;
  b := (LongWord(c) shr 16) and $FF;
  Result := (r shl 24) or (g shl 16) or (b shl 8) or (alpha and $FF);
end;

function PickColor(title: PAnsiChar; initial: LongWord; outRGBA: PLongWord): Integer;
var
  cc: TCHOOSECOLORW;
  alpha: LongWord;
begin
  LastErr := '';
  Result := 0;
  if outRGBA = nil then
  begin
    LastErr := 'PickColor: output pointer is nil';
    Exit;
  end;
  { ChooseColorW does not show a custom title; title stays part of the
    cross-platform signature. Alpha is not editable here, so it is preserved. }
  alpha := initial and $FF;
  FillChar(cc, SizeOf(cc), 0);
  cc.lStructSize := SizeOf(cc);
  cc.hwndOwner := GetActiveWindow;
  cc.rgbResult := RGBAtoColorRef(initial);
  cc.lpCustColors := @CustColors[0];
  cc.Flags := CC_RGBINIT or CC_FULLOPEN;
  if ChooseColorW(@cc) then
  begin
    outRGBA^ := ColorRefToRGBA(cc.rgbResult, alpha);
    Result := 1;
  end;
end;

end.
