unit blink_lamp;
{
 TBlinkLamp наследник TColorLamp со своим таймером (TTimer), используя
 который он может включаться и выключаться на заданные интервалы (Blink)
 или ступенчато менять яркость от минимальной  до максимальной (FadeInOut)
 Каждый режим запускается своей функцией с нужными параметрами, а
 остановка обоих режимов 2-мя одинаковыми фукнкциями. Одна из которых
 оставляет состояние On, а другая Off
}

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

interface

uses
  Classes, SysUtils, ExtCtrls, color_lamp;

{ ****************************************************** }
{   Created by: С.П.Подъячев S.P.Podyachev 20.08.2025    }
{ ****************************************************** }

type
  { TBlinkLamp Pulse Light indicator}

  TBlinkLamp = class(TColorLamp)
  private
    FTimer: TTimer;
    FTimeOnMS, FTimeOffMS: cardinal;
    FFadeStep: integer;
    FFadeIn: boolean;
    //fFadeState: byte;
    FMode: byte;
    FOnTimeOn, FOnTimeOff: TNotifyEvent;
    SavedBrigthness: byte; // хранит FBraightness пока Fade in/out
    function GetBlinkInterval: Integer;
    procedure BlinkTimerTimer(Sender: TObject);
    procedure FadeTimerTimer(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure StartBlink(TimeOn_ms: word = 150; TimeOff_ms: word = 350);
    procedure StartFadeInOut(StepTime_ms: word = 40; StepCount: byte = 25);
    procedure StopAndTurnOn;
    procedure StopAndTurnOff;
    function  IsTimerOn: Boolean;
  published
    property LampColor default lciLime;
    property OnTimeOn: TNotifyEvent read FOnTimeOn write FOnTimeOn;
    property OnTimeOff: TNotifyEvent read FOnTimeOff write FOnTimeOff;
  end;


implementation

{ TBlinkLamp }

Const
  mStop = 0;
  mBlink = 1;
  mFade = 2;

constructor TBlinkLamp.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  SetColorId(lciLime);
  FTimer := TTimer.Create(Self);
  FMode := mStop;
end;

destructor TBlinkLamp.Destroy;
begin
  FTimer.Enabled := False;
  FTimer.Free;
  inherited Destroy;
end;


function TBlinkLamp.GetBlinkInterval: Integer;
begin
  Result:= FTimer.Interval;
end;

procedure TBlinkLamp.BlinkTimerTimer(Sender: TObject);
begin
  // Инвертируем состояние для мигания
  Toggle;
  if IsOn then
  begin
    FTimer.Interval:= FTimeOnMS;
    if Assigned(FOnTimeOn) then FOnTimeOn(Self);
  end
  else
  begin
    FTimer.Interval:= FTimeOffMS;
    if Assigned(FOnTimeOff) then FOnTimeOff(Self);
  end;
end;

procedure TBlinkLamp.StartBlink(TimeOn_ms: word = 150; TimeOff_ms: word = 350);

  function SetInterval(AValue: word): cardinal;
  begin
    if AValue < 20 then Result := 20 // Минимальный интервал
    else
      if AValue > 2000 then Result := 2000 // Максимальный интервал
        else
          Result := AValue;
  end;

begin
  FTimer.Enabled := False;
  FTimeOnMS:= SetInterval(TimeOn_ms);
  FTimeOffMS:= SetInterval(TimeOff_ms);
  FTimer.OnTimer := BlinkTimerTimer;
  FTimer.Interval:= FTimeOnMS; // начинаем  с On
  TurnOn;  // Убедимся, что светодиод включен для начала мигания
  FMode := mBlink;
  FTimer.Enabled := True;
end;



procedure TBlinkLamp.StartFadeInOut(StepTime_ms: word = 40; StepCount: byte = 25);
begin
  FTimer.Enabled := False;
  if StepCount < 1 then StepCount:=1;
  if StepTime_ms < 1 then FTimer.Interval:= 1
  else FTimer.Interval:= StepTime_ms;
  FFadeStep:= ((255 - MinBrightness)+1) div StepCount;
  if FFadeStep < 1 then FFadeStep:=1;
  FTimer.OnTimer := FadeTimerTimer;
  SavedBrigthness:= Brightness;
  Brightness:= MinBrightness;
  FFadeIn := True;
  TurnOn;  // Убедимся, что светодиод включен для FadeIn
  FMode := mFade;
  FTimer.Enabled := True;
end;

procedure TBlinkLamp.FadeTimerTimer(Sender: TObject);
var tb: integer;
begin
  tb:= Brightness;
  if FFadeIn then
  begin
    inc(tb, FFadeStep);
    if tb >= 255 then
    begin
      FFadeIn:= False;
      tb:= 255;
    end
  end
  else
  begin
    dec(tb, FFadeStep);
    if tb <= MinBrightness then
    begin
      FFadeIn:= True;
      tb:= MinBrightness;
    end;
  end;
  Brightness:= tb;
end;

procedure TBlinkLamp.StopAndTurnOn;
begin
  FTimer.Enabled := False;
  if FMode = mFade then Brightness:= SavedBrigthness;
  FMode := mStop;
  TurnOn;
end;

procedure TBlinkLamp.StopAndTurnOff;
begin
  FTimer.Enabled := False;
  if FMode = mFade then Brightness:= SavedBrigthness;
  FMode := mStop;
  TurnOff;
end;

function TBlinkLamp.IsTimerOn: Boolean;
begin
  Result:= FTimer.Enabled;
end;

end.

