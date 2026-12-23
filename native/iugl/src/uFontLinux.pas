unit uFontLinux;
{$mode delphi}{$H+}

{ Linux-бэкенд текста: FreeType + Fontconfig.
  Глифы растеризуются в 8-битное покрытие (серый AA) и кладутся в общий
  атлас 2048x2048; шейдер рисует их как R_MODE_MASK. }

interface

uses
  uTheme, uRender;

type
  TTextAlign = (taLeft, taCenter, taRight);
  TTextVAlign = (tvTop, tvMiddle, tvBaseline);

var
  FontSubpixel: Boolean = True;

procedure FontInit;
procedure FontShutdown;

function FontGet(const Face: string; SizePx, Weight: Integer): Integer;
function FontAscent(Idx: Integer): Integer;
function FontHeight(Idx: Integer): Integer;
function FontIsSubpixel: Boolean;

function TextWidth(Idx: Integer; const S: string): Single;
function TextWidthU(Idx: Integer; const S: UnicodeString): Single;
procedure TextOutBox(Idx: Integer; const S: string; X, Y, W, H: Single;
  Color: TColor32; Align: TTextAlign = taLeft; VAlign: TTextVAlign = tvMiddle);
procedure TextOutAt(Idx: Integer; X, BaselineY: Single; const S: string;
  Color: TColor32);
function FitText(Idx: Integer; const S: string; MaxW: Single): string;

implementation

uses
  SysUtils, Math, GL, GLExt, freetypeh, uPlatformSDL, uGL, uFontConfig;

const
  ATLAS_W = 2048;
  ATLAS_H = 2048;
  GLYPH_SLOTS = 8192;
  FT_LOAD_TARGET_LIGHT_ = $10000;
  FT_PIXEL_MODE_GRAY_ = 2;
  FALLBACK_COUNT = 6;

type
  TGlyph = record
    X, Y, W, H: Integer;
    OffX, OffY, Adv: Integer;
  end;

  TGlyphSlot = record
    Key: Int64;
    Used: Boolean;
    G: TGlyph;
  end;

  TFontRec = record
    ReqFace, Face: string;
    Size, Weight: Integer;
    Handle: PFT_Face;
    Height, Ascent, Descent: Integer;
    Fallbacks: array of PFT_Face;
    FallbacksTried: Boolean;
  end;

var
  Fonts: array of TFontRec;
  Slots: array of TGlyphSlot;
  Atlas: array of Byte;
  AtlasTex: GLuint;
  AtlasX, AtlasY, AtlasRowH: Integer;
  SlotsUsed: Integer;
  FTLib: PFT_Library;
  FTReady: Boolean = False;

const
  FallbackFaces: array[0..FALLBACK_COUNT - 1] of string = (
    'DejaVu Sans', 'Liberation Sans', 'Noto Sans', 'FreeSans', 'Arial', 'sans-serif'
  );

procedure AtlasInit;
var
  tex: GLuint;
begin
  AtlasTex := 0;
  SetLength(Atlas, ATLAS_W * ATLAS_H * 4);
  FillChar(Atlas[0], Length(Atlas), 0);
  AtlasX := 1;
  AtlasY := 1;
  AtlasRowH := 0;
  glGenTextures(1, @tex);
  AtlasTex := tex;
  glBindTexture(GL_TEXTURE_2D, tex);
  glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, ATLAS_W, ATLAS_H, 0, GL_RGBA,
    GL_UNSIGNED_BYTE, nil);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
end;

procedure AtlasClear;
begin
  FillChar(Atlas[0], Length(Atlas), 0);
  AtlasX := 1;
  AtlasY := 1;
  AtlasRowH := 0;
  FillChar(Slots[0], Length(Slots) * SizeOf(TGlyphSlot), 0);
  SlotsUsed := 0;
  if AtlasTex <> 0 then
  begin
    glBindTexture(GL_TEXTURE_2D, AtlasTex);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, ATLAS_W, ATLAS_H, GL_RGBA,
      GL_UNSIGNED_BYTE, @Atlas[0]);
  end;
end;

procedure AtlasReserve(W, H: Integer; out GX, GY: Integer);
begin
  if AtlasX + W + 2 > ATLAS_W then
  begin
    AtlasX := 1;
    Inc(AtlasY, AtlasRowH + 2);
    AtlasRowH := 0;
  end;
  if AtlasY + H + 2 > ATLAS_H then
    AtlasClear;
  GX := AtlasX;
  GY := AtlasY;
  Inc(AtlasX, W + 2);
  if H > AtlasRowH then
    AtlasRowH := H;
end;

procedure AtlasUpload(GX, GY, W, H: Integer);
begin
  if (W <= 0) or (H <= 0) or (AtlasTex = 0) then
    Exit;
  glBindTexture(GL_TEXTURE_2D, AtlasTex);
  glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  glPixelStorei(GL_UNPACK_ROW_LENGTH, ATLAS_W);
  glTexSubImage2D(GL_TEXTURE_2D, 0, GX, GY, W, H, GL_RGBA,
    GL_UNSIGNED_BYTE, @Atlas[(GY * ATLAS_W + GX) * 4]);
  glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
end;

function HashKey(Key: Int64): Integer; inline;
begin
  Result := Integer((UInt64(Key) * UInt64(2654435761)) shr 20) and (GLYPH_SLOTS - 1);
end;

function FindGlyph(FontIdx: Integer; Ch: WideChar; out G: TGlyph): Boolean;
var
  key: Int64;
  h, steps: Integer;
begin
  key := (Int64(FontIdx + 1) shl 16) or Ord(Ch);
  h := HashKey(key);
  steps := 0;
  while Slots[h].Used and (steps < GLYPH_SLOTS) do
  begin
    if Slots[h].Key = key then
    begin
      G := Slots[h].G;
      Exit(True);
    end;
    h := (h + 1) and (GLYPH_SLOTS - 1);
    Inc(steps);
  end;
  Result := False;
end;

procedure StoreGlyph(FontIdx: Integer; Ch: WideChar; const G: TGlyph);
var
  key: Int64;
  h: Integer;
begin
  if SlotsUsed * 4 >= GLYPH_SLOTS * 3 then
    AtlasClear;
  key := (Int64(FontIdx + 1) shl 16) or Ord(Ch);
  h := HashKey(key);
  while Slots[h].Used and (Slots[h].Key <> key) do
    h := (h + 1) and (GLYPH_SLOTS - 1);
  if not Slots[h].Used then
    Inc(SlotsUsed);
  Slots[h].Used := True;
  Slots[h].Key := key;
  Slots[h].G := G;
end;

function FindFontFile(const Face: string; Weight: Integer;
  out FilePath: string; out FaceIndex: Integer): Boolean;
var
  pat, match: PFcPattern;
  s: PAnsiChar;
  idx, res: Integer;
  family: AnsiString;
  fcWeight: Integer;
begin
  Result := False;
  FilePath := '';
  FaceIndex := 0;
  family := AnsiString(Face);
  if family = '' then
    family := 'sans-serif';
  if Weight >= 600 then
    fcWeight := FC_WEIGHT_BOLD
  else
    fcWeight := FC_WEIGHT_REGULAR;
  pat := FcPatternCreate;
  if pat = nil then
    Exit;
  try
    FcPatternAddString(pat, PAnsiChar('family'), PAnsiChar(family));
    FcPatternAddInteger(pat, PAnsiChar('weight'), fcWeight);
    FcConfigSubstitute(nil, pat, FC_MATCH_PATTERN);
    FcDefaultSubstitute(pat);
    res := 0;
    match := FcFontMatch(nil, pat, @res);
    if match = nil then
      Exit;
    try
      s := nil;
      if FcPatternGetString(match, PAnsiChar('file'), 0, @s) = FC_RESULT_MATCH then
      begin
        if s <> nil then
        begin
          FilePath := string(AnsiString(s));
          idx := 0;
          if FcPatternGetInteger(match, PAnsiChar('index'), 0, @idx) = FC_RESULT_MATCH then
            FaceIndex := idx;
          Result := FilePath <> '';
        end;
      end;
    finally
      FcPatternDestroy(match);
    end;
  finally
    FcPatternDestroy(pat);
  end;
end;

function OpenFace(const FilePath: string; FaceIndex, SizePx: Integer): PFT_Face;
var
  face: PFT_Face;
begin
  face := nil;
  if not FTReady or (FilePath = '') then
    Exit(nil);
  if FT_New_Face(FTLib, PAnsiChar(AnsiString(FilePath)), FaceIndex, face) <> 0 then
    Exit(nil);
  if FT_Set_Pixel_Sizes(face, 0, SizePx) <> 0 then
  begin
    FT_Done_Face(face);
    Exit(nil);
  end;
  Result := face;
end;

procedure EnsureFallbacks(Idx: Integer);
var
  i: Integer;
  filePath: string;
  fidx: Integer;
  face: PFT_Face;
begin
  if Fonts[Idx].FallbacksTried or not FTReady then
    Exit;
  Fonts[Idx].FallbacksTried := True;
  for i := 0 to FALLBACK_COUNT - 1 do
  begin
    if FindFontFile(FallbackFaces[i], Fonts[Idx].Weight, filePath, fidx) then
    begin
      face := OpenFace(filePath, fidx, Fonts[Idx].Size);
      if face <> nil then
      begin
        SetLength(Fonts[Idx].Fallbacks, Length(Fonts[Idx].Fallbacks) + 1);
        Fonts[Idx].Fallbacks[High(Fonts[Idx].Fallbacks)] := face;
      end;
    end;
  end;
end;

function RasterFace(Face: PFT_Face; Ch: WideChar; out G: TGlyph): Boolean;
var
  glyph: FT_UInt;
  slot: PFT_GlyphSlot;
  bm: FT_Bitmap;
  w, h, gx, gy, i, j, srcPitch, idx: Integer;
  src, dst: PByte;
  cov: Byte;
begin
  Result := False;
  G.X := 0; G.Y := 0; G.W := 0; G.H := 0;
  G.OffX := 0; G.OffY := 0; G.Adv := 0;
  if Face = nil then
    Exit;
  glyph := FT_Get_Char_Index(Face, Ord(Ch));
  if glyph = 0 then
    Exit;
  if FT_Load_Char(Face, Ord(Ch), FT_LOAD_RENDER or FT_LOAD_TARGET_LIGHT_) <> 0 then
    Exit;

  slot := Face^.glyph;
  if slot = nil then
    Exit;
  G.Adv := Round(slot^.advance.x / 64.0);
  if G.Adv < 0 then
    G.Adv := 0;
  G.OffX := slot^.bitmap_left;
  G.OffY := -slot^.bitmap_top;

  bm := slot^.bitmap;
  w := bm.width;
  h := bm.rows;
  if (w <= 0) or (h <= 0) or (bm.buffer = nil) then
  begin
    { Пробел и другие невидимые глифы: важна только ширина. }
    Result := True;
    Exit;
  end;
  { В связке FPC 3.2.2 поле FT_Bitmap.palette_mode фактически читает
    C-поле pixel_mode (см. libfreetype.inc: num_grays объявлен shortint). }
  if Ord(bm.palette_mode) <> FT_PIXEL_MODE_GRAY_ then
    Exit;

  AtlasReserve(w, h, gx, gy);
  srcPitch := bm.pitch;
  if srcPitch < 0 then
    srcPitch := -srcPitch;
  for j := 0 to h - 1 do
  begin
    src := PByte(bm.buffer) + j * srcPitch;
    for i := 0 to w - 1 do
    begin
      cov := src[i];
      idx := ((gy + j) * ATLAS_W + (gx + i)) * 4;
      dst := @Atlas[idx];
      dst[0] := cov;
      dst[1] := cov;
      dst[2] := cov;
      dst[3] := 255;
    end;
  end;
  AtlasUpload(gx, gy, w, h);

  G.X := gx;
  G.Y := gy;
  G.W := w;
  G.H := h;
  Result := True;
end;

procedure RasterGlyph(FontIdx: Integer; Ch: WideChar; out G: TGlyph);
var
  i: Integer;
  loaded: Boolean;
begin
  G.X := 0; G.Y := 0; G.W := 0; G.H := 0;
  G.OffX := 0; G.OffY := 0; G.Adv := 0;
  loaded := False;
  if Fonts[FontIdx].Handle <> nil then
    loaded := RasterFace(Fonts[FontIdx].Handle, Ch, G);
  if not loaded then
  begin
    EnsureFallbacks(FontIdx);
    i := 0;
    while (not loaded) and (i < Length(Fonts[FontIdx].Fallbacks)) do
    begin
      loaded := RasterFace(Fonts[FontIdx].Fallbacks[i], Ch, G);
      Inc(i);
    end;
  end;
  if not loaded then
  begin
    { Запасная ширина, чтобы строки с отсутствующими глифами не слипались. }
    G.X := 0; G.Y := 0; G.W := 0; G.H := 0;
    G.OffX := 0; G.OffY := 0;
    G.Adv := Max(1, Fonts[FontIdx].Size div 2);
  end;
end;

function GetGlyph(FontIdx: Integer; Ch: WideChar; out G: TGlyph): Boolean;
begin
  if FindGlyph(FontIdx, Ch, G) then
    Exit(True);
  RasterGlyph(FontIdx, Ch, G);
  StoreGlyph(FontIdx, Ch, G);
  Result := True;
end;

procedure FontInitRec(var F: TFontRec; const Face: string;
  SizePx, Weight: Integer);
var
  filePath: string;
  fidx: Integer;
  facePtr: PFT_Face;
begin
  F.ReqFace := Face;
  F.Face := Face;
  F.Size := SizePx;
  F.Weight := Weight;
  F.Handle := nil;
  F.FallbacksTried := False;
  SetLength(F.Fallbacks, 0);
  F.Height := SizePx;
  F.Ascent := Round(SizePx * 0.8);
  F.Descent := SizePx - F.Ascent;
  if not FTReady then
    Exit;

  facePtr := nil;
  if FindFontFile(Face, Weight, filePath, fidx) then
    facePtr := OpenFace(filePath, fidx, SizePx);
  if facePtr = nil then
    Exit;
  F.Handle := facePtr;
  if (facePtr^.size <> nil) then
  begin
    F.Height := Max(1, Round(facePtr^.size^.metrics.height / 64.0));
    F.Ascent := Max(1, Round(facePtr^.size^.metrics.ascender / 64.0));
    F.Descent := Max(0, Round(-facePtr^.size^.metrics.descender / 64.0));
  end;
end;

procedure FontInit;
begin
  SetLength(Fonts, 0);
  SetLength(Slots, GLYPH_SLOTS);
  FillChar(Slots[0], Length(Slots) * SizeOf(TGlyphSlot), 0);
  SlotsUsed := 0;
  FTLib := nil;
  FTReady := FT_Init_FreeType(FTLib) = 0;
  if not FTReady then
  begin
    FTLib := nil;
    LogLn('WARNING: FreeType initialization failed');
  end;
  AtlasInit;
end;

procedure FontShutdown;
var
  i, j: Integer;
begin
  for i := 0 to High(Fonts) do
  begin
    if Fonts[i].Handle <> nil then
      FT_Done_Face(Fonts[i].Handle);
    for j := 0 to High(Fonts[i].Fallbacks) do
      if Fonts[i].Fallbacks[j] <> nil then
        FT_Done_Face(Fonts[i].Fallbacks[j]);
  end;
  SetLength(Fonts, 0);
  if FTReady and (FTLib <> nil) then
  begin
    FT_Done_FreeType(FTLib);
    FTLib := nil;
    FTReady := False;
  end;
  if AtlasTex <> 0 then
    glDeleteTextures(1, @AtlasTex);
  AtlasTex := 0;
  SetLength(Atlas, 0);
  SetLength(Slots, 0);
end;

function FontGet(const Face: string; SizePx, Weight: Integer): Integer;
var
  i: Integer;
begin
  for i := 0 to High(Fonts) do
    if (Fonts[i].Size = SizePx) and (Fonts[i].Weight = Weight) and
       (Fonts[i].ReqFace = Face) then
      Exit(i);
  i := Length(Fonts);
  SetLength(Fonts, i + 1);
  FontInitRec(Fonts[i], Face, Max(1, SizePx), Weight);
  Result := i;
end;

function FontAscent(Idx: Integer): Integer;
begin
  Result := Fonts[Idx].Ascent;
end;

function FontHeight(Idx: Integer): Integer;
begin
  Result := Fonts[Idx].Height;
end;

function FontIsSubpixel: Boolean;
begin
  Result := False;
end;

function DecodeUtf8(const S: string): UnicodeString;
var
  i, n, k, b, cp, b2, b3, b4: Integer;
begin
  n := Length(S);
  SetLength(Result, n);
  k := 0;
  i := 1;
  while i <= n do
  begin
    b := Ord(S[i]);
    if b < $80 then
    begin
      Inc(k); Result[k] := WideChar(b); Inc(i);
    end
    else if ((b and $E0) = $C0) and (i + 1 <= n) then
    begin
      b2 := Ord(S[i + 1]);
      cp := ((b and $1F) shl 6) or (b2 and $3F);
      Inc(k); Result[k] := WideChar(cp); Inc(i, 2);
    end
    else if ((b and $F0) = $E0) and (i + 2 <= n) then
    begin
      b2 := Ord(S[i + 1]); b3 := Ord(S[i + 2]);
      cp := ((b and $0F) shl 12) or ((b2 and $3F) shl 6) or (b3 and $3F);
      Inc(k); Result[k] := WideChar(cp); Inc(i, 3);
    end
    else if ((b and $F8) = $F0) and (i + 3 <= n) then
    begin
      b2 := Ord(S[i + 1]); b3 := Ord(S[i + 2]); b4 := Ord(S[i + 3]);
      cp := ((b and $07) shl 18) or ((b2 and $3F) shl 12) or
            ((b3 and $3F) shl 6) or (b4 and $3F);
      if cp <= $10FFFF then
      begin
        Dec(cp, $10000);
        Inc(k); Result[k] := WideChar($D800 or (cp shr 10));
        Inc(k); Result[k] := WideChar($DC00 or (cp and $3FF));
      end;
      Inc(i, 4);
    end
    else
      Inc(i);
  end;
  SetLength(Result, k);
end;

function TextWidthU(Idx: Integer; const S: UnicodeString): Single;
var
  i: Integer;
  g: TGlyph;
begin
  Result := 0;
  for i := 1 to Length(S) do
  begin
    if Ord(S[i]) < 32 then
      Continue;
    if (Ord(S[i]) >= $D800) and (Ord(S[i]) <= $DBFF) then
    begin
      Result := Result + Fonts[Idx].Size * 0.6;
      Continue;
    end;
    if (Ord(S[i]) >= $DC00) and (Ord(S[i]) <= $DFFF) then
      Continue;
    GetGlyph(Idx, S[i], g);
    Result := Result + g.Adv;
  end;
end;

function TextWidth(Idx: Integer; const S: string): Single;
begin
  Result := TextWidthU(Idx, DecodeUtf8(S));
end;

procedure TextOutAt(Idx: Integer; X, BaselineY: Single; const S: string;
  Color: TColor32);
var
  U: UnicodeString;
  i: Integer;
  g: TGlyph;
  pen, base: Single;
  a: Single;
begin
  U := DecodeUtf8(S);
  a := (Color shr 24) and $FF;
  if a = 0 then
    Exit;
  pen := Round(X);
  base := Round(BaselineY);
  for i := 1 to Length(U) do
  begin
    if Ord(U[i]) < 32 then
      Continue;
    if (Ord(U[i]) >= $DC00) and (Ord(U[i]) <= $DFFF) then
      Continue;
    GetGlyph(Idx, U[i], g);
    if (g.W > 0) and (g.H > 0) then
      R_MaskRect(AtlasTex, pen + g.OffX, base + g.OffY, g.W, g.H,
        g.X / ATLAS_W, g.Y / ATLAS_H,
        (g.X + g.W) / ATLAS_W, (g.Y + g.H) / ATLAS_H, Color);
    pen := pen + g.Adv;
  end;
end;

procedure TextOutBox(Idx: Integer; const S: string; X, Y, W, H: Single;
  Color: TColor32; Align: TTextAlign; VAlign: TTextVAlign);
var
  tw, tx, by: Single;
begin
  tw := TextWidth(Idx, S);
  case Align of
    taCenter: tx := X + (W - tw) / 2;
    taRight:  tx := X + W - tw;
  else
    tx := X;
  end;
  case VAlign of
    tvTop:      by := Y + Fonts[Idx].Ascent;
    tvBaseline: by := Y;
  else
    by := Y + (H - Fonts[Idx].Height) / 2 + Fonts[Idx].Ascent;
  end;
  TextOutAt(Idx, tx, by, S, Color);
end;

function FitText(Idx: Integer; const S: string; MaxW: Single): string;
var
  U: UnicodeString;
  i: Integer;
  g: TGlyph;
  w: Single;
  acc: Single;
begin
  if TextWidth(Idx, S) <= MaxW then
    Exit(S);
  U := UTF8Decode(S);
  acc := 0;
  for i := 1 to Length(U) do
  begin
    GetGlyph(Idx, U[i], g);
    w := g.Adv;
    if acc + w > MaxW - 12 then
      Exit(UTF8Encode(Copy(U, 1, i - 1)) + '…');
    acc := acc + w;
  end;
  Result := S;
end;

end.
