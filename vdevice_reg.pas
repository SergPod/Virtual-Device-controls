unit vdevice_reg; // virt. device controls  vd_controls_reg
{
 Предполагается тут будут компоненты для панели управдения виртуальным прибором.
}
{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ (c) S.P.Pod'yachev 2025 still in progress, Delphi пока не поддерживается}

interface

uses Classes,
{$IFDEF FPC}
  LResources,
{$ELSE}
  VCL.Imaging.pngimage,
{$ENDIF}
 color_lamp, blink_lamp, slide_switch, dm_display, vu_meter;
{***************************************************}
{ Register Sgraph components                        }
{***************************************************}
{:}

procedure Register;

implementation


procedure Register;
begin
 RegisterComponents('VD Controls', [TColorLamp, TBlinkLamp, TSlideSwitch,
                                TDMeterDisplay, TVUMeter]);
 //RegisterNonActiveX([], axrComponentOnly);
end;
{ Назначение RegisterNonActiveX: Эта процедура сообщает IDE Delphi, что
перечисленные компоненты НЕ должны быть доступны для использования
в технологии ActiveX
 Параметр axrComponentOnly: Это флаг, который уточняет, как именно компонент
должен быть исключён из поддержки ActiveX. Конкретно axrComponentOnly означает,
что компонент является чисто визуальным компонентом (потомком TComponent или
TGraphicControl), который не предоставляет и не требует ActiveX-интерфейсов.
}
initialization

{$IFDEF FPC}
  {$I res_laz/vdevice_icons.lrs}
{$ELSE}  todo
{$ENDIF}
end.

