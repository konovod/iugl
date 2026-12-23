unit nonogl_ui;
{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Windows, nonogl_api;

type
  TNgColor = LongWord;
  TNgNotifyEvent = TNotifyEvent;
  TNgKeyEvent = procedure(Sender: TObject; var Key: Word; Shift: TShiftState) of object;
  TNgHAlign = (haLeft, haCenter, haRight);
  TNgVAlign = (vaTop, vaCenter, vaBottom);
  TNgButtonState = (bsNormal, bsPressed, bsDisabled);

  TNgApplication = class;
  TNgControl = class;

  TNgControl = class(TObject)
  private
    FApp: TNgApplication;
    FHandle: TnglNode;
    FParent: TNgControl;
    FChildren: TList;
    FLeft, FTop, FWidth, FHeight: Integer;
    FTag: PtrInt;
    FVisible, FEnabled: Boolean;
    FClickThrough, FAutoClickThrough: Boolean;
    FOnClick, FOnMouseEnter, FOnMouseLeave: TNgNotifyEvent;
    FOnMouseDown, FOnMouseUp: TNgNotifyEvent;
    procedure SetLeft(AValue: Integer);
    procedure SetTop(AValue: Integer);
    procedure SetWidth(AValue: Integer);
    procedure SetHeight(AValue: Integer);
    procedure SetVisible(AValue: Boolean);
    procedure SetEnabled(AValue: Boolean);
    procedure SetClickThrough(AValue: Boolean);
    procedure SetOnClick(AValue: TNgNotifyEvent);
    procedure SetOnMouseEnter(AValue: TNgNotifyEvent);
    procedure SetOnMouseLeave(AValue: TNgNotifyEvent);
    procedure SetOnMouseDown(AValue: TNgNotifyEvent);
    procedure SetOnMouseUp(AValue: TNgNotifyEvent);
    procedure UpdateAutoClickThrough;
  protected
    function CreateNative(AParentHandle: TnglNode): TnglNode; virtual;
    procedure Resized; virtual;
    procedure EnabledChanged; virtual;
    procedure AddChild(AChild: TNgControl);
    procedure RemoveChild(AChild: TNgControl);
    procedure SetAutoClickThrough(AValue: Boolean);
    property App: TNgApplication read FApp;
  public
    constructor Create(AParent: TNgControl); virtual;
    destructor Destroy; override;
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
    procedure BringToFront;
    procedure Invalidate;
    procedure DoClick; virtual;
    procedure DoChange; virtual;
    procedure DoMouseDown; virtual;
    procedure DoMouseUp; virtual;
    procedure DoMouseEnter; virtual;
    procedure DoMouseLeave; virtual;
    property Handle: TnglNode read FHandle;
    property Parent: TNgControl read FParent;
    property Left: Integer read FLeft write SetLeft;
    property Top: Integer read FTop write SetTop;
    property Width: Integer read FWidth write SetWidth;
    property Height: Integer read FHeight write SetHeight;
    property Tag: PtrInt read FTag write FTag;
    property Visible: Boolean read FVisible write SetVisible;
    property Enabled: Boolean read FEnabled write SetEnabled;
    property ClickThrough: Boolean read FClickThrough write SetClickThrough;
    property OnClick: TNgNotifyEvent read FOnClick write SetOnClick;
    property OnMouseEnter: TNgNotifyEvent read FOnMouseEnter write SetOnMouseEnter;
    property OnMouseLeave: TNgNotifyEvent read FOnMouseLeave write SetOnMouseLeave;
    property OnMouseDown: TNgNotifyEvent read FOnMouseDown write SetOnMouseDown;
    property OnMouseUp: TNgNotifyEvent read FOnMouseUp write SetOnMouseUp;
  end;

  TNgPanel = class(TNgControl)
  private
    FColor: TNgColor;
    FBorder: Boolean;
    FClipChildren: Boolean;
    FVerticalScroll, FHorizontalScroll: Boolean;
    FScrollbarWidth: Integer;
    FScrollContentWidth, FScrollContentHeight: Integer;
    procedure SetColor(AValue: TNgColor);
    procedure SetBorder(AValue: Boolean);
    procedure SetClipChildren(AValue: Boolean);
    procedure SetVerticalScroll(AValue: Boolean);
    procedure SetHorizontalScroll(AValue: Boolean);
    procedure SetScrollbarWidth(AValue: Integer);
    procedure SetScrollContentWidth(AValue: Integer);
    procedure SetScrollContentHeight(AValue: Integer);
    function GetScrollX: Integer;
    function GetScrollY: Integer;
    function GetScrollMaxX: Integer;
    function GetScrollMaxY: Integer;
  protected
    function CreateNative(AParentHandle: TnglNode): TnglNode; override;
  public
    constructor Create(AParent: TNgControl); override;
    property Color: TNgColor read FColor write SetColor;
    property Border: Boolean read FBorder write SetBorder;
    property ClipChildren: Boolean read FClipChildren write SetClipChildren;
    property VerticalScroll: Boolean read FVerticalScroll write SetVerticalScroll;
    property HorizontalScroll: Boolean read FHorizontalScroll write SetHorizontalScroll;
    property ScrollbarWidth: Integer read FScrollbarWidth write SetScrollbarWidth;
    property ScrollContentWidth: Integer read FScrollContentWidth write SetScrollContentWidth;
    property ScrollContentHeight: Integer read FScrollContentHeight write SetScrollContentHeight;
    property ScrollX: Integer read GetScrollX;
    property ScrollY: Integer read GetScrollY;
    property ScrollMaxX: Integer read GetScrollMaxX;
    property ScrollMaxY: Integer read GetScrollMaxY;
    procedure ScrollTo(AX, AY: Integer);
    procedure EnsureVisible(AChild: TNgControl);
    procedure LoadScrollbarImage(AAxis, APart: Integer; const AFileName: string;
      ANine: Boolean; ALeft, ATop, ARight, ABottom: Integer; AScale: Single);
  end;

  TNgForm = class(TNgPanel)
  private
    FOnKeyDown: TNgKeyEvent;
    FOnClose: TNgNotifyEvent;
    FCaption: string;
    procedure SetCaption(const AValue: string);
  public
    constructor Create(AParent: TNgControl); override;
    procedure HandleKey(AKey, AShift: Integer);
    procedure DoClose;
    procedure Close;
    property Caption: string read FCaption write SetCaption;
    property OnKeyDown: TNgKeyEvent read FOnKeyDown write FOnKeyDown;
    property OnClose: TNgNotifyEvent read FOnClose write FOnClose;
  end;

  TNgLabel = class(TNgControl)
  private
    FCaption: string;
    FFontName: string;
    FFontSize: Integer;
    FFontColor: TNgColor;
    FBold: Boolean;
    FHAlign: TNgHAlign;
    FVAlign: TNgVAlign;
    procedure SetCaption(const AValue: string);
    procedure SetFontName(const AValue: string);
    procedure SetFontSize(AValue: Integer);
    procedure SetFontColor(AValue: TNgColor);
    procedure SetBold(AValue: Boolean);
    procedure SetHAlign(AValue: TNgHAlign);
    procedure SetVAlign(AValue: TNgVAlign);
  protected
    function CreateNative(AParentHandle: TnglNode): TnglNode; override;
  public
    constructor Create(AParent: TNgControl); override;
    property Caption: string read FCaption write SetCaption;
    property FontName: string read FFontName write SetFontName;
    property FontSize: Integer read FFontSize write SetFontSize;
    property FontColor: TNgColor read FFontColor write SetFontColor;
    property Bold: Boolean read FBold write SetBold;
    property HAlign: TNgHAlign read FHAlign write SetHAlign;
    property VAlign: TNgVAlign read FVAlign write SetVAlign;
  end;

  TNgImage = class(TNgControl)
  private
    FTextureId: Integer;
    FStretch: Boolean;
    FNine: Boolean;
    FSliceLeft, FSliceTop, FSliceRight, FSliceBottom: Integer;
    FDesignW, FDesignH, FOrigW, FOrigH: Integer;
    procedure ApplyImage;
  protected
    function CreateNative(AParentHandle: TnglNode): TnglNode; override;
  public
    constructor Create(AParent: TNgControl); override;
    procedure LoadAsset(const AFileName: string);
    procedure SetTextureId(AId: Integer);
    procedure Configure(AStretch, ANine: Boolean;
      ALeft, ATop, ARight, ABottom, ADesignW, ADesignH, AOrigW, AOrigH: Integer);
    property TextureId: Integer read FTextureId;
  end;

  TNgShape = class(TNgControl)
  private
    FShapeKind: string;
    FFillColor: TNgColor;
    FPenColor: TNgColor;
    FPenWidth: Integer;
    procedure SetFillColor(AValue: TNgColor);
    procedure SetPenColor(AValue: TNgColor);
    procedure SetPenWidth(AValue: Integer);
  protected
    function CreateNative(AParentHandle: TnglNode): TnglNode; override;
  public
    constructor Create(AParent: TNgControl; const AShape: string); reintroduce;
    property ShapeKind: string read FShapeKind;
    property FillColor: TNgColor read FFillColor write SetFillColor;
    property PenColor: TNgColor read FPenColor write SetPenColor;
    property PenWidth: Integer read FPenWidth write SetPenWidth;
  end;

  TNgEdit = class(TNgControl)
  private
    FFontName: string;
    FFontSize: Integer;
    FFontColor: TNgColor;
    FBorder: Boolean;
    FPassword: Boolean;
    FOnChange: TNgNotifyEvent;
    procedure SetText(const AValue: string);
    function GetText: string;
    procedure SetBackgroundColor(AValue: TNgColor);
    procedure SetFontName(const AValue: string);
    procedure SetFontSize(AValue: Integer);
    procedure SetFontColor(AValue: TNgColor);
    procedure SetBorder(AValue: Boolean);
    procedure SetPassword(AValue: Boolean);
    procedure SetOnChange(AValue: TNgNotifyEvent);
  protected
    function CreateNative(AParentHandle: TnglNode): TnglNode; override;
  public
    constructor Create(AParent: TNgControl); override;
    procedure SetFocus;
    function Focused: Boolean;
    procedure DoChange; override;
    property Text: string read GetText write SetText;
    property BackgroundColor: TNgColor write SetBackgroundColor;
    property FontName: string read FFontName write SetFontName;
    property FontSize: Integer read FFontSize write SetFontSize;
    property FontColor: TNgColor read FFontColor write SetFontColor;
    property Border: Boolean read FBorder write SetBorder;
    property Password: Boolean read FPassword write SetPassword;
    property OnChange: TNgNotifyEvent read FOnChange write SetOnChange;
  end;

  TNgButton = class(TNgPanel)
  private
    type
      TButtonAsset = record
        FileName: string;
        TextureId: Integer;
        HasAsset: Boolean;
        Nine: Boolean;
        SliceLeft, SliceTop, SliceRight, SliceBottom: Integer;
        DesignW, DesignH, OrigW, OrigH: Integer;
      end;
  private
    FImage: TNgImage;
    FLabel: TNgLabel;
    FAssets: array[TNgButtonState] of TButtonAsset;
    FCaption: string;
    FFontName: string;
    FFontSize: Integer;
    FFontColor: TNgColor;
    FBold: Boolean;
    FPressed: Boolean;
    FMouseDown: Boolean;
    procedure LayoutChildren;
    procedure UpdateVisual;
    procedure SetCaption(const AValue: string);
    procedure SetFontName(const AValue: string);
    procedure SetFontSize(AValue: Integer);
    procedure SetFontColor(AValue: TNgColor);
    procedure SetBold(AValue: Boolean);
    procedure SetPressed(AValue: Boolean);
    function SelectedState: TNgButtonState;
  protected
    procedure Resized; override;
    procedure EnabledChanged; override;
  public
    constructor Create(AParent: TNgControl); override;
    destructor Destroy; override;
    procedure LoadAsset(AState: TNgButtonState; const AFileName: string);
    procedure ConfigureAsset(AState: TNgButtonState; ANine: Boolean;
      ALeft, ATop, ARight, ABottom, ADesignW, ADesignH, AOrigW, AOrigH: Integer);
    procedure DoMouseDown; override;
    procedure DoMouseUp; override;
    procedure DoMouseLeave; override;
    property Caption: string read FCaption write SetCaption;
    property FontName: string read FFontName write SetFontName;
    property FontSize: Integer read FFontSize write SetFontSize;
    property FontColor: TNgColor read FFontColor write SetFontColor;
    property Bold: Boolean read FBold write SetBold;
    property Pressed: Boolean read FPressed write SetPressed;
  end;

  TNgTimer = class(TObject)
  private
    FApp: TNgApplication;
    FInterval: Integer;
    FEnabled: Boolean;
    FOnTimer: TNgNotifyEvent;
    FNextTick: QWord;
    procedure SetInterval(AValue: Integer);
    procedure SetEnabled(AValue: Boolean);
    procedure SetOnTimer(AValue: TNgNotifyEvent);
  public
    constructor Create;
    destructor Destroy; override;
    property Interval: Integer read FInterval write SetInterval;
    property Enabled: Boolean read FEnabled write SetEnabled;
    property OnTimer: TNgNotifyEvent read FOnTimer write SetOnTimer;
  end;

  TNgApplication = class(TObject)
  private
    class var FCurrent: TNgApplication;
    FWindow: TnglNode;
    FInitialized: Boolean;
    FShown: Boolean;
    FControls: TList;
    FTimers: TList;
    FTextures: TStringList;
    FActiveForm: TNgForm;
    procedure TickTimers;
    procedure DispatchEvents;
    function ControlByHandle(AHandle: TnglNode): TNgControl;
    function GetWindowNode: TnglNode;
  public
    constructor Create;
    destructor Destroy; override;
    class function Current: TNgApplication; static;
    function Initialize(const ATitle: string; AWidth, AHeight: Integer;
      AFullScreen: Boolean; AMinW: Integer = 0; AMinH: Integer = 0): Boolean;
    procedure Run(AForm: TNgForm);
    procedure Quit;
    function LoadTexture(const AFileName: string): Integer;
    function CapturePng(const AFileName: string): Boolean;
    procedure SetCaretEnabled(AEnabled: Boolean);
    procedure RegisterControl(AControl: TNgControl);
    procedure UnregisterControl(AControl: TNgControl);
    procedure RegisterTimer(ATimer: TNgTimer);
    procedure UnregisterTimer(ATimer: TNgTimer);
    property WindowNode: TnglNode read GetWindowNode;
  end;

function NgColor(const Value: string): TNgColor;
function NGRGB(R, G, B: Byte): TNgColor;
function NgAssetPath(const AFileName: string): string;
function NgMonotonicSeconds: Double;

implementation

function NgColor(const Value: string): TNgColor;
var
  S: string;
  R, G, B, A: Integer;
begin
  S := StringReplace(Trim(Value), '#', '', [rfReplaceAll]);
  if Length(S) < 6 then
    Exit(0);
  R := StrToIntDef('$' + Copy(S, 1, 2), 0);
  G := StrToIntDef('$' + Copy(S, 3, 2), 0);
  B := StrToIntDef('$' + Copy(S, 5, 2), 0);
  if Length(S) >= 8 then
    A := StrToIntDef('$' + Copy(S, 7, 2), 255)
  else
    A := 255;
  Result := (LongWord(R and $FF) shl 24) or (LongWord(G and $FF) shl 16) or
    (LongWord(B and $FF) shl 8) or LongWord(A and $FF);
end;

function NGRGB(R, G, B: Byte): TNgColor;
begin
  Result := (LongWord(R) shl 24) or (LongWord(G) shl 16) or
    (LongWord(B) shl 8) or $FF;
end;

function NgAssetPath(const AFileName: string): string;
begin
  if AFileName = '' then
    Exit('');
  Result := ExtractFilePath(ParamStr(0)) + 'assets' + PathDelim + AFileName;
end;

function QpcNow: QWord;
var
  Counter: Int64;
begin
  QueryPerformanceCounter(Counter);
  Result := QWord(Counter);
end;

function MsToQpc(AMs: Integer): QWord;
var
  Freq: Int64;
begin
  QueryPerformanceFrequency(Freq);
  if Freq <= 0 then
    Exit(QWord(AMs));
  Result := QWord(AMs) * QWord(Freq) div 1000;
end;

function NgMonotonicSeconds: Double;
var
  Freq: Int64;
begin
  QueryPerformanceFrequency(Freq);
  if Freq <= 0 then
    Exit(GetTickCount64 / 1000.0);
  Result := QpcNow / Freq;
end;

procedure SetNativeText(AHandle: TnglNode; const AValue: string);
var
  U: UTF8String;
begin
  if AHandle = 0 then
    Exit;
  U := UTF8Encode(AValue);
  ngl_set_text(AHandle, PAnsiChar(U));
end;

procedure SetNativeFontName(AHandle: TnglNode; const AValue: string);
var
  U: UTF8String;
begin
  if AHandle = 0 then
    Exit;
  U := UTF8Encode(AValue);
  ngl_set_font_name(AHandle, PAnsiChar(U));
end;

{ ---------- TNgControl ---------- }

constructor TNgControl.Create(AParent: TNgControl);
begin
  inherited Create;
  FApp := TNgApplication.Current;
  if FApp = nil then
    raise Exception.Create('TNgApplication must be created before controls');
  FParent := AParent;
  FChildren := TList.Create;
  FLeft := 0;
  FTop := 0;
  FWidth := 0;
  FHeight := 0;
  FTag := 0;
  FVisible := True;
  FEnabled := True;
  FClickThrough := False;
  FAutoClickThrough := False;
  if FParent <> nil then
    FHandle := CreateNative(FParent.Handle)
  else
    FHandle := CreateNative(FApp.WindowNode);
  FApp.RegisterControl(Self);
  if FParent <> nil then
    FParent.AddChild(Self);
end;

destructor TNgControl.Destroy;
begin
  while (FChildren <> nil) and (FChildren.Count > 0) do
    TNgControl(FChildren[FChildren.Count - 1]).Free;
  if FApp <> nil then
    FApp.UnregisterControl(Self);
  if FHandle <> 0 then
  begin
    ngl_destroy(FHandle);
    FHandle := 0;
  end;
  if FParent <> nil then
    FParent.RemoveChild(Self);
  FChildren.Free;
  inherited Destroy;
end;

procedure TNgControl.AddChild(AChild: TNgControl);
begin
  if FChildren <> nil then
    FChildren.Add(AChild);
end;

procedure TNgControl.RemoveChild(AChild: TNgControl);
var
  I: Integer;
begin
  if FChildren = nil then
    Exit;
  I := FChildren.IndexOf(AChild);
  if I >= 0 then
    FChildren.Delete(I);
end;

function TNgControl.CreateNative(AParentHandle: TnglNode): TnglNode;
begin
  Result := 0;
end;

procedure TNgControl.Resized;
begin
end;

procedure TNgControl.EnabledChanged;
begin
end;

procedure TNgControl.SetAutoClickThrough(AValue: Boolean);
begin
  FAutoClickThrough := AValue;
  UpdateAutoClickThrough;
end;

procedure TNgControl.UpdateAutoClickThrough;
var
  Interactive: Boolean;
begin
  if (FHandle = 0) or (not FAutoClickThrough) then
    Exit;
  Interactive := Assigned(FOnClick) or Assigned(FOnMouseEnter) or
    Assigned(FOnMouseLeave) or Assigned(FOnMouseDown) or Assigned(FOnMouseUp);
  FClickThrough := not Interactive;
  ngl_set_click_through(FHandle, Ord(FClickThrough));
end;

procedure TNgControl.SetLeft(AValue: Integer);
begin
  if FLeft = AValue then
    Exit;
  FLeft := AValue;
  if FHandle <> 0 then
    ngl_set_x(FHandle, FLeft);
end;

procedure TNgControl.SetTop(AValue: Integer);
begin
  if FTop = AValue then
    Exit;
  FTop := AValue;
  if FHandle <> 0 then
    ngl_set_y(FHandle, FTop);
end;

procedure TNgControl.SetWidth(AValue: Integer);
begin
  if FWidth = AValue then
    Exit;
  FWidth := AValue;
  if FHandle <> 0 then
    ngl_set_w(FHandle, FWidth);
  Resized;
end;

procedure TNgControl.SetHeight(AValue: Integer);
begin
  if FHeight = AValue then
    Exit;
  FHeight := AValue;
  if FHandle <> 0 then
    ngl_set_h(FHandle, FHeight);
  Resized;
end;

procedure TNgControl.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
begin
  Left := ALeft;
  Top := ATop;
  Width := AWidth;
  Height := AHeight;
end;

procedure TNgControl.SetVisible(AValue: Boolean);
begin
  if FVisible = AValue then
    Exit;
  FVisible := AValue;
  if FHandle <> 0 then
    ngl_set_visible(FHandle, Ord(FVisible));
end;

procedure TNgControl.SetEnabled(AValue: Boolean);
begin
  if FEnabled = AValue then
    Exit;
  FEnabled := AValue;
  if FHandle <> 0 then
    ngl_set_enabled(FHandle, Ord(FEnabled));
  EnabledChanged;
end;

procedure TNgControl.SetClickThrough(AValue: Boolean);
begin
  FAutoClickThrough := False;
  if FClickThrough = AValue then
    Exit;
  FClickThrough := AValue;
  if FHandle <> 0 then
    ngl_set_click_through(FHandle, Ord(FClickThrough));
end;

procedure TNgControl.SetOnClick(AValue: TNgNotifyEvent);
begin
  FOnClick := AValue;
  UpdateAutoClickThrough;
end;

procedure TNgControl.SetOnMouseEnter(AValue: TNgNotifyEvent);
begin
  FOnMouseEnter := AValue;
  UpdateAutoClickThrough;
end;

procedure TNgControl.SetOnMouseLeave(AValue: TNgNotifyEvent);
begin
  FOnMouseLeave := AValue;
  UpdateAutoClickThrough;
end;

procedure TNgControl.SetOnMouseDown(AValue: TNgNotifyEvent);
begin
  FOnMouseDown := AValue;
  UpdateAutoClickThrough;
end;

procedure TNgControl.SetOnMouseUp(AValue: TNgNotifyEvent);
begin
  FOnMouseUp := AValue;
  UpdateAutoClickThrough;
end;

procedure TNgControl.BringToFront;
begin
  if FHandle <> 0 then
    ngl_raise(FHandle);
end;

procedure TNgControl.Invalidate;
begin
  // nonogl redraws the whole tree every frame.
end;

procedure TNgControl.DoClick;
begin
  if Assigned(FOnClick) then
    FOnClick(Self);
end;

procedure TNgControl.DoChange;
begin
end;

procedure TNgControl.DoMouseDown;
begin
  if Assigned(FOnMouseDown) then
    FOnMouseDown(Self);
end;

procedure TNgControl.DoMouseUp;
begin
  if Assigned(FOnMouseUp) then
    FOnMouseUp(Self);
end;

procedure TNgControl.DoMouseEnter;
begin
  if Assigned(FOnMouseEnter) then
    FOnMouseEnter(Self);
end;

procedure TNgControl.DoMouseLeave;
begin
  if Assigned(FOnMouseLeave) then
    FOnMouseLeave(Self);
end;

{ ---------- TNgPanel ---------- }

constructor TNgPanel.Create(AParent: TNgControl);
begin
  inherited Create(AParent);
  FColor := $00000000;
  FBorder := False;
  FClipChildren := True;
  FVerticalScroll := True;
  FHorizontalScroll := True;
  FScrollbarWidth := 12;
  FScrollContentWidth := 0;
  FScrollContentHeight := 0;
  if FHandle <> 0 then
  begin
    ngl_set_color(FHandle, FColor);
    ngl_set_border(FHandle, Ord(FBorder));
    ngl_set_clip_children(FHandle, Ord(FClipChildren));
    ngl_set_scroll_v(FHandle, Ord(FVerticalScroll));
    ngl_set_scroll_h(FHandle, Ord(FHorizontalScroll));
    ngl_set_scrollbar_width(FHandle, FScrollbarWidth);
  end;
end;

function TNgPanel.CreateNative(AParentHandle: TnglNode): TnglNode;
begin
  Result := ngl_create_panel(AParentHandle);
end;

procedure TNgPanel.SetColor(AValue: TNgColor);
begin
  if FColor = AValue then
    Exit;
  FColor := AValue;
  if FHandle <> 0 then
    ngl_set_color(FHandle, FColor);
end;

procedure TNgPanel.SetBorder(AValue: Boolean);
begin
  if FBorder = AValue then
    Exit;
  FBorder := AValue;
  if FHandle <> 0 then
    ngl_set_border(FHandle, Ord(FBorder));
end;

procedure TNgPanel.SetClipChildren(AValue: Boolean);
begin
  if FClipChildren = AValue then
    Exit;
  FClipChildren := AValue;
  if FHandle <> 0 then
    ngl_set_clip_children(FHandle, Ord(FClipChildren));
end;

procedure TNgPanel.SetVerticalScroll(AValue: Boolean);
begin
  FVerticalScroll := AValue;
  if FHandle <> 0 then
    ngl_set_scroll_v(FHandle, Ord(AValue));
end;

procedure TNgPanel.SetHorizontalScroll(AValue: Boolean);
begin
  FHorizontalScroll := AValue;
  if FHandle <> 0 then
    ngl_set_scroll_h(FHandle, Ord(AValue));
end;

procedure TNgPanel.SetScrollbarWidth(AValue: Integer);
begin
  FScrollbarWidth := AValue;
  if FHandle <> 0 then
    ngl_set_scrollbar_width(FHandle, AValue);
end;

procedure TNgPanel.SetScrollContentWidth(AValue: Integer);
begin
  FScrollContentWidth := AValue;
  if FHandle <> 0 then
    ngl_set_scroll_content_size(FHandle, FScrollContentWidth, FScrollContentHeight);
end;

procedure TNgPanel.SetScrollContentHeight(AValue: Integer);
begin
  FScrollContentHeight := AValue;
  if FHandle <> 0 then
    ngl_set_scroll_content_size(FHandle, FScrollContentWidth, FScrollContentHeight);
end;

function TNgPanel.GetScrollX: Integer;
begin
  if FHandle <> 0 then Result := ngl_get_scroll_x(FHandle) else Result := 0;
end;

function TNgPanel.GetScrollY: Integer;
begin
  if FHandle <> 0 then Result := ngl_get_scroll_y(FHandle) else Result := 0;
end;

function TNgPanel.GetScrollMaxX: Integer;
begin
  if FHandle <> 0 then Result := ngl_get_scroll_max_x(FHandle) else Result := 0;
end;

function TNgPanel.GetScrollMaxY: Integer;
begin
  if FHandle <> 0 then Result := ngl_get_scroll_max_y(FHandle) else Result := 0;
end;

procedure TNgPanel.ScrollTo(AX, AY: Integer);
begin
  if FHandle <> 0 then
    ngl_set_scroll_pos(FHandle, AX, AY);
end;

procedure TNgPanel.EnsureVisible(AChild: TNgControl);
begin
  if (FHandle <> 0) and (AChild <> nil) and (AChild.Handle <> 0) then
    ngl_scroll_into_view(FHandle, AChild.Handle);
end;

procedure TNgPanel.LoadScrollbarImage(AAxis, APart: Integer;
  const AFileName: string; ANine: Boolean; ALeft, ATop, ARight, ABottom: Integer;
  AScale: Single);
var
  Id: Integer;
  U: UTF8String;
begin
  if (FHandle = 0) or (AFileName = '') or (not FileExists(AFileName)) then
    Exit;
  U := UTF8String(AFileName);
  Id := ngl_load_texture(PAnsiChar(U));
  if Id < 0 then
    Exit;
  if ANine then
    ngl_set_scrollbar_image(FHandle, AAxis, APart, Id, ALeft, ATop, ARight,
      ABottom, AScale)
  else
    ngl_set_scrollbar_image(FHandle, AAxis, APart, Id, 0, 0, 0, 0, 1.0);
end;

{ ---------- TNgForm ---------- }

constructor TNgForm.Create(AParent: TNgControl);
begin
  inherited Create(AParent);
  VerticalScroll := False;
  HorizontalScroll := False;
end;

procedure TNgForm.SetCaption(const AValue: string);
begin
  FCaption := AValue;
end;

procedure TNgForm.HandleKey(AKey, AShift: Integer);
var
  Key: Word;
  Shift: TShiftState;
begin
  if not Assigned(FOnKeyDown) then
    Exit;
  Key := Word(AKey and $FFFF);
  Shift := [];
  if (AShift and 1) <> 0 then
    Include(Shift, ssShift);
  if (AShift and 2) <> 0 then
    Include(Shift, ssCtrl);
  if (AShift and 4) <> 0 then
    Include(Shift, ssAlt);
  FOnKeyDown(Self, Key, Shift);
end;

procedure TNgForm.DoClose;
begin
  if Assigned(FOnClose) then
    FOnClose(Self);
end;

procedure TNgForm.Close;
begin
  if TNgApplication.Current <> nil then
    TNgApplication.Current.Quit;
end;

{ ---------- TNgLabel ---------- }

constructor TNgLabel.Create(AParent: TNgControl);
begin
  FFontName := 'Segoe UI';
  FFontSize := 16;
  FFontColor := $E6EAF0FF;
  FHAlign := haLeft;
  FVAlign := vaCenter;
  inherited Create(AParent);
  SetAutoClickThrough(True);
  if FHandle <> 0 then
  begin
    ngl_set_transparent(FHandle, 1);
    ngl_set_autosize(FHandle, 0);
    ngl_set_autowrap(FHandle, 0);
    SetFontName(FFontName);
    SetFontSize(FFontSize);
    SetFontColor(FFontColor);
    SetHAlign(FHAlign);
    SetVAlign(FVAlign);
  end;
end;

function TNgLabel.CreateNative(AParentHandle: TnglNode): TnglNode;
begin
  Result := ngl_create_label(AParentHandle);
end;

procedure TNgLabel.SetCaption(const AValue: string);
begin
  FCaption := AValue;
  SetNativeText(FHandle, FCaption);
end;

procedure TNgLabel.SetFontName(const AValue: string);
begin
  FFontName := AValue;
  SetNativeFontName(FHandle, FFontName);
end;

procedure TNgLabel.SetFontSize(AValue: Integer);
begin
  FFontSize := AValue;
  if FHandle <> 0 then
    ngl_set_font_height(FHandle, Max(1, FFontSize + 2));
end;

procedure TNgLabel.SetFontColor(AValue: TNgColor);
begin
  FFontColor := AValue;
  if FHandle <> 0 then
    ngl_set_font_color(FHandle, FFontColor);
end;

procedure TNgLabel.SetBold(AValue: Boolean);
begin
  FBold := AValue;
  if FHandle <> 0 then
    ngl_set_font_style(FHandle, Ord(FBold));
end;

procedure TNgLabel.SetHAlign(AValue: TNgHAlign);
begin
  FHAlign := AValue;
  if FHandle <> 0 then
    ngl_set_text_align(FHandle, Ord(FHAlign));
end;

procedure TNgLabel.SetVAlign(AValue: TNgVAlign);
begin
  FVAlign := AValue;
  if FHandle <> 0 then
    ngl_set_text_layout(FHandle, Ord(FVAlign));
end;

{ ---------- TNgImage ---------- }

constructor TNgImage.Create(AParent: TNgControl);
begin
  FTextureId := -1;
  FStretch := True;
  FNine := False;
  inherited Create(AParent);
  SetAutoClickThrough(True);
  if FHandle <> 0 then
    ngl_set_stretch(FHandle, 1);
end;

function TNgImage.CreateNative(AParentHandle: TnglNode): TnglNode;
begin
  Result := ngl_create_picture(AParentHandle);
end;

procedure TNgImage.SetTextureId(AId: Integer);
begin
  FTextureId := AId;
  if FHandle <> 0 then
  begin
    if AId >= 0 then
      ngl_set_image(FHandle, LongWord(AId))
    else
      ngl_set_image(FHandle, 0);
  end;
end;

procedure TNgImage.LoadAsset(const AFileName: string);
var
  Id: Integer;
begin
  if (AFileName = '') or (not FileExists(AFileName)) then
  begin
    SetTextureId(-1);
    Exit;
  end;
  Id := FApp.LoadTexture(AFileName);
  SetTextureId(Id);
end;

procedure TNgImage.ApplyImage;
var
  Scale: Single;
begin
  if FHandle = 0 then
    Exit;
  ngl_set_stretch(FHandle, Ord(FStretch));
  if FNine and (FOrigW > 0) and (FTextureId >= 0) then
  begin
    if FDesignW > 0 then
      Scale := FDesignW / FOrigW
    else
      Scale := 1.0;
    ngl_set_nine_slice(FHandle, FSliceLeft, FSliceTop, FSliceRight,
      FSliceBottom, Scale);
  end
  else
    ngl_set_nine_slice(FHandle, 0, 0, 0, 0, 1.0);
end;

procedure TNgImage.Configure(AStretch, ANine: Boolean;
  ALeft, ATop, ARight, ABottom, ADesignW, ADesignH, AOrigW, AOrigH: Integer);
begin
  FStretch := AStretch;
  FNine := ANine;
  FSliceLeft := ALeft;
  FSliceTop := ATop;
  FSliceRight := ARight;
  FSliceBottom := ABottom;
  FDesignW := ADesignW;
  FDesignH := ADesignH;
  FOrigW := AOrigW;
  FOrigH := AOrigH;
  ApplyImage;
end;

{ ---------- TNgShape ---------- }

function ShapeToNative(const AShape: string): Integer;
begin
  if AShape = 'ellipse' then Result := NGL_SHAPE_ELLIPSE
  else if AShape = 'round' then Result := NGL_SHAPE_ROUND_RECT
  else if AShape = 'tria-up' then Result := NGL_SHAPE_TRIA_UP
  else if AShape = 'tria-down' then Result := NGL_SHAPE_TRIA_DOWN
  else if AShape = 'tria-left' then Result := NGL_SHAPE_TRIA_LEFT
  else if AShape = 'tria-right' then Result := NGL_SHAPE_TRIA_RIGHT
  else if AShape = 'diamond' then Result := NGL_SHAPE_DIAMOND
  else Result := NGL_SHAPE_RECT;
end;

constructor TNgShape.Create(AParent: TNgControl; const AShape: string);
begin
  FShapeKind := AShape;
  FFillColor := $4C8DFFFF;
  FPenColor := $00000000;
  FPenWidth := 0;
  inherited Create(AParent);
  SetAutoClickThrough(True);
  if FHandle <> 0 then
  begin
    ngl_set_brushcolor(FHandle, FFillColor);
    ngl_set_pencolor(FHandle, FPenColor);
    ngl_set_pen_none(FHandle, 1);
  end;
end;

function TNgShape.CreateNative(AParentHandle: TnglNode): TnglNode;
begin
  Result := ngl_create_shape(AParentHandle, ShapeToNative(FShapeKind));
end;

procedure TNgShape.SetFillColor(AValue: TNgColor);
begin
  FFillColor := AValue;
  if FHandle <> 0 then
    ngl_set_brushcolor(FHandle, FFillColor);
end;

procedure TNgShape.SetPenColor(AValue: TNgColor);
begin
  FPenColor := AValue;
  if FHandle <> 0 then
    ngl_set_pencolor(FHandle, FPenColor);
end;

procedure TNgShape.SetPenWidth(AValue: Integer);
begin
  FPenWidth := AValue;
  if FHandle <> 0 then
  begin
    ngl_set_pen_width(FHandle, FPenWidth);
    ngl_set_pen_none(FHandle, Ord(FPenWidth <= 0));
  end;
end;

{ ---------- TNgEdit ---------- }

constructor TNgEdit.Create(AParent: TNgControl);
begin
  FFontName := 'Segoe UI';
  FFontSize := 16;
  FFontColor := $E6EAF0FF;
  FBorder := True;
  FPassword := False;
  inherited Create(AParent);
  if FHandle <> 0 then
  begin
    ngl_set_autosize(FHandle, 0);
    ngl_set_color(FHandle, $11151BFF);
    ngl_set_border(FHandle, 1);
    SetFontName(FFontName);
    SetFontSize(FFontSize);
    SetFontColor(FFontColor);
  end;
end;

function TNgEdit.CreateNative(AParentHandle: TnglNode): TnglNode;
begin
  Result := ngl_create_edit(AParentHandle);
end;

procedure TNgEdit.SetText(const AValue: string);
begin
  SetNativeText(FHandle, AValue);
end;

function TNgEdit.GetText: string;
begin
  if FHandle = 0 then
    Exit('');
  Result := AnsiString(ngl_get_text(FHandle));
end;

procedure TNgEdit.SetBackgroundColor(AValue: TNgColor);
begin
  if FHandle <> 0 then
    ngl_set_color(FHandle, AValue);
end;

procedure TNgEdit.SetFontName(const AValue: string);
begin
  FFontName := AValue;
  SetNativeFontName(FHandle, FFontName);
end;

procedure TNgEdit.SetFontSize(AValue: Integer);
begin
  FFontSize := AValue;
  if FHandle <> 0 then
    ngl_set_font_height(FHandle, Max(1, FFontSize + 2));
end;

procedure TNgEdit.SetFontColor(AValue: TNgColor);
begin
  FFontColor := AValue;
  if FHandle <> 0 then
    ngl_set_font_color(FHandle, FFontColor);
end;

procedure TNgEdit.SetBorder(AValue: Boolean);
begin
  FBorder := AValue;
  if FHandle <> 0 then
    ngl_set_border(FHandle, Ord(FBorder));
end;

procedure TNgEdit.SetPassword(AValue: Boolean);
begin
  FPassword := AValue;
  if FHandle <> 0 then
  begin
    if FPassword then
      ngl_set_password_char(FHandle, 42)
    else
      ngl_set_password_char(FHandle, 0);
  end;
end;

procedure TNgEdit.SetOnChange(AValue: TNgNotifyEvent);
begin
  FOnChange := AValue;
end;

procedure TNgEdit.DoChange;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TNgEdit.SetFocus;
begin
  if FHandle <> 0 then
    ngl_set_focus(FHandle);
end;

function TNgEdit.Focused: Boolean;
begin
  Result := (FHandle <> 0) and (ngl_get_focus = FHandle);
end;

{ ---------- TNgButton ---------- }

constructor TNgButton.Create(AParent: TNgControl);
var
  S: TNgButtonState;
begin
  FCaption := '';
  FFontName := 'Segoe UI';
  FFontSize := 16;
  FFontColor := $FFFFFFFF;
  FPressed := False;
  FMouseDown := False;
  for S := Low(TNgButtonState) to High(TNgButtonState) do
  begin
    FAssets[S].FileName := '';
    FAssets[S].TextureId := -1;
    FAssets[S].HasAsset := False;
    FAssets[S].Nine := False;
    FAssets[S].SliceLeft := 0;
    FAssets[S].SliceTop := 0;
    FAssets[S].SliceRight := 0;
    FAssets[S].SliceBottom := 0;
    FAssets[S].DesignW := 0;
    FAssets[S].DesignH := 0;
    FAssets[S].OrigW := 0;
    FAssets[S].OrigH := 0;
  end;
  inherited Create(AParent);
  FColor := $3A63B0FF;
  if FHandle <> 0 then
    ngl_set_color(FHandle, FColor);
  FImage := TNgImage.Create(Self);
  FLabel := TNgLabel.Create(Self);
  FLabel.HAlign := haCenter;
  FLabel.VAlign := vaCenter;
  FLabel.FontName := FFontName;
  FLabel.FontSize := FFontSize;
  FLabel.FontColor := FFontColor;
  LayoutChildren;
  UpdateVisual;
end;

destructor TNgButton.Destroy;
begin
  FImage := nil;
  FLabel := nil;
  inherited Destroy;
end;

procedure TNgButton.Resized;
begin
  inherited Resized;
  LayoutChildren;
end;

procedure TNgButton.EnabledChanged;
begin
  inherited EnabledChanged;
  UpdateVisual;
end;

procedure TNgButton.LayoutChildren;
begin
  if (FImage = nil) or (FLabel = nil) then
    Exit;
  FImage.SetBounds(0, 0, Width, Height);
  FLabel.SetBounds(0, 0, Width, Height);
end;

function TNgButton.SelectedState: TNgButtonState;
begin
  Result := bsNormal;
  if (not Enabled) and FAssets[bsDisabled].HasAsset then
    Result := bsDisabled
  else if (FPressed or FMouseDown) and FAssets[bsPressed].HasAsset then
    Result := bsPressed;
  if (Result <> bsNormal) and (not FAssets[Result].HasAsset) then
    Result := bsNormal;
end;

procedure TNgButton.UpdateVisual;
var
  S: TNgButtonState;
  A: TButtonAsset;
begin
  if (FImage = nil) or (FLabel = nil) then
    Exit;
  S := SelectedState;
  A := FAssets[S];
  if A.HasAsset and (A.TextureId >= 0) then
  begin
    FImage.SetTextureId(A.TextureId);
    FImage.Configure(True, A.Nine, A.SliceLeft, A.SliceTop, A.SliceRight,
      A.SliceBottom, A.DesignW, A.DesignH, A.OrigW, A.OrigH);
    FImage.Visible := True;
  end
  else
    FImage.Visible := False;
  FLabel.Caption := FCaption;
  FLabel.FontName := FFontName;
  FLabel.FontSize := FFontSize;
  FLabel.FontColor := FFontColor;
  FLabel.Bold := FBold;
end;

procedure TNgButton.LoadAsset(AState: TNgButtonState; const AFileName: string);
var
  Id: Integer;
begin
  FAssets[AState].FileName := AFileName;
  if (AFileName = '') or (not FileExists(AFileName)) then
  begin
    FAssets[AState].HasAsset := False;
    FAssets[AState].TextureId := -1;
  end
  else
  begin
    Id := FApp.LoadTexture(AFileName);
    FAssets[AState].TextureId := Id;
    FAssets[AState].HasAsset := Id >= 0;
  end;
  UpdateVisual;
end;

procedure TNgButton.ConfigureAsset(AState: TNgButtonState; ANine: Boolean;
  ALeft, ATop, ARight, ABottom, ADesignW, ADesignH, AOrigW, AOrigH: Integer);
begin
  FAssets[AState].Nine := ANine;
  FAssets[AState].SliceLeft := ALeft;
  FAssets[AState].SliceTop := ATop;
  FAssets[AState].SliceRight := ARight;
  FAssets[AState].SliceBottom := ABottom;
  FAssets[AState].DesignW := ADesignW;
  FAssets[AState].DesignH := ADesignH;
  FAssets[AState].OrigW := AOrigW;
  FAssets[AState].OrigH := AOrigH;
  UpdateVisual;
end;

procedure TNgButton.SetCaption(const AValue: string);
begin
  FCaption := AValue;
  UpdateVisual;
end;

procedure TNgButton.SetFontName(const AValue: string);
begin
  FFontName := AValue;
  UpdateVisual;
end;

procedure TNgButton.SetFontSize(AValue: Integer);
begin
  FFontSize := AValue;
  UpdateVisual;
end;

procedure TNgButton.SetFontColor(AValue: TNgColor);
begin
  FFontColor := AValue;
  UpdateVisual;
end;

procedure TNgButton.SetBold(AValue: Boolean);
begin
  FBold := AValue;
  UpdateVisual;
end;

procedure TNgButton.SetPressed(AValue: Boolean);
begin
  if FPressed = AValue then
    Exit;
  FPressed := AValue;
  UpdateVisual;
end;

procedure TNgButton.DoMouseDown;
begin
  inherited DoMouseDown;
  if Enabled and (not FMouseDown) then
  begin
    FMouseDown := True;
    UpdateVisual;
  end;
end;

procedure TNgButton.DoMouseUp;
begin
  inherited DoMouseUp;
  if FMouseDown then
  begin
    FMouseDown := False;
    UpdateVisual;
  end;
end;

procedure TNgButton.DoMouseLeave;
begin
  inherited DoMouseLeave;
  if FMouseDown then
  begin
    FMouseDown := False;
    UpdateVisual;
  end;
end;

{ ---------- TNgTimer ---------- }

constructor TNgTimer.Create;
begin
  inherited Create;
  FApp := TNgApplication.Current;
  FInterval := 16;
  FEnabled := False;
  FOnTimer := nil;
  FNextTick := 0;
  if FApp <> nil then
    FApp.RegisterTimer(Self);
end;

destructor TNgTimer.Destroy;
begin
  if FApp <> nil then
    FApp.UnregisterTimer(Self);
  inherited Destroy;
end;

procedure TNgTimer.SetInterval(AValue: Integer);
begin
  if AValue < 1 then
    AValue := 1;
  FInterval := AValue;
  if FEnabled then
    FNextTick := QpcNow + MsToQpc(FInterval);
end;

procedure TNgTimer.SetEnabled(AValue: Boolean);
begin
  FEnabled := AValue;
  if FEnabled then
    FNextTick := QpcNow + MsToQpc(FInterval)
  else
    FNextTick := 0;
end;

procedure TNgTimer.SetOnTimer(AValue: TNgNotifyEvent);
begin
  FOnTimer := AValue;
end;

{ ---------- TNgApplication ---------- }

constructor TNgApplication.Create;
begin
  inherited Create;
  FCurrent := Self;
  FControls := TList.Create;
  FTimers := TList.Create;
  FTextures := TStringList.Create;
  FTextures.CaseSensitive := True;
  FWindow := 0;
  FInitialized := False;
  FShown := False;
  FActiveForm := nil;
end;

destructor TNgApplication.Destroy;
var
  I: Integer;
begin
  if FInitialized then
  begin
    for I := 0 to FTextures.Count - 1 do
      ngl_free_texture(Integer(PtrInt(FTextures.Objects[I])));
  end;
  FTextures.Free;
  FTimers.Free;
  FControls.Free;
  if FCurrent = Self then
    FCurrent := nil;
  inherited Destroy;
end;

class function TNgApplication.Current: TNgApplication;
begin
  Result := FCurrent;
end;

function TNgApplication.GetWindowNode: TnglNode;
begin
  Result := FWindow;
end;

function TNgApplication.Initialize(const ATitle: string; AWidth, AHeight: Integer;
  AFullScreen: Boolean; AMinW, AMinH: Integer): Boolean;
var
  U: UTF8String;
  Rc: Int32;
begin
  Result := False;
  if FInitialized then
    Exit(True);
  if AMinW <= 0 then
    AMinW := AWidth;
  if AMinH <= 0 then
    AMinH := AHeight;
  if AFullScreen then
    Rc := ngl_app_init
  else
  begin
    U := ATitle;
    Rc := ngl_app_init_windowed(PAnsiChar(U), AWidth, AHeight, AMinW, AMinH);
  end;
  if Rc <> 0 then
    Exit(False);
  FWindow := ngl_create_window;
  if FWindow = 0 then
    Exit(False);
  FInitialized := True;
  Result := True;
end;

procedure TNgApplication.RegisterControl(AControl: TNgControl);
begin
  FControls.Add(AControl);
end;

procedure TNgApplication.UnregisterControl(AControl: TNgControl);
var
  I: Integer;
begin
  if FControls = nil then
    Exit;
  I := FControls.IndexOf(AControl);
  if I >= 0 then
    FControls.Delete(I);
end;

procedure TNgApplication.RegisterTimer(ATimer: TNgTimer);
begin
  FTimers.Add(ATimer);
end;

procedure TNgApplication.UnregisterTimer(ATimer: TNgTimer);
var
  I: Integer;
begin
  if FTimers = nil then
    Exit;
  I := FTimers.IndexOf(ATimer);
  if I >= 0 then
    FTimers.Delete(I);
end;

function TNgApplication.ControlByHandle(AHandle: TnglNode): TNgControl;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to FControls.Count - 1 do
    if TNgControl(FControls[I]).Handle = AHandle then
      Exit(TNgControl(FControls[I]));
end;

procedure TNgApplication.TickTimers;
var
  I: Integer;
  T: TNgTimer;
  NowTick: QWord;
begin
  if FTimers.Count = 0 then
    Exit;
  NowTick := QpcNow;
  for I := 0 to FTimers.Count - 1 do
  begin
    if I >= FTimers.Count then
      Break;
    T := TNgTimer(FTimers[I]);
    if T.FEnabled and (NowTick >= T.FNextTick) then
    begin
      T.FNextTick := NowTick + MsToQpc(T.FInterval);
      if Assigned(T.FOnTimer) then
        T.FOnTimer(T);
    end;
  end;
end;

procedure TNgApplication.DispatchEvents;
var
  Ev: TnglEvent;
  C: TNgControl;
begin
  while ngl_poll_event(@Ev) <> 0 do
  begin
    case Ev.Typ of
      NGL_EVT_CLOSE_REQUEST:
        begin
          if FActiveForm <> nil then
            FActiveForm.DoClose;
          ngl_quit;
        end;
      NGL_EVT_KEYBOARD:
        begin
          if (Ev.Down <> 0) and (FActiveForm <> nil) then
            FActiveForm.HandleKey(Ev.Key, Ev.Shift);
        end;
      NGL_EVT_CLICK:
        begin
          C := ControlByHandle(Ev.Node);
          if C <> nil then
            C.DoClick;
        end;
      NGL_EVT_CHANGE:
        begin
          C := ControlByHandle(Ev.Node);
          if C <> nil then
            C.DoChange;
        end;
      NGL_EVT_MOUSE_BUTTON:
        begin
          C := ControlByHandle(Ev.Node);
          if C <> nil then
          begin
            if Ev.Down <> 0 then
              C.DoMouseDown
            else
              C.DoMouseUp;
          end;
        end;
      NGL_EVT_MOUSE_BORDER:
        begin
          C := ControlByHandle(Ev.Node);
          if C <> nil then
          begin
            if Ev.Down <> 0 then
              C.DoMouseEnter
            else
              C.DoMouseLeave;
          end;
        end;
    end;
  end;
end;

function TNgApplication.LoadTexture(const AFileName: string): Integer;
var
  U: UTF8String;
  Idx: Integer;
begin
  Result := -1;
  if (not FInitialized) or (AFileName = '') then
    Exit;
  Idx := FTextures.IndexOf(AFileName);
  if Idx >= 0 then
    Exit(Integer(PtrInt(FTextures.Objects[Idx])));
  U := AFileName;
  Result := ngl_load_texture(PAnsiChar(U));
  if Result >= 0 then
    FTextures.AddObject(AFileName, TObject(PtrInt(Result)));
end;

function TNgApplication.CapturePng(const AFileName: string): Boolean;
var
  U: UTF8String;
begin
  Result := False;
  if (not FInitialized) or (AFileName = '') then
    Exit;
  U := AFileName;
  Result := ngl_capture_png(PAnsiChar(U)) <> 0;
end;

procedure TNgApplication.SetCaretEnabled(AEnabled: Boolean);
begin
  ngl_set_caret_enabled(Ord(AEnabled));
end;

procedure TNgApplication.Quit;
begin
  ngl_quit;
end;

procedure TNgApplication.Run(AForm: TNgForm);
var
  FrameStart, Spent: QWord;
begin
  FActiveForm := AForm;
  if (FWindow <> 0) and (not FShown) then
  begin
    ngl_show_window(FWindow);
    FShown := True;
  end;
  while ngl_quitting = 0 do
  begin
    FrameStart := GetTickCount64;
    TickTimers;
    ngl_process;
    DispatchEvents;
    if ngl_quitting <> 0 then
      Break;
    Spent := GetTickCount64 - FrameStart;
    // ngl_process swaps with vsync; keep the loop responsive without adding
    // a full timer tick of delay on top of the presentation interval.
    if Spent = 0 then
      Sleep(0);
  end;
end;

end.
