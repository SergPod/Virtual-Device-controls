{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit vdevice;

{$warn 5023 off : no warning about unused units}
interface

uses
  color_lamp, slide_switch, vdevice_reg, blink_lamp, dm_display, vu_meter, 
  LazarusPackageIntf;

implementation

procedure Register;
begin
  RegisterUnit('vdevice_reg', @vdevice_reg.Register);
end;

initialization
  RegisterPackage('vdevice', @Register);
end.
