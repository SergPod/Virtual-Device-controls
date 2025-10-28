unit color_lamp;
{
 TColorLamp световой индикатор типа лампочки или светодиода на панели прибора.
 Можно выбрать вид рамки лампочки (TLampFrameShape) и несколько фиксированных
 цветовых тонов (TLampColorID) - это для того чтобы можно было
 менять яркость цвета лампы без пересчетов RGB<->HSL.
}
{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

interface

uses
  Types, Classes, SysUtils, Graphics, Controls, ExtCtrls;

const
  LampDefaultSize = 18;  // для DPI=96

  { ****************************************************** }
  {   Created by: С.П.Подъячев S.P.Podyachev 17.08.2025    }
  { ****************************************************** }

type
  TLampFrameShape = (ls3DRect, lsRect, lsTriangleUp, lsTriangleDown);
  //lsCircle, lsHexagonV);

  TLampColorID = (lciRed, lciLime, lciYellow, lciFuchsia, lciBlue, lciAqua);

  { TColorLamp }

  TColorLamp = class(TGraphicControl) // Light Indicator type
  private
    FColorID: TLampColorID;  // задает базовый цвет
    FOnColor, FOffColor: TColor; // получаются из базового цвета
    FBrightness: byte;  // управляет яркостью светового сигнала FOnColor
    FBorderWidth: byte;
    FBorderColor: TColor;  // цвет рамки для "плоского" отображения
    FShape: TLampFrameShape;
    FIsOn: boolean;
    function CalcLampColorFor(BrtValue: byte): TColor;
    procedure SetBrightness(BrtValue: byte);
    procedure SetBorderWidth(AValue: byte);
    procedure SetBorderColor(AValue: TColor);
    procedure SetOnOff(AValue: boolean);
    procedure SetShape(AValue: TLampFrameShape);
  protected
  const
    MinBrightness = 64;
    procedure SetColorId(AValue: TLampColorID);
    class function GetControlClassDefaultSize: TSize; override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure TurnOn;
    procedure TurnOff;
    procedure Toggle;
  published
    property Brightness: byte read FBrightness write SetBrightness default 255;
    property LampColor: TLampColorID read FColorID write SetColorId
             default lciRed;
    property BorderColor: TColor read FBorderColor write SetBorderColor
             default $555555;
    property IsOn: boolean read FIsOn write SetOnOff default True;
    property BorderWidth: byte read FBorderWidth write SetBorderWidth default 2;
    property FrameShape: TLampFrameShape read FShape write SetShape
             default ls3DRect;

    property Align;
    property Anchors;
    //property Constraints;
    property Enabled;
    property Hint;
    property Height default LampDefaultSize;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property Width default LampDefaultSize;

    property OnMouseEnter;
    property OnMouseLeave;
    property OnClick;
    property OnDblClick;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    //property OnResize;
  end;

implementation

type
  TLColors = array[TLampColorID] of TColor;

const
  // выбираем цвета как комбинации до 2-х $FF и для Blue = $FF0000 небольшой
  // добавок (<= $10) который учитываем при обработке яркости
  clLBlue = $00FF8800;
  // подобрал цвет на своем мониторе синего светодиода
  LColors: TLColors = (clRed, clLime, clYellow, clFuchsia, clLBlue, clAqua);

  OffBrightness = 32;
  OffGrayBack: TColor = $333333;

function DimColor(AColor: TColor; DimValue: byte): TColor;

  function DimByte(rgbByte: byte): byte;
  var i:integer;
  begin
    if rgbByte < $03 then
      Result := 0
    else
    if rgbByte > $FE then
      Result := DimValue
    else
    begin
      i := rgbByte;
      Result := (i*DimValue) shr 8;
    end;
  end;

begin
  Result := DimByte(AColor and $FF);
  Result := Result or (DimByte((AColor shr 8) and $FF) shl 8);
  Result := Result or (DimByte((AColor shr 16) and $FF) shl 16);
end;

{ TColorLamp }

function TColorLamp.CalcLampColorFor(BrtValue: byte): TColor;
begin
  Result := DimColor(LColors[FColorID], BrtValue);
end;

procedure TColorLamp.SetColorId(AValue: TLampColorID);
begin
  if FColorID = AValue then Exit;
  FColorID := AValue;
  FOnColor := CalcLampColorFor(FBrightness);
  FOffColor := CalcLampColorFor(OffBrightness) + OffGrayBack;
  Invalidate;
end;

procedure TColorLamp.SetBrightness(BrtValue: byte);
begin
  if FBrightness = BrtValue then Exit;
  if BrtValue < MinBrightness then
    BrtValue := MinBrightness;
  FBrightness := BrtValue;
  FOnColor := CalcLampColorFor(FBrightness);
  Invalidate;
end;

class function TColorLamp.GetControlClassDefaultSize: TSize;
begin
  Result.CX := LampDefaultSize;
  Result.CY := LampDefaultSize;
end;

constructor TColorLamp.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csNoFocus];
  FIsOn := True;
  FBrightness := 255;
  FShape := ls3DRect;
  FBorderWidth := 2;
  FBorderColor := $555555;
  FColorID := lciRed;
  FOnColor := CalcLampColorFor(FBrightness);
  FOffColor := CalcLampColorFor(OffBrightness) + OffGrayBack;
  with GetControlClassDefaultSize do
    SetInitialBounds(0, 0, CX, CY);
end;

procedure TColorLamp.Paint;
var
  R: TRect;
  BWidth: integer;
  BColor: TColor;

  procedure DrawRectLED();
  begin
    Canvas.Pen.Width := 1;
    Canvas.Frame3D(R, BColor, BColor, BWidth);
    Canvas.FillRect(R);
  end;

  procedure Draw3dRectLED();
  begin
    Canvas.Pen.Width := 1;
    //Canvas.Frame3D(R, clWhite, BColor, BWidth);
    Canvas.Frame3D(R, BorderWidth, bvRaised);
    //Canvas.Frame3D(R, BColor, clWhite, 1);
    Canvas.Frame3D(R, 1, bvLowered);
    Canvas.FillRect(R);
  end;

  procedure DrawTriangleUpLED;
  //lsTriangleUp: // Треугольник вершиной вверх
  var
    Points: array[0..2] of Tpoint;
  begin
    Canvas.Pen.Width := BWidth;
    Canvas.Pen.Color := BColor;
    with R do
    begin
      Points[0] := Point(Width div 2, 0); // Верхняя вершина
      Points[1] := Point(BWidth, R.Height - 1 - BWidth);  // Левый угол
      Points[2] := Point(R.Width - 1 - BWidth, R.Height - 1 - BWidth);
      Canvas.Polygon(Points, 3);
    end;
  end;

  procedure DrawTriangleDownLED;
  //lsTriangleDown: // Треугольник вершиной вниз
  var
    Points: array[0..2] of Tpoint;
  begin
    Canvas.Pen.Width := BWidth;
    Canvas.Pen.Color := BColor;
    with R do
    begin
      Points[0] := Point(Width div 2, Height - 1); // Нижняя вершина
      Points[1] := Point(BWidth, BWidth);  // Левый верхний угол
      Points[2] := Point(Width - 1 - BWidth, BWidth); // Правый верхний
      Canvas.Polygon(Points, 3);
    end;
  end;

begin
  R := Rect(0, 0, Self.Width, Self.Height);
  if not Enabled then
  begin
    BWidth := 1;
    BColor := clGray;
    Canvas.Brush.Color := clMedGray;
  end
  else
  begin
    BWidth := BorderWidth;
    BColor := BorderColor;
    if FIsOn then
      Canvas.Brush.Color := FOnColor
    else
      Canvas.Brush.Color := FOffColor;
  end;
  case FShape of
    ls3DRect: Draw3dRectLED;
    lsRect: DrawRectLED;
    lsTriangleUp: DrawTriangleUpLED;
    lsTriangleDown: DrawTriangleDownLED;
    else
      Draw3dRectLED;
  end;
end;

procedure TColorLamp.TurnOn;
begin
  if FIsOn = True then Exit;
  FIsOn := True;
  Paint;
end;

procedure TColorLamp.TurnOff;
begin
  if FIsOn = False then Exit;
  FIsOn := False;
  Paint;
end;

procedure TColorLamp.Toggle;
begin
  FIsOn := not FIsOn;
  Paint;
end;

procedure TColorLamp.SetBorderWidth(AValue: byte);
begin
  if FBorderWidth = AValue then Exit;
  FBorderWidth := AValue;
  Invalidate;
end;

procedure TColorLamp.SetBorderColor(AValue: TColor);
begin
  if FBorderColor = AValue then Exit;
  FBorderColor := AValue;
  Invalidate;
end;

procedure TColorLamp.SetOnOff(AValue: boolean);
begin
  if FIsOn = AValue then Exit;
  FIsOn := AValue;
  Invalidate;
end;

procedure TColorLamp.SetShape(AValue: TLampFrameShape);
begin
  if FShape = AValue then Exit;
  FShape := AValue;
  if FShape = ls3DRect then
    FBorderColor := clGray;
  Invalidate;
end;


end.
