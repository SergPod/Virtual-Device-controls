unit dm_display; // digital meter display as GraphicControl;
{
Компонент для отображения численного значения, имитирует табло цифрового
тестера. Можно задать число цифр (DigitPlaces), диапазон Range (т.е. положение
десятичного разделителя) и автоматическое переключение диапазона AutoRange.
Если значение слишком велико для отображения? то показывает переполнение.
Для отображения использует унаследованные GraphicControl.Font на фоне
GraphicControl.Color.
Отличия от стандартного LCL CustomLabel:
Autosize, GetPrefferedSize не реализованы, но имеет AutoWidth;
Cвой Border рисуется как и все остальное прямо в ClientRect
у которого Width Height как и у всего компонента
}

{$IFDEF FPC}
  {$mode Delphi}
{$ENDIF}
{$H+}

interface

uses
  Classes, SysUtils, Graphics, Controls;

const
  DMSTR_MaxDigits = 10; // достаточно для любых наших потребностей
  DMSTR_MaxSigns = DMSTR_MaxDigits + 2; // знак и разделитель => всего знаков
  DMSTR_MinDigits = 2;  // меньше не имеет смысла

type

{ *** TValueToDMString ***

Отдельно от компонента реализует параметры и функции для форматирования
строки представляющей число в цифровом табло. Указывается
(1) максимальное число цифр (Digits = сокращение Digit Places)
(2) диапазон (Range) значений отображаемых величин, который указывает
сколько цифр после десятичного разделител (DecimalPlaces), cамый
чувствительный диапазон измеренний Digits-1
(3) имеется и AutoRange который автоматически покрывает все возможные
диапазоны от 0 до Digits-1
Поскльку параметры взаимозависимы то установка должна выполняться сеттерами
SetXXX(значение)и в определенном порядке, поскольку приоритет у Digits,
который ограничивает максимальное значение Range, а установка SetRange
сбросит AutoRange }

  TValueToDMString = record
    Digits: byte; // основной параметр (сокращенное имя для Digit Places)
    Range: byte; // диапазон  Range (0 .. Digits -1)
    AutoRange: boolean; // атоматический выбор
    // Result: boolean;
    function GetString(FValue: double): string;
    function MaxLength: byte;
    function SetDigits(AValue: byte): boolean;
    function SetRange(AValue: byte): boolean;
    function SetAutoRange(AValue: boolean): boolean;
    procedure SetFormat(IntgrLength, FractnLenght: byte);
  end;

const
  // константы для Create и для значениий свойств по умолчанию
  DMDISP_Digits = 4;   // на табло 4 места для цифр
  DMDISP_Range = 1;    // на табло 1 место после "точки" (дробная часть)
  DMDISP_AutoRange = False;  // положение "точки" зависит от величины числа
  DMDISP_BorderColor = clGray;
  DMDISP_BorderWidth = 2;
  DMDISP_Height = 22;
  DMDISP_Width = 55; // for 4.1 w~2.5*h
  DMDISP_ParentFont = False;
  DMDISP_ParentColor = False;
  DMDISP_Color = $00003200;
  DMDISP_FontColor = clLime;
  DMDISP_FontHeight = 39; // ~ 1.75* DMDISP_Height

type

  TRectBorderStyle = (rbsNone, rbsLowered, rbsRaised, rbsFrame);

  { TDMeterDisplay }

  TDMeterDisplay = class(TGraphicControl)
  protected
    FValue: double;
    FDString: string;
    FBorderColor: TColor;
    FBorderWidth: byte;
    FBorderStyle: TRectBorderStyle;
    FAutoWidth: boolean;
    FNeededWidth: integer;
    FZeroWidth: integer;
    Fv2s: TValueToDMString;
    //FOnChange: TNotifyEvent;
    procedure DoAutotWidth;
    procedure DrawBackground;
    procedure DrawText(AText: string);
    procedure Paint; override;
    procedure SetBorderColor(AValue: TColor);
    procedure SetBorderStyle(AValue: TRectBorderStyle);
    procedure SetBorderWidth(AValue: byte);
    procedure SetAutoWidth(AValue: boolean);

    procedure SetValue(const AValue: double);
    procedure SetDigits(const AValue: byte);
    procedure SetRange(const AValue: byte);
    procedure SetAutoRange(const AValue: boolean);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property BorderColor: TColor read FBorderColor write SetBorderColor default clGray;
    property BorderWidth: byte read FBorderWidth write SetBorderWidth default 2;
    property BorderStyle: TRectBorderStyle read FBorderStyle
      write SetBorderStyle default rbsNone;
    property Value: double read FValue write SetValue;
    property DigitPlaces: byte read Fv2s.Digits write SetDigits
      default DMDISP_Digits;
    property Range: byte read Fv2s.Range write SetRange default DMDISP_Range;
    property AutoRange: boolean read Fv2s.AutoRange write SetAutoRange default
      DMDISP_AutoRange;
    // property OnDestroy: TNotifyEvent read FOnDestroy write FOnDestroy;
    // Публикуем свойства TGraphicControl которые хотим в инспекторе объектов
    property Align;
    property Anchors;
    property AutoWidth: boolean read FAutoWidth write SetAutoWidth;
    // property NeededWidth: integer read FNeededWidth;
    property BiDiMode;
    property Color;
    property Constraints;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    property ParentBiDiMode;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    //property Transparent;
    property Visible;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnStartDock;
    property OnStartDrag;
  end;

implementation

{ TValueToDMString }

function TValueToDMString.GetString(FValue: double): string;
var
  IntL, b, maxL: integer;
begin
  // автоматическое переключение диапазонов
  if AutoRange then
  begin
    // максимальное число знаков после разделителя Digits-1
    // максимальное число знако в целой части Digits;
    // плюс 2 на знак и разделитель => в сумме Digits + Digits -1 + 2
    // добавляем спереди пробел для выровненого влево вывода
    Result := Format(' %-*.*f', [Digits + Digits + 1, Digits -1, FValue]);
    // положение разделителя позволит распознать переполнение
    IntL := Pos(DefaultFormatSettings.DecimalSeparator, Result);
    // если число положительное то начиная с
    b := 1;
    // максимальное число знаков которое мы можем показать
    maxL := Digits+2;
    if Result[2] = '-' then // учтем что с минусом
    begin
      b:= 2;
      Dec(IntL); // и положение разделителя сдвинется
    end;
    if IntL = maxL then // разделитель в конце не копируем
      Result := Copy(Result, b, maxL-1)
    else
      Result := Copy(Result, b, maxL);
    if (IntL > maxL) then
      Result := Result[1] + '^!'; // переполнение
  end
  // форматируем значение c заданным диапазоном
  else
  begin
    Result := Format('%.*f', [Range, FValue]);
    if Result[1] <> '-' then
      Result := ' ' + Result;
    if Length(Result) > MaxLength then
      Result := Result[1] + '^!'; // переполнение
  end;
end;

function TValueToDMString.MaxLength: byte;
begin
  if AutoRange or (Range > 0) then
    Result := Digits + 2 // + знак и разделитель
  else
    Result := Digits + 1; // + знак
end;

function TValueToDMString.SetDigits(AValue: byte): boolean;
begin
  if AValue < DMSTR_MinDigits then AValue := DMSTR_MinDigits;
  if AValue > DMSTR_MaxDigits then AValue := DMSTR_MaxDigits;
  Result := Digits <> AValue;
  if Result then
  begin
    Digits := AValue;
    if (not AutoRange) and (Range > Digits - 1) then
      Range := Digits - 1;
  end;
end;

function TValueToDMString.SetRange(AValue: byte): boolean;
begin
  if AValue > Digits - 1 then AValue := Digits - 1;
  Result := AutoRange or (Range <> AValue);
  if Result then
  begin
    AutoRange := False;
    Range := AValue;
  end;
end;

function TValueToDMString.SetAutoRange(AValue: boolean): boolean;
begin
  Result := AutoRange <> AValue;
  if Result then
    AutoRange := AValue;
end;

procedure TValueToDMString.SetFormat(IntgrLength, FractnLenght: byte);
begin
  AutoRange := False;
  SetDigits(IntgrLength + FractnLenght);
  SetRange(FractnLenght);
end;



{ TDMeterDisplay }

constructor TDMeterDisplay.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  // Устанавливаем размеры по умолчанию
  Height := DMDISP_Height;
  Width := DMDISP_Width;
  // Настраиваем внешний вид
  ParentFont := DMDISP_ParentFont;
  ParentColor := DMDISP_ParentColor;
  //Font.Pitch := fpFixed;
  Color := DMDISP_Color;
  Font.Color := DMDISP_FontColor;
  Font.Height := DMDISP_FontHeight;
  Font.Style := Font.Style + [fsBold];
  FBorderColor := clGray;
  FBorderWidth := 2;
  Fv2s.SetFormat(DMDISP_Digits - DMDISP_Range, DMDISP_Range);
  FDString := Fv2s.GetString(FValue);
end;

destructor TDMeterDisplay.Destroy;
begin
  inherited Destroy;
end;

procedure TDMeterDisplay.SetValue(const AValue: double);
begin
  if FValue <> AValue then
  begin
    FValue := AValue;
    FDString := Fv2s.GetString(FValue);
    Invalidate;
  end;
end;

procedure TDMeterDisplay.DoAutotWidth;
begin
  if FZeroWidth < 1 then exit;
  if FBorderStyle = rbsNone then
    FNeededWidth := FZeroWidth * Fv2s.MaxLength
  else
    FNeededWidth := FZeroWidth * Fv2s.MaxLength + BorderWidth;
  Width := FNeededWidth;
end;

procedure TDMeterDisplay.SetAutoWidth(AValue: boolean);
begin
  if FAutoWidth <> AValue then
    FAutoWidth := AValue;
  if FAutoWidth then DoAutotWidth;
end;

procedure TDMeterDisplay.SetRange(const AValue: byte);
begin
  if Fv2s.SetRange(AValue) then
  begin
    FDString := Fv2s.GetString(FValue);
    if FAutoWidth then DoAutotWidth;
    Invalidate;
  end;
end;

procedure TDMeterDisplay.SetAutoRange(const AValue: boolean);
begin
  if Fv2s.SetAutoRange(AValue) then
  begin
    FDString := Fv2s.GetString(FValue);
    if FAutoWidth then DoAutotWidth;
    Invalidate;
  end;
end;

procedure TDMeterDisplay.SetDigits(const AValue: byte);
begin
  if Fv2s.SetDigits(AValue) then
  begin
    FDString := Fv2s.GetString(FValue);
    if FAutoWidth then DoAutotWidth;
    Invalidate;
  end;
end;

procedure TDMeterDisplay.DrawBackground;
var
  R: TRect;
begin
  Canvas.Pen.Width := 1;
  R := ClientRect;
  if not Enabled then
  begin
    Canvas.Brush.Color := clGray;    // Серый фон
    //Canvas.Pen.Color := clDkGray;  // Темно-серая рамка
    Canvas.FillRect(R);
    Exit;
  end;
  Canvas.Brush.Color := Color;
  //Canvas.Pen.Color := FBorderColor;
  case FBorderStyle of
    //rbsNone: Canvas.FillRect(R);
    rbsLowered: Canvas.Frame3D(R, BorderWidth, bvLowered);
    rbsRaised: Canvas.Frame3D(R, BorderWidth, bvRaised);
    rbsFrame: Canvas.Frame3D(R, FBorderColor, FBorderColor, BorderWidth);
  end;
  Canvas.FillRect(R);
end;

procedure TDMeterDisplay.DrawText(AText: string);
var
  TextX, TextY: integer;
  SColor: TColor;
  ZH, BW: integer;
begin

  // Берем все настройки из свойства Font но добавляем
  Canvas.Font.Style := Canvas.Font.Style;
  // Добавляем жирность
  // test метрик
  ZH := Canvas.TextHeight('0');
  FZeroWidth := Canvas.TextWidth('0');
  SColor := Canvas.Font.Color;
  if FBorderStyle = rbsNone then BW := 0
  else
    BW := FBorderWidth;
  if not Enabled then
    Canvas.Font.Color := clSilver;
  // Черный текст когда компонент выключен
  Canvas.Brush.Style := bsClear;
  // небольшим отступом справа
  TextX := Canvas.TextWidth(AText);
  TextX := (Width - TextX - BW) - FZeroWidth div 4;
  TextY := (Height - ZH - BW) div 2; // специально BorderWidth div 2

  Canvas.TextOut(TextX, TextY, AText);
  Canvas.Font.Color := SColor;
end;

procedure TDMeterDisplay.Paint;
begin
  DrawBackground;
  DrawText(FDString);
end;

procedure TDMeterDisplay.SetBorderColor(AValue: TColor);
begin
  if FBorderColor <> AValue then
  begin
    FBorderColor := AValue;
    Invalidate;
  end;
end;

procedure TDMeterDisplay.SetBorderStyle(AValue: TRectBorderStyle);
begin
  if FBorderStyle <> AValue then
  begin
    FBorderStyle := AValue;
    Invalidate;
  end;
end;

procedure TDMeterDisplay.SetBorderWidth(AValue: byte);
begin
  if FBorderWidth <> AValue then
  begin
    FBorderWidth := AValue;
    Invalidate;
  end;
end;


end.
