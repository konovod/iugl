unit uGL;
{$mode delphi}{$H+}

{ Загрузка OpenGL 3.3 core и компиляция шейдеров. }

interface

uses
  SysUtils, GL, GLExt;

const
  GL_R8             = $8229;
  GL_RED_           = $1903;
  GL_UNPACK_ROW_LENGTH_ = $0CF2;

function GLLoad: Boolean;
function GLVersionString: string;
function GLCompile(const Src: string; Kind: GLenum; out Obj: GLuint; out Log: string): Boolean;
function GLProgram(const VS, FS: string; out Prog: GLuint; out Log: string): Boolean;

implementation

function GLLoad: Boolean;
begin
  Result := False;
  if not Load_GL_VERSION_3_3_CORE then
    Exit;
  Result :=
    Assigned(glCreateShader) and Assigned(glShaderSource) and
    Assigned(glCompileShader) and Assigned(glGetShaderiv) and
    Assigned(glGetShaderInfoLog) and Assigned(glDeleteShader) and
    Assigned(glCreateProgram) and Assigned(glAttachShader) and
    Assigned(glLinkProgram) and Assigned(glGetProgramiv) and
    Assigned(glGetProgramInfoLog) and Assigned(glUseProgram) and
    Assigned(glGetUniformLocation) and Assigned(glUniform1i) and
    Assigned(glUniform2f) and Assigned(glGenVertexArrays) and
    Assigned(glBindVertexArray) and Assigned(glGenBuffers) and
    Assigned(glBindBuffer) and Assigned(glBufferData) and
    Assigned(glBufferSubData) and Assigned(glEnableVertexAttribArray) and
    Assigned(glVertexAttribPointer) and Assigned(glActiveTexture) and
    Assigned(glTexSubImage2D) and Assigned(glTexImage2D) and
    Assigned(glBlendFunc) and Assigned(glScissor);
end;

function GLVersionString: string;
var
  p: PAnsiChar;
begin
  p := glGetString(GL_VERSION);
  if p = nil then
    Result := '(unknown)'
  else
    Result := string(p);
end;

function GLCompile(const Src: string; Kind: GLenum; out Obj: GLuint; out Log: string): Boolean;
var
  psrc: PAnsiChar;
  status: GLint;
  len: GLint;
  buf: array[0..4095] of AnsiChar;
begin
  Result := False;
  Log := '';
  Obj := glCreateShader(Kind);
  if Obj = 0 then
  begin
    Log := 'glCreateShader failed';
    Exit;
  end;
  psrc := PAnsiChar(Src);
  glShaderSource(Obj, 1, @psrc, nil);
  glCompileShader(Obj);
  status := 0;
  glGetShaderiv(Obj, GL_COMPILE_STATUS, @status);
  if status <> GL_TRUE then
  begin
    len := 0;
    glGetShaderiv(Obj, GL_INFO_LOG_LENGTH, @len);
    if len > SizeOf(buf) - 1 then
      len := SizeOf(buf) - 1;
    FillChar(buf, SizeOf(buf), 0);
    glGetShaderInfoLog(Obj, len, nil, @buf[0]);
    Log := string(PAnsiChar(@buf[0]));
    glDeleteShader(Obj);
    Obj := 0;
    Exit;
  end;
  Result := True;
end;

function GLProgram(const VS, FS: string; out Prog: GLuint; out Log: string): Boolean;
var
  v, f: GLuint;
  status: GLint;
  len: GLint;
  buf: array[0..4095] of AnsiChar;
  vlog, flog: string;
begin
  Result := False;
  Prog := 0;
  Log := '';
  if not GLCompile(VS, GL_VERTEX_SHADER, v, vlog) then
  begin
    Log := 'vertex shader: ' + vlog;
    Exit;
  end;
  if not GLCompile(FS, GL_FRAGMENT_SHADER, f, flog) then
  begin
    Log := 'fragment shader: ' + flog;
    glDeleteShader(v);
    Exit;
  end;
  Prog := glCreateProgram();
  glAttachShader(Prog, v);
  glAttachShader(Prog, f);
  glLinkProgram(Prog);
  status := 0;
  glGetProgramiv(Prog, GL_LINK_STATUS, @status);
  if status <> GL_TRUE then
  begin
    len := 0;
    glGetProgramiv(Prog, GL_INFO_LOG_LENGTH, @len);
    if len > SizeOf(buf) - 1 then
      len := SizeOf(buf) - 1;
    FillChar(buf, SizeOf(buf), 0);
    glGetProgramInfoLog(Prog, len, nil, @buf[0]);
    Log := 'link: ' + string(PAnsiChar(@buf[0]));
    glDeleteProgram(Prog);
    Prog := 0;
    glDeleteShader(v);
    glDeleteShader(f);
    Exit;
  end;
  glDeleteShader(v);
  glDeleteShader(f);
  Result := True;
end;

end.
