unit uTexture;
{$mode delphi}{$H+}

{ Загрузка PNG в GL-текстуры с кэшем по имени файла. }

interface

uses
  SysUtils, Classes, GL, GLExt, fpimage, fpreadpng,
  {$IFDEF MSWINDOWS}
  uPlatform;
  {$ELSE}
  uPlatformSDL;
  {$ENDIF}

function TexLoad(const Path: string): GLuint;
function TexLoadEx(const Path: string; out W, H: Integer): GLuint;
procedure TexShutdown;

implementation

var
  Names: TStringList;
  Dims: TStringList;
  LastW, LastH: Integer;

function TexLoadEx(const Path: string; out W, H: Integer): GLuint;
begin
  Result := TexLoad(Path);
  W := LastW;
  H := LastH;
end;

function MakeFallback: GLuint;
var
  tex: GLuint;
  buf: array[0..15] of Byte;
  i: Integer;
begin
  for i := 0 to 3 do
  begin
    buf[i * 4 + 0] := 255;
    buf[i * 4 + 1] := 0;
    buf[i * 4 + 2] := 255;
    buf[i * 4 + 3] := 255;
  end;
  glGenTextures(1, @tex);
  glBindTexture(GL_TEXTURE_2D, tex);
  glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
  glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 2, 2, 0, GL_RGBA,
    GL_UNSIGNED_BYTE, @buf[0]);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
  Result := tex;
end;

function TexLoad(const Path: string): GLuint;
var
  idx: Integer;
  img: TFPMemoryImage;
  reader: TFPReaderPNG;
  fs: TFileStream;
  w, h, x, y: Integer;
  buf: array of Byte;
  col: TFPColor;
  p: Integer;
  tex: GLuint;
begin
  if Names = nil then
  begin
    Names := TStringList.Create;
    Names.Sorted := True;
    Names.CaseSensitive := True;
    Dims := TStringList.Create;
    Dims.Sorted := True;
    Dims.CaseSensitive := True;
  end;
  if Names.Sorted then
  begin
    idx := Names.IndexOf(Path);
    if idx >= 0 then
    begin
      Result := GLuint(PtrUInt(Names.Objects[idx]));
      if idx < Dims.Count then
      begin
        LastW := Integer(PtrUInt(Dims.Objects[idx]) shr 16);
        LastH := Integer(PtrUInt(Dims.Objects[idx]) and $FFFF);
      end
      else
      begin
        LastW := 2; LastH := 2;
      end;
      Exit;
    end;
  end;

  Result := 0;
  if not FileExists(Path) then
  begin
    LogLn('WARNING: asset not found: ' + Path);
    Result := MakeFallback;
    Names.AddObject(Path, TObject(PtrUInt(Result)));
    Dims.AddObject(Path, TObject(PtrUInt((2 shl 16) or 2)));
    LastW := 2; LastH := 2;
    Exit;
  end;

  img := TFPMemoryImage.Create(0, 0);
  reader := TFPReaderPNG.Create;
  fs := TFileStream.Create(Path, fmOpenRead or fmShareDenyNone);
  try
    try
      img.LoadFromStream(fs, reader);
      w := img.Width;
      h := img.Height;
      SetLength(buf, w * h * 4);
      for y := 0 to h - 1 do
        for x := 0 to w - 1 do
        begin
          col := img.Colors[x, y];
          p := (y * w + x) * 4;
          buf[p + 0] := col.Red shr 8;
          buf[p + 1] := col.Green shr 8;
          buf[p + 2] := col.Blue shr 8;
          buf[p + 3] := col.Alpha shr 8;
        end;
    except
      on E: Exception do
      begin
        LogLn('WARNING: cannot read ' + Path + ': ' + E.Message);
        w := 0; h := 0;
      end;
    end;
  finally
    fs.Free;
    reader.Free;
    img.Free;
  end;

  if (w <= 0) or (h <= 0) then
  begin
    Result := MakeFallback;
    Names.AddObject(Path, TObject(PtrUInt(Result)));
    Dims.AddObject(Path, TObject(PtrUInt((2 shl 16) or 2)));
    LastW := 2; LastH := 2;
    Exit;
  end;

  glGenTextures(1, @tex);
  glBindTexture(GL_TEXTURE_2D, tex);
  glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
  glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, w, h, 0, GL_RGBA,
    GL_UNSIGNED_BYTE, @buf[0]);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
  Result := tex;
  Names.AddObject(Path, TObject(PtrUInt(Result)));
  Dims.AddObject(Path, TObject(PtrUInt((w shl 16) or h)));
  LastW := w;
  LastH := h;
end;

procedure TexShutdown;
var
  i: Integer;
  tex: GLuint;
begin
  if Names = nil then
    Exit;
  for i := 0 to Names.Count - 1 do
  begin
    tex := GLuint(PtrUInt(Names.Objects[i]));
    if tex <> 0 then
      glDeleteTextures(1, @tex);
  end;
  Names.Free;
  Names := nil;
  Dims.Free;
  Dims := nil;
end;

end.
