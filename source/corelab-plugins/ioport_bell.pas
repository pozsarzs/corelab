{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | ioport_bell.pas                                                          | }
{ | BELL device output module                                                | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

library ioport_bell;
{$MODE OBJFPC}{$H+}
{$I define.pas}
uses
  CMem, Classes, SysUtils, core_ioport;
type
  { TBELLPort }
  TBELLPort = class(TIOPort)
  protected
  public
    constructor Create; override;
    procedure Reset; override;
    function ReadPort(APort: Word): Byte; override;
    procedure WritePort(APort: Word; AValue: Byte); override;
  end;

{ TBELLPort }

// ---- PUBLIC METHODS ----
 
// CREATE TBELLPORT INSTANCE
constructor TBELLPort.Create;
begin
  inherited Create;
  FModname := 'BELL device';
  FDescription := 'It rings at a value greater than zero.';
  FHasPanel := false;
  Reset;
end;

// RESET VIRTUAL PORT
procedure TBELLPort.Reset;
begin
end;

// READ VIRTUAL PORT
function TBELLPort.ReadPort(APort: Word): Byte;
begin
  if FEnabled and (APort = 0)
    then Result := $00
    else Result := $FF;
end;

// WRITE VIRTUAL PORT
procedure TBELLPort.WritePort(APort: Word; AValue: Byte);
begin
  if FEnabled and (APort = 0) then
    if AValue > 0 then Beep;
end;

// ---- EXPORTABLE FUNCTIONS AND PROCEDURES ----

function CreatePort: TIOPort; CALLTYPE; export;
begin
  try
    Result := TBELLPort.Create;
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

// ---- EXPORTED FUNCTIONS AND PROCEDURES ----

exports CreatePort name 'ioport_create';
exports DestroyPort name 'ioport_destroy';
exports SetIntHandler name 'ioport_setinthandler';
exports LoadState name 'ioport_loadstate';
exports SaveState name 'ioport_savestate';

begin
end.
