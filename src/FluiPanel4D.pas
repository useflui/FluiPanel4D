unit FluiPanel4D;

interface

uses
  System.SysUtils, System.Classes, System.Types, System.Math, System.UITypes,
  Vcl.Controls, Vcl.ExtCtrls, Vcl.Graphics, Vcl.Themes,
  Winapi.Windows, Winapi.Messages, Winapi.GDIPOBJ, Winapi.GDIPAPI;

const
  WM_FLUI_MOTION_CONFIG = WM_USER + 751;

type
  TFluiGradientDirection = (gdVertical, gdHorizontal, gdForwardDiagonal,
    gdBackwardDiagonal);

  TFluiCorner = (cpTopLeft, cpTopRight, cpBottomRight, cpBottomLeft);
  TFluiCorners = set of TFluiCorner;

  TFluiBorderDashStyle = (bdsSolid, bdsDash, bdsDot, bdsDashDot);

  TFluiAccentBarPosition = (abpTop, abpLeft, abpBottom, abpRight);

  TFluiPanelBeamTrigger = (pbtAlways, pbtOnHover, pbtOnClick);

  TFluiPanelMotion = class(TPersistent)
  private
    FOwner: TPersistent;
    FEnabled: Boolean;
    FBorderBeamEnabled: Boolean;
    FBorderBeamTrigger: TFluiPanelBeamTrigger;
    FBorderBeamColorStart: TColor;
    FBorderBeamColorEnd: TColor;
    FBorderBeamWidth: Single;
    FBorderBeamLength: Single;
    FBorderBeamDurationMs: Integer;
    FHoverSpotlight: Boolean;
    FSpotlightColor: TColor;
    FSpotlightAlpha: Byte;
    FClickRipple: Boolean;
    FRippleColor: TColor;
    FOnChange: TNotifyEvent;
    procedure SetEnabled(const Value: Boolean);
    procedure SetBorderBeamEnabled(const Value: Boolean);
    procedure SetBorderBeamTrigger(const Value: TFluiPanelBeamTrigger);
    procedure SetBorderBeamColorStart(const Value: TColor);
    procedure SetBorderBeamColorEnd(const Value: TColor);
    procedure SetBorderBeamWidth(const Value: Single);
    function IsBorderBeamWidthStored: Boolean;
    procedure SetBorderBeamLength(const Value: Single);
    function IsBorderBeamLengthStored: Boolean;
    procedure SetBorderBeamDurationMs(const Value: Integer);
    procedure SetHoverSpotlight(const Value: Boolean);
    procedure SetSpotlightColor(const Value: TColor);
    procedure SetSpotlightAlpha(const Value: Byte);
    procedure SetClickRipple(const Value: Boolean);
    procedure SetRippleColor(const Value: TColor);
    procedure Changed;
  protected
    function GetOwner: TPersistent; override;
  public
    constructor Create(AOwner: TPersistent);
    procedure Assign(Source: TPersistent); override;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  published
    property Enabled: Boolean read FEnabled write SetEnabled default True;
    property BorderBeamEnabled: Boolean read FBorderBeamEnabled write SetBorderBeamEnabled default False;
    property BorderBeamTrigger: TFluiPanelBeamTrigger read FBorderBeamTrigger write SetBorderBeamTrigger default pbtOnHover;
    property BorderBeamColorStart: TColor read FBorderBeamColorStart write SetBorderBeamColorStart default $00EB6325;
    property BorderBeamColorEnd: TColor read FBorderBeamColorEnd write SetBorderBeamColorEnd default $00ED3A7C;
    property BorderBeamWidth: Single read FBorderBeamWidth write SetBorderBeamWidth stored IsBorderBeamWidthStored;
    property BorderBeamLength: Single read FBorderBeamLength write SetBorderBeamLength stored IsBorderBeamLengthStored;
    property BorderBeamDurationMs: Integer read FBorderBeamDurationMs write SetBorderBeamDurationMs default 2600;
    property HoverSpotlight: Boolean read FHoverSpotlight write SetHoverSpotlight default False;
    property SpotlightColor: TColor read FSpotlightColor write SetSpotlightColor default $00EB6325;
    property SpotlightAlpha: Byte read FSpotlightAlpha write SetSpotlightAlpha default 36;
    property ClickRipple: Boolean read FClickRipple write SetClickRipple default False;
    property RippleColor: TColor read FRippleColor write SetRippleColor default $00EB6325;
  end;

  TFluiPanel = class(TCustomPanel)
  private
    FRounding: Integer;
    FBorderColor: TColor;
    FBorderWidth: Single;
    FBorderDashStyle: TFluiBorderDashStyle;
    FBackgroundAlpha: Byte;
    FGradientColorStart: TColor;
    FGradientColorEnd: TColor;
    FGradientDirection: TFluiGradientDirection;
    FEnableGradient: Boolean;
    FEnableBorderGradient: Boolean;
    FBorderGradientColorStart: TColor;
    FBorderGradientColorEnd: TColor;
    FCorners: TFluiCorners;
    FWordWrap: Boolean;

    // Hover / Interactive Card
    FHoverEnabled: Boolean;
    FHoverColor: TColor;
    FHoverBorderColor: TColor;
    FHoverElevation: Boolean;
    FIsHovered: Boolean;

    // Accent Bar
    FAccentBarEnabled: Boolean;
    FAccentBarColor: TColor;
    FAccentBarSize: Integer;
    FAccentBarPosition: TFluiAccentBarPosition;

    // Drop Shadow
    FDropShadowEnabled: Boolean;
    FDropShadowColor: TColor;
    FDropShadowBlur: Integer;
    FDropShadowOffsetX: Integer;
    FDropShadowOffsetY: Integer;
    FDropShadowAlpha: Byte;

    // Inner Shadow
    FInnerShadowEnabled: Boolean;
    FInnerShadowColor: TColor;
    FInnerShadowBlur: Integer;
    FInnerShadowOffsetX: Integer;
    FInnerShadowOffsetY: Integer;
    FInnerShadowAlpha: Byte;

    // Motion & BorderBeam
    FMotion: TFluiPanelMotion;
    FMotionTimer: TTimer;
    FLastMotionTick: Cardinal;
    FBeamPhase: Single;
    FClickBeamActive: Boolean;
    FClickBeamStartTick: Cardinal;
    FMousePos: TPoint;
    FHasMousePos: Boolean;
    FRippleActive: Boolean;
    FRippleStartTick: Cardinal;
    FRippleOrigin: TGPPointF;

    procedure SetRounding(const Value: Integer);
    procedure SetBorderColor(const Value: TColor);
    procedure SetBorderWidth(const Value: Single);
    procedure SetBorderDashStyle(const Value: TFluiBorderDashStyle);
    procedure SetBackgroundAlpha(const Value: Byte);
    procedure SetGradientColorStart(const Value: TColor);
    procedure SetGradientColorEnd(const Value: TColor);
    procedure SetGradientDirection(const Value: TFluiGradientDirection);
    procedure SetEnableGradient(const Value: Boolean);
    procedure SetEnableBorderGradient(const Value: Boolean);
    procedure SetBorderGradientColorStart(const Value: TColor);
    procedure SetBorderGradientColorEnd(const Value: TColor);
    procedure SetCorners(const Value: TFluiCorners);
    procedure SetWordWrap(const Value: Boolean);

    procedure SetHoverEnabled(const Value: Boolean);
    procedure SetHoverColor(const Value: TColor);
    procedure SetHoverBorderColor(const Value: TColor);
    procedure SetHoverElevation(const Value: Boolean);

    procedure SetAccentBarEnabled(const Value: Boolean);
    procedure SetAccentBarColor(const Value: TColor);
    procedure SetAccentBarSize(const Value: Integer);
    procedure SetAccentBarPosition(const Value: TFluiAccentBarPosition);

    procedure SetDropShadowEnabled(const Value: Boolean);
    procedure SetDropShadowColor(const Value: TColor);
    procedure SetDropShadowBlur(const Value: Integer);
    procedure SetDropShadowOffsetX(const Value: Integer);
    procedure SetDropShadowOffsetY(const Value: Integer);
    procedure SetDropShadowAlpha(const Value: Byte);

    procedure SetInnerShadowEnabled(const Value: Boolean);
    procedure SetInnerShadowColor(const Value: TColor);
    procedure SetInnerShadowBlur(const Value: Integer);
    procedure SetInnerShadowOffsetX(const Value: Integer);
    procedure SetInnerShadowOffsetY(const Value: Integer);
    procedure SetInnerShadowAlpha(const Value: Byte);
    procedure SetMotion(const Value: TFluiPanelMotion);
    procedure MotionChanged(Sender: TObject);

    function NeedsHoverTracking: Boolean;
    function IsBorderBeamRunning: Boolean;
    procedure EnsureMotionTimer;
    procedure UpdateMotionTimer;
    procedure MotionTimerTick(Sender: TObject);
    function LerpGPColor(AColorA, AColorB: TColor; AT: Single; AAlpha: Byte): TGPColor;
    function PointOnPanelPath(const ARect: TGPRectF; ARadius, AFraction: Single): TGPPointF;
    procedure DrawMotionEffects(AGraphics: TGPGraphics; AClipPath: TGPGraphicsPath;
      const APathRect: TGPRectF);
    procedure DrawBorderBeam(AGraphics: TGPGraphics; const APathRect: TGPRectF;
      ARadius: Single);

    function ColorToGPColor(AColor: TColor; AAlpha: Byte = 255): TGPColor;
    function GetParentSurfaceColor: TColor;
    procedure CalcShadowMargins(out ALeft, ATop, ARight, ABottom: Integer);
    procedure BuildPath(APath: TGPGraphicsPath; ARect: TGPRectF; ARadius: Single);
    procedure DrawSoftDropShadow(AGraphics: TGPGraphics; const ACardRect: TGPRectF;
      ARadius: Single; ABlur, AOffsetX, AOffsetY: Integer; AAlpha: Byte);
    procedure DrawAccentBar(AGraphics: TGPGraphics; const APathRect: TGPRectF);
  protected
    procedure Loaded; override;
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure CMTextChanged(var Message: TMessage); message CM_TEXTCHANGED;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMFluiMotionConfig(var Message: TMessage); message WM_FLUI_MOTION_CONFIG;
    procedure AdjustClientRect(var Rect: TRect); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property IsHovered: Boolean read FIsHovered;
  published
    property Rounding: Integer read FRounding write SetRounding default 10;
    property Corners: TFluiCorners read FCorners write SetCorners
      default [cpTopLeft, cpTopRight, cpBottomRight, cpBottomLeft];
    property BorderColor: TColor read FBorderColor write SetBorderColor default clNone;
    property BorderWidth: Single read FBorderWidth write SetBorderWidth;
    property BorderDashStyle: TFluiBorderDashStyle read FBorderDashStyle
      write SetBorderDashStyle default bdsSolid;
    property BackgroundAlpha: Byte read FBackgroundAlpha write SetBackgroundAlpha default 255;
    property WordWrap: Boolean read FWordWrap write SetWordWrap default False;

    property EnableGradient: Boolean read FEnableGradient write SetEnableGradient default False;
    property GradientColorStart: TColor read FGradientColorStart write SetGradientColorStart default clWhite;
    property GradientColorEnd: TColor read FGradientColorEnd write SetGradientColorEnd default clSilver;
    property GradientDirection: TFluiGradientDirection read FGradientDirection
      write SetGradientDirection default gdVertical;

    property EnableBorderGradient: Boolean read FEnableBorderGradient
      write SetEnableBorderGradient default False;
    property BorderGradientColorStart: TColor read FBorderGradientColorStart
      write SetBorderGradientColorStart default clGray;
    property BorderGradientColorEnd: TColor read FBorderGradientColorEnd
      write SetBorderGradientColorEnd default clBlack;

    // Hover / Interactive Properties
    property HoverEnabled: Boolean read FHoverEnabled write SetHoverEnabled default False;
    property HoverColor: TColor read FHoverColor write SetHoverColor default clNone;
    property HoverBorderColor: TColor read FHoverBorderColor write SetHoverBorderColor default clNone;
    property HoverElevation: Boolean read FHoverElevation write SetHoverElevation default False;

    // Accent Bar Properties
    property AccentBarEnabled: Boolean read FAccentBarEnabled write SetAccentBarEnabled default False;
    property AccentBarColor: TColor read FAccentBarColor write SetAccentBarColor default $00EB6325;
    property AccentBarSize: Integer read FAccentBarSize write SetAccentBarSize default 4;
    property AccentBarPosition: TFluiAccentBarPosition read FAccentBarPosition
      write SetAccentBarPosition default abpTop;

    // Drop Shadow Properties
    property DropShadowEnabled: Boolean read FDropShadowEnabled write SetDropShadowEnabled default False;
    property DropShadowColor: TColor read FDropShadowColor write SetDropShadowColor default clBlack;
    property DropShadowBlur: Integer read FDropShadowBlur write SetDropShadowBlur default 10;
    property DropShadowOffsetX: Integer read FDropShadowOffsetX write SetDropShadowOffsetX default 0;
    property DropShadowOffsetY: Integer read FDropShadowOffsetY write SetDropShadowOffsetY default 5;
    property DropShadowAlpha: Byte read FDropShadowAlpha write SetDropShadowAlpha default 150;

    // Inner Shadow Properties
    property InnerShadowEnabled: Boolean read FInnerShadowEnabled write SetInnerShadowEnabled default False;
    property InnerShadowColor: TColor read FInnerShadowColor write SetInnerShadowColor default clBlack;
    property InnerShadowBlur: Integer read FInnerShadowBlur write SetInnerShadowBlur default 5;
    property InnerShadowOffsetX: Integer read FInnerShadowOffsetX write SetInnerShadowOffsetX default 0;
    property InnerShadowOffsetY: Integer read FInnerShadowOffsetY write SetInnerShadowOffsetY default 2;
    property InnerShadowAlpha: Byte read FInnerShadowAlpha write SetInnerShadowAlpha default 100;

    // Motion & BorderBeam Properties
    property Motion: TFluiPanelMotion read FMotion write SetMotion;

    property Align;
    property Alignment;
    property Anchors;
    property AutoSize;
    property BevelEdges;
    property BevelInner;
    property BevelKind;
    property BevelOuter;
    property BevelWidth;
    property BiDiMode;
    property BorderStyle;
    property Caption;
    property Color;
    property Constraints;
    property Ctl3D;
    property Cursor;
    property UseDockManager default True;
    property DockSite;
    property DoubleBuffered;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property FullRepaint;
    property Font;
    property Locked;
    property Padding;
    property ParentBiDiMode;
    property ParentBackground;
    property ParentColor;
    property ParentCtl3D;
    property ParentDoubleBuffered;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowCaption;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Touch;
    property VerticalAlignment;
    property Visible;
    property StyleElements;
    property OnAlignInsertBefore;
    property OnAlignPosition;
    property OnCanResize;
    property OnClick;
    property OnConstrainedResize;
    property OnContextPopup;
    property OnDockDrop;
    property OnDockOver;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnGesture;
    property OnGetSiteInfo;
    property OnMouseActivate;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
    property OnStartDock;
    property OnStartDrag;
    property OnUnDock;
  end;

implementation

type
  TControlColorCracker = class(TControl);

function ClampPanelByte(AValue: Integer): Byte;
begin
  if AValue < 0 then
    Result := 0
  else if AValue > 255 then
    Result := 255
  else
    Result := Byte(AValue);
end;

{ TFluiPanelMotion }

constructor TFluiPanelMotion.Create(AOwner: TPersistent);
begin
  inherited Create;
  FOwner := AOwner;
  FEnabled := True;
  FBorderBeamEnabled := False;
  FBorderBeamTrigger := pbtOnHover;
  FBorderBeamColorStart := $00EB6325;
  FBorderBeamColorEnd := $00ED3A7C;
  FBorderBeamWidth := 2.4;
  FBorderBeamLength := 0.25;
  FBorderBeamDurationMs := 2600;
  FHoverSpotlight := False;
  FSpotlightColor := $00EB6325;
  FSpotlightAlpha := 36;
  FClickRipple := False;
  FRippleColor := $00EB6325;
end;

function TFluiPanelMotion.GetOwner: TPersistent;
begin
  Result := FOwner;
end;

procedure TFluiPanelMotion.Assign(Source: TPersistent);
var
  LSrc: TFluiPanelMotion;
begin
  if Source is TFluiPanelMotion then
  begin
    LSrc := TFluiPanelMotion(Source);
    FEnabled := LSrc.FEnabled;
    FBorderBeamEnabled := LSrc.FBorderBeamEnabled;
    FBorderBeamTrigger := LSrc.FBorderBeamTrigger;
    FBorderBeamColorStart := LSrc.FBorderBeamColorStart;
    FBorderBeamColorEnd := LSrc.FBorderBeamColorEnd;
    FBorderBeamWidth := LSrc.FBorderBeamWidth;
    FBorderBeamLength := LSrc.FBorderBeamLength;
    FBorderBeamDurationMs := LSrc.FBorderBeamDurationMs;
    FHoverSpotlight := LSrc.FHoverSpotlight;
    FSpotlightColor := LSrc.FSpotlightColor;
    FSpotlightAlpha := LSrc.FSpotlightAlpha;
    FClickRipple := LSrc.FClickRipple;
    FRippleColor := LSrc.FRippleColor;
    Changed;
  end
  else
    inherited Assign(Source);
end;

procedure TFluiPanelMotion.Changed;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TFluiPanelMotion.SetEnabled(const Value: Boolean);
begin
  if FEnabled <> Value then
  begin
    FEnabled := Value;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetBorderBeamEnabled(const Value: Boolean);
begin
  if FBorderBeamEnabled <> Value then
  begin
    FBorderBeamEnabled := Value;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetBorderBeamTrigger(const Value: TFluiPanelBeamTrigger);
begin
  if FBorderBeamTrigger <> Value then
  begin
    FBorderBeamTrigger := Value;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetBorderBeamColorStart(const Value: TColor);
begin
  if FBorderBeamColorStart <> Value then
  begin
    FBorderBeamColorStart := Value;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetBorderBeamColorEnd(const Value: TColor);
begin
  if FBorderBeamColorEnd <> Value then
  begin
    FBorderBeamColorEnd := Value;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetBorderBeamWidth(const Value: Single);
var
  LClamped: Single;
begin
  LClamped := Max(0.5, Min(8.0, Value));
  if Abs(FBorderBeamWidth - LClamped) > 0.001 then
  begin
    FBorderBeamWidth := LClamped;
    Changed;
  end;
end;

function TFluiPanelMotion.IsBorderBeamWidthStored: Boolean;
begin
  Result := Abs(FBorderBeamWidth - 2.4) > 0.001;
end;

procedure TFluiPanelMotion.SetBorderBeamLength(const Value: Single);
var
  LClamped: Single;
begin
  LClamped := Max(0.05, Min(0.85, Value));
  if Abs(FBorderBeamLength - LClamped) > 0.001 then
  begin
    FBorderBeamLength := LClamped;
    Changed;
  end;
end;

function TFluiPanelMotion.IsBorderBeamLengthStored: Boolean;
begin
  Result := Abs(FBorderBeamLength - 0.25) > 0.001;
end;

procedure TFluiPanelMotion.SetBorderBeamDurationMs(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := Max(300, Min(15000, Value));
  if FBorderBeamDurationMs <> LClamped then
  begin
    FBorderBeamDurationMs := LClamped;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetHoverSpotlight(const Value: Boolean);
begin
  if FHoverSpotlight <> Value then
  begin
    FHoverSpotlight := Value;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetSpotlightColor(const Value: TColor);
begin
  if FSpotlightColor <> Value then
  begin
    FSpotlightColor := Value;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetSpotlightAlpha(const Value: Byte);
begin
  if FSpotlightAlpha <> Value then
  begin
    FSpotlightAlpha := Value;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetClickRipple(const Value: Boolean);
begin
  if FClickRipple <> Value then
  begin
    FClickRipple := Value;
    Changed;
  end;
end;

procedure TFluiPanelMotion.SetRippleColor(const Value: TColor);
begin
  if FRippleColor <> Value then
  begin
    FRippleColor := Value;
    Changed;
  end;
end;

{ TFluiPanel }

constructor TFluiPanel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FRounding := 10;
  FCorners := [cpTopLeft, cpTopRight, cpBottomRight, cpBottomLeft];
  FBorderColor := clNone;
  FBorderWidth := 1.0;
  FBorderDashStyle := bdsSolid;
  FBackgroundAlpha := 255;
  FWordWrap := False;

  FEnableGradient := False;
  FGradientColorStart := clWhite;
  FGradientColorEnd := clSilver;
  FGradientDirection := gdVertical;
  FEnableBorderGradient := False;
  FBorderGradientColorStart := clGray;
  FBorderGradientColorEnd := clBlack;

  // Hover Defaults
  FHoverEnabled := False;
  FHoverColor := clNone;
  FHoverBorderColor := clNone;
  FHoverElevation := False;
  FIsHovered := False;

  // Accent Bar Defaults
  FAccentBarEnabled := False;
  FAccentBarColor := $00EB6325; // Blue-600
  FAccentBarSize := 4;
  FAccentBarPosition := abpTop;

  // Drop Shadow Defaults
  FDropShadowEnabled := False;
  FDropShadowColor := clBlack;
  FDropShadowBlur := 10;
  FDropShadowOffsetX := 0;
  FDropShadowOffsetY := 5;
  FDropShadowAlpha := 150;

  // Inner Shadow Defaults
  FInnerShadowEnabled := False;
  FInnerShadowColor := clBlack;
  FInnerShadowBlur := 5;
  FInnerShadowOffsetX := 0;
  FInnerShadowOffsetY := 2;
  FInnerShadowAlpha := 100;

  // Motion & BorderBeam Defaults
  FMotion := TFluiPanelMotion.Create(Self);
  FMotion.OnChange := MotionChanged;
  FMotionTimer := nil;
  FLastMotionTick := GetTickCount;
  FBeamPhase := 0.0;
  FClickBeamActive := False;
  FClickBeamStartTick := 0;
  FMousePos := Point(0, 0);
  FHasMousePos := False;
  FRippleActive := False;
  FRippleStartTick := 0;
  FRippleOrigin := MakePoint(0.0, 0.0);

  ControlStyle := ControlStyle + [csAcceptsControls];
  ControlStyle := ControlStyle - [csOpaque];

  BevelOuter := bvNone;
  ParentBackground := True;
  FullRepaint := True;
  DoubleBuffered := True;
  Width := 185;
  Height := 41;
end;

destructor TFluiPanel.Destroy;
begin
  FreeAndNil(FMotionTimer);
  FreeAndNil(FMotion);
  inherited Destroy;
end;

procedure TFluiPanel.Loaded;
begin
  inherited Loaded;
  UpdateMotionTimer;
  Invalidate;
end;

function TFluiPanel.ColorToGPColor(AColor: TColor; AAlpha: Byte): TGPColor;
var
  LActualColor: TColor;
  LColorRGB: Longint;
begin
  LActualColor := AColor;
  if LActualColor = clNone then
    LActualColor := Color;

  LColorRGB := ColorToRGB(LActualColor);
  Result := MakeColor(AAlpha, GetRValue(LColorRGB), GetGValue(LColorRGB),
    GetBValue(LColorRGB));
end;

function TFluiPanel.GetParentSurfaceColor: TColor;
begin
  if Assigned(Parent) then
    Result := TControlColorCracker(Parent).Color
  else
    Result := clBtnFace;
end;

procedure TFluiPanel.CalcShadowMargins(out ALeft, ATop, ARight, ABottom: Integer);
var
  LExtraBlur: Integer;
  LBlur: Integer;
begin
  ALeft := 0;
  ATop := 0;
  ARight := 0;
  ABottom := 0;

  if not FDropShadowEnabled then
    Exit;

  LBlur := Max(0, FDropShadowBlur);
  if FHoverEnabled and FHoverElevation then
    LExtraBlur := 4
  else
    LExtraBlur := 0;

  ALeft := LBlur + LExtraBlur + 2 + Max(0, -FDropShadowOffsetX);
  ATop := LBlur + LExtraBlur + 2 + Max(0, -FDropShadowOffsetY);
  ARight := LBlur + LExtraBlur + 2 + Max(0, FDropShadowOffsetX);
  ABottom := LBlur + LExtraBlur + 2 + Max(0, FDropShadowOffsetY);
end;

procedure TFluiPanel.AdjustClientRect(var Rect: TRect);
var
  LLeft, LTop, LRight, LBottom: Integer;
begin
  inherited AdjustClientRect(Rect);
  if FDropShadowEnabled then
  begin
    CalcShadowMargins(LLeft, LTop, LRight, LBottom);
    Inc(Rect.Left, LLeft);
    Inc(Rect.Top, LTop);
    Dec(Rect.Right, LRight);
    Dec(Rect.Bottom, LBottom);
  end;
end;

procedure TFluiPanel.BuildPath(APath: TGPGraphicsPath; ARect: TGPRectF; ARadius: Single);
var
  LR, LD: Single;
  LX, LY, LW, LH: Single;
  LHasTopLeft, LHasTopRight, LHasBottomRight, LHasBottomLeft: Boolean;
begin
  LX := ARect.X;
  LY := ARect.Y;
  LW := ARect.Width;
  LH := ARect.Height;

  if (LW <= 0.0) or (LH <= 0.0) then
    Exit;

  LR := Max(0.0, ARadius);
  if LR > (LW / 2.0) then
    LR := LW / 2.0;
  if LR > (LH / 2.0) then
    LR := LH / 2.0;
  LD := LR * 2.0;

  LHasTopLeft := (cpTopLeft in FCorners) and (LD >= 1.0);
  LHasTopRight := (cpTopRight in FCorners) and (LD >= 1.0);
  LHasBottomRight := (cpBottomRight in FCorners) and (LD >= 1.0);
  LHasBottomLeft := (cpBottomLeft in FCorners) and (LD >= 1.0);

  if (not LHasTopLeft) and (not LHasTopRight) and
     (not LHasBottomRight) and (not LHasBottomLeft) then
  begin
    APath.AddRectangle(ARect);
    Exit;
  end;

  APath.StartFigure;

  // Canto superior esquerdo -> aresta superior
  if LHasTopLeft then
    APath.AddArc(LX, LY, LD, LD, 180, 90)
  else
    APath.AddLine(LX, LY + LR, LX, LY);

  // Aresta superior -> canto superior direito
  if LHasTopRight then
    APath.AddArc(LX + LW - LD, LY, LD, LD, 270, 90)
  else
    APath.AddLine(LX + LW - LR, LY, LX + LW, LY);

  // Aresta direita -> canto inferior direito
  if LHasBottomRight then
    APath.AddArc(LX + LW - LD, LY + LH - LD, LD, LD, 0, 90)
  else
    APath.AddLine(LX + LW, LY + LH - LR, LX + LW, LY + LH);

  // Aresta inferior -> canto inferior esquerdo
  if LHasBottomLeft then
    APath.AddArc(LX, LY + LH - LD, LD, LD, 90, 90)
  else
    APath.AddLine(LX + LR, LY + LH, LX, LY + LH);

  APath.CloseFigure;
end;

procedure TFluiPanel.DrawSoftDropShadow(AGraphics: TGPGraphics;
  const ACardRect: TGPRectF; ARadius: Single; ABlur, AOffsetX, AOffsetY: Integer;
  AAlpha: Byte);
var
  LSteps, I: Integer;
  LT, LSpread, LLayerAlphaFloat: Double;
  LLayerAlpha: Byte;
  LShadowRect: TGPRectF;
  LShadowPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
begin
  if (ABlur <= 0) or (AAlpha = 0) then
    Exit;

  // Multiplas camadas com decaimento quadratico evitam artefatos diagonais do PathGradientBrush
  LSteps := EnsureRange(ABlur, 3, 18);
  for I := LSteps downto 1 do
  begin
    LT := I / LSteps; // 1.0 (mais externo) ate ~0.0 (mais proximo do card)
    LSpread := LT * ABlur;

    // Decaimento suave: mais transparente nas bordas externas, mais denso proximo ao card
    LLayerAlphaFloat := (AAlpha / (LSteps * 1.65)) * Power(1.0 - (LT * 0.72), 1.6);
    LLayerAlpha := Byte(EnsureRange(Round(LLayerAlphaFloat), 1, 255));

    LShadowRect := MakeRect(
      ACardRect.X + AOffsetX - LSpread,
      ACardRect.Y + AOffsetY - LSpread,
      ACardRect.Width + (LSpread * 2.0),
      ACardRect.Height + (LSpread * 2.0)
    );

    LShadowPath := TGPGraphicsPath.Create;
    try
      BuildPath(LShadowPath, LShadowRect, ARadius + (LSpread * 0.55));
      LBrush := TGPSolidBrush.Create(ColorToGPColor(FDropShadowColor, LLayerAlpha));
      try
        AGraphics.FillPath(LBrush, LShadowPath);
      finally
        LBrush.Free;
      end;
    finally
      LShadowPath.Free;
    end;
  end;
end;

procedure TFluiPanel.DrawAccentBar(AGraphics: TGPGraphics; const APathRect: TGPRectF);
var
  LBarSize: Single;
  LBarRect: TGPRectF;
  LBrush: TGPSolidBrush;
begin
  if (not FAccentBarEnabled) or (FAccentBarSize <= 0) then
    Exit;

  LBarSize := FAccentBarSize;
  case FAccentBarPosition of
    abpTop:
      LBarRect := MakeRect(APathRect.X, APathRect.Y, APathRect.Width, LBarSize);
    abpBottom:
      LBarRect := MakeRect(APathRect.X, APathRect.Y + APathRect.Height - LBarSize,
        APathRect.Width, LBarSize);
    abpLeft:
      LBarRect := MakeRect(APathRect.X, APathRect.Y, LBarSize, APathRect.Height);
    abpRight:
      LBarRect := MakeRect(APathRect.X + APathRect.Width - LBarSize, APathRect.Y,
        LBarSize, APathRect.Height);
  else
    LBarRect := MakeRect(APathRect.X, APathRect.Y, APathRect.Width, LBarSize);
  end;

  LBrush := TGPSolidBrush.Create(ColorToGPColor(FAccentBarColor, FBackgroundAlpha));
  try
    AGraphics.FillRectangle(LBrush, LBarRect);
  finally
    LBrush.Free;
  end;
end;

procedure TFluiPanel.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  // Evita flicker: o Paint desenha integralmente o fundo em DoubleBuffered
  Message.Result := 1;
end;

procedure TFluiPanel.CMTextChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFluiPanel.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  if NeedsHoverTracking and (not FIsHovered) then
  begin
    FIsHovered := True;
    UpdateMotionTimer;
    Invalidate;
  end;
end;

procedure TFluiPanel.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHasMousePos := False;
  if FIsHovered then
  begin
    FIsHovered := False;
    UpdateMotionTimer;
    Invalidate;
  end;
end;

procedure TFluiPanel.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and Enabled and FMotion.Enabled and
     (not (csDesigning in ComponentState)) then
  begin
    FMousePos := Point(X, Y);
    FHasMousePos := True;
    if FMotion.ClickRipple then
    begin
      FRippleOrigin := MakePoint(X * 1.0, Y * 1.0);
      FRippleStartTick := GetTickCount;
      FRippleActive := True;
    end;
    if FMotion.BorderBeamEnabled and (FMotion.BorderBeamTrigger = pbtOnClick) then
    begin
      FClickBeamStartTick := GetTickCount;
      FClickBeamActive := True;
      FBeamPhase := 0.0;
    end;
    UpdateMotionTimer;
    Invalidate;
  end;
end;

procedure TFluiPanel.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  FMousePos := Point(X, Y);
  FHasMousePos := True;
  if FMotion.Enabled and FMotion.HoverSpotlight and FIsHovered and Enabled then
    Invalidate;
end;

procedure TFluiPanel.WMFluiMotionConfig(var Message: TMessage);
begin
  FMotion.Enabled := Message.WParam <> 0;
  FMotion.BorderBeamEnabled := Message.LParam <> 0;
  UpdateMotionTimer;
  Invalidate;
  Message.Result := 1;
end;

procedure TFluiPanel.Paint;
var
  LGraphics: TGPGraphics;
  LPath, LShadowPath: TGPGraphicsPath;
  LBrush: TGPBrush;
  LBorderBrush: TGPBrush;
  LPen: TGPPen;
  LTextRect: TRect;
  LRound: Single;
  LInnerRect, LPathRect: TGPRectF;
  LGPMode: LinearGradientMode;
  LClientRect: TRect;
  LMarginLeft, LMarginTop, LMarginRight, LMarginBottom: Integer;
  I, LSteps: Integer;
  LInnerAlpha: Byte;
  LT: Double;
  LEffectiveFillColor, LEffectiveBorderColor: TColor;
  LEffectiveShadowBlur, LEffectiveShadowOffsetY: Integer;
  LEffectiveShadowAlpha: Byte;
  LDrawFlags: UINT;
  LTextHeight: Integer;
  LCalcRect: TRect;
  LBorderInset: Single;
begin
  if (Width <= 1) or (Height <= 1) then
    Exit;

  // 0. Fundo externo para garantir cantos arredondados perfeitos sem vazamento quadrado
  LClientRect := GetClientRect;
  if ParentBackground and Assigned(Parent) and StyleServices.Enabled then
  begin
    Canvas.Brush.Color := GetParentSurfaceColor;
    Canvas.FillRect(LClientRect);
    StyleServices.DrawParentBackground(Handle, Canvas.Handle, nil, False, @LClientRect);
  end
  else
  begin
    Canvas.Brush.Color := GetParentSurfaceColor;
    Canvas.FillRect(LClientRect);
  end;

  CalcShadowMargins(LMarginLeft, LMarginTop, LMarginRight, LMarginBottom);

  LInnerRect := MakeRect(
    LMarginLeft * 1.0,
    LMarginTop * 1.0,
    Width - (LMarginLeft + LMarginRight) * 1.0,
    Height - (LMarginTop + LMarginBottom) * 1.0
  );

  if (LInnerRect.Width <= 1.0) or (LInnerRect.Height <= 1.0) then
    Exit;

  LBorderInset := Max(0.0, FBorderWidth) / 2.0;
  LPathRect := MakeRect(
    LInnerRect.X + LBorderInset,
    LInnerRect.Y + LBorderInset,
    Max(1.0, LInnerRect.Width - Max(0.0, FBorderWidth)),
    Max(1.0, LInnerRect.Height - Max(0.0, FBorderWidth))
  );

  LRound := Max(0, FRounding);
  if LRound * 2.0 > LPathRect.Width then
    LRound := LPathRect.Width / 2.0;
  if LRound * 2.0 > LPathRect.Height then
    LRound := LPathRect.Height / 2.0;

  // Cores e elevacao efetivas (considerando Hover)
  LEffectiveFillColor := Color;
  if FHoverEnabled and FIsHovered and (FHoverColor <> clNone) then
    LEffectiveFillColor := FHoverColor;

  LEffectiveBorderColor := FBorderColor;
  if FHoverEnabled and FIsHovered and (FHoverBorderColor <> clNone) then
    LEffectiveBorderColor := FHoverBorderColor;

  LEffectiveShadowBlur := FDropShadowBlur;
  LEffectiveShadowOffsetY := FDropShadowOffsetY;
  LEffectiveShadowAlpha := FDropShadowAlpha;
  if FDropShadowEnabled and FHoverEnabled and FHoverElevation and FIsHovered then
  begin
    LEffectiveShadowBlur := FDropShadowBlur + 4;
    LEffectiveShadowOffsetY := FDropShadowOffsetY + 2;
    LEffectiveShadowAlpha := Byte(Min(255, Integer(FDropShadowAlpha) + 35));
  end;

  LGraphics := TGPGraphics.Create(Canvas.Handle);
  try
    LGraphics.SetSmoothingMode(SmoothingModeHighQuality);
    LGraphics.SetPixelOffsetMode(PixelOffsetModeHighQuality);

    // 1. Drop Shadow suave sem clipping
    if FDropShadowEnabled and (LEffectiveShadowBlur > 0) then
      DrawSoftDropShadow(LGraphics, LInnerRect, LRound, LEffectiveShadowBlur,
        FDropShadowOffsetX, LEffectiveShadowOffsetY, LEffectiveShadowAlpha);

    LPath := TGPGraphicsPath.Create;
    try
      BuildPath(LPath, LPathRect, LRound);

      case FGradientDirection of
        gdHorizontal:       LGPMode := LinearGradientModeHorizontal;
        gdVertical:         LGPMode := LinearGradientModeVertical;
        gdForwardDiagonal:  LGPMode := LinearGradientModeForwardDiagonal;
        gdBackwardDiagonal: LGPMode := LinearGradientModeBackwardDiagonal;
      else
        LGPMode := LinearGradientModeVertical;
      end;

      // 2. Preenchimento do painel (Solido ou Gradiente + Alpha)
      if FEnableGradient and (not (FHoverEnabled and FIsHovered and (FHoverColor <> clNone))) then
        LBrush := TGPLinearGradientBrush.Create(LPathRect,
          ColorToGPColor(FGradientColorStart, FBackgroundAlpha),
          ColorToGPColor(FGradientColorEnd, FBackgroundAlpha), LGPMode)
      else
        LBrush := TGPSolidBrush.Create(ColorToGPColor(LEffectiveFillColor, FBackgroundAlpha));

      try
        LGraphics.FillPath(LBrush, LPath);
      finally
        LBrush.Free;
      end;

      // 3. Barra de destaque (Accent Bar), Motion Overlays (Spotlight/Ripple) e Sombra Interna recortadas no Path
      if FAccentBarEnabled or (FInnerShadowEnabled and (FInnerShadowBlur > 0)) or
         (FMotion.Enabled and (FRippleActive or (FMotion.HoverSpotlight and FIsHovered and FHasMousePos))) then
      begin
        LGraphics.SetClip(LPath);
        try
          DrawMotionEffects(LGraphics, LPath, LPathRect);

          if FAccentBarEnabled then
            DrawAccentBar(LGraphics, LPathRect);

          if FInnerShadowEnabled and (FInnerShadowBlur > 0) and (FInnerShadowAlpha > 0) then
          begin
            LSteps := EnsureRange(FInnerShadowBlur, 1, 16);
            for I := LSteps downto 1 do
            begin
              LT := I / LSteps;
              LInnerAlpha := Byte(EnsureRange(
                Round((FInnerShadowAlpha / (LSteps * 1.5)) * Power(1.0 - LT * 0.6, 1.4)),
                1, 255));
              LPen := TGPPen.Create(ColorToGPColor(FInnerShadowColor, LInnerAlpha),
                (LT * FInnerShadowBlur) * 2.0);
              try
                LPen.SetLineJoin(LineJoinRound);
                LShadowPath := TGPGraphicsPath.Create;
                try
                  BuildPath(LShadowPath, MakeRect(
                    LPathRect.X + FInnerShadowOffsetX,
                    LPathRect.Y + FInnerShadowOffsetY,
                    LPathRect.Width, LPathRect.Height), LRound);
                  LGraphics.DrawPath(LPen, LShadowPath);
                finally
                  LShadowPath.Free;
                end;
              finally
                LPen.Free;
              end;
            end;
          end;
        finally
          LGraphics.ResetClip;
        end;
      end;

      // 4. Borda (Solida, Gradiente ou Tracejada/Pontilhada)
      if ((LEffectiveBorderColor <> clNone) or FEnableBorderGradient) and (FBorderWidth > 0.05) then
      begin
        if FEnableBorderGradient and (not (FHoverEnabled and FIsHovered and (FHoverBorderColor <> clNone))) then
          LBorderBrush := TGPLinearGradientBrush.Create(LPathRect,
            ColorToGPColor(FBorderGradientColorStart),
            ColorToGPColor(FBorderGradientColorEnd), LGPMode)
        else
          LBorderBrush := TGPSolidBrush.Create(ColorToGPColor(LEffectiveBorderColor));

        try
          LPen := TGPPen.Create(LBorderBrush, FBorderWidth);
          try
            LPen.SetLineJoin(LineJoinRound);
            LPen.SetAlignment(PenAlignmentCenter);
            case FBorderDashStyle of
              bdsSolid:   LPen.SetDashStyle(DashStyleSolid);
              bdsDash:    LPen.SetDashStyle(DashStyleDash);
              bdsDot:     LPen.SetDashStyle(DashStyleDot);
              bdsDashDot: LPen.SetDashStyle(DashStyleDashDot);
            end;
            LGraphics.DrawPath(LPen, LPath);
          finally
            LPen.Free;
          end;
        finally
          LBorderBrush.Free;
        end;
      end;

      // 4b. Luminous GDI+ BorderBeam along panel perimeter
      DrawBorderBeam(LGraphics, LPathRect, LRound);
    finally
      LPath.Free;
    end;
  finally
    LGraphics.Free;
  end;

  // 5. Caption respeitando ShowCaption, Alignment, VerticalAlignment, WordWrap e Padding
  if ShowCaption and (Caption <> '') then
  begin
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Assign(Font);

    LTextRect := Rect(
      LMarginLeft + Padding.Left + 4,
      LMarginTop + Padding.Top + 2,
      Width - LMarginRight - Padding.Right - 4,
      Height - LMarginBottom - Padding.Bottom - 2
    );

    if (LTextRect.Right > LTextRect.Left) and (LTextRect.Bottom > LTextRect.Top) then
    begin
      case Alignment of
        taLeftJustify:  LDrawFlags := DT_LEFT;
        taRightJustify: LDrawFlags := DT_RIGHT;
      else
        LDrawFlags := DT_CENTER;
      end;

      if FWordWrap then
      begin
        LDrawFlags := LDrawFlags or DT_WORDBREAK or DT_NOPREFIX;
        LCalcRect := LTextRect;
        LTextHeight := DrawText(Canvas.Handle, PChar(Caption), -1, LCalcRect,
          LDrawFlags or DT_CALCRECT);
        case VerticalAlignment of
          taAlignTop:
            ;
          taAlignBottom:
            LTextRect.Top := Max(LTextRect.Top, LTextRect.Bottom - LTextHeight);
        else
          LTextRect.Top := Max(LTextRect.Top,
            LTextRect.Top + ((LTextRect.Bottom - LTextRect.Top) - LTextHeight) div 2);
        end;
        DrawText(Canvas.Handle, PChar(Caption), -1, LTextRect, LDrawFlags);
      end
      else
      begin
        LDrawFlags := LDrawFlags or DT_SINGLELINE or DT_NOPREFIX or DT_END_ELLIPSIS;
        case VerticalAlignment of
          taAlignTop:    LDrawFlags := LDrawFlags or DT_TOP;
          taAlignBottom: LDrawFlags := LDrawFlags or DT_BOTTOM;
        else
          LDrawFlags := LDrawFlags or DT_VCENTER;
        end;
        DrawText(Canvas.Handle, PChar(Caption), -1, LTextRect, LDrawFlags);
      end;
    end;
  end;
end;

procedure TFluiPanel.Resize;
begin
  inherited Resize;
  Invalidate;
end;

procedure TFluiPanel.SetBorderColor(const Value: TColor);
begin
  if FBorderColor <> Value then
  begin
    FBorderColor := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetBorderWidth(const Value: Single);
var
  LVal: Single;
begin
  LVal := Max(0.0, Value);
  if FBorderWidth <> LVal then
  begin
    FBorderWidth := LVal;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetBorderDashStyle(const Value: TFluiBorderDashStyle);
begin
  if FBorderDashStyle <> Value then
  begin
    FBorderDashStyle := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetBackgroundAlpha(const Value: Byte);
begin
  if FBackgroundAlpha <> Value then
  begin
    FBackgroundAlpha := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetRounding(const Value: Integer);
var
  LVal: Integer;
begin
  LVal := Max(0, Value);
  if FRounding <> LVal then
  begin
    FRounding := LVal;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetWordWrap(const Value: Boolean);
begin
  if FWordWrap <> Value then
  begin
    FWordWrap := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetEnableGradient(const Value: Boolean);
begin
  if FEnableGradient <> Value then
  begin
    FEnableGradient := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetGradientColorEnd(const Value: TColor);
begin
  if FGradientColorEnd <> Value then
  begin
    FGradientColorEnd := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetGradientColorStart(const Value: TColor);
begin
  if FGradientColorStart <> Value then
  begin
    FGradientColorStart := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetGradientDirection(const Value: TFluiGradientDirection);
begin
  if FGradientDirection <> Value then
  begin
    FGradientDirection := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetBorderGradientColorEnd(const Value: TColor);
begin
  if FBorderGradientColorEnd <> Value then
  begin
    FBorderGradientColorEnd := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetBorderGradientColorStart(const Value: TColor);
begin
  if FBorderGradientColorStart <> Value then
  begin
    FBorderGradientColorStart := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetEnableBorderGradient(const Value: Boolean);
begin
  if FEnableBorderGradient <> Value then
  begin
    FEnableBorderGradient := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetCorners(const Value: TFluiCorners);
begin
  if FCorners <> Value then
  begin
    FCorners := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetHoverEnabled(const Value: Boolean);
begin
  if FHoverEnabled <> Value then
  begin
    FHoverEnabled := Value;
    if not NeedsHoverTracking then
      FIsHovered := False;
    Realign;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetHoverColor(const Value: TColor);
begin
  if FHoverColor <> Value then
  begin
    FHoverColor := Value;
    if FIsHovered then
      Invalidate;
  end;
end;

procedure TFluiPanel.SetHoverBorderColor(const Value: TColor);
begin
  if FHoverBorderColor <> Value then
  begin
    FHoverBorderColor := Value;
    if FIsHovered then
      Invalidate;
  end;
end;

procedure TFluiPanel.SetHoverElevation(const Value: Boolean);
begin
  if FHoverElevation <> Value then
  begin
    FHoverElevation := Value;
    Realign;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetAccentBarEnabled(const Value: Boolean);
begin
  if FAccentBarEnabled <> Value then
  begin
    FAccentBarEnabled := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetAccentBarColor(const Value: TColor);
begin
  if FAccentBarColor <> Value then
  begin
    FAccentBarColor := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetAccentBarSize(const Value: Integer);
var
  LVal: Integer;
begin
  LVal := Max(0, Value);
  if FAccentBarSize <> LVal then
  begin
    FAccentBarSize := LVal;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetAccentBarPosition(const Value: TFluiAccentBarPosition);
begin
  if FAccentBarPosition <> Value then
  begin
    FAccentBarPosition := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetDropShadowEnabled(const Value: Boolean);
begin
  if FDropShadowEnabled <> Value then
  begin
    FDropShadowEnabled := Value;
    Realign;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetDropShadowColor(const Value: TColor);
begin
  if FDropShadowColor <> Value then
  begin
    FDropShadowColor := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetDropShadowBlur(const Value: Integer);
var
  LVal: Integer;
begin
  LVal := Max(0, Value);
  if FDropShadowBlur <> LVal then
  begin
    FDropShadowBlur := LVal;
    Realign;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetDropShadowOffsetX(const Value: Integer);
begin
  if FDropShadowOffsetX <> Value then
  begin
    FDropShadowOffsetX := Value;
    Realign;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetDropShadowOffsetY(const Value: Integer);
begin
  if FDropShadowOffsetY <> Value then
  begin
    FDropShadowOffsetY := Value;
    Realign;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetDropShadowAlpha(const Value: Byte);
begin
  if FDropShadowAlpha <> Value then
  begin
    FDropShadowAlpha := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetInnerShadowEnabled(const Value: Boolean);
begin
  if FInnerShadowEnabled <> Value then
  begin
    FInnerShadowEnabled := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetInnerShadowColor(const Value: TColor);
begin
  if FInnerShadowColor <> Value then
  begin
    FInnerShadowColor := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetInnerShadowBlur(const Value: Integer);
var
  LVal: Integer;
begin
  LVal := Max(0, Value);
  if FInnerShadowBlur <> LVal then
  begin
    FInnerShadowBlur := LVal;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetInnerShadowOffsetX(const Value: Integer);
begin
  if FInnerShadowOffsetX <> Value then
  begin
    FInnerShadowOffsetX := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetInnerShadowOffsetY(const Value: Integer);
begin
  if FInnerShadowOffsetY <> Value then
  begin
    FInnerShadowOffsetY := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetInnerShadowAlpha(const Value: Byte);
begin
  if FInnerShadowAlpha <> Value then
  begin
    FInnerShadowAlpha := Value;
    Invalidate;
  end;
end;

procedure TFluiPanel.SetMotion(const Value: TFluiPanelMotion);
begin
  FMotion.Assign(Value);
end;

procedure TFluiPanel.MotionChanged(Sender: TObject);
begin
  if not FMotion.Enabled then
  begin
    FClickBeamActive := False;
    FRippleActive := False;
  end;
  if not NeedsHoverTracking then
    FIsHovered := False;
  UpdateMotionTimer;
  Invalidate;
end;

function TFluiPanel.NeedsHoverTracking: Boolean;
begin
  Result := FHoverEnabled or
    (FMotion.Enabled and
      (FMotion.HoverSpotlight or
       (FMotion.BorderBeamEnabled and (FMotion.BorderBeamTrigger = pbtOnHover))));
end;

function TFluiPanel.IsBorderBeamRunning: Boolean;
begin
  if (not FMotion.Enabled) or (not FMotion.BorderBeamEnabled) or (not Enabled) then
    Exit(False);

  case FMotion.BorderBeamTrigger of
    pbtAlways:  Result := True;
    pbtOnHover: Result := FIsHovered;
    pbtOnClick: Result := FClickBeamActive;
  else
    Result := False;
  end;
end;

procedure TFluiPanel.EnsureMotionTimer;
begin
  if csDesigning in ComponentState then
    Exit;

  if FMotionTimer = nil then
  begin
    FMotionTimer := TTimer.Create(nil);
    FMotionTimer.Interval := 16;
    FMotionTimer.OnTimer := MotionTimerTick;
  end;
end;

procedure TFluiPanel.UpdateMotionTimer;
var
  LNeedsTimer: Boolean;
begin
  if csDesigning in ComponentState then
  begin
    if Assigned(FMotionTimer) then
      FMotionTimer.Enabled := False;
    Exit;
  end;

  LNeedsTimer := FMotion.Enabled and (IsBorderBeamRunning or FRippleActive);
  if LNeedsTimer then
  begin
    EnsureMotionTimer;
    if Assigned(FMotionTimer) and (not FMotionTimer.Enabled) then
    begin
      FLastMotionTick := GetTickCount;
      FMotionTimer.Enabled := True;
    end;
  end
  else if Assigned(FMotionTimer) then
  begin
    FMotionTimer.Enabled := False;
  end;
end;

procedure TFluiPanel.MotionTimerTick(Sender: TObject);
const
  RIPPLE_DURATION_MS = 480.0;
var
  LNow: Cardinal;
  LDeltaMs: Single;
  LDurationMs: Single;
begin
  LNow := GetTickCount;
  LDeltaMs := Min(64.0, Max(1.0, Single(LNow - FLastMotionTick)));
  FLastMotionTick := LNow;

  if FRippleActive and (Single(LNow - FRippleStartTick) >= RIPPLE_DURATION_MS) then
    FRippleActive := False;

  if FClickBeamActive then
  begin
    LDurationMs := Max(300, FMotion.BorderBeamDurationMs);
    if Single(LNow - FClickBeamStartTick) >= LDurationMs then
    begin
      FClickBeamActive := False;
      FBeamPhase := 0.0;
    end
    else
      FBeamPhase := Single(LNow - FClickBeamStartTick) / LDurationMs;
  end
  else if IsBorderBeamRunning then
  begin
    FBeamPhase := FBeamPhase + (LDeltaMs / Max(300, FMotion.BorderBeamDurationMs));
    if FBeamPhase >= 1.0 then
      FBeamPhase := FBeamPhase - Trunc(FBeamPhase);
  end;

  UpdateMotionTimer;
  if Visible and HandleAllocated then
    Invalidate;
end;

function TFluiPanel.LerpGPColor(AColorA, AColorB: TColor; AT: Single;
  AAlpha: Byte): TGPColor;
var
  LC1, LC2: COLORREF;
  LT: Single;
  R, G, B: Byte;
begin
  LT := Max(0.0, Min(1.0, AT));
  LC1 := ColorToRGB(AColorA);
  LC2 := ColorToRGB(AColorB);
  R := ClampPanelByte(Round(GetRValue(LC1) + (GetRValue(LC2) - GetRValue(LC1)) * LT));
  G := ClampPanelByte(Round(GetGValue(LC1) + (GetGValue(LC2) - GetGValue(LC1)) * LT));
  B := ClampPanelByte(Round(GetBValue(LC1) + (GetBValue(LC2) - GetBValue(LC1)) * LT));
  Result := MakeColor(AAlpha, R, G, B);
end;

function TFluiPanel.PointOnPanelPath(const ARect: TGPRectF;
  ARadius, AFraction: Single): TGPPointF;
var
  LW, LH, LR: Single;
  RTL, RTR, RBR, RBL: Single;
  LTop, LRight, LBottom, LLeft: Single;
  LArcTR, LArcBR, LArcBL, LArcTL: Single;
  LPerim, LD, LFrac, LAngle: Single;
begin
  LW := Max(1.0, ARect.Width);
  LH := Max(1.0, ARect.Height);
  LR := Max(0.0, Min(ARadius, Min(LW, LH) * 0.5));

  if cpTopLeft in FCorners then RTL := LR else RTL := 0.0;
  if cpTopRight in FCorners then RTR := LR else RTR := 0.0;
  if cpBottomRight in FCorners then RBR := LR else RBR := 0.0;
  if cpBottomLeft in FCorners then RBL := LR else RBL := 0.0;

  LTop := Max(0.0, LW - RTL - RTR);
  LRight := Max(0.0, LH - RTR - RBR);
  LBottom := Max(0.0, LW - RBR - RBL);
  LLeft := Max(0.0, LH - RBL - RTL);

  LArcTR := (Pi * 0.5) * RTR;
  LArcBR := (Pi * 0.5) * RBR;
  LArcBL := (Pi * 0.5) * RBL;
  LArcTL := (Pi * 0.5) * RTL;

  LPerim := Max(1.0, LTop + LArcTR + LRight + LArcBR + LBottom + LArcBL + LLeft + LArcTL);
  LFrac := AFraction - Floor(AFraction);
  LD := LFrac * LPerim;

  if LD < LTop then
    Result := MakePoint(ARect.X + RTL + LD, ARect.Y)
  else
  begin
    LD := LD - LTop;
    if (LArcTR > 0.001) and (LD < LArcTR) then
    begin
      LAngle := -Pi * 0.5 + (LD / LArcTR) * (Pi * 0.5);
      Result := MakePoint(ARect.X + LW - RTR + Cos(LAngle) * RTR, ARect.Y + RTR + Sin(LAngle) * RTR);
    end
    else
    begin
      LD := LD - LArcTR;
      if LD < LRight then
        Result := MakePoint(ARect.X + LW, ARect.Y + RTR + LD)
      else
      begin
        LD := LD - LRight;
        if (LArcBR > 0.001) and (LD < LArcBR) then
        begin
          LAngle := (LD / LArcBR) * (Pi * 0.5);
          Result := MakePoint(ARect.X + LW - RBR + Cos(LAngle) * RBR, ARect.Y + LH - RBR + Sin(LAngle) * RBR);
        end
        else
        begin
          LD := LD - LArcBR;
          if LD < LBottom then
            Result := MakePoint(ARect.X + LW - RBR - LD, ARect.Y + LH)
          else
          begin
            LD := LD - LBottom;
            if (LArcBL > 0.001) and (LD < LArcBL) then
            begin
              LAngle := Pi * 0.5 + (LD / LArcBL) * (Pi * 0.5);
              Result := MakePoint(ARect.X + RBL + Cos(LAngle) * RBL, ARect.Y + LH - RBL + Sin(LAngle) * RBL);
            end
            else
            begin
              LD := LD - LArcBL;
              if LD < LLeft then
                Result := MakePoint(ARect.X, ARect.Y + LH - RBL - LD)
              else
              begin
                LD := LD - LLeft;
                if LArcTL > 0.001 then
                begin
                  LAngle := Pi + (LD / LArcTL) * (Pi * 0.5);
                  Result := MakePoint(ARect.X + RTL + Cos(LAngle) * RTL, ARect.Y + RTL + Sin(LAngle) * RTL);
                end
                else
                  Result := MakePoint(ARect.X, ARect.Y);
              end;
            end;
          end;
        end;
      end;
    end;
  end;
end;

procedure TFluiPanel.DrawMotionEffects(AGraphics: TGPGraphics;
  AClipPath: TGPGraphicsPath; const APathRect: TGPRectF);
const
  RIPPLE_DURATION_MS = 480.0;
var
  LSpotR: Single;
  LSpotPath: TGPGraphicsPath;
  LSpotBrush: TGPPathGradientBrush;
  LSurround: array[0..0] of TGPColor;
  LCount: Integer;
  LProgress, LEased, LMaxR, LCurR: Single;
  LRippleAlpha: Byte;
  LRippleBrush: TGPSolidBrush;
begin
  if (not FMotion.Enabled) or (AClipPath = nil) then
    Exit;

  // Fluent Reveal cursor-following radial spotlight
  if FMotion.HoverSpotlight and FIsHovered and FHasMousePos and Enabled and
     (FMotion.SpotlightAlpha > 0) then
  begin
    LSpotR := Max(72.0, Min(220.0, Max(APathRect.Width, APathRect.Height) * 0.55));
    LSpotPath := TGPGraphicsPath.Create;
    try
      LSpotPath.AddEllipse(
        FMousePos.X - LSpotR,
        FMousePos.Y - LSpotR,
        LSpotR * 2.0,
        LSpotR * 2.0
      );
      LSpotBrush := TGPPathGradientBrush.Create(LSpotPath);
      try
        LSpotBrush.SetCenterColor(ColorToGPColor(FMotion.SpotlightColor, FMotion.SpotlightAlpha));
        LSurround[0] := ColorToGPColor(FMotion.SpotlightColor, 0);
        LCount := 1;
        LSpotBrush.SetSurroundColors(@LSurround[0], LCount);
        AGraphics.FillPath(LSpotBrush, LSpotPath);
      finally
        LSpotBrush.Free;
      end;
    finally
      LSpotPath.Free;
    end;
  end;

  // Expanding Click Ripple clipped inside rounded panel
  if FRippleActive and FMotion.ClickRipple then
  begin
    LProgress := Min(1.0, Single(GetTickCount - FRippleStartTick) / RIPPLE_DURATION_MS);
    LEased := 1.0 - Power(1.0 - LProgress, 3.0);
    LMaxR := Sqrt(Sqr(APathRect.Width) + Sqr(APathRect.Height)) * 0.75;
    LCurR := Max(4.0, LMaxR * LEased);
    LRippleAlpha := ClampPanelByte(Round(72.0 * (1.0 - LProgress)));
    if LRippleAlpha > 1 then
    begin
      LRippleBrush := TGPSolidBrush.Create(ColorToGPColor(FMotion.RippleColor, LRippleAlpha));
      try
        AGraphics.FillEllipse(
          LRippleBrush,
          FRippleOrigin.X - LCurR,
          FRippleOrigin.Y - LCurR,
          LCurR * 2.0,
          LCurR * 2.0
        );
      finally
        LRippleBrush.Free;
      end;
    end;
  end;
end;

procedure TFluiPanel.DrawBorderBeam(AGraphics: TGPGraphics;
  const APathRect: TGPRectF; ARadius: Single);
const
  BEAM_SEGMENTS = 30;
var
  I: Integer;
  LU0, LU1, LUMid: Single;
  LT0, LT1: Single;
  LP0, LP1: TGPPointF;
  LAlphaFrac: Single;
  LEnvFade: Single;
  LCoreAlpha, LGlowAlpha: Byte;
  LCorePen, LGlowPen: TGPPen;
begin
  if not IsBorderBeamRunning then
    Exit;

  // Smooth fade-in/fade-out envelope for one-shot pbtOnClick trigger
  LEnvFade := 1.0;
  if FClickBeamActive then
    LEnvFade := Sin(Min(1.0, Max(0.0, FBeamPhase)) * Pi);

  for I := 0 to BEAM_SEGMENTS - 1 do
  begin
    LU0 := I / BEAM_SEGMENTS;
    LU1 := (I + 1) / BEAM_SEGMENTS;
    LUMid := (LU0 + LU1) * 0.5;

    LT0 := FBeamPhase - FMotion.BorderBeamLength * (1.0 - LU0);
    LT1 := FBeamPhase - FMotion.BorderBeamLength * (1.0 - LU1);

    LP0 := PointOnPanelPath(APathRect, ARadius, LT0);
    LP1 := PointOnPanelPath(APathRect, ARadius, LT1);

    LAlphaFrac := Power(LUMid, 1.35) * Sin(Min(1.0, (1.0 - LUMid) * 6.0) * (Pi * 0.5)) * LEnvFade;
    LCoreAlpha := ClampPanelByte(Round(255.0 * LAlphaFrac));
    LGlowAlpha := ClampPanelByte(Round(78.0 * LAlphaFrac));

    if LGlowAlpha > 2 then
    begin
      LGlowPen := TGPPen.Create(
        LerpGPColor(FMotion.BorderBeamColorStart, FMotion.BorderBeamColorEnd, LUMid, LGlowAlpha),
        FMotion.BorderBeamWidth * 2.0
      );
      try
        LGlowPen.SetStartCap(LineCapRound);
        LGlowPen.SetEndCap(LineCapRound);
        AGraphics.DrawLine(LGlowPen, LP0.X, LP0.Y, LP1.X, LP1.Y);
      finally
        LGlowPen.Free;
      end;
    end;

    if LCoreAlpha > 2 then
    begin
      LCorePen := TGPPen.Create(
        LerpGPColor(FMotion.BorderBeamColorStart, FMotion.BorderBeamColorEnd, LUMid, LCoreAlpha),
        FMotion.BorderBeamWidth
      );
      try
        LCorePen.SetStartCap(LineCapRound);
        LCorePen.SetEndCap(LineCapRound);
        AGraphics.DrawLine(LCorePen, LP0.X, LP0.Y, LP1.X, LP1.Y);
      finally
        LCorePen.Free;
      end;
    end;
  end;
end;

end.
