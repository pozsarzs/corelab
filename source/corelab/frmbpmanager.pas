{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmbpmanager.pas                                                         | }
{ | Breakpoint Manager form                                                  | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmbpmanager;
{$MODE OBJFPC}{$H+}
interface
uses
  Buttons, Classes, Controls, Dialogs, ExtCtrls, Forms, Graphics, StdCtrls,
  SysUtils, breakpointframe, uconfig, ubreakpoint, ucommon;
type
  { TForm10 }
  TForm10 = class(TForm)
    Bevel1:     TBevel;
    Button1:    TButton;
    Button2:    TButton;
    Button3: TButton;
    ScrollBox1: TScrollBox;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormShow(Sender: TObject);
  private
    FBreakpointList: TBreakpointList;
  public
    destructor Destroy; override;
    property BreakpointList: TBreakpointList write FBreakpointList;
  end;
var
  Form10: TForm10;

implementation

{$R *.lfm}

{ TForm10 }

// ---- PUBLIC METHODS ----

// DESTROY FORM
destructor TForm10.Destroy;
begin
  while ScrollBox1.ControlCount > 0 do ScrollBox1.Controls[0].Free;
  inherited Destroy;
end;

// ---- EVENT HANDLER METHODS ----

// APPLY
procedure TForm10.Button1Click(Sender: TObject);
var
  Addr:       DWord;
  BPLine:     TFrame1;
  Breakpoint: TBreakpoint;
  i:          Integer;
  s:          string;
begin
  if not Assigned(FBreakpointList) then Exit;
  GlobalSimLock.Acquire;
  try
    FBreakpointList.Clear;
    for i := 0 to ScrollBox1.ControlCount - 1 do
    begin
      if not (ScrollBox1.Controls[i] is TFrame1) then Continue;
      BPLine := TFrame1(ScrollBox1.Controls[i]);
      s := RemoveSpace(Trim(BPLine.Edit1.Text));
      if (Length(s) > 0) and TryStrToDWord('$' + s, Addr) then
      begin
        Breakpoint := TBreakpoint.Create;
        Breakpoint.Address := Addr;
        Breakpoint.Enabled := BPLine.CheckBox1.Checked;
        FBreakpointList.Add(Breakpoint);
      end;
    end;
  finally
    GlobalSimLock.Release;
  end;
  Close;
end;

// ADD NEW LINE
procedure TForm10.Button2Click(Sender: TObject);
var
  BPLine: TFrame1;
begin
  BPLine := TFrame1.Create(nil);
  BPLine.Top := ScrollBox1.ControlCount * BPLine.Height;
  BPLine.Align := alTop;
  BPLine.Parent := ScrollBox1;
end;

// SHOW FORM
procedure TForm10.FormShow(Sender: TObject);
var
  i:      Integer;
  BPLine: TFrame1;
  s:      string;
begin
  // retrieve settings
  with uconfig.AppConfig.BPManagerConfig do
  begin
    Form10.Top := top;
    Form10.Left := left;
    Form10.Height := height;
    Form10.Width := width;
  end;
  // clear scrollbox
  while ScrollBox1.ControlCount > 0 do ScrollBox1.Controls[0].Free;
  // make lines
  if not Assigned(FBreakpointList) then Exit;
  for i := 0 to FBreakpointList.Count - 1 do
  begin
    BPLine := TFrame1.Create(nil);
    s := '';
    if FormatHexValue(IntToHex(FBreakpointList.Items[i].Address, 6), 6, s)
      then BPLine.Edit1.Text := s
      else BPLine.Edit1.Text := '00 00 00';
    BPLine.CheckBox1.Checked := FBreakpointList.Items[i].Enabled;
    BPLine.Parent := ScrollBox1;
    BPLine.Top := ScrollBox1.ControlCount * BPLine.Height;
    BPLine.Align := alTop;
    BPLine.Parent := ScrollBox1;
  end;
end;

// CLOSE
procedure TForm10.Button3Click(Sender: TObject);
begin
  Close;
end;

// CLOSE FORM
procedure TForm10.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  // store settings
  with uconfig.AppConfig.BPManagerConfig do
  begin
    top := Form10.Top;
    left := Form10.Left;
    height := Form10.Height;
    width := Form10.Width;
  end;
end;

end.

