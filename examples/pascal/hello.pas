program hello;
{$mode objfpc}{$H+}
{$codepage utf8}

uses
  SysUtils, nonogl_ui;

type
  THello = class
  public
    App: TNgApplication;
    Form: TNgForm;
    Label1: TNgLabel;
    Button1: TNgButton;
    procedure OnClick(Sender: TObject);
    procedure Run;
  end;

procedure THello.OnClick(Sender: TObject);
begin
  Label1.Caption := 'Closed';
  App.Quit;
end;

procedure THello.Run;
var
  Panel: TNgPanel;
begin
  App := TNgApplication.Create;
  try
    if not App.Initialize('iugl hello', 640, 480, False) then
      Halt(1);
    Form := TNgForm.Create(nil);
    try
      Form.SetBounds(0, 0, 640, 480);
      Form.Color := NgColor('#20252BFF');
      Panel := TNgPanel.Create(Form);
      Panel.SetBounds(20, 20, 600, 440);
      Panel.Color := NgColor('#2A303AFF');
      Panel.Border := True;
      Label1 := TNgLabel.Create(Panel);
      Label1.SetBounds(20, 20, 560, 40);
      Label1.Caption := 'Hello from iugl';
      Label1.FontSize := 22;
      Label1.FontColor := NgColor('#E6EAF0FF');
      Button1 := TNgButton.Create(Panel);
      Button1.SetBounds(20, 80, 160, 40);
      Button1.Caption := 'Close';
      Button1.Color := NgColor('#3A63B0FF');
      Button1.OnClick := @OnClick;
      App.Run(Form);
    finally
      Form.Free;
    end;
  finally
    App.Free;
  end;
end;

var
  H: THello;
begin
  H := THello.Create;
  try
    H.Run;
  finally
    H.Free;
  end;
end.
