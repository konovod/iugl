program iugl_pascal_smoke;
{$mode objfpc}{$H+}
{$codepage utf8}

uses
  SysUtils, Classes, iugl_api, iugl_ui;

type
  TSmoke = class
  public
    App: TNgApplication;
    Form: TNgForm;
    Title: TNgLabel;
    OutPath: string;
    Ticks: Integer;
    Clicked: Boolean;
    ButtonPressedAfterClick: Boolean;
    Button: TNgButton;
    procedure OnTick(Sender: TObject);
    procedure OnButtonClick(Sender: TObject);
    procedure OnValueChange(Sender: TObject; AValue: Integer);
    procedure OnScroll(Sender: TObject; AX, AY, AMaxX, AMaxY: Integer);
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
  ButtonPressedAfterClick := Button.Pressed;
  Title.Caption := 'clicked';
end;

procedure TSmoke.OnValueChange(Sender: TObject; AValue: Integer);
begin
end;

procedure TSmoke.OnScroll(Sender: TObject; AX, AY, AMaxX, AMaxY: Integer);
begin
end;

procedure TSmoke.Run;
var
  Panel: TNgPanel;
  Input: TNgEdit;
  Shape: TNgShape;
  LineShape, BracketShape, ArcShape, CustomShape: TNgShape;
  CheckBox: TNgCheckBox;
  ListBox: TNgListBox;
  Memo: TNgMemo;
  Combo: TNgComboBox;
  Tree: TNgTree;
  Pages: TNgPages;
  Page: TNgPage;
  Slider: TNgSlider;
  Progress: TNgProgressBar;
  Scroll: TNgScroll;
  Flow: TNgFlow;
  Item: TNgPanel;
  I: Integer;
  ImageId: Integer;
  Timer: TNgTimer;
begin
  OutPath := ParamStr(1);
  if OutPath = '' then
    OutPath := 'smoke.png';
  App := TNgApplication.Create;
  try
    if not App.Initialize('Iugl Pascal smoke', 640, 480, False) then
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
      Title.Caption := 'Pascal iugl';
      Title.FontSize := 22;
      Title.FontColor := NgColor('#E6EAF0FF');
      Title.HAlign := haCenter;
      Input := TNgEdit.Create(Panel);
      Input.SetBounds(40, 80, 300, 36);
      Input.Text := 'abc';
      if Input.Text <> 'abc' then
        Halt(2);
      Input.CursorPos := 3;
      if Input.CursorPos <> 3 then
        Halt(40);
      Input.SetSelection(1, 2);
      if (Input.SelStart <> 1) or (Input.SelEnd <> 2) or
         (Input.SelLength <> 1) or (Input.SelectedText <> 'b') then
        Halt(41);
      Input.SetSelection(2, 0);
      if (Input.SelStart <> 0) or (Input.SelEnd <> 2) or
         (Input.SelLength <> 2) or (Input.SelectedText <> 'ab') then
        Halt(42);
      Input.SetSelection(1, 1);
      if (Input.SelStart <> -1) or (Input.SelLength <> 0) then
        Halt(43);
      Input.SelectAll;
      if (Input.SelStart <> 0) or (Input.SelEnd <> 3) or
         (Input.SelLength <> 3) or (Input.SelectedText <> 'abc') then
        Halt(44);
      Input.Text := 'abc';
      if (Input.SelStart <> -1) or (Input.CursorPos <> 3) then
        Halt(45);
      Input.SelectAll;
      if Input.CopyToClipboard then
      begin
        Input.SetSelection(0, 0);
        if not Input.PasteFromClipboard then
          Halt(46);
        if Input.Text <> 'abcabc' then
          Halt(47);
        if Input.CursorPos <> 3 then
          Halt(48);
        Input.SetSelection(0, 3);
        if not Input.CutToClipboard then
          Halt(49);
        if Input.Text <> 'abc' then
          Halt(50);
        if (Input.SelStart <> -1) or (Input.CursorPos <> 0) then
          Halt(51);
      end;
      Input.Text := 'abc';
      Input.SetSelection(0, 2);
      Button := TNgButton.Create(Panel);
      Button.SetBounds(360, 80, 160, 40);
      Button.Caption := 'OK';
      Button.OnClick := @OnButtonClick;
      Button.Color := NgColor('#3A63B0FF');
      Button.LoadAsset(bsNormal, NgAssetPath('test.png'));
      Button.ConfigureAsset(bsNormal, False, 0, 0, 0, 0, 64, 64, 64, 64);
      Button.Pressed := True;
      if not Button.Pressed then
        Halt(6);
      CheckBox := TNgCheckBox.Create(Panel);
      CheckBox.SetBounds(360, 135, 180, 28);
      CheckBox.Caption := 'Flag';
      CheckBox.Checked := True;
      CheckBox.OnChange := @OnValueChange;
      if not CheckBox.Checked then
        Halt(7);
      ImageId := App.LoadTexture(NgAssetPath('test.png'));
      if (ImageId < 0) or
         (not CheckBox.LoadSkinImage(NGL_CHECKBOX_PART_CHECK, NgAssetPath('test.png'))) or
         (CheckBox.SkinImageId(NGL_CHECKBOX_PART_CHECK) <> ImageId) then
        Halt(8);
      CheckBox.ClearSkinImage(NGL_CHECKBOX_PART_CHECK);
      if CheckBox.SkinImageId(NGL_CHECKBOX_PART_CHECK) <> -1 then
        Halt(9);
      ListBox := TNgListBox.Create(Panel);
      ListBox.SetBounds(40, 245, 220, 90);
      ListBox.Items := 'one' + #10 + 'two' + #10 + 'three';
      ListBox.Index := 1;
      ListBox.OnChange := @OnValueChange;
      if ListBox.Index <> 1 then
        Halt(10);
      Memo := TNgMemo.Create(Panel);
      Memo.SetBounds(40, 165, 220, 64);
      Memo.Caption := 'line 1' + #10 + 'line 2' + #10 + 'line 3';
      Memo.VerticalScroll := True;
      Memo.AutoWrap := True;
      if Memo.ScrollMaxY < 0 then
        Halt(20);
      Combo := TNgComboBox.Create(Panel);
      Combo.SetBounds(290, 165, 260, 30);
      Combo.Items := 'one' + #10 + 'two' + #10 + 'three';
      Combo.Index := 1;
      Combo.OnChange := @OnValueChange;
      if (Combo.Index <> 1) or (Combo.Items <> 'one' + #10 + 'two' + #10 + 'three') then
        Halt(21);
      Tree := TNgTree.Create(Panel);
      Tree.SetBounds(290, 330, 250, 90);
      Tree.AddNode('Root', -1, True);
      Tree.AddNode('Child', 0, False);
      Tree.AddNode('Other', -1, False);
      if (Tree.GetExpanded(0) <> True) or (Tree.GetExpanded(1) <> False) then
        Halt(23);
      Tree.SetExpanded(0, False);
      if Tree.GetExpanded(0) then
        Halt(24);
      Tree.SelectedNode := 1;
      if Tree.SelectedNode <> 1 then
        Halt(25);
      Tree.SetNodeText(1, 'Renamed');
      Tree.RemoveNode(1);
      if Tree.SelectedNode <> -1 then
        Halt(26);
      Pages := TNgPages.Create(Panel);
      Pages.SetBounds(40, 340, 480, 80);
      Pages.Visible := False;
      if not Pages.TabsVisible then
        Halt(27);
      Pages.TabsVisible := False;
      if Pages.TabsVisible then
        Halt(28);
      Page := Pages.AddPage('First');
      Pages.AddPage('Second');
      Pages.Index := 1;
      Pages.TabsVisible := True;
      Pages.OnChange := @OnValueChange;
      if (Pages.Index <> 1) or (Page.Caption <> 'First') or (not Pages.TabsVisible) then
        Halt(22);
      Slider := TNgSlider.Create(Panel);
      Slider.SetBounds(290, 245, 260, 32);
      Slider.Value := 150;
      Slider.OnChange := @OnValueChange;
      if Slider.Value <> 100 then
        Halt(11);
      Progress := TNgProgressBar.Create(Panel);
      Progress.SetBounds(290, 290, 260, 24);
      Progress.Value := 40;
      if Progress.Value <> 40 then
        Halt(12);
      Scroll := TNgScroll.Create(Panel);
      Scroll.SetBounds(40, 355, 480, 70);
      Scroll.OnScroll := @OnScroll;
      Flow := TNgFlow.Create(Scroll);
      Flow.Width := 460;
      Flow.Autowrap := True;
      for I := 1 to 10 do
      begin
        Item := TNgPanel.Create(Flow);
        Item.SetBounds(0, 0, 200, 25);
      end;
      if (Flow.Height <> 125) or (Scroll.ScrollMaxY <> 55) then
        Halt(13);
      Scroll.ScrollTo(0, 100);
      if Scroll.ScrollY <> 55 then
        Halt(14);
      Shape := TNgShape.Create(Panel, 'ellipse');
      Shape.SetBounds(40, 150, 80, 80);
      Shape.FillColor := NgColor('#4C8DFFFF');
      Shape.Angle := 45;
      if Abs(Shape.Angle - 45.0) > 0.001 then
        Halt(30);
      Shape.Angle := -90;
      if Abs(Shape.Angle - 270.0) > 0.001 then
        Halt(31);
      LineShape := TNgShape.Create(Panel, 'line');
      LineShape.SetBounds(130, 150, 50, 80);
      LineShape.FillColor := NgColor('#F5C542FF');
      LineShape.Angle := 90;
      if (Abs(LineShape.Angle - 90.0) > 0.001) or
         (ngl_get_shape(LineShape.Handle) <> NGL_SHAPE_LINE) then
        Halt(32);
      BracketShape := TNgShape.Create(Panel, 'bracket');
      BracketShape.SetBounds(190, 150, 60, 80);
      BracketShape.FillColor := NgColor('#41C7B5FF');
      BracketShape.Angle := 15;
      ArcShape := TNgShape.Create(Panel, 'arc');
      ArcShape.SetBounds(260, 150, 70, 70);
      ArcShape.FillColor := NgColor('#E06C75FF');
      CustomShape := TNgShape.Create(Panel, 'custom');
      CustomShape.SetBounds(350, 150, 90, 80);
      CustomShape.FillColor := NgColor('#98C379FF');
      CustomShape.SetPoints([0.1, 0.1, 0.9, 0.1, 0.9, 0.6, 0.5, 0.95, 0.1, 0.6]);
      if (ngl_get_shape(CustomShape.Handle) <> NGL_SHAPE_CUSTOM) or
         (ngl_get_shape_point_count(CustomShape.Handle) <> 5) then
        Halt(33);
      CustomShape.Angle := 30;
      if Abs(CustomShape.Angle - 30.0) > 0.001 then
        Halt(34);
      Timer := TNgTimer.Create;
      Timer.Interval := 30;
      Timer.OnTimer := @OnTick;
      Timer.Enabled := True;
      App.Run(Form);
      Timer.Free;
      if (not Clicked) or (Ticks = 0) or (not ButtonPressedAfterClick) then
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
  Title := 'Iugl Pascal smoke probe';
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
