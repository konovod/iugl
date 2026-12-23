unit uRender;
{$mode delphi}{$H+}

{ Батчер квадов на OpenGL 3.3 core: заливки, градиенты, линии,
  круги, треугольники, изображения и текстурные маски (текст). }

interface

uses
  SysUtils, GL, GLExt, uTheme, uGL;

const
  R_MODE_SOLID = 0;
  R_MODE_RGBA  = 1;
  R_MODE_MASK  = 2;
  R_MODE_LCD   = 3;

procedure R_Init(W, H: Integer);
procedure R_Resize(W, H: Integer);
procedure R_Shutdown;
procedure R_Begin;
procedure R_EndFrame;
procedure R_Flush;

procedure R_SetView(Scale, TX, TY: Single);
procedure R_ResetView;

{ Clip coordinates are in window pixels. }
procedure R_SetClip(X, Y, W, H: Integer);
procedure R_ResetClip;

procedure R_Quad(X, Y, W, H: Single; Color: TColor32);
procedure R_QuadGrad(X, Y, W, H: Single; Top, Bottom: TColor32);
procedure R_Frame(X, Y, W, H, Thick: Single; Color: TColor32);
procedure R_Line(X1, Y1, X2, Y2, Thick: Single; Color: TColor32);
procedure R_Circle(CX, CY, R: Single; Color: TColor32; Segments: Integer = 24);
procedure R_CircleRing(CX, CY, R, Thick: Single; Color: TColor32;
  Segments: Integer = 32);
procedure R_Ellipse(CX, CY, RX, RY: Single; Color: TColor32; Segments: Integer = 32);
procedure R_EllipseRing(CX, CY, RX, RY, Thick: Single; Color: TColor32;
  Segments: Integer = 32);
procedure R_RoundRectFill(X, Y, W, H: Single; Color: TColor32);
procedure R_Triangle(X1, Y1, X2, Y2, X3, Y3: Single; Color: TColor32);
procedure R_Image(Tex: GLuint; X, Y, W, H: Single; Alpha: Byte = 255);
procedure R_ImageRect(Tex: GLuint; X, Y, W, H: Single;
  U0, V0, U1, V1: Single; Color: TColor32);
procedure R_ImageGrad(Tex: GLuint; X, Y, W, H: Single;
  TopAlpha, BottomAlpha: Byte);
procedure R_MaskRect(Tex: GLuint; X, Y, W, H: Single;
  U0, V0, U1, V1: Single; Color: TColor32);
procedure R_LcdRect(Tex: GLuint; X, Y, W, H: Single;
  U0, V0, U1, V1: Single; Color: TColor32);

function R_WhiteTexture: GLuint;
function R_Width: Integer;
function R_Height: Integer;
function R_ViewScale: Single;
function R_ViewTX: Single;
function R_ViewTY: Single;

implementation

type
  TVertex = packed record
    X, Y: Single;
    U, V: Single;
    R, G, B, A: Byte;
  end;

const
  MAX_VERTS = 16384 * 4;

var
  Prog, VAO, VBO: GLuint;
  LocScale, LocOffset, LocTex, LocMode: GLint;
  WhiteTex: GLuint;
  Verts: array of TVertex;
  VCount, VCap: Integer;
  CapBytes: Integer;
  CurTex: GLuint;
  CurMode: Integer;
  FbW, FbH: Integer;
  ClipOn: Boolean;
  ClipX, ClipY, ClipW, ClipH: Integer;
  ViewScale, ViewTX, ViewTY: Single;

procedure UploadVBO;
begin
  glBindBuffer(GL_ARRAY_BUFFER, VBO);
  if VCount * SizeOf(TVertex) > CapBytes then
  begin
    CapBytes := VCount * SizeOf(TVertex) + 65536;
    glBufferData(GL_ARRAY_BUFFER, CapBytes, nil, GL_STREAM_DRAW);
  end;
  glBufferSubData(GL_ARRAY_BUFFER, 0, VCount * SizeOf(TVertex), @Verts[0]);
end;

procedure R_Flush;
begin
  if VCount = 0 then
    Exit;
  glUseProgram(Prog);
  glBindVertexArray(VAO);
  UploadVBO;
  glActiveTexture(GL_TEXTURE0);
  glBindTexture(GL_TEXTURE_2D, CurTex);
  glUniform1i(LocMode, CurMode);
  { Субпиксельный текст: цвет уже умножен на покрытие (premultiplied),
    затухание фона — по средней альфе. Это даёт dst = color*cov + dst*(1-cov)
    по каждому каналу и корректно работает и для чёрного текста. }
  if CurMode = R_MODE_LCD then
    glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA)
  else
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
  glDrawArrays(GL_TRIANGLES, 0, VCount);
  VCount := 0;
end;

procedure UseState(Tex: GLuint; Mode: Integer);
begin
  if (Tex <> CurTex) or (Mode <> CurMode) then
  begin
    R_Flush;
    CurTex := Tex;
    CurMode := Mode;
  end;
end;

function ClipReject(X, Y, W, H: Single): Boolean;
var
  SX, SY, SW, SH: Single;
begin
  Result := False;
  if not ClipOn then
    Exit;
  SX := X * ViewScale + ViewTX;
  SY := Y * ViewScale + ViewTY;
  SW := W * ViewScale;
  SH := H * ViewScale;
  if (SX >= ClipX + ClipW) or (SY >= ClipY + ClipH) or
     (SX + SW <= ClipX) or (SY + SH <= ClipY) then
    Result := True;
end;

procedure AddVert(X, Y, U, V: Single; C: TColor32);
var
  vr: TVertex;
begin
  X := X * ViewScale + ViewTX;
  Y := Y * ViewScale + ViewTY;
  if VCount >= VCap then
  begin
    VCap := VCap * 2;
    SetLength(Verts, VCap);
  end;
  vr.X := X; vr.Y := Y; vr.U := U; vr.V := V;
  vr.R := (C shr 16) and $FF;
  vr.G := (C shr 8) and $FF;
  vr.B := C and $FF;
  vr.A := (C shr 24) and $FF;
  Verts[VCount] := vr;
  Inc(VCount);
end;

procedure AddQuadUV(Tex: GLuint; Mode: Integer;
  X, Y, W, H, U0, V0, U1, V1: Single; C: TColor32);
begin
  if (W <= 0) or (H <= 0) then
    Exit;
  if ClipReject(X, Y, W, H) then
    Exit;
  UseState(Tex, Mode);
  AddVert(X,     Y,     U0, V0, C);
  AddVert(X + W, Y,     U1, V0, C);
  AddVert(X + W, Y + H, U1, V1, C);
  AddVert(X,     Y,     U0, V0, C);
  AddVert(X + W, Y + H, U1, V1, C);
  AddVert(X,     Y + H, U0, V1, C);
end;

procedure AddQuadGrad(Tex: GLuint; Mode: Integer; X, Y, W, H: Single;
  CTop, CBot: TColor32);
begin
  if (W <= 0) or (H <= 0) then
    Exit;
  if ClipReject(X, Y, W, H) then
    Exit;
  UseState(Tex, Mode);
  AddVert(X,     Y,     0, 0, CTop);
  AddVert(X + W, Y,     1, 0, CTop);
  AddVert(X + W, Y + H, 1, 1, CBot);
  AddVert(X,     Y,     0, 0, CTop);
  AddVert(X + W, Y + H, 1, 1, CBot);
  AddVert(X,     Y + H, 0, 1, CBot);
end;

procedure R_Init(W, H: Integer);
const
  VS =
    '#version 330 core'#10 +
    'layout(location=0) in vec2 aPos;'#10 +
    'layout(location=1) in vec2 aUV;'#10 +
    'layout(location=2) in vec4 aColor;'#10 +
    'uniform vec2 uScale;'#10 +
    'uniform vec2 uOffset;'#10 +
    'out vec2 vUV;'#10 +
    'out vec4 vColor;'#10 +
    'void main(){'#10 +
    '  vUV = aUV;'#10 +
    '  vColor = aColor;'#10 +
    '  gl_Position = vec4(aPos.x*uScale.x + uOffset.x, aPos.y*uScale.y + uOffset.y, 0.0, 1.0);'#10 +
    '}';
  FS =
    '#version 330 core'#10 +
    'in vec2 vUV;'#10 +
    'in vec4 vColor;'#10 +
    'uniform sampler2D uTex;'#10 +
    'uniform int uMode;'#10 +
    'out vec4 fragColor;'#10 +
    'void main(){'#10 +
    '  if (uMode == 0) fragColor = vColor;'#10 +
    '  else if (uMode == 1) fragColor = texture(uTex, vUV) * vColor;'#10 +
    '  else if (uMode == 2) fragColor = vec4(vColor.rgb, vColor.a * texture(uTex, vUV).r);'#10 +
    '  else {'#10 +
    '    vec3 cov = texture(uTex, vUV).rgb;'#10 +
    '    fragColor = vec4(vColor.rgb * cov * vColor.a, ((cov.r + cov.g + cov.b) / 3.0) * vColor.a);'#10 +
    '  }'#10 +
    '}';
var
  err: string;
  data: array[0..3] of Byte;
  px: GLuint;
begin
  FbW := W;
  FbH := H;
  if not GLProgram(VS, FS, Prog, err) then
    raise Exception.Create('Shader error: ' + err);

  LocScale := glGetUniformLocation(Prog, 'uScale');
  LocOffset := glGetUniformLocation(Prog, 'uOffset');
  LocTex := glGetUniformLocation(Prog, 'uTex');
  LocMode := glGetUniformLocation(Prog, 'uMode');
  glUseProgram(Prog);
  glUniform2f(LocScale, 2.0 / W, -2.0 / H);
  glUniform2f(LocOffset, -1.0, 1.0);
  glUniform1i(LocTex, 0);

  glGenVertexArrays(1, @VAO);
  glBindVertexArray(VAO);
  glGenBuffers(1, @VBO);
  glBindBuffer(GL_ARRAY_BUFFER, VBO);
  CapBytes := MAX_VERTS * SizeOf(TVertex);
  glBufferData(GL_ARRAY_BUFFER, CapBytes, nil, GL_STREAM_DRAW);
  glEnableVertexAttribArray(0);
  glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, SizeOf(TVertex), Pointer(0));
  glEnableVertexAttribArray(1);
  glVertexAttribPointer(1, 2, GL_FLOAT, GL_FALSE, SizeOf(TVertex), Pointer(PtrUInt(8)));
  glEnableVertexAttribArray(2);
  glVertexAttribPointer(2, 4, GL_UNSIGNED_BYTE, GL_TRUE, SizeOf(TVertex), Pointer(PtrUInt(16)));

  VCap := MAX_VERTS;
  SetLength(Verts, VCap);
  VCount := 0;
  CurTex := 0;
  CurMode := -1;
  ClipOn := False;
  ViewScale := 1; ViewTX := 0; ViewTY := 0;

  glGenTextures(1, @px);
  WhiteTex := px;
  glBindTexture(GL_TEXTURE_2D, WhiteTex);
  data[0] := 255; data[1] := 255; data[2] := 255; data[3] := 255;
  glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 1, 1, 0, GL_RGBA,
    GL_UNSIGNED_BYTE, @data[0]);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

  glDisable(GL_DEPTH_TEST);
  glDisable(GL_CULL_FACE);
  glDisable(GL_SCISSOR_TEST);
  glEnable(GL_BLEND);
  glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
  glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
  glViewport(0, 0, W, H);
end;

procedure R_Resize(W, H: Integer);
begin
  if (W < 1) then W := 1;
  if (H < 1) then H := 1;
  FbW := W;
  FbH := H;
  glViewport(0, 0, W, H);
  glUseProgram(Prog);
  glUniform2f(LocScale, 2.0 / W, -2.0 / H);
  if ClipOn then
    glScissor(ClipX, FbH - (ClipY + ClipH), ClipW, ClipH);
end;

procedure R_Shutdown;
begin
  if WhiteTex <> 0 then
    glDeleteTextures(1, @WhiteTex);
  if VBO <> 0 then
    glDeleteBuffers(1, @VBO);
  if VAO <> 0 then
    glDeleteVertexArrays(1, @VAO);
  if Prog <> 0 then
    glDeleteProgram(Prog);
  WhiteTex := 0; VBO := 0; VAO := 0; Prog := 0;
end;

procedure R_Begin;
begin
  VCount := 0;
  CurTex := 0;
  CurMode := -1;
  ClipOn := False;
  ViewScale := 1; ViewTX := 0; ViewTY := 0;
  glViewport(0, 0, FbW, FbH);
  glDisable(GL_SCISSOR_TEST);
  glClearColor(47 / 255, 51 / 255, 44 / 255, 1.0);
  glClear(GL_COLOR_BUFFER_BIT);
end;

procedure R_SetView(Scale, TX, TY: Single);
begin
  if (Scale <= 0.001) then Scale := 0.001;
  if (ViewScale = Scale) and (ViewTX = TX) and (ViewTY = TY) then
    Exit;
  R_Flush;
  ViewScale := Scale;
  ViewTX := TX;
  ViewTY := TY;
end;

procedure R_ResetView;
begin
  R_SetView(1, 0, 0);
end;

procedure R_EndFrame;
begin
  R_Flush;
  glDisable(GL_SCISSOR_TEST);
end;

procedure R_SetClip(X, Y, W, H: Integer);
begin
  if W < 0 then W := 0;
  if H < 0 then H := 0;
  if ClipOn and (ClipX = X) and (ClipY = Y) and (ClipW = W) and (ClipH = H) then
    Exit;
  R_Flush;
  ClipOn := True;
  ClipX := X; ClipY := Y; ClipW := W; ClipH := H;
  glEnable(GL_SCISSOR_TEST);
  glScissor(X, FbH - (Y + H), W, H);
end;

procedure R_ResetClip;
begin
  R_Flush;
  ClipOn := False;
  glDisable(GL_SCISSOR_TEST);
end;

procedure R_Quad(X, Y, W, H: Single; Color: TColor32);
begin
  AddQuadUV(WhiteTex, R_MODE_SOLID, X, Y, W, H, 0, 0, 1, 1, Color);
end;

procedure R_QuadGrad(X, Y, W, H: Single; Top, Bottom: TColor32);
begin
  AddQuadGrad(WhiteTex, R_MODE_SOLID, X, Y, W, H, Top, Bottom);
end;

procedure R_Frame(X, Y, W, H, Thick: Single; Color: TColor32);
begin
  R_Quad(X, Y, W, Thick, Color);
  R_Quad(X, Y + H - Thick, W, Thick, Color);
  R_Quad(X, Y, Thick, H, Color);
  R_Quad(X + W - Thick, Y, Thick, H, Color);
end;

procedure R_Line(X1, Y1, X2, Y2, Thick: Single; Color: TColor32);
var
  dx, dy, len, nx, ny: Single;
begin
  dx := X2 - X1;
  dy := Y2 - Y1;
  len := Sqrt(dx * dx + dy * dy);
  if len < 0.0001 then
    Exit;
  nx := -dy / len * (Thick / 2);
  ny := dx / len * (Thick / 2);
  UseState(WhiteTex, R_MODE_SOLID);
  AddVert(X1 + nx, Y1 + ny, 0, 0, Color);
  AddVert(X2 + nx, Y2 + ny, 0, 0, Color);
  AddVert(X2 - nx, Y2 - ny, 0, 0, Color);
  AddVert(X1 + nx, Y1 + ny, 0, 0, Color);
  AddVert(X2 - nx, Y2 - ny, 0, 0, Color);
  AddVert(X1 - nx, Y1 - ny, 0, 0, Color);
end;

procedure R_Circle(CX, CY, R: Single; Color: TColor32; Segments: Integer);
var
  i: Integer;
  a0, a1: Single;
begin
  if R <= 0 then Exit;
  if Segments < 3 then Segments := 3;
  if ClipReject(CX - R, CY - R, R * 2, R * 2) then Exit;
  UseState(WhiteTex, R_MODE_SOLID);
  for i := 0 to Segments - 1 do
  begin
    a0 := 2 * Pi * i / Segments;
    a1 := 2 * Pi * (i + 1) / Segments;
    AddVert(CX, CY, 0, 0, Color);
    AddVert(CX + Cos(a0) * R, CY + Sin(a0) * R, 0, 0, Color);
    AddVert(CX + Cos(a1) * R, CY + Sin(a1) * R, 0, 0, Color);
  end;
end;

procedure R_CircleRing(CX, CY, R, Thick: Single; Color: TColor32;
  Segments: Integer);
var
  i: Integer;
  a0, a1, r0, r1: Single;
begin
  if (R <= 0) or (Thick <= 0) then Exit;
  if Segments < 3 then Segments := 3;
  r0 := R - Thick / 2;
  r1 := R + Thick / 2;
  if ClipReject(CX - r1, CY - r1, r1 * 2, r1 * 2) then Exit;
  UseState(WhiteTex, R_MODE_SOLID);
  for i := 0 to Segments - 1 do
  begin
    a0 := 2 * Pi * i / Segments;
    a1 := 2 * Pi * (i + 1) / Segments;
    AddVert(CX + Cos(a0) * r0, CY + Sin(a0) * r0, 0, 0, Color);
    AddVert(CX + Cos(a0) * r1, CY + Sin(a0) * r1, 0, 0, Color);
    AddVert(CX + Cos(a1) * r1, CY + Sin(a1) * r1, 0, 0, Color);
    AddVert(CX + Cos(a0) * r0, CY + Sin(a0) * r0, 0, 0, Color);
    AddVert(CX + Cos(a1) * r1, CY + Sin(a1) * r1, 0, 0, Color);
    AddVert(CX + Cos(a1) * r0, CY + Sin(a1) * r0, 0, 0, Color);
  end;
end;

procedure R_Ellipse(CX, CY, RX, RY: Single; Color: TColor32; Segments: Integer);
var
  i: Integer;
  a0, a1: Single;
begin
  if (RX <= 0) or (RY <= 0) then Exit;
  if Segments < 3 then Segments := 3;
  if ClipReject(CX - RX, CY - RY, RX * 2, RY * 2) then Exit;
  UseState(WhiteTex, R_MODE_SOLID);
  for i := 0 to Segments - 1 do
  begin
    a0 := 2 * Pi * i / Segments;
    a1 := 2 * Pi * (i + 1) / Segments;
    AddVert(CX, CY, 0, 0, Color);
    AddVert(CX + Cos(a0) * RX, CY + Sin(a0) * RY, 0, 0, Color);
    AddVert(CX + Cos(a1) * RX, CY + Sin(a1) * RY, 0, 0, Color);
  end;
end;

procedure R_EllipseRing(CX, CY, RX, RY, Thick: Single; Color: TColor32;
  Segments: Integer);
var
  i: Integer;
  a0, a1, ix, iy: Single;
begin
  if (RX <= 0) or (RY <= 0) or (Thick <= 0) then Exit;
  if Segments < 3 then Segments := 3;
  ix := RX - Thick; if ix < 0 then ix := 0;
  iy := RY - Thick; if iy < 0 then iy := 0;
  if ClipReject(CX - RX, CY - RY, RX * 2, RY * 2) then Exit;
  UseState(WhiteTex, R_MODE_SOLID);
  for i := 0 to Segments - 1 do
  begin
    a0 := 2 * Pi * i / Segments;
    a1 := 2 * Pi * (i + 1) / Segments;
    AddVert(CX + Cos(a0) * ix, CY + Sin(a0) * iy, 0, 0, Color);
    AddVert(CX + Cos(a0) * RX, CY + Sin(a0) * RY, 0, 0, Color);
    AddVert(CX + Cos(a1) * RX, CY + Sin(a1) * RY, 0, 0, Color);
    AddVert(CX + Cos(a0) * ix, CY + Sin(a0) * iy, 0, 0, Color);
    AddVert(CX + Cos(a1) * RX, CY + Sin(a1) * RY, 0, 0, Color);
    AddVert(CX + Cos(a1) * ix, CY + Sin(a1) * iy, 0, 0, Color);
  end;
end;

procedure R_RoundRectFill(X, Y, W, H: Single; Color: TColor32);
var
  r: Single;
begin
  if (W <= 0) or (H <= 0) then Exit;
  if W >= H then
  begin
    r := H / 2;
    R_Quad(X + r, Y, W - H, H, Color);
    R_Circle(X + r, Y + r, r, Color, 40);
    R_Circle(X + W - r, Y + r, r, Color, 40);
  end
  else
  begin
    r := W / 2;
    R_Quad(X, Y + r, W, H - W, Color);
    R_Circle(X + r, Y + r, r, Color, 40);
    R_Circle(X + r, Y + H - r, r, Color, 40);
  end;
end;

procedure R_Triangle(X1, Y1, X2, Y2, X3, Y3: Single; Color: TColor32);
begin
  UseState(WhiteTex, R_MODE_SOLID);
  AddVert(X1, Y1, 0, 0, Color);
  AddVert(X2, Y2, 0, 0, Color);
  AddVert(X3, Y3, 0, 0, Color);
end;

procedure R_Image(Tex: GLuint; X, Y, W, H: Single; Alpha: Byte);
begin
  R_ImageRect(Tex, X, Y, W, H, 0, 0, 1, 1, C(255, 255, 255, Alpha));
end;

procedure R_ImageRect(Tex: GLuint; X, Y, W, H: Single;
  U0, V0, U1, V1: Single; Color: TColor32);
begin
  AddQuadUV(Tex, R_MODE_RGBA, X, Y, W, H, U0, V0, U1, V1, Color);
end;

procedure R_ImageGrad(Tex: GLuint; X, Y, W, H: Single;
  TopAlpha, BottomAlpha: Byte);
begin
  AddQuadGrad(Tex, R_MODE_RGBA, X, Y, W, H,
    C(255, 255, 255, TopAlpha), C(255, 255, 255, BottomAlpha));
end;

procedure R_MaskRect(Tex: GLuint; X, Y, W, H: Single;
  U0, V0, U1, V1: Single; Color: TColor32);
begin
  AddQuadUV(Tex, R_MODE_MASK, X, Y, W, H, U0, V0, U1, V1, Color);
end;

procedure R_LcdRect(Tex: GLuint; X, Y, W, H: Single;
  U0, V0, U1, V1: Single; Color: TColor32);
begin
  AddQuadUV(Tex, R_MODE_LCD, X, Y, W, H, U0, V0, U1, V1, Color);
end;

function R_WhiteTexture: GLuint;
begin
  Result := WhiteTex;
end;

function R_Width: Integer;
begin
  Result := FbW;
end;

function R_Height: Integer;
begin
  Result := FbH;
end;

function R_ViewScale: Single;
begin
  Result := ViewScale;
end;

function R_ViewTX: Single;
begin
  Result := ViewTX;
end;

function R_ViewTY: Single;
begin
  Result := ViewTY;
end;

end.
