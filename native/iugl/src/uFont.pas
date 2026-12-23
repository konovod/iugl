unit uFont;
{$mode delphi}{$H+}

{ Текст через атлас глифов, растеризованный GDI.

  Глиф рисуется штатным GDI-рендером (TextOutW) в 32-битный DIB, поэтому
  маска сразу содержит гамму и контраст, которыми Windows рисует текст на
  экране. При ClearType в маске есть попиксельное (субпиксельное) покрытие
  по каналам R/G/B; оно смешивается в шейдере попиксельно (R_MODE_LCD).
  Флаг FontSubpixel = False даёт обычный серый AA из той же маски.

  Атлас — 2048x2048 RGBA8. Позиции глифов привязаны к целым пикселям,
  иначе линейная фильтрация размывает штрихи. }

interface

uses
  Windows, SysUtils, GL, GLExt, uTheme, uRender, uPlatform, uGL;

type
  TTextAlign = (taLeft, taCenter, taRight);
  TTextVAlign = (tvTop, tvMiddle, tvBaseline);

var
  { True — субпиксельный ClearType, False — серый AA. }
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

const
  ATLAS_W = 2048;
  ATLAS_H = 2048;
  GLYPH_SLOTS = 8192;
  SCRATCH_SIZE = 192;
  SCRATCH_PAD = 8;
  CLEARTYPE_QUALITY_ = 5;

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
    ReqFace: string;
    Face: string;
    Size, Weight: Integer;
    Handle: HFONT;
    DC: HDC;
    Height, Ascent, Descent: Integer;
  end;

  TMaskMode = (mmSubpixel, mmGray, mmOutline);

var
  Fonts: array of TFontRec;
  Slots: array of TGlyphSlot;
  Atlas: array of Byte;
  AtlasTex: GLuint;
  AtlasX, AtlasY, AtlasRowH: Integer;
  SlotsUsed: Integer;

  ScratchDC: HDC;
  ScratchBmp: HBITMAP;
  ScratchBits: Pointer;
  ScratchOld: HGDIOBJ;
  ProbeDone: Boolean;
  ProbeMode: TMaskMode;


procedure ScratchInit;
var
  bmi: TBitmapInfo;
begin
  FillChar(bmi, SizeOf(bmi), 0);
  bmi.bmiHeader.biSize := SizeOf(TBITMAPINFOHEADER);
  bmi.bmiHeader.biWidth := SCRATCH_SIZE;
  bmi.bmiHeader.biHeight := -SCRATCH_SIZE;
  bmi.bmiHeader.biPlanes := 1;
  bmi.bmiHeader.biBitCount := 32;
  bmi.bmiHeader.biCompression := BI_RGB;

  ScratchDC := CreateCompatibleDC(0);
  ScratchBmp := CreateDIBSection(ScratchDC, bmi, DIB_RGB_COLORS, ScratchBits, 0, 0);
  if (ScratchDC <> 0) and (ScratchBmp <> 0) then
  begin
    ScratchOld := SelectObject(ScratchDC, ScratchBmp);
    SetBkMode(ScratchDC, OPAQUE);
    SetBkColor(ScratchDC, 0);
    SetTextColor(ScratchDC, $FFFFFF);
    SetTextAlign(ScratchDC, TA_LEFT or TA_TOP or TA_NOUPDATECP);
  end;
end;

procedure ScratchShutdown;
begin
  if ScratchDC <> 0 then
  begin
    if ScratchBmp <> 0 then
      SelectObject(ScratchDC, ScratchOld);
    DeleteDC(ScratchDC);
    ScratchDC := 0;
  end;
  if ScratchBmp <> 0 then
  begin
    DeleteObject(ScratchBmp);
    ScratchBmp := 0;
  end;
  ScratchBits := nil;
  ScratchOld := 0;
end;

procedure ScratchClear; inline;
begin
  FillChar(ScratchBits^, SCRATCH_SIZE * SCRATCH_SIZE * 4, 0);
end;


procedure AtlasInit;
var
  tex: GLuint;
begin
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
  glBindTexture(GL_TEXTURE_2D, AtlasTex);
  glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, ATLAS_W, ATLAS_H, GL_RGBA,
    GL_UNSIGNED_BYTE, @Atlas[0]);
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
  if (W <= 0) or (H <= 0) then
    Exit;
  glBindTexture(GL_TEXTURE_2D, AtlasTex);
  glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  glPixelStorei(GL_UNPACK_ROW_LENGTH, ATLAS_W);
  glTexSubImage2D(GL_TEXTURE_2D, 0, GX, GY, W, H, GL_RGBA,
    GL_UNSIGNED_BYTE, @Atlas[(GY * ATLAS_W + GX) * 4]);
  glPixelStorei(GL_UNPACK_ROW_LENGTH, 0);
end;

{ ---------- глифы ---------- }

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

{ Маска, нарисованная GDI через TextOutW в DIB:
  покрытие уже с гаммой/контрастом, при ClearType — по каналам. }
function RasterGlyphGdi(FontIdx: Integer; Ch: WideChar; out G: TGlyph): Boolean;
var
  f: TFontRec;
  px: PRGBQuad;
  i, j, minX, minY, maxX, maxY, gx, gy, idx, w, h, v: Integer;
  rr, gg, bb, adv: Integer;
  src: PRGBQuad;
  dst: PByte;
begin
  Result := False;
  G.X := 0; G.Y := 0; G.W := 0; G.H := 0;
  G.OffX := 0; G.OffY := 0; G.Adv := 0;
  if (ScratchDC = 0) or (ScratchBits = nil) then
    Exit;
  f := Fonts[FontIdx];

  adv := 0;
  if not GetCharWidth32W(f.DC, Ord(Ch), Ord(Ch), adv) then
    adv := f.Size div 2;
  G.Adv := adv;

  ScratchClear;
  SelectObject(ScratchDC, f.Handle);
  TextOutW(ScratchDC, SCRATCH_PAD, SCRATCH_PAD, @Ch, 1);

  px := PRGBQuad(ScratchBits);
  minX := SCRATCH_SIZE; minY := SCRATCH_SIZE; maxX := -1; maxY := -1;
  for j := 0 to SCRATCH_SIZE - 1 do
    for i := 0 to SCRATCH_SIZE - 1 do
    begin
      idx := j * SCRATCH_SIZE + i;
      if (px[idx].rgbRed <> 0) or (px[idx].rgbGreen <> 0) or
         (px[idx].rgbBlue <> 0) then
      begin
        if i < minX then minX := i;
        if i > maxX then maxX := i;
        if j < minY then minY := j;
        if j > maxY then maxY := j;
      end;
    end;

  G.OffX := 0;
  G.OffY := 0;
  if maxX < minX then
  begin
    Result := True;
    Exit;
  end;

  w := maxX - minX + 1;
  h := maxY - minY + 1;
  AtlasReserve(w, h, gx, gy);

  dst := @Atlas[(gy * ATLAS_W + gx) * 4];
  for j := 0 to h - 1 do
  begin
    for i := 0 to w - 1 do
    begin
      src := @px[(minY + j) * SCRATCH_SIZE + (minX + i)];
      if (ProbeMode = mmGray) or (not FontSubpixel) then
      begin
        v := (src^.rgbRed + src^.rgbGreen + src^.rgbBlue) div 3;
        rr := v; gg := v; bb := v;
      end
      else
      begin
        rr := src^.rgbRed;
        gg := src^.rgbGreen;
        bb := src^.rgbBlue;
      end;
      dst[0] := Byte(rr);
      dst[1] := Byte(gg);
      dst[2] := Byte(bb);
      dst[3] := 255;
      Inc(dst, 4);
    end;
    { строки атласа идут с шагом ATLAS_W пикселей }
    dst := @Atlas[((gy + j + 1) * ATLAS_W + gx) * 4];
  end;

  AtlasUpload(gx, gy, w, h);

  G.X := gx; G.Y := gy;
  G.W := w; G.H := h;
  G.OffX := minX - SCRATCH_PAD;
  G.OffY := minY - SCRATCH_PAD - f.Ascent;
  Result := True;
end;

{ Запасной путь: покрытие 0..64 из GetGlyphOutlineW (если система
  почему-то не отдаёт сглаженную маску через DIB). }
procedure RasterGlyphOutline(FontIdx: Integer; Ch: WideChar; out G: TGlyph);
var
  f: TFontRec;
  gm: TGLYPHMETRICS;
  mat: TMAT2;
  size: DWORD;
  buf: TBytes;
  w, h, pitch, i, j, v, gx, gy: Integer;
  w32: Integer;
  adv: Integer;
  dst: PByte;
begin
  G.X := 0; G.Y := 0; G.W := 0; G.H := 0;
  G.OffX := 0; G.OffY := 0; G.Adv := 0;
  f := Fonts[FontIdx];

  FillChar(mat, SizeOf(mat), 0);
  mat.eM11.value := 1; mat.eM11.fract := 0;
  mat.eM22.value := 1; mat.eM22.fract := 0;

  FillChar(gm, SizeOf(gm), 0);
  size := GetGlyphOutlineW(f.DC, Ord(Ch), GGO_GRAY8_BITMAP, gm, 0, nil, mat);

  adv := gm.gmCellIncX;
  if (adv <= 0) then
  begin
    w32 := 0;
    if GetCharWidth32W(f.DC, Ord(Ch), Ord(Ch), w32) then
      adv := w32;
  end;
  G.Adv := adv;

  if (size = 0) or (size = $FFFFFFFF) then
    Exit;

  w := gm.gmBlackBoxX;
  h := gm.gmBlackBoxY;
  if (w <= 0) or (h <= 0) then
    Exit;

  pitch := (w + 3) and not 3;
  if size < DWORD(pitch * h) then
    pitch := (size + h - 1) div h;

  SetLength(buf, size);
  if GetGlyphOutlineW(f.DC, Ord(Ch), GGO_GRAY8_BITMAP, gm, size, @buf[0], mat) = $FFFFFFFF then
    Exit;
  if (gm.gmBlackBoxX <= 0) or (gm.gmBlackBoxY <= 0) then
    Exit;
  w := gm.gmBlackBoxX;
  h := gm.gmBlackBoxY;
  if size < DWORD(pitch * h) then
    pitch := w;

  AtlasReserve(w, h, gx, gy);
  dst := @Atlas[(gy * ATLAS_W + gx) * 4];
  for j := 0 to h - 1 do
  begin
    for i := 0 to w - 1 do
    begin
      v := buf[j * pitch + i];
      v := (v * 255) div 64;
      if v > 255 then v := 255;
      dst[0] := Byte(v);
      dst[1] := Byte(v);
      dst[2] := Byte(v);
      dst[3] := 255;
      Inc(dst, 4);
    end;
    dst := @Atlas[((gy + j + 1) * ATLAS_W + gx) * 4];
  end;
  AtlasUpload(gx, gy, w, h);

  G.X := gx; G.Y := gy;
  G.W := w; G.H := h;
  G.OffX := gm.gmptGlyphOrigin.X;
  G.OffY := -gm.gmptGlyphOrigin.Y;
  G.Adv := gm.gmCellIncX;
  if G.Adv <= 0 then
    G.Adv := adv;
end;

procedure RasterGlyph(FontIdx: Integer; Ch: WideChar; out G: TGlyph);
begin
  if ProbeMode = mmOutline then
  begin
    RasterGlyphOutline(FontIdx, Ch, G);
    Exit;
  end;
  if RasterGlyphGdi(FontIdx, Ch, G) then
    Exit;
  ProbeMode := mmOutline;
  RasterGlyphOutline(FontIdx, Ch, G);
end;

function GetGlyph(FontIdx: Integer; Ch: WideChar; out G: TGlyph): Boolean;
begin
  if FindGlyph(FontIdx, Ch, G) then
    Exit(True);
  RasterGlyph(FontIdx, Ch, G);
  StoreGlyph(FontIdx, Ch, G);
  Result := True;
end;

{ ---------- проба режима ---------- }

procedure ProbeMask(FontIdx: Integer);
var
  ch: WideChar;
  px: PRGBQuad;
  i, j, idx, mid, colored, v, r, g, b, maxDelta: Integer;
begin
  ProbeDone := True;
  ProbeMode := mmOutline;
  if (ScratchDC = 0) or (ScratchBits = nil) then
    Exit;

  ch := WideChar($0428);
  ScratchClear;
  SelectObject(ScratchDC, Fonts[FontIdx].Handle);
  TextOutW(ScratchDC, SCRATCH_PAD, SCRATCH_PAD, @ch, 1);

  px := PRGBQuad(ScratchBits);
  mid := 0;
  colored := 0;
  maxDelta := 0;
  for j := 0 to SCRATCH_SIZE - 1 do
    for i := 0 to SCRATCH_SIZE - 1 do
    begin
      idx := j * SCRATCH_SIZE + i;
      r := px[idx].rgbRed;
      g := px[idx].rgbGreen;
      b := px[idx].rgbBlue;
      v := r;
      if g > v then v := g;
      if b > v then v := b;
      if (v > 0) and (v < 250) then
        Inc(mid);
      if Abs(r - g) > maxDelta then maxDelta := Abs(r - g);
      if Abs(g - b) > maxDelta then maxDelta := Abs(g - b);
      if (r <> g) or (g <> b) then Inc(colored);
    end;

  if mid = 0 then
    ProbeMode := mmOutline
  else if (colored > 0) and (maxDelta > 4) then
    ProbeMode := mmSubpixel
  else
    ProbeMode := mmGray;
end;

function MaskModeName(M: TMaskMode): string;
begin
  case M of
    mmSubpixel: Result := 'clearType (subpixel)';
    mmGray: Result := 'grayscale AA';
  else
    Result := 'outline fallback';
  end;
end;

{ ---------- шрифты ---------- }

function FontInitRec(const Face: string; SizePx, Weight: Integer): TFontRec;
var
  faces: array[0..3] of string;
  i: Integer;

  h, cw: Integer;
  tm: TTextMetricW;
  buf: array[0..127] of WideChar;
  hf: HFONT;
  actual: string;
  DC: HDC;
begin
  faces[0] := Face;
  faces[1] := 'Segoe UI';
  faces[2] := 'Tahoma';
  faces[3] := 'Arial';

  h := -SizePx;
  if h > -1 then h := -1;

  dc := CreateCompatibleDC(0);
  hf := 0;
  actual := Face;
  for i := 0 to 3 do
  begin
    if faces[i] = '' then
      Continue;
    hf := CreateFontW(h, 0, 0, 0, Weight, 0, 0, 0, DEFAULT_CHARSET,
      OUT_TT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY_,
      DEFAULT_PITCH or FF_DONTCARE, PWideChar(UnicodeString(faces[i])));
    if hf = 0 then
      Continue;
    SelectObject(dc, hf);
    FillChar(buf, SizeOf(buf), 0);
    cw := GetTextFaceW(dc, 127, @buf[0]);
    if cw > 0 then
      actual := UTF8Encode(UnicodeString(PWideChar(@buf[0])))
    else
      actual := faces[i];
    if SameText(actual, faces[i]) then
      Break;
    DeleteObject(hf);
    hf := 0;
  end;

  Result.ReqFace := Face;
  Result.Face := actual;
  Result.Size := SizePx;
  Result.Weight := Weight;
  Result.Handle := hf;
  Result.DC := dc;
  if hf <> 0 then
  begin
    FillChar(tm, SizeOf(tm), 0);
    GetTextMetricsW(dc, @tm);
    Result.Height := tm.tmHeight;
    Result.Ascent := tm.tmAscent;
    Result.Descent := tm.tmDescent;
  end
  else
  begin
    Result.Height := SizePx;
    Result.Ascent := SizePx;
    Result.Descent := 0;
  end;
end;

procedure FontInit;
begin
  SetLength(Fonts, 0);
  SetLength(Slots, GLYPH_SLOTS);
  FillChar(Slots[0], Length(Slots) * SizeOf(TGlyphSlot), 0);
  SlotsUsed := 0;
  ProbeDone := False;
  ProbeMode := mmSubpixel;
  AtlasInit;
  ScratchInit;
end;

procedure FontShutdown;
var
  i: Integer;
begin
  for i := 0 to High(Fonts) do
  begin
    if Fonts[i].Handle <> 0 then
      DeleteObject(Fonts[i].Handle);
    if Fonts[i].DC <> 0 then
      DeleteDC(Fonts[i].DC);
  end;
  SetLength(Fonts, 0);
  ScratchShutdown;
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
       SameText(Fonts[i].ReqFace, Face) then
      Exit(i);
  i := Length(Fonts);
  SetLength(Fonts, i + 1);
  Fonts[i] := FontInitRec(Face, SizePx, Weight);
  if not ProbeDone and (Fonts[i].Handle <> 0) then
  begin
    ProbeMask(i);
    LogLn('font mask mode: ' + MaskModeName(ProbeMode));
  end;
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
  Result := (ProbeMode = mmSubpixel) and FontSubpixel;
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
      Dec(cp, $10000);
      Inc(k); Result[k] := WideChar($D800 or (cp shr 10));
      Inc(k); Result[k] := WideChar($DC00 or (cp and $3FF));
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
  subpixel: Boolean;
begin
  U := DecodeUtf8(S);
  a := (Color shr 24) and $FF;
  if a = 0 then
    Exit;
  { Привязка к целой сетке: иначе атлас сэмплируется между текселями
    и штрихи размазываются линейной фильтрацией. }
  pen := Round(X);
  base := Round(BaselineY);
  subpixel := FontIsSubpixel;
  for i := 1 to Length(U) do
  begin
    if Ord(U[i]) < 32 then
      Continue;
    if (Ord(U[i]) >= $DC00) and (Ord(U[i]) <= $DFFF) then
      Continue;
    GetGlyph(Idx, U[i], g);
    if (g.W > 0) and (g.H > 0) then
    begin
      if subpixel then
        R_LcdRect(AtlasTex, pen + g.OffX, base + g.OffY, g.W, g.H,
          g.X / ATLAS_W, g.Y / ATLAS_H,
          (g.X + g.W) / ATLAS_W, (g.Y + g.H) / ATLAS_H, Color)
      else
        R_MaskRect(AtlasTex, pen + g.OffX, base + g.OffY, g.W, g.H,
          g.X / ATLAS_W, g.Y / ATLAS_H,
          (g.X + g.W) / ATLAS_W, (g.Y + g.H) / ATLAS_H, Color);
    end;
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
