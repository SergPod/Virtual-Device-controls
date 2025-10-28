unit DM_dispaly_GC_test_form;
{ тест цифрового табло}

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, Spin,
  StdCtrls, dm_display;

type

  { TForm1 }

  TForm1 = class(TForm)
    cbEnabled: TCheckBox;
    AutoWidth: TCheckBox;
    fseV: TFloatSpinEdit;
    Label1: TLabel;
    lblFR: TLabel;
    Label3: TLabel;
    Panel1: TPanel;
    seML: TSpinEdit;
    seFR: TSpinEdit;
    seBorder: TSpinEdit;
    procedure AutoWidthChange(Sender: TObject);
    procedure cbEnabledChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure fseVChange(Sender: TObject);
    procedure seBorderChange(Sender: TObject);
    procedure seFRChange(Sender: TObject);
    procedure seMLChange(Sender: TObject);
  private
    DT: TDMeterDisplay;
  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  DT:= TDMeterDisplay.Create(Self);
  DT.Parent:= Self;
  DT.Height:= 23*2;
  DT.Width:= 57*2; // for 4.1 w~2.5*h
  DT.Value:= fseV.Value;
  DT.Font.Height:= DT.Height;
  DT.Left:= seFR.Left + seFR.Width + 40;
  DT.Top := lblFR.Top+25;
  DT.BorderStyle := rbsLowered;
  DT.AutoWidth:= True;
  Self.seBorderChange(nil);
  seML.MaxValue:=  DMSTR_MaxDigits;
  seML.MinValue:= DMSTR_MinDigits;
  seML.Value:= DT.DigitPlaces;
  seFR.MaxValue:= DMSTR_MaxDigits-1;
  seFR.MinValue := 0;
  seFR.Value:= DT.Range;
  fseV.Value:= DT.Value;
  AutoWidth.Checked:= DT.AutoWidth;
  cbEnabled.Checked:= DT.Enabled;
end;

procedure TForm1.cbEnabledChange(Sender: TObject);
begin
  if Assigned(DT) then
    DT.Enabled:= cbEnabled.Checked;
end;

procedure TForm1.AutoWidthChange(Sender: TObject);
begin
  DT.AutoWidth:= AutoWidth.Checked;
end;

procedure TForm1.fseVChange(Sender: TObject);
begin
  DT.Value:= fseV.Value;
end;

procedure TForm1.seBorderChange(Sender: TObject);
var ti : integer;
begin
  ti:= seBorder.Value;
  if ti<0 then ti:=0;
  DT.BorderWidth:= ti;
  //ti:= Math.EnsureRange(ti, integer(rbsNone), integer(rbsFrame));
  //DT.BorderStyle:= TRectBorderStyle(ti);}
end;

procedure TForm1.seFRChange(Sender: TObject);
begin
  DT.Range:= seFR.Value;
end;

procedure TForm1.seMLChange(Sender: TObject);
begin
  DT.DigitPlaces:= seML.Value;
end;




end.

