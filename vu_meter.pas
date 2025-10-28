unit vu_meter;  // от усточивого выражения Volume Units meter

{ Компонент, имитирующий индикатор в виде вертикальной или горизонтальной
полосы вдоль шкалы с метками и пописями, длина которой отражает значени
свойства Value относительно пределов заданных свойствами Min Max.
Расположение полосы со шкалой определяется свойством TickSide. Значения
tsBottom или tsTop задают горизонтальное положение,
tsRight или tsLeft задают вертикальное положение}

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}
{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Math;

type
  //TOrientation = (sloHorizontal, sloVertucal);
  TEnTickSets = (en3Ticks, en5Ticks, en11Ticks);
  TTickSide = (tsBottom, tsTop, tsRight, tsLeft);
  TTickLabels = (tlAuto, tlMinMax, tlNone);

  { TScaleTicks }

  TScaleTicks = class(TGraphicControl)
  protected
    FTickSide: TTickSide;
    FTickLength: byte;     // длина меток делений
    FTickSet: TEnTickSets; // задает количество меток
    FLastTick: byte;       // индекс последней метки
    FTickLabels: TTickLabels;  // какие метки пописывать
    FMin, FMax: double;
    FDcmlPlaces: byte;         // число знаков после целой части
    MinLbl, MaxLbl, MedLbl: string; // подписи меток
    FMinPos, FMaxPos: integer;
    // позиции первого и последнего пикселя в строке пикселей линии шкалы,
    // со стороны без меток делений (важно когда LineWidth > 1)
    procedure ChangeHandler;
    procedure UpdateTickLabels;
    procedure SetTickSide(const V: TTickSide);
    procedure SetTickLength(const V: byte);
    procedure SetMin(const V: double);
    procedure SetMax(const V: double);
    procedure SetTickSet(const V: TEnTickSets);
    function GetTickCount: byte;
    procedure SetTickCount(V: byte);
    procedure SetDcmlPlaces(const V: byte);
    procedure DrawBottomTicks(lx, rx, y: integer);
    // рисует для горизонтальной шкалы метки и подписи снизу
    procedure DrawTopTicks(lx, rx, y: integer);
    procedure DrawRightTicks(by, ty, x: integer);
    procedure DrawLeftTicks(by, ty, x: integer);
    // рисует для  вертикальной шкалы метки и подписи слева
    function Crosscut: integer;
    // максимальный поперечный размер метки + подпись метки если < tlNone
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetMinMax(const Vmin, Vmax: double);
    function V2P(V: double): integer;  // значение в позицию на шкале
    procedure Rescale(PPIScaleFactor:double); // Учесть изменение PPI
    property TickCount: byte read GetTickCount;
    // на будушее есть SetTickCount;
    property MinPos: integer read FMinPos;
    property MaxPos: integer read FMaxPos;
  published
    property TickSide: TTickSide read FTickSide write SetTickSide;
    property TickSet: TEnTickSets read FTickSet write SetTickSet;
    property TickLength: byte read FTickLength write SetTickLength;
    property Min: double read FMin write SetMin;
    property Max: double read FMax write SetMax;
    property DecimalPlaces: byte read FDcmlPlaces write SetDcmlPlaces;
    //  property Inversed: boolean index FbposInversed
  end;

  { For Scale Test }
  { TTickedScale   }

  TTickedScale = class(TScaleTicks)
  protected
    FLineWidth: byte;      // толщина линии шкалы
    procedure Paint; override;
    procedure SetLineWidth(const V: byte);
    procedure DrawLine(p: integer);
  public
    constructor Create(AOwner: TComponent); override;
    procedure Rescale(PPIScaleFactor:double);
  published
    property LineWidth: byte read FLineWidth write SetLineWidth;
  end;
  { FLinePos property LinePos: integer read FLinePos;
      TBaseVUMeter }

  TBandFrameKind = (bfSpace, bfRaised, bfLowered, bfRect);

  { TVUMeter }

  TVUMeter = class(TScaleTicks)
  protected
    FBandWidth: word;  // ширина полоски индикатора значения
    FBandFrameWidth: byte;
    FFrameKind: TBandFrameKind;
    FValueColor, FBackColor: TColor;  // цвета для индикатора значения
    FValue: double; // значение
    procedure SetBandWidth(const V: word);
    procedure SetBandFrameWidth(const V: byte);
    procedure SetFrameKind(const V: TBandFrameKind);
    procedure SetValueColor(const V: TColor);
    procedure SetBackColor(const V: TColor);
    procedure SetValue(V: double);
    procedure DrawBar(br: TRect; const ValPos: integer);
    procedure Paint; override;
  public
    procedure Rescale(PPIScaleFactor:double);
  published
    constructor Create(AOwner: TComponent); override;
    property BandWidth: word read FBandWidth write SetBandWidth;
    property ValueColor: TColor read FValueColor write SetValueColor;
    property BandFrameWidth: byte read fBandFrameWidth write SetBandFrameWidth;
    property BandFrameKind: TBandFrameKind read FFrameKind write SetFrameKind;
    property BackColor: TColor read FBackColor write SetBackColor;
    property Value: double read FValue write SetValue;
  end;



implementation

{ TScaleTicks }
const
  DfltMin = 0.0;
  DfltMax = 10.0;
  DfltLineWidth = 1;   // scale line or bar frame line width
  DfltTickLength = 5;
  DfltBandWidth = 20;
  DfltTickSide = tsRight;
  DFltWidth = 30;
  DfltHeight = 90;
  MinTickCount = 3;
  MaxTickCount = 11;

  TickCounts: array[TEnTickSets] of byte = (3, 5, 11);


function sp_ReScaleInt(W:integer; PPIScaleFactor:double): integer;
//Introduce auxiliary scaling for HDPI support
//do not permit decrease w>0 to less than 1
begin
  Result := round(w*PPIScaleFactor);
  if Result = 0 then
    if w > 0 then
       Result := 1
    else if w < 0 then
      Result := -1
end;

procedure TScaleTicks.UpdateTickLabels;
begin
  if FTickLabels < tlNone then
  begin
    MinLbl := FloatToStrF(FMin, FfFixed, 8, FDcmlPlaces);
    MaxLbl := FloatToStrF(FMax, FfFixed, 8, FDcmlPlaces);
    if FTickLabels < tlMinMax then
      MedLbl := FloatToStrF((FMax + FMin) / 2, FfFixed, 8, FDcmlPlaces);
  end;
end;

procedure TScaleTicks.ChangeHandler;
begin
  Invalidate;
end;

constructor TScaleTicks.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FTickLength := DfltTickLength;
  FTickSide := DfltTickSide;
  SetMinMax(DfltMin, DfltMax);
  SetTickSet(en5Ticks);
end;

function TScaleTicks.V2P(V: double): integer;
begin
  Result := round(FMinPos + (FMaxPos - FMinPos) * (V - FMin) / (FMax - FMin));
end;

procedure TScaleTicks.Rescale(PPIScaleFactor: double);
begin
  FTickLength := sp_ReScaleInt(FTickLength, PPIScaleFactor);
end;

procedure TScaleTicks.SetMinMax(const Vmin, Vmax: double);
begin
  if Vmin > Vmax then
  begin
    FMin := Vmax;
    FMax := Vmin;
  end
  else
  begin
    FMin := Vmin;
    FMax := Vmax;
  end;
  if FMin = FMax then
  begin
    if abs(FMax) < 10 then
    begin
      FMax := FMax + 1;
      FMin := FMax - 1;
    end
    else
    begin
      FMax := FMax + abs(FMax) / 10;
      FMin := FMax - abs(FMax) / 10;
    end;
  end;
  UpdateTickLabels;
  ChangeHandler;
end;

procedure TScaleTicks.SetTickSet(const V: TEnTickSets);
var TCnt: integer;
begin
  TCnt:= TickCounts[V] - 1;
  if (V <> FTickSet) or (TCnt <> FLastTick) then
  begin
    FTickSet := V;
    FLastTick := TCnt;
    UpdateTickLabels;
    ChangeHandler;
  end;
end;

procedure TScaleTicks.SetTickSide(const V: TTickSide);
  procedure swapWH;
  var h: integer;
  begin
    h:= Height;
    Height := Width;
    Width := h;
  end;
begin
  if V <> FTickSide then
  begin
    FTickSide := V;
    if (FTickSide < tsRight) then
    begin
      if (Width < Height) then swapWH;
    end
    else
      if (Height < Width) then swapWH;
    ChangeHandler;
  end;
end;


function TScaleTicks.GetTickCount: byte;
begin
  Result := FLastTick + 1;
end;

procedure TScaleTicks.SetTickCount(V: byte);
begin
  if V < MinTickCount then V := MinTickCount;
  if V > MaxTickCount then V := MaxTickCount;
  Dec(V);
  if (V <> FLastTick) then
  begin
    FLastTick := V;
    UpdateTickLabels;
    ChangeHandler;
  end;
end;

procedure TScaleTicks.SetDcmlPlaces(const V: byte);
begin
  if (V <> FDcmlPlaces) then
  begin
    FDcmlPlaces := V;
    UpdateTickLabels;
    ChangeHandler;
  end;
end;

procedure TScaleTicks.SetMin(const V: double);
begin
  if V <> FMin then
    SetMinMax(V, FMax);
end;

procedure TScaleTicks.SetMax(const V: double);
begin
  if V <> FMax then
    SetMinMax(FMin, V);
end;

procedure TScaleTicks.SetTickLength(const V: byte);
begin
  if V <> FTickLength then
  begin
    FTickLength := V;
    ChangeHandler;
  end;
end;

procedure TScaleTicks.DrawBottomTicks(lx, rx, y: integer);  //tsDec
var
  i, x, yb: integer;
  fx, dx: double;
begin
  with Canvas do
  begin
    if FTickLabels < tlNone then
    begin
      FMinPos := lx + TextWidth(MinLbl) div 2;
      FMaxPos := rx - TextWidth(MaxLbl) div 2;
    end
    else
    begin
      FMinPos := lx;
      FMaxPos := rx;
    end;

    if FTickLength > 0 then    // draw Ticks
    begin
      Pen.Color := Font.Color;
      Pen.Style := psSolid;
      Pen.Mode := pmCopy;
      Pen.Width := 1;
      yb := y;
      Inc(y, FTickLength);
      MoveTo(FMaxPos, yb);
      LineTo(FMaxPos, y); // draw LastTick
      MoveTo(FMinPos, yb);
      LineTo(FMinPos, y); // draw the First
      dx := (FMaxPos - FMinPos + 1) / FLastTick;
      fx := FMinPos;
      if round(dx) > 1 then
        for i := 1 to FLastTick - 1 do
        begin
          fx := fx + dx;
          x := round(fx);
          MoveTo(x, yb);
          LineTo(x, y);
        end;
    end;

    if FTickLabels < tlNone then
    begin
      Brush.Style := bsClear;
      TextOut(rx - TextWidth(MaxLbl), y, MaxLbl);
      TextOut(lx, y, MinLbl);
      if FTickLabels < tlMinMax then
      begin
        fx := FMinPos + FMaxPos - TextWidth(MedLbl);
        TextOut(round(fx / 2), y, MedLbl);
      end;
    end;

  end;
end;

procedure TScaleTicks.DrawTopTicks(lx, rx, y: integer);  //tsDec
var
  i, x, yb: integer;
  fx, dx: double;
begin
  with Canvas do
  begin
    if FTickLabels < tlNone then with Canvas do
      begin
        FMinPos := lx + TextWidth(MinLbl) div 2;
        FMaxPos := rx - TextWidth(MaxLbl) div 2;
      end
    else
    begin
      FMinPos := lx;
      FMaxPos := rx;
    end;

    if FTickLength > 0 then    // draw Ticks
    begin
      yb := y;
      Dec(y, FTickLength);
      MoveTo(FMaxPos, yb);
      LineTo(FMaxPos, y); // draw LastTick
      MoveTo(FMinPos, yb);
      LineTo(FMinPos, y); // draw the first
      dx := (FMaxPos - FMinPos + 1) / FLastTick;
      fx := FMinPos;
      if round(dx) > 1 then
        for i := 1 to FLastTick - 1 do
        begin
          fx := fx + dx;
          x := round(fx);
          MoveTo(x, yb);
          LineTo(x, y);
        end;
    end;

    if FTickLabels < tlNone then
    begin
      Brush.Style := bsClear;
      Dec(y, TextHeight('8'));
      TextOut(rx - TextWidth(MaxLbl), y, MaxLbl);
      TextOut(lx, y, MinLbl);
      if FTickLabels < tlMinMax then
      begin
        fx := FMinPos + FMaxPos - TextWidth(MedLbl);
        TextOut(round(fx / 2), y, MedLbl);
      end;
    end;

  end;
end;

procedure TScaleTicks.DrawRightTicks(by, ty, x: integer);
var
  i, h8, y, xb: integer;
  fy, dy: double;
begin
  with Canvas do
  begin
    h8 := TextHeight('8') div 2;
    if FTickLabels < tlNone then
    begin
      FMinPos := by - h8;
      FMaxPos := ty + h8;
    end
    else
    begin
      FMinPos := by;
      FMaxPos := ty;
    end;

    Pen.Color := Font.Color;
    Pen.Style := psSolid;
    Pen.Mode := pmCopy;
    Pen.Width := 1;
    if FTickLength > 0 then    // draw Ticks
    begin
      xb := x;
      Inc(x, FTickLength);
      MoveTo(xb, FMaxPos);
      LineTo(x, FMaxPos); // draw LastTick
      MoveTo(xb, FMinPos);
      LineTo(x, FMinPos); // draw the first
      dy := (FMinPos - FMaxPos + 1) / FLastTick;
      Fy := FMaxPos;
      if round(dy) > 1 then
        for i := 1 to FLastTick - 1 do
        begin
          fy := Fy + dy;
          y := round(fy);
          MoveTo(xb, y);
          LineTo(x, y);
        end;
    end;

    Inc(x, h8 div 2); //xLblOfs);
    if FTickLabels < tlNone then
    begin
      Brush.Style := bsClear;
      TextOut(x, FMaxPos - h8, MaxLbl);
      TextOut(x, FMinPos - h8, MinLbl);
      if FTickLabels < tlMinMax then
      begin
        fy := (FMinPos + FMaxPos);
        TextOut(x, round(fy / 2) - h8, MedLbl);
      end;
    end;
  end;
end;

procedure TScaleTicks.DrawLeftTicks(by, ty, x: integer);
var
  i, h8, y, xb: integer;
  fy, dy: double;
begin
  with Canvas do
  begin
    h8 := TextHeight('8') div 2;
    if FTickLabels < tlNone then
    begin
      FMinPos := by - h8;
      FMaxPos := ty + h8;
    end
    else
    begin
      FMinPos := by;
      FMaxPos := ty;
    end;

    Pen.Color := Font.Color;
    Pen.Style := psSolid;
    Pen.Mode := pmCopy;
    Pen.Width := 1;
    if FTickLength > 0 then    // draw Ticks
    begin
      xb := x;
      Dec(x, FTickLength);
      MoveTo(xb, FMaxPos);
      LineTo(x, FMaxPos); // draw LastTick
      MoveTo(xb, FMinPos);
      LineTo(x, FMinPos); // draw the first
      dy := (FMinPos - FMaxPos + 1) / FLastTick;
      fy := FMaxPos;
      if round(dy) > 1 then
        for i := 1 to FLastTick - 1 do
        begin
          fy := fy + dy;
          y := round(fy);
          MoveTo(xb, y);
          LineTo(x, y);
        end;
    end;

    Dec(x, h8 div 2);
    if FTickLabels < tlNone then
    begin
      Brush.Style := bsClear;
      TextOut(x - TextWidth(MaxLbl), FMaxPos - h8, MaxLbl);
      TextOut(x - TextWidth(MinLbl), FMinPos - h8, MinLbl);
      if FTickLabels < tlMinMax then
      begin
        Fy := (FMinPos + FMaxPos);
        TextOut(x - TextWidth(MedLbl), round(fy / 2) - h8, MedLbl);
      end;
    end;
  end;
end;

function TScaleTicks.Crosscut: integer;
 // максимальный поперечный размер метки + подпись метки если < tlNone
begin
  if FTickLabels < tlNone then with Canvas do
  begin
    if FTickSide < tsRight then
      Result := TextHeight('8')
    else
    begin
      Result := Math.max(TextWidth(MinLbl), TextWidth(MaxLbl));
      if FTickLabels < tlMinMax then
        Result := Math.max(Result, TextWidth(MedLbl));
      Inc(Result, TextHeight('8') div 4);  // см  DrawRightTicks
    end;
  end;
  Inc(Result, FTickLength);
end;

 { TTickedScale }

procedure TTickedScale.SetLineWidth(const V: byte);
begin
  if V <> FLineWidth then
  begin
    FLineWidth := V;
    ChangeHandler;
  end;
end;

procedure TTickedScale.DrawLine(p: integer);
var
  i: integer;
begin
  if FLineWidth > 0 then with Canvas do
    begin
      Pen.Color := Font.Color;//fLineColor;
      Pen.Style := psSolid;
      Pen.Mode := pmCopy;
      Pen.Width := 1;
      if FTickSide < tsRight then
        for i := 1 to FLineWidth do
        begin
          MoveTo(FMinPos, p);
          LineTo(FMaxPos + 1, p);
          Inc(p);
        end
      else
        for i := 1 to FLineWidth do
        begin
          MoveTo(p, FMaxPos);
          LineTo(p, FMinPos + 1);
          Inc(p);
        end;
    end;
end;

constructor TTickedScale.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FLineWidth := DfltLineWidth;
end;

procedure TTickedScale.Rescale(PPIScaleFactor: double);
begin
  inherited  Rescale(PPIScaleFactor);
  FLineWidth := sp_ReScaleInt(FLineWidth, PPIScaleFactor);
end;

procedure TTickedScale.Paint;
begin
  inherited Paint;
  //Canvas.Frame(ClientRect);
  with ClientRect do
    case FTickSide of
      tsBottom:
      begin
        DrawBottomTicks(Left + 1, Right - 1, Top + FLineWidth);
        DrawLine(Top);
      end;
      tsTop:
      begin
        DrawTopTicks(Left + 1, Right - 1, Bottom - 1 - FLineWidth);
        DrawLine(Bottom - FLineWidth);
      end;
      tsRight:
      begin
        DrawRightTicks(Bottom - 1, Top + 1, Left + FLineWidth);
        DrawLine(Left);
      end;
      tsLeft:
      begin
        DrawLeftTicks(Bottom - 1, Top + 1, Right - 1 - FLineWidth);
        DrawLine(Right - FLineWidth);
      end;
    end;
end;

{ TVUMeter }

procedure TVUMeter.SetBandWidth(const V: word);
begin
  if V <> FBandWidth then
  begin
    FBandWidth := V;
    ChangeHandler;
  end;
end;

procedure TVUMeter.SetBandFrameWidth(const V: byte);
begin
  if V <> fBandFrameWidth then
  begin
    fBandFrameWidth := V;
    ChangeHandler;
  end;
end;

procedure TVUMeter.SetFrameKind(const V: TBandFrameKind);
begin
  if V <> FFrameKind then
  begin
    FFrameKind := V;
    ChangeHandler;
  end;
end;

procedure TVUMeter.SetValueColor(const V: TColor);
begin
  if V <> FValueColor then
  begin
    FValueColor := V;
    ChangeHandler;
  end;
end;

procedure TVUMeter.SetBackColor(const V: TColor);
begin
  if V <> FBackColor then
  begin
    FBackColor := V;
    ChangeHandler;
  end;
end;

procedure TVUMeter.SetValue(V: double);
begin
  if V <> FValue then
  begin
    FValue := V;
    ChangeHandler;
  end;
end;

procedure TVUMeter.DrawBar(br: TRect; const ValPos: integer);

  procedure FillHzBar();
  var tp: integer;
  begin
    with Canvas do
    if (ValPos >= br.Left) and (ValPos < br.Right) then
    begin
      tp := br.Right;
      br.Right := ValPos + 1;
      Brush.Color := ValueColor;
      FillRect(br);
      br.Right := tp;
      br.Left := ValPos + 1;
      Brush.Color := BackColor;
      FillRect(br);
    end
    else
    begin
      if ValPos >= br.Right then Brush.Color := ValueColor
      else Brush.Color := BackColor;
      FillRect(br);
    end;
  end;

  procedure FillVtBar();
  var tp: integer;
  begin
    with Canvas do
    if (ValPos <= br.Bottom) and (ValPos >= br.Top) then
    begin
      tp := br.Top;
      br.Top := ValPos + 1;
      Canvas.Brush.Color := ValueColor;
      Canvas.FillRect(br);
      br.Top := tp;
      br.Bottom := ValPos + 1;
      Canvas.Brush.Color := BackColor;
      Canvas.FillRect(br);
    end
    else
    begin
      if ValPos <= br.Top then Brush.Color := ValueColor
      else Brush.Color := BackColor;
      FillRect(br);
    end;
  end;

begin
  with Canvas do
  if not Enabled then
  begin
    Brush.Color := clGray;
    FillRect(br);
    Exit;
  end
  else
  case fFrameKind of
    bfSpace: br.Inflate(-FBandFrameWidth, -FBandFrameWidth);
    bfRaised:  Frame3D(br, FBandFrameWidth, bvRaised);
    bfLowered: Frame3D(br, FBandFrameWidth, bvLowered);
    bfRect:    Frame3D(br, Font.Color, Font.Color, FBandFrameWidth);
  end;
  if fTickSide < tsRight then
    FillHzBar()
  else
    FillVtBar();
end;


constructor TVUMeter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FBandWidth := DfltBandWidth;
  FBandFrameWidth := DfltLineWidth;
  FFrameKind := bfRect;
  FValueColor := clGreen;
  FBackColor := clMoneyGreen;
  fValue := fMax / 2;
  Width := DFltWidth;
  Height := DfltHeight;

end;


procedure TVUMeter.Paint;

  procedure DrawBottom;
  var
    br: TRect;
    vx: integer;
  begin
    br.Top := ClientRect.Top;
    br.Bottom := br.Top + FBandWidth;
    with ClientRect do
      DrawBottomTicks(Left + FBandFrameWidth, Right - FBandFrameWidth, br.Bottom);
    br.Left := FMinPos - FBandFrameWidth;
    br.Right := FMaxPos + 1+ FBandFrameWidth;
    vx := V2P(FValue);
    DrawBar(br, vx);
  end;

  procedure DrawTop;
  var
    br: TRect;
    vx: integer;
  begin
    br.Bottom := ClientRect.Bottom;
    br.Top := br.Bottom - FBandWidth;
    with ClientRect do
      DrawTopTicks(Left + FBandFrameWidth, Right - FBandFrameWidth, br.Top - 1);
    br.Left := FMinPos - FBandFrameWidth;
    br.Right := FMaxPos + 1 + FBandFrameWidth;
    vx := V2P(FValue);
    DrawBar(br, vx);
  end;

  procedure DrawRight;
  var
    br: TRect;
    vy: integer;
  begin
    br.Left := ClientRect.Left;
    br.Right := br.Left + FBandWidth;
    with ClientRect do
      DrawRightTicks(Bottom + FBandFrameWidth, Top - FBandFrameWidth, br.Right);
    br.Bottom := FMinPos + 1 + FBandFrameWidth;
    br.Top := FMaxPos - FBandFrameWidth;
    vy := V2P(FValue);
    DrawBar(br, vy -1);
  end;

  procedure DrawLeft;
  var
    br: TRect;
    vy: integer;
  begin
    br.Right := ClientRect.Right;
    br.Left := br.Right - FBandWidth;
    with ClientRect do
      DrawLeftTicks(Bottom + FBandFrameWidth, Top - FBandFrameWidth, br.Left - 1);
    br.Bottom := FMinPos + 1 + FBandFrameWidth;
    br.Top := FMaxPos - FBandFrameWidth;
    vy := V2P(FValue);
    DrawBar(br, vy-1);
  end;

begin
  inherited Paint;
  with ClientRect do
    case FTickSide of
      tsBottom:
        DrawBottom;
      tsTop:
        DrawTop;
      tsRight:
        DrawRight;
      tsLeft:
        DrawLeft;
    end;
end;

procedure TVUMeter.Rescale(PPIScaleFactor: double);
begin
  inherited  Rescale(PPIScaleFactor);
  FBandWidth := sp_ReScaleInt(FBandWidth, PPIScaleFactor);
  FBandFrameWidth := sp_ReScaleInt(FBandFrameWidth, PPIScaleFactor);
end;

end.
