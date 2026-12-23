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

{$IFDEF LINUX}
uses
  uSDL2;

function GetGLProc(const Name: PAnsiChar): Pointer;
begin
  Result := SDL_GL_GetProcAddress(Name);
end;

function GLLoad: Boolean;
var
  ok: Boolean;
  p: Pointer;
begin
  ok := True;

  { OpenGL 1.1 entry points (FPC GL unit already loaded libGL, but under
    SDL/EGL or GLVND we route them through SDL_GL_GetProcAddress too). }
  p := GetGLProc('glClear');             if p <> nil then @glClear := p else ok := False;
  p := GetGLProc('glClearColor');        if p <> nil then @glClearColor := p else ok := False;
  p := GetGLProc('glViewport');          if p <> nil then @glViewport := p else ok := False;
  p := GetGLProc('glEnable');            if p <> nil then @glEnable := p else ok := False;
  p := GetGLProc('glDisable');           if p <> nil then @glDisable := p else ok := False;
  p := GetGLProc('glBlendFunc');         if p <> nil then @glBlendFunc := p else ok := False;
  p := GetGLProc('glDrawArrays');        if p <> nil then @glDrawArrays := p else ok := False;
  p := GetGLProc('glGenTextures');       if p <> nil then @glGenTextures := p else ok := False;
  p := GetGLProc('glDeleteTextures');    if p <> nil then @glDeleteTextures := p else ok := False;
  p := GetGLProc('glBindTexture');       if p <> nil then @glBindTexture := p else ok := False;
  p := GetGLProc('glTexImage2D');        if p <> nil then @glTexImage2D := p else ok := False;
  p := GetGLProc('glTexSubImage2D');     if p <> nil then @glTexSubImage2D := p else ok := False;
  p := GetGLProc('glTexParameteri');     if p <> nil then @glTexParameteri := p else ok := False;
  p := GetGLProc('glPixelStorei');       if p <> nil then @glPixelStorei := p else ok := False;
  p := GetGLProc('glReadBuffer');        if p <> nil then @glReadBuffer := p else ok := False;
  p := GetGLProc('glReadPixels');        if p <> nil then @glReadPixels := p else ok := False;
  p := GetGLProc('glScissor');           if p <> nil then @glScissor := p else ok := False;
  p := GetGLProc('glGetString');         if p <> nil then @glGetString := p else ok := False;
  p := GetGLProc('glGetError');          if p <> nil then @glGetError := p else ok := False;

  { OpenGL 2.0+ / 3.0+ entry points from GLExt. }
  p := GetGLProc('glCreateShader');      if p <> nil then @glCreateShader := p else ok := False;
  p := GetGLProc('glShaderSource');      if p <> nil then @glShaderSource := p else ok := False;
  p := GetGLProc('glCompileShader');     if p <> nil then @glCompileShader := p else ok := False;
  p := GetGLProc('glGetShaderiv');       if p <> nil then @glGetShaderiv := p else ok := False;
  p := GetGLProc('glGetShaderInfoLog');  if p <> nil then @glGetShaderInfoLog := p else ok := False;
  p := GetGLProc('glDeleteShader');      if p <> nil then @glDeleteShader := p else ok := False;
  p := GetGLProc('glCreateProgram');     if p <> nil then @glCreateProgram := p else ok := False;
  p := GetGLProc('glAttachShader');      if p <> nil then @glAttachShader := p else ok := False;
  p := GetGLProc('glLinkProgram');       if p <> nil then @glLinkProgram := p else ok := False;
  p := GetGLProc('glGetProgramiv');      if p <> nil then @glGetProgramiv := p else ok := False;
  p := GetGLProc('glGetProgramInfoLog'); if p <> nil then @glGetProgramInfoLog := p else ok := False;
  p := GetGLProc('glDeleteProgram');     if p <> nil then @glDeleteProgram := p else ok := False;
  p := GetGLProc('glUseProgram');        if p <> nil then @glUseProgram := p else ok := False;
  p := GetGLProc('glGetUniformLocation');if p <> nil then @glGetUniformLocation := p else ok := False;
  p := GetGLProc('glUniform1i');         if p <> nil then @glUniform1i := p else ok := False;
  p := GetGLProc('glUniform2f');         if p <> nil then @glUniform2f := p else ok := False;
  p := GetGLProc('glGenVertexArrays');   if p <> nil then @glGenVertexArrays := p else ok := False;
  p := GetGLProc('glBindVertexArray');   if p <> nil then @glBindVertexArray := p else ok := False;
  p := GetGLProc('glDeleteVertexArrays');if p <> nil then @glDeleteVertexArrays := p else ok := False;
  p := GetGLProc('glGenBuffers');        if p <> nil then @glGenBuffers := p else ok := False;
  p := GetGLProc('glBindBuffer');        if p <> nil then @glBindBuffer := p else ok := False;
  p := GetGLProc('glDeleteBuffers');     if p <> nil then @glDeleteBuffers := p else ok := False;
  p := GetGLProc('glBufferData');        if p <> nil then @glBufferData := p else ok := False;
  p := GetGLProc('glBufferSubData');     if p <> nil then @glBufferSubData := p else ok := False;
  p := GetGLProc('glEnableVertexAttribArray'); if p <> nil then @glEnableVertexAttribArray := p else ok := False;
  p := GetGLProc('glVertexAttribPointer'); if p <> nil then @glVertexAttribPointer := p else ok := False;
  p := GetGLProc('glActiveTexture');     if p <> nil then @glActiveTexture := p else ok := False;

  Result := ok;
end;

{$ELSE}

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

{$ENDIF}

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
