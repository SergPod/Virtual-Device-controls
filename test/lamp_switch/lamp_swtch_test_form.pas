unit lamp_swtch_test_form;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Spin,
  slide_switch, color_lamp, blink_lamp;

type
  TLeds = array [0..5] of TBlinkLamp;

  { TForm1 }

  TForm1 = class(TForm)
    Button1: TButton;
    cbEnableSwitch1: TCheckBox;
    Label1: TLabel;
    Panel1: TPanel;
    SpinEdit1: TSpinEdit;
    Switch1, Switch2: TSlideSwitch;
    Led1: TColorLamp;
    BLed: TBlinkLamp;
    procedure Button1Click(Sender: TObject);
    procedure cbEnableSwitch1Change(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure SpinEdit1Change(Sender: TObject);
    procedure Switch1Change(Sender: TObject);
    procedure Switch2Change(Sender: TObject);
  private

  public
    Leds: TLeds;
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.Switch1Change(Sender: TObject);
begin
  if TSlideSwitch(Sender).IsOn then
  begin
    Led1.IsOn := True;
    Caption := 'включен Переключатель';
  end
  else
  begin
    Caption := 'выключен Переключатель';
    Led1.IsOn := False;
  end;
end;


procedure TForm1.FormCreate(Sender: TObject);
var
  i, x, y: integer;
begin
  y := 10;
  Switch1 := TSlideSwitch.Create(Self);
  Switch1.Parent := Panel1;
  Switch1.Left := 10;
  Switch1.Top := y;
  Switch1.TabOrder := 1;
  Switch1.Width:= Switch1.Width*7 div 4;
  Switch1.Height:= Switch1.Height*7 div 4;
  //Switch1.ThumbColor:=clBlack;
  //Switch1.BorderWidth := 2;

  Led1 := TBlinkLamp.Create(Self);
  Led1.Parent := Panel1;
  Led1.Left := Switch1.Left + Switch1.Width + 10;
  Led1.Top := y - (Led1.Height - Switch1.Height) div 2;
  Led1.IsOn := Switch1.IsOn;
  Switch1.OnChange := @Switch1Change;
  Switch1.FrameShape:= sfRect;

  x := Button1.Left+24;
  y := Button1.Top + Button1.Height + 20;
  for i := 0 to 5 do
  begin
    Leds[i] := TBlinkLamp.Create(Self);
    with Leds[i] do
    begin
      Parent := Self;
      Width:= 25;
      Height:= 25;
      FrameShape := TLampFrameShape(i mod (Ord(lsTriangleDown) + 1));
      LampColor := TLampColorID(i);
      Left := x;
      Top := y;
      if FrameShape in [lsTriangleUp, lsTriangleDown] then
        BorderWidth := BorderWidth div 2;
      //BorderColor:= clGreen;
      // Width:= 37;
      // Height:=37;
      x := x + Width + 24;
    end;
  end;
  Switch2 := TSlideSwitch.Create(Self);
  Switch2.Parent := Self;
  Switch2.Left := Label1.Left + Label1.Width + 35;
  Switch2.Top := Label1.Top-5;
  Switch2.Width:= 90;
  Switch2.Height:= 48;

  Switch2.OnChange := @Switch2Change;
end;

procedure TForm1.SpinEdit1Change(Sender: TObject);
var i: integer;
begin
  for i := 0 to 1 do
  with Leds[i] do
  if FrameShape in [lsTriangleUp, lsTriangleDown] then
     BorderWidth := SpinEdit1.Value div 2
  else
    BorderWidth := SpinEdit1.Value;
  Switch1.BorderWidth:= SpinEdit1.Value;
  Switch2.BorderWidth:= SpinEdit1.Value;
end;

procedure TForm1.Button1Click(Sender: TObject);
var
  i: integer;
begin
  for i := 0 to 5 do
    Leds[i].Toggle;
end;

procedure TForm1.cbEnableSwitch1Change(Sender: TObject);
begin
  Switch1.Enabled := not cbEnableSwitch1.Checked;
  Switch2.Enabled := Switch1.Enabled;
  Leds[0].Enabled := Switch1.Enabled;
  Leds[1].Enabled := Switch1.Enabled;
  Leds[2].Enabled := Switch1.Enabled;
  Leds[3].Enabled := Switch1.Enabled;
  Leds[4].Enabled := Switch1.Enabled;
  Leds[5].Enabled := Switch1.Enabled;
end;

procedure TForm1.Switch2Change(Sender: TObject);
begin
  if Switch2.IsOn then
  begin
    Leds[0].StartBlink;
    Leds[1].StartBlink(750, 250);
    //Leds[2].StartFadeInOut(250, 2);
    Leds[3].StartBlink;
    Leds[4].StartFadeInOut(250, 2);
    Leds[5].StartFadeInOut();
  end
  else
  begin
    Leds[0].StopAndTurnOn;
    Leds[1].StopAndTurnOn;
   // Leds[2].StopAndTurnOn;
    Leds[3].StopAndTurnOff;
    Leds[4].StopAndTurnOff;
    Leds[5].StopAndTurnOff;
  end;
end;


end.
