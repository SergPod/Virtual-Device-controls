unit scale_uvmeter_test_form;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  vu_meter;

type

  { TForm1 }

  TForm1 = class(TForm)
    procedure FormCreate(Sender: TObject);
  private

  public
    HS, HS1: TTickedScale;
    VS, VS1: TTickedScale;
    HB, HB1: TVUMeter;
    VB, VB1: TVUMeter;
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

const V = 7.5;
{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  HS := TTickedScale.Create(Self);
  HS.Parent := Self;
  HS.TickSide := tsBottom;
  HS.Left := 10;
  HS.Top := 10;
  HS.Width := 200;
  HS.Height := 50;

  HB := TVUMeter.Create(Self);
  HB.Parent := Self;
  HB.TickSide := tsBottom;
  HB.Left := 230;
  HB.Top := 10;
  HB.Width := 220;
  HB.Height := 60;
  HB.Value := V;
  HB.TickSet := en11Ticks;

  HS1 := TTickedScale.Create(Self);
  HS1.Parent := Self;
  HS1.Left := 10;
  HS1.Top := 80;
  HS1.Width := 200;
  HS1.Height := 60;

  HS1.TickSide := tsTop;
  HS1.TickSet := en11Ticks;
  HS1.SetMinMax(-10, 0);

  HB1 := TVUMeter.Create(Self);
  HB1.Parent := Self;
  HB1.Left := 230;
  HB1.Top := 100;
  HB1.Width := 220;
  HB1.Height := 60;
  HB1.Value := V;
  HB1.TickSide := tsTop;

  VS := TTickedScale.Create(Self);
  VS.Parent := Self;
  VS.TickSide := tsRight;
  VS.Left := 30;
  VS.Top := 180;
  VS.Width := 50;
  VS.Height := 230;
  VS.SetMinMax(-10, 0);

  VB := TVUMeter.Create(Self);
  VB.Parent := Self;
  VB.TickSide := tsRight;
  VB.Left := 230;
  VB.Top := 180;
  VB.Width := 60;
  VB.Height := 230;
  VB.Value := V;

  VS1 := TTickedScale.Create(Self);
  VS1.Parent := Self;
  VS1.Left := 110;
  VS1.Top := 180;
  VS1.Width := 60;
  VS1.Height := 230;
  VS1.TickSide := tsLeft;
  VS1.TickSet := en11Ticks;

  VB1 := TVUMeter.Create(Self);
  VB1.Parent := Self;
  VB1.Left := 370;
  VB1.Top := 180;
  VB1.Width := 70;
  VB1.Height := 230;
  VB1.TickSide := tsLeft;
  VB1.TickSet := en11Ticks;
  VB1.Value := V;
end;

end.
