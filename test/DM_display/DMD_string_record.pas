unit DMD_string_record;
{ параметры и функции для форматирования строки представляющей
число в цифровом табло. Указывается
(1) максимальное число цифр (Digits), т.е. разрешение отображения величины
(2) диапазон (Range) значений отображаемых величин, который указывает
сколько цифр после десятичного разделителя, cамый чувствительный Digits-1
(3) имеется и AutoRange который автоматически покрывает все возможные
диапазоны от 0 до Digits-1
Поскльку параметры взаимозависимы то установка должна выполняться сеттерами
SetXXX(значение)и в определенном порядке, поскольку приоритет у Digits,
который ограничивает максимальное значение Range, а установка SetRange
сбросит AutoRange }

{$IFDEF FPC}
  {$mode Delphi}
{$ENDIF}
{$H+}

interface

uses
  Classes, SysUtils;

const
  DMD_MaxDigits = 10;
  // достаточно для любых наших потребностей
  DMD_MaxSigns = DMD_MaxDigits + 2; // знак и разделитель
  DMD_MinDigits = 2;

type

  { TDMDStringRecord }

  TDMDStringRecord = record
    Digits: byte; // основной параметр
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


implementation

{ TDMDStringRecord }

function TDMDStringRecord.GetString(FValue: double): string;
var
  IntL, b, c, I, F, maxL: integer;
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

function TDMDStringRecord.MaxLength: byte;
begin
  if AutoRange or (Range > 0) then
    Result := Digits + 2 // + знак и разделитель
  else
    Result := Digits + 1; // + знак
end;

function TDMDStringRecord.SetDigits(AValue: byte): boolean;
begin
  if AValue < DMD_MinDigits then AValue := DMD_MinDigits;
  if AValue > DMD_MaxDigits then AValue := DMD_MaxDigits;
  Result := Digits <> AValue;
  if Result then
  begin
    Digits := AValue;
    if (not AutoRange) and (Range > Digits - 1) then
      Range := Digits - 1;
  end;
end;

function TDMDStringRecord.SetRange(AValue: byte): boolean;
begin
  if AValue > Digits - 1 then AValue := Digits - 1;
  Result := AutoRange or (Range <> AValue);
  if Result then
  begin
    AutoRange := False;
    Range := AValue;
  end;
end;

function TDMDStringRecord.SetAutoRange(AValue: boolean): boolean;
begin
  Result := AutoRange <> AValue;
  if Result then
    AutoRange := AValue;
end;

procedure TDMDStringRecord.SetFormat(IntgrLength, FractnLenght: byte);
begin
  AutoRange := False;
  SetDigits(IntgrLength + FractnLenght);
  SetRange(FractnLenght);
end;



end.
