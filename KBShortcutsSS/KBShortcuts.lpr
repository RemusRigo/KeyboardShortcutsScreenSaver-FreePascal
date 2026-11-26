{--------------------------------------------------------------------------------------------------
   KBShortcutsSS: KBShortcutsSS.lpr
      © 2026 Remus Rigo
         v1.1.20261126
--------------------------------------------------------------------------------------------------}

program KBShortcuts;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  {$IFDEF HASAMIGA}
  athreads,
  {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, LCLType, SysUtils,
  wndSS, wndCfg, libData;

{$R *.res}

var
   prm: string;

begin
   RequireDerivedFormResource:=True;
   Application.Scaled:=True;
   {$PUSH}{$WARN 5044 OFF}
   Application.MainFormOnTaskbar:=False;
   {$POP}
   //Application.Initialize;
   //Application.CreateForm(TfrmSS, frmSS);
   //Application.Run;

   Application.Initialize;

   // Windows starts a screensaver with no arguments when it wants the settings dialog
   if ParamCount > 0 then
      prm:=Copy(LowerCase(Trim(ParamStr(1))), 1, 2)
   else
      prm:='/c';

   begin
      case prm of
         '/s':
            Application.CreateForm(TfrmSS, frmSS);

         '/c':
         begin
            Application.CreateForm(TfrmCfg, frmCfg);
         end;

         '/p':
         begin
            // Preview mode – usually ignore or handle differently
            Halt;
         end;

      else

         begin
         // Default: act like /s
         Application.CreateForm(TfrmSS, frmSS);
         end;
      end;
   end;
   Application.Run;
end.
