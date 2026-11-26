{--------------------------------------------------------------------------------------------------
   KBShortcutsSS: wndSS
      © 2026 Remus Rigo
         v1.1.20261126
--------------------------------------------------------------------------------------------------}

unit wndSS;

{$mode ObjFPC}{$H+}

interface

uses
   Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls, Registry, Types, Math,
   libData;

type

   { TfrmSS }

   TfrmSS = class(TForm)
      lblMsg: TLabel;
      tmrMsg: TTimer;
      tmrMove: TTimer;
      procedure FormCreate(Sender: TObject);
      procedure FormDestroy(Sender: TObject);
      procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
      procedure FormMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
      procedure FormMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
      procedure tmrMoveTimer(Sender: TObject);
      procedure tmrMsgTimer(Sender: TObject);
   private
      LastX, LastY: Integer;
      dx, dy: Integer;
      reg: TRegistry;
      catWindows, catExcel, catWord, catBrowser: Boolean;
      dbMsg: TStringList;
   public

   end;

var
   frmSS: TfrmSS;

implementation

{$R *.lfm}

{ TfrmSS }

procedure TfrmSS.FormCreate(Sender: TObject);
var
   i: Integer;
   VirtualRect: TRect;
begin
   {Cover every monitor: the form spans the union of all monitor rectangles}
   VirtualRect:=Screen.Monitors[0].BoundsRect;
   for i:=1 to Screen.MonitorCount-1 do
      UnionRect(VirtualRect, VirtualRect, Screen.Monitors[i].BoundsRect);
   BoundsRect:=VirtualRect;

   Randomize;

   {Mouse events over the label should also close the screensaver}
   lblMsg.OnMouseMove:=@FormMouseMove;
   lblMsg.OnMouseDown:=@FormMouseDown;

   LastX:=Mouse.CursorPos.X;   // Initial Cursor Position
   LastY:=Mouse.CursorPos.Y;

   dx:=2;   // Direction X
   dy:=2;   // Direction Y

   lblMsg.Caption:=dbWindows[High(dbWindows)];

   {Defaults: all categories on (used when the registry key does not exist yet)}
   catWindows:=True;
   catExcel:=True;
   catWord:=True;
   catBrowser:=True;

   {Read settings from registry}
   reg := TRegistry.Create(KEY_READ);
   try
      reg.RootKey := HKEY_CURRENT_USER;
      if reg.OpenKeyReadOnly('\Software\Remus RIGO\SS\KB Shortcuts') then
      begin
         if Reg.ValueExists('catWindows') then
            catWindows:=Reg.ReadBool('catWindows')
         else
            catWindows:=True;
         if Reg.ValueExists('catExcel') then
            catExcel:=Reg.ReadBool('catExcel')
         else
            catExcel:=True;
          if Reg.ValueExists('catWord') then
            catWord:=Reg.ReadBool('catWord')
         else
            catWord:=True;
          if Reg.ValueExists('catBrowser') then
            catBrowser:=Reg.ReadBool('catBrowser')
         else
            catBrowser:=True;
        reg.CloseKey;
      end;
   finally
      reg.Free;
   end;

   {Initialize Message Shortcuts}
   dbMsg:=TStringList.Create;
   if catWindows then
      dbMsg.AddStrings(dbWindows);
   if catExcel then
      dbMsg.AddStrings(dbExcel);
   if catWord then
      dbMsg.AddStrings(dbWord);
   if catBrowser then
      dbMsg.AddStrings(dbBrowser);
end;

procedure TfrmSS.FormDestroy(Sender: TObject);
begin
   tmrMsg.Enabled:=False;
   tmrMove.Enabled:=False;
   FreeAndNil(dbMsg);
end;

procedure TfrmSS.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
   Application.Terminate;
end;

procedure TfrmSS.FormMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
   Application.Terminate;
end;

procedure TfrmSS.FormMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
   if (Abs(Mouse.CursorPos.X-LastX) > 5) or (Abs(Mouse.CursorPos.Y-LastY) > 5) then
      Application.Terminate;
end;

procedure TfrmSS.tmrMoveTimer(Sender: TObject);
var
   NewLeft, NewTop, MaxLeft, MaxTop: Integer;
begin
   NewLeft:=lblMsg.Left+dx;
   NewTop:=lblMsg.Top+dy;
   MaxLeft:=Max(0, ClientWidth-lblMsg.Width);
   MaxTop:=Max(0, ClientHeight-lblMsg.Height);

   // Bounce off the edges; clamp so a wider/taller caption can't leave the label stuck outside
   if NewLeft <= 0 then
   begin
      NewLeft:=0;
      dx:=Abs(dx);
   end
   else if NewLeft >= MaxLeft then
   begin
      NewLeft:=MaxLeft;
      dx:=-Abs(dx);
   end;

   if NewTop <= 0 then
   begin
      NewTop:=0;
      dy:=Abs(dy);
   end
   else if NewTop >= MaxTop then
   begin
      NewTop:=MaxTop;
      dy:=-Abs(dy);
   end;

   lblMsg.SetBounds(NewLeft, NewTop, lblMsg.Width, lblMsg.Height);
end;

procedure TfrmSS.tmrMsgTimer(Sender: TObject);
begin
   if Assigned(dbMsg) and (dbMsg.Count>0) then
   begin
      lblMsg.Caption:=dbMsg[Random(dbMsg.count)];
   end;
end;

end.

