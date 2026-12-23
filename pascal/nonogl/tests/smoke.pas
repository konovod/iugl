program nonogl_pascal_smoke;
{$mode objfpc}{$H+}
{$codepage utf8}

uses
  SysUtils, Classes, nonogl_api, nonogl_ui;

type
  TSmoke = class
  public
    App: TNgApplication;
    Form: TNgForm;
    Title: TNgLabel;
    OutPath: string;
    Ticks: Integer;
    Clicked: Boolean;
    procedure OnTick(Sender: TObject);
    procedure OnButtonClick(Sender: TObject);
    procedure Run;
  end;

procedure TSmoke.OnTick(Sender: TObject);
begin
  Inc(Ticks);
  if Clicked then
  begin
    if not App.CapturePng(OutPath) then
    begin
      WriteLn(ErrOutput, 'NGP_SMOKE_CAPTURE_FAILED: ' + NgLastError);
      Halt(3);
    end;
    App.Quit;
  end
  else if Ticks > 300 then
    Halt(5);
end;

procedure TSmoke.OnButtonClick(Sender: TObject);
begin
  Clicked := True;
  Title.Caption := 'clicked';
end;

procedure TSmoke.Run;
var
  Panel: TNgPanel;
  Input: TNgEdit;
  Button: TNgButton;
  Shape: TNgShape;
  Timer: TNgTimer;
begin
  OutPath := ParamStr(1);
  if OutPath = '' then
    OutPath := 'smoke.png';
  App := TNgApplication.Create;
  try
    if not App.Initialize('Nonogl Pascal smoke', 640, 480, False) then
    begin
      WriteLn(ErrOutput, 'NGP_SMOKE_INIT_FAILED: ' + NgLastError);
      Halt(1);
    end;
    Form := TNgForm.Create(nil);
    try
      Form.SetBounds(0, 0, 640, 480);
      Form.Color := NgColor('#20252BFF');
      Panel := TNgPanel.Create(Form);
      Panel.SetBounds(20, 20, 600, 440);
      Panel.Color := NgColor('#2A303AFF');
      Panel.Border := True;
      Title := TNgLabel.Create(Panel);
      Title.SetBounds(20, 20, 560, 40);
      Title.Caption := 'Pascal nonogl';
      Title.FontSize := 22;
      Title.FontColor := NgColor('#E6EAF0FF');
      Title.HAlign := haCenter;
      Input := TNgEdit.Create(Panel);
      Input.SetBounds(40, 80, 300, 36);
      Input.Text := 'abc';
      if Input.Text <> 'abc' then
        Halt(2);
      Button := TNgButton.Create(Panel);
      Button.SetBounds(360, 80, 160, 40);
      Button.Caption := 'OK';
      Button.OnClick := @OnButtonClick;
      Button.Color := NgColor('#3A63B0FF');
      Button.LoadAsset(bsNormal, NgAssetPath('test.png'));
      Button.ConfigureAsset(bsNormal, False, 0, 0, 0, 0, 64, 64, 64, 64);
      Shape := TNgShape.Create(Panel, 'ellipse');
      Shape.SetBounds(40, 150, 80, 80);
      Shape.FillColor := NgColor('#4C8DFFFF');
      Timer := TNgTimer.Create;
      Timer.Interval := 30;
      Timer.OnTimer := @OnTick;
      Timer.Enabled := True;
      App.Run(Form);
      Timer.Free;
      if (not Clicked) or (Ticks = 0) then
        Halt(4);
    finally
      Form.Free;
    end;
  finally
    App.Free;
  end;
end;

function ProbeGraphics: Byte;
var
  Title: UTF8String;
  Rc: Int32;
begin
  Title := 'Nonogl Pascal smoke probe';
  Rc := ngl_app_init_windowed(PAnsiChar(Title), 640, 480, 640, 480);
  if Rc <> 0 then
  begin
    WriteLn(ErrOutput, 'NGP_SMOKE_UNAVAILABLE: ' + NgLastError);
    Exit(69);
  end;
  Result := 0;
end;

var
  S: TSmoke;
begin
  if (ParamCount >= 1) and (ParamStr(1) = '--probe') then
    Halt(ProbeGraphics);
  S := TSmoke.Create;
  try
    S.Run;
  finally
    S.Free;
  end;
end.
