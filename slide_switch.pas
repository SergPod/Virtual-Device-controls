unit slide_switch;
{
Сдвижной переключатель, определим что он состоит из корпуса Base
и ползункового рычага Pin. И Base и Pin имеют бордюр цвета
BorderColor (или цвета 3dFrame) и шириной BorderWidth, Base имеет
свой цвет заполнения для вкл SwitchOnColor и выкл SwitchOffColor.
Цвет заполнения Pin PinColor. FrameShape = sf3DRect для
рисования на стандартном цвете Формы или Панели с объемными
эфектами. FrameShape = sfRect рисует плоский интерфейс.
}
{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Types, LCLType;

{ ****************************************************** }
{   Created by: С.П.Подъячев S.P.Podyachev 19.08.2025    }
{ ****************************************************** }

const
  SlideSwitchDefaultWidth = 45;  // для DPI=96
  SlideSwitchDefaultHeight = 23; // для DPI=96
    DefaultBaseOffColor = clForm;     // или $E0D0C0;
    DefaultBaseOnColor = $00ECBB8E;// $00EFC59E;// около clSkyBlue; //$00B0DDB0;// около clMoneyGreen;
    DefaultPinOnColor  = DefaultBaseOffColor;
    DefaultPinOffColor = DefaultBaseOnColor;
    DefaultBorderColor = $805050;

    //DrawFram3D TGraphicsBevelCut

type

  TSwitchFrameKind = (sf3DRect, sfRect);

  { TSlideSwitch }

  TSlideSwitch = class(TCustomControl)
  private
    FIsOn: boolean;
    FOnChange: TNotifyEvent;
    FBaseOffColor, FBaseOnColor: TColor;
    FPinOFFColor, FPinOnColor : TColor;
    FBorderColor: TColor;
    FFrameShape: TSwitchFrameKind;
    procedure SetSwitchOn(AValue: boolean);
    procedure SetSwitchOnColor(AValue: TColor);
    procedure SetSwitchOffColor(AValue: TColor);
    procedure SetPinOnColor(AValue: TColor);
    procedure SetPinOffColor(AValue: TColor);
    procedure SetBorderColor(AValue: TColor);
    procedure SetFrameShape(AValue: TSwitchFrameKind);
  protected
    procedure DrawSwitch(R: TRect);
    procedure Paint; override;
    class function GetControlClassDefaultSize: TSize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: integer); override;
    procedure KeyDown(var Key: word; Shift: TShiftState); override;
    procedure DoEnter; override;
    procedure DoExit; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property IsOn: boolean read FIsOn write SetSwitchOn default False;
    property SwitchOnColor: TColor read FBaseOnColor write SetSwitchOnColor
       default DefaultBaseOnColor;
    property SwitchOffColor: TColor read FBaseOffColor write SetSwitchOffColor
       default DefaultBaseOffColor;
    property PinOnColor: TColor read FPinOnColor write SetPinOnColor
       default DefaultPinOnColor;
    property PinOffColor: TColor read FPinOffColor write SetPinOffColor
       default DefaultPinOffColor;
    property BorderColor: TColor read FBorderColor write SetBorderColor
       default DefaultBorderColor;
    property FrameShape: TSwitchFrameKind read FFrameShape write SetFrameShape
       default sf3DRect;
     // Событие
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnMouseEnter;
    property OnMouseLeave;
    // Наследуемые свойства
    property Align;
    property Anchors;
    property Borderwidth;  //  we use it in the Pain
    property Enabled;
    //property Font;
    property Height default SlideSwitchDefaultHeight;
    //property ParentColor;
    property ParentShowHint;
    property ShowHint;
    property TabStop;
    property TabOrder;
    property Visible;
    property Width default SlideSwitchDefaultWidth;
  end;

implementation

class function TSlideSwitch.GetControlClassDefaultSize: TSize;
begin
  Result.CX := SlideSwitchDefaultWidth;
  Result.CY := SlideSwitchDefaultHeight;
end;

constructor TSlideSwitch.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csParentBackground, csClickEvents];
  TabStop := True;
  FIsOn := False;
  FBaseOnColor := DefaultBaseOnColor;
  FBaseOffColor := DefaultBaseOffColor;//  clForm= $F0F0F0 240 240 240
  //ParentColor := False;
  FPinOnColor := DefaultPinOnColor;
  FPinOffColor := DefaultPinOffColor;
  FBorderColor := DefaultBorderColor;
  BorderWidth := 2;
  with GetControlClassDefaultSize do
    SetInitialBounds(0, 0, CX, CY);
end;

procedure TSlideSwitch.DrawSwitch(R: TRect);
var
  Gap: integer;
  PinSize: integer;

  procedure DrawDisabled;
  begin   // Disabled state - flat
    Canvas.Pen.Color := clGray;
    Canvas.Brush.Color := clSilver;
    Canvas.Pen.Width:=2;
    Canvas.Rectangle(R);
    InflateRect(R, -(Gap+BorderWidth+1), -(Gap+BorderWidth));
    if FIsOn then
      R.Left := R.Right - PinSize
    else
      R.Right := R.Left + PinSize;
      Canvas.Rectangle(R);
  end;

  procedure DrawEnabled;
  begin
    Canvas.Pen.Width:= 1;
    Canvas.Pen.Style:= psSolid;
    if FIsOn then
      Canvas.Brush.Color := FBaseOnColor
    else
      Canvas.Brush.Color := FBaseOffColor;

    if FFrameShape = sf3DRect then
    begin
      Canvas.Frame3D(R, BorderWidth, bvLowered);
      //Canvas.Frame3D(R, FBorderColor, clWhite, BorderWidth);
      Canvas.FillRect(R);
    end
    else
    begin
      Canvas.Frame3D(R, FBorderColor, FBorderColor, BorderWidth);
      Canvas.FillRect(R);
    end;

    // Pin position
    InflateRect(R, -Gap, -Gap);
    if FIsOn then
      R.Left := R.Right - PinSize
    else
      R.Right := R.Left + PinSize;

     //  Draw the Pin
     if FIsOn then
      Canvas.Brush.Color := FPinOnColor
    else
      Canvas.Brush.Color := FPinOffColor;

    if FFrameShape = sf3DRect then
    begin
      Canvas.Frame3D(R, BorderWidth, bvRaised);
      //Canvas.Frame3D(R, clWhite, FBorderColor, BorderWidth);
      Canvas.FillRect(R);
    end
    else
    begin
      Canvas.Frame3D(R, FBorderColor, FBorderColor, BorderWidth);
      Canvas.FillRect(R);
    end;
  end;

begin
  // Calc the Pin size
  Gap := round(Self.Height*0.07)+1;
  PinSize := R.Height - (Gap+BorderWidth) * 2 ;
  if Enabled then
    DrawEnabled
  else
    DrawDisabled;
end;

procedure TSlideSwitch.Paint;
var
  R: TRect;
begin
  // Не очищяем фон цветом родителя, надеюсь не нужно если csParentBackground
  // выделяем место 3 пикс.) под Focus Rectangle
  R := Rect(3, 3, Width - 3, Height - 3);
  DrawSwitch(R); //пока без текста
  if Focused then   // Рисуем прямоугольник фокуса
  begin
    Canvas.Pen.Color := clBlue;
    Canvas.Pen.Style := psDot;
    Canvas.Pen.Width := 0;
    Canvas.Frame(0, 0, Width-1, Height-1)
  end;
end;

procedure TSlideSwitch.SetSwitchOn(AValue: boolean);
begin
  if FIsOn = AValue then Exit;
  FIsOn := AValue;
  Invalidate;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TSlideSwitch.SetSwitchOnColor(AValue: TColor);
begin
  if FBaseOnColor = AValue then Exit;
  FBaseOnColor := AValue;
  Invalidate;
end;

procedure TSlideSwitch.SetSwitchOffColor(AValue: TColor);
begin
  if FBaseOffColor = AValue then Exit;
  FBaseOffColor := AValue;
  Invalidate;
end;

procedure TSlideSwitch.SetPinOnColor(AValue: TColor);
begin
  if FPinOnColor = AValue then Exit;
  FPinOnColor := AValue;
  Invalidate;
end;

procedure TSlideSwitch.SetPinOffColor(AValue: TColor);
begin
  if FPinOnColor = AValue then Exit;
  FPinOffColor := AValue;
  Invalidate;
end;

procedure TSlideSwitch.SetBorderColor(AValue: TColor);
begin
  if FBorderColor = AValue then Exit;
  FBorderColor := AValue;
  Invalidate;
end;

procedure TSlideSwitch.SetFrameShape(AValue: TSwitchFrameKind);
begin
  if FFrameShape = AValue then Exit;
  FFrameShape := AValue;
  Invalidate;
end;


procedure TSlideSwitch.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: integer);
begin
  inherited;
  if Enabled and (Button = mbLeft) then
  begin
    // SetFocus;
    IsOn := not IsOn;
   end;
end;

procedure TSlideSwitch.KeyDown(var Key: word; Shift: TShiftState);
begin
  inherited;
  if Enabled and ((Key = VK_SPACE) or (Key = VK_RETURN)) then
  begin
    IsOn := not IsOn;
    Key := 0;
  end;
end;

procedure TSlideSwitch.DoEnter;
begin
  inherited DoEnter;
  Invalidate; // Перерисовываем при потере фокуса
end;

procedure TSlideSwitch.DoExit;
begin
  inherited DoExit;
  Invalidate; // Перерисовываем при потере фокуса
end;

{ передумал но не удалил пока
Tsp_CaptionPosition = (cpLeft, cpRight); ToDo or not ToDo
Tsp_CpnSldSwitch = class(TSlideSwitch)
private
  FCaptionOn: string;
  FCaptionOff: string;
  FCaptionPos: Tsp_CaptionPosition;
  procedure SetCaptionOn(AValue: string);
  procedure SetCaptionOff(AValue: string);
  procedure SetCaptionPosition(AValue: TSwitchCaptionPosition);
protected
  procedure Paint; override;
  procedure SetSwitchWidth(AValue: Integer);
public
  constructor Create(AOwner: TComponent); override;
  published
  // Текстовые свойства
  property CaptionOn: string read FCaptionOn write SetCaptionOn;
  property CaptionOff: string read FCaptionOff write SetCaptionOff;
  property CaptionPosition: Tsp_CaptionPosition read FCaptionPos
  write SetCaptionPosition default scpRight;

  property LabelWidth: Integer read FLabelWidth write SetLabelWidth default 0;
  property SwitchWidth: Integer read FSwitchWidth write SetSwitchWidth default 70;
  }
{

procedure TSlideSwitch.SetSwitchWidth(AValue: Integer);
begin
  if FSwitchWidth = AValue then Exit;
  FSwitchWidth := AValue;
  Invalidate; // Запрос на перерисовку
end;

end;

constructor Tsp_CpnSldSwitch.Create(AOwner: TComponent); override;
  inherited Create(AOwner);
  FCaptionOn := 'Вкл.';
  FCaptionOff := 'Выкл.';
  FCaptionPosition := scpRight;
end; }

 {
procedure Tsp_CpnSldSwitch.Paint;

procedure DrawText(TextRect: TRect);
  var
    TextY: integer;
  begin
    // Определяем текст в зависимости от состояния
    // Рисуем текст в зависимости от положения
    Canvas.Font := Self.Font;
    Canvas.Brush.Style := bsClear;
    TextY := (Height - Canvas.TextHeight(CaptionText)) div 2;
    Canvas.TextRect(TextRect, TextRect.Left, TextY, CaptionText);
  end;

    if FIsOn then
    CaptionText := FCaptionOn
  else
    CaptionText := FCaptionOff;
  if (CaptionText <> '') and (FLabelWidth > 4) then
  begin
    // Calc TxR
    //DrawText(TxR: TRect);
  end;
  if FCaptionPosition = scpLeft then
  begin
    R := Rect(TextWidth, 4, Width - 4, Height - 4);
  end;}
 {
procedure TSlideSwitch.SetCaptionOn(AValue: string);
begin
  if FCaptionOn = AValue then Exit;
  FCaptionOn := AValue;
  Invalidate;
end;

procedure TSlideSwitch.SetCaptionOff(AValue: string);
begin
  if FCaptionOff = AValue then Exit;
  FCaptionOff := AValue;
  Invalidate;
end;

procedure TSlideSwitch.SetCaptionPosition(AValue: TSwitchCaptionPosition);
begin
  if FCaptionPosition = AValue then Exit;
  FCaptionPosition := AValue;
  Invalidate;
end;   }

end.
