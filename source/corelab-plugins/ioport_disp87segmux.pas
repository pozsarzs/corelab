{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | ioport_disp87segmux.pas                                                  | }
{ | 8x7 segments display output module                                       | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

library ioport_disp87segmux;
{$MODE OBJFPC}{$H+}
{$I define.pas}
uses
  CMem, Classes, Controls, ExtCtrls, Forms, Interfaces, StdCtrls, SysUtils,
  core_ioport, core_gioport, display_til302;
const
  MAXX = 7;
type
  { TDisp87segMUX }
  TDisp87segMUX = class(TGIOPort)
  private
    FValue:    array[0..MAXX] of Byte;
  protected
    FPanel:    TPanel;
    FPaintBox: TPaintBox;
    FDP:       array[0..MAXX] of TDisplayTIL302;
    FSelLine:  Byte;
    procedure PaintBoxPaint(Sender: TObject);
    procedure UpdateDisplay(AIndex: Byte);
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

{$i bcd7seg_7447.pas}

{ TDisp87segMUX }

// ---- PROTECTED METHODS ----

// PAINTBOX ONPAINT EVENT
procedure TDisp87segMUX.PaintBoxPaint(Sender: TObject);
var
  b: Byte;
begin
  for b := 0 to MAXX do FDP[b].RenderTo(FPaintBox.Canvas, 1 + (112 * b), 1);
end;

// UPDATE DISPLAY
procedure TDisp87segMUX.UpdateDisplay(AIndex: Byte);
var
  Value: Byte;
begin
  Value := FValue[AIndex];
  with FDP[AIndex] do
    case FDataInMode of
      lmDirect: begin
                  if FDataInNegation then Value := not Value;
                  SetRightDot((Value and $80) > 0);
                  SetSegments(Value and $7F);
                end;
      lmBCD:    begin
                  SetRightDot((Value and $80) > 0);
                  SetSegments(BCD7seg_7447[Value and $0F]);
                end;
    end;
end;

// ---- PUBLIC METHODS ----

// CREATE TDISP87SEGMUX INSTANCE
constructor TDisp87segMUX.Create;
var
  b: Byte;
begin
  inherited Create;
  FModname := '8-digit 7 segments multiplexed display';
  FDescription := 'TIL302 style display; A0: direct inversable input, A1: select.';
  FAddressRangeSize:= 2;
  FHasPanel := true;
  FLatchedOutput := true;
  FSelLine := 0;
  for b := 0 to MAXX do
  begin
    FDP[b] := TDisplayTIL302.Create;
    FDP[b].Reset;
  end;
end;

// DESTROY TDISP87SEGMUX INSTANCE
destructor TDisp87segMUX.Destroy;
var
  b: Byte;
begin
  FreePanel;
  for b := 0 to MAXX do FreeAndNil(FDP[b]);
  inherited Destroy;
end;

// RESET PORT
procedure TDisp87segMUX.Reset;
var
  b: Byte;
begin
  FSelLine := 0;
  FillChar(FValue, SizeOf(FValue), 0);
  for b := 0 to MAXX do FDP[b].Reset;
  if Assigned(FPaintBox) then FPaintBox.Invalidate;
end;

// READ PORT
function TDisp87segMUX.ReadPort(APort: Word): Byte;
begin
  if FEnabled then Result := 0 else Result := $FF;
end;

// WRITE PORT
procedure TDisp87segMUX.WritePort(APort: Word; AValue: Byte);
begin
  if FEnabled then
    case APort of
      0: begin
           FValue[FSelLine] := AValue;
           UpdateDisplay(FSelLine);
           if Assigned(FPaintBox) then FPaintBox.Invalidate;
         end;
      1: if AValue <= MAXX then FSelLine := AValue;
    end;
end;

// LOAD SAVED STATE
function TDisp87segMUX.LoadState(AStream: TStream): Boolean;
var
  b: Byte;
begin
  Result := inherited LoadState(AStream);
  if Result then
    try
      AStream.ReadBuffer(FSelLine, SizeOf(FSelLine));
      if FSelLine > MAXX then FSelLine := 0;
      for b := 0 to MAXX do
      begin
        AStream.ReadBuffer(FValue[b], SizeOf(FValue[b]));
        UpdateDisplay(b);
      end;
      if Assigned(FPaintBox) then FPaintBox.Invalidate;
    except
      Result := False;
    end;
end;

// SAVE ACTUAL STATE
function TDisp87segMUX.SaveState(AStream: TStream): Boolean;
var
  b: Byte;
begin
  Result := inherited SaveState(AStream);
  if Result then
    try
      AStream.WriteBuffer(FSelLine, SizeOf(FSelLine));
      for b := 0 to MAXX do
        AStream.WriteBuffer(FValue[b], SizeOf(FValue[b]));
    except
      Result := False;
    end;
end;

// CREATE PANEL
procedure TDisp87segMUX.CreatePanel;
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
    ClientWidth := (MAXX + 1) * 112 + FrameX;
    ClientHeight := 94 + FrameY;
    Left := 8;
    Top := 8;
  end;

  FPaintBox := TPaintBox.Create(FPanelForm);
  with FPaintBox do
  begin
    Parent := FPanel;
    Align := alClient;
    OnPaint := @PaintBoxPaint;
  end;
  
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
procedure TDisp87segMUX.FreePanel;
begin
  FPaintBox := nil;
  FPanel := nil;
  inherited FreePanel;
end;


// ---- EXPORTABLE FUNCTIONS AND PROCEDURES ----

function CreatePort: TIOPort; CALLTYPE; export;
begin
  try
    Result := TDisp87segMUX.Create;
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
    if Assigned(APort) and (APort is TDisp87segMUX)
      then TDisp87segMUX(APort).CreatePanel;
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
