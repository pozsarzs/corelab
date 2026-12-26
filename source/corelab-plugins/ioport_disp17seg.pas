{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | ioport_disp17segbcd.pas                                                  | }
{ | 7 segments display output module                                         | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

library ioport_disp17seg;
{$MODE OBJFPC}{$H+}
{$I define.pas}
uses
  CMem, Classes, Controls, ExtCtrls, Forms, Interfaces, StdCtrls, SysUtils,
  core_ioport, core_gioport, display_til302;
type
  { TDisp17seg }
  TDisp17seg = class(TGIOPort)
  private
    FValue:     Byte;
  protected
    FPanel:     TPanel;
    FPaintBox:  TPaintBox;
    FDP:        TDisplayTIL302;
    procedure PaintBoxPaint(Sender: TObject);
    procedure UpdateDisplay;
  public
    constructor Create; override;
    destructor Destroy; override;
    procedure Reset; override;
    function ReadPort(APort: Word): Byte; override;
    procedure WritePort(APort: Word; AValue: Byte); override;
    function LoadState(AStream: TStream): Boolean; override;
    function SaveState(AStream: TStream): Boolean; override;
    procedure CreatePanel; override;
    procedure FreePanel; override;
  end;
var
  AppInitialized: Boolean = False;

{$I BCD7seg_7447.pas}

{ TDisp17seg }

// ---- PROTECTED METHODS ----

// PAINTBOX ONPAINT EVENT
procedure TDisp17seg.PaintBoxPaint(Sender: TObject);
begin
    FDP.RenderTo(FPaintBox.Canvas, 1, 1);
end;

// UPDATE DISPLAY
procedure TDisp17seg.UpdateDisplay;
var
  Value: Byte;
begin
  Value := FValue;
  with FDP do
  begin
    case FDataOutMode of
      lmDirect: begin
                  if FDataOutNegation then Value := not Value;
                  SetRightDot((Value and $80) > 0);
                  SetSegments(Value and $7F);
                end;
      lmBCD:    begin
                  SetRightDot((Value and $80) > 0);
                  SetSegments(BCD7seg_7447[Value and $0F]);
                end;
    end;
  end;
  if Assigned(FPaintBox) then FPaintBox.Invalidate;
end;

// ---- PUBLIC METHODS ----

// CREATE TDISP17SEG INSTANCE
constructor TDisp17seg.Create;
begin
  inherited Create;
  FModname := '7 segments display';
  FDescription := 'TIL302 style display with direct inversable and BCD input.';
  FHasPanel := true;
  FLatchedOutput := true;
  FDP := TDisplayTIL302.Create;
  FDP.Reset;
end;

// DESTROY TDISP17SEG INSTANCE
destructor TDisp17seg.Destroy;
begin
  FreePanel;
  FreeAndNil(FDP);
  inherited Destroy;
end;

// RESET PORT
procedure TDisp17seg.Reset;
begin
  FValue := 0;
  FDP.Reset;
  if Assigned(FPaintBox) then FPaintBox.Invalidate;
end;

// READ PORT
function TDisp17seg.ReadPort(APort: Word): Byte;
begin
  if FEnabled and (APort = 0) then Result := 0 else Result := $FF;
end;

// WRITE PORT
procedure TDisp17seg.WritePort(APort: Word; AValue: Byte);
begin
  if FEnabled and (APort = 0) then
  begin
    FValue := AValue;
    UpdateDisplay;
  end;
end;

// LOAD SAVED STATE
function TDisp17seg.LoadState(AStream: TStream): Boolean;
begin
  Result := inherited LoadState(AStream);
  if Result then
    try
      AStream.ReadBuffer(FValue, SizeOf(FValue));
      UpdateDisplay;
    except
      Result := False;
    end;
end;

// SAVE ACTUAL STATE
function TDisp17seg.SaveState(AStream: TStream): Boolean;
begin
  Result := inherited SaveState(AStream);
  if Result then
    try
      AStream.WriteBuffer(FValue, SizeOf(FValue));
    except
      Result := False;
    end;
end;

// CREATE PANEL
procedure TDisp17seg.CreatePanel;
begin
  if Assigned(FPanelForm) then exit;

  if not AppInitialized then
  begin
    Application.Initialize;
    AppInitialized := True;
  end;

  FPanelForm := TForm.Create(nil);
  with FPanelForm do
  begin
    Caption := StrPas(FPanelCaption);
    Position := poDesigned;
    BorderIcons := [biSystemMenu, biMinimize];
  end;

  FPanel := TPanel.Create(FPanelForm);
  with FPanel do
  begin
    Parent := FPanelForm;
    BevelInner := bvLowered;
    BevelOuter := bvLowered;
    ClientWidth := 104 + FrameX;
    ClientHeight := 94 + FrameY;
    Left := 8;
    Top := 8;
  end;

  FPaintBox := TPaintBox.Create(FPanelForm);
  FPaintBox.Parent := FPanel;
  FPaintBox.Align := alClient;
  FPaintBox.OnPaint := @PaintBoxPaint;
  
  with FPanelForm do
  begin
    ClientWidth := FPanel.Width + 16;
    ClientHeight := FPanel.Height + 16;
    FPanelLeft := Left;
    FPanelTop := Top;
    FPanelHeight := Height;
    FPanelWidth := Width;
    Constraints.MinWidth := Width;
    Constraints.MaxWidth := Width;
    Constraints.MinHeight := Height;
    Constraints.MaxHeight := Height;
  end;
end;

// DESTROY PANEL
procedure TDisp17seg.FreePanel;
begin
  FPaintBox := nil;
  FPanel := nil;
  inherited FreePanel;
end;

// ---- EXPORTABLE FUNCTIONS AND PROCEDURES ----

function CreatePort: TIOPort; CALLTYPE; export;
begin
  try
    Result := TDisp17seg.Create;
  except
    Result := nil;
  end;
end;

procedure DestroyPort(APort: TIOPort); CALLTYPE; export;
begin
  try
    if Assigned(APort) then APort.Free;
  except
  end;
end;

procedure SetIntHandler(APort: TIOPort; AIntProc: TInterruptCallback; AIntVect: Byte); CALLTYPE; export;
begin
  try
    if Assigned(APort) then
    begin
      APort.OnInterrupt := AIntProc;
      APort.IntVector := AIntVect;
    end;
  except
  end;
end;

function LoadState(APort: TIOPort; AStream: TStream): Boolean; CALLTYPE; export;
begin
  try
    if Assigned(APort)
      then Result := APort.LoadState(AStream)
      else Result := False;
  except
    Result := False;
  end;
end;

function SaveState(APort: TIOPort; AStream: TStream): Boolean; CALLTYPE; export;
begin
  try
    if Assigned(APort)
      then Result := APort.SaveState(AStream)
      else Result := False;
  except
    Result := False;
  end;
end;

procedure CreatePanel(APort: TIOPort); CALLTYPE; export;
begin
  try
    if Assigned(APort) and (APort is TDisp17seg)
      then TDisp17seg(APort).CreatePanel;
  except
  end;
end;

procedure FreePanel(APort: TIOPort); CALLTYPE; export;
begin
  try
    if Assigned(APort) and (APort is TGIOPort)
      then TGIOPort(APort).FreePanel;
  except
  end;
end;

procedure ShowPanel(APort: TIOPort); CALLTYPE; export;
begin
  try
    if Assigned(APort) and (APort is TGIOPort)
      then TGIOPort(APort).ShowPanel;
  except
  end;
end;

procedure HidePanel(APort: TIOPort); CALLTYPE; export;
begin
  try
    if Assigned(APort) and (APort is TGIOPort)
      then TGIOPort(APort).HidePanel;
  except
  end;
end;

procedure RenamePanel(APort: TIOPort; ACaption: PChar); CALLTYPE; export;
begin
  try
    if Assigned(APort) and (APort is TGIOPort)
      then TGIOPort(APort).RenamePanel(ACaption);
  except
  end;
end;

function ResizePanel(APort: TIOPort; AWidth, AHeight: Integer): Boolean; CALLTYPE; export;
begin
  Result := False;
  try
    if Assigned(APort) and (APort is TGIOPort) 
      then Result := TGIOPort(APort).ResizePanel(AWidth, AHeight);
  except
    Result := False;
  end;
end;

function MovePanel(APort: TIOPort; ALeft, ATop: Integer): Boolean; CALLTYPE; export;
begin
  Result := False;
  try
    if Assigned(APort) and (APort is TGIOPort)
      then Result := TGIOPort(APort).MovePanel(ALeft, ATop);
  except
    Result := False;
  end;
end;

// ---- EXPORTED FUNCTIONS AND PROCEDURES ----

exports CreatePort name 'ioport_create';
exports DestroyPort name 'ioport_destroy';
exports SetIntHandler name 'ioport_setinthandler';
exports LoadState name 'ioport_loadstate';
exports SaveState name 'ioport_savestate';
exports CreatePanel name 'ioport_createpanel';
exports FreePanel name 'ioport_freepanel';
exports HidePanel name 'ioport_hidepanel';
exports ShowPanel name 'ioport_showpanel';
exports RenamePanel name 'ioport_renamepanel';
exports ResizePanel name 'ioport_resizepanel';
exports MovePanel name 'ioport_movepanel';

begin
end.
