{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | cpu_4040.pas                                                             | }
{ | Intel 4040 CPU module                                                    | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

library cpu_4040;
{$MODE OBJFPC}{$H+}{$Q-}{$R-}
{$I define.pas}
uses
  CMem, Classes, SysUtils, core_cpu, cpu_4004;
type
  { T4040CPU }
  T4040CPU = class(T4004CPU)
  private
  protected
    FRegBank: Byte;
    procedure ApplyRegBank;
    procedure DoInterrupt(AEvent: TCPUEvent; AMode: Byte = 0); override;
    procedure RunOpCode(AOC: Byte); override;
  public
    constructor Create; override;
    procedure Reset; override;
    function LoadState(AStream: TStream): Boolean; override;
    function SaveState(AStream: TStream): Boolean; override;
    procedure Step; override;
    function GetRegisterCount: Byte; override;
    function GetRegisterName(AIndex: Byte): PChar; override;
    function GetRegisterSize(AIndex: Byte): Byte; override;
  end;
const
  PubRegNames4040: array[0..25] of PChar = ('R0',  'R1',  'R2',  'R3',
                                            'R4',  'R5',  'R6',  'R7',
                                            'R8',  'R9',  'R10', 'R11',
                                            'R12', 'R13', 'R14', 'R15',
                                            'R16', 'R17', 'R18', 'R19',
                                            'R20', 'R21', 'R22', 'R23',
                                            'A',   'PC');
  PubRegSize4040:  array[0..25] of Byte  = (1, 1, 1, 1, 1, 1, 1, 1,
                                            1, 1, 1, 1, 1, 1, 1, 1,
                                            1, 1, 1, 1, 1, 1, 1, 1,
                                            1, 4);
{ T4040CPU }
                                           
// ---- PROTECTED METHODS ----

// INTERRUPT HANDLER
procedure T4040CPU.DoInterrupt(AEvent: TCPUEvent; AMode: Byte = 0);
begin
  inherited DoInterrupt(AEvent, AMode);
  if AEvent = ceInterrupt then
  begin
    FInterruptEnabled := False;
    with FStack do
    begin
      Regs[Pointer] := FRegs.PC;
      Pointer := (Pointer + 1) mod FStackSize;
    end;
    FROMBank := 0;
    FRegs.PC := $003;
  end;
end;

// APPLY SELECTED REGISTER BANK
procedure T4040CPU.ApplyRegBank;
var
  b: Byte;
begin
  if FRegBank = 0 then
    for b := 0 to 7 do RegPointers[b] := @FRegs.R[b]
  else
    for b := 0 to 7 do RegPointers[b] := @FRegs.R[16 + b];
end;

// RUN SPECIFIED OPCODE
procedure T4040CPU.RunOpCode(AOC: Byte);
begin
  case AOC of
    {$I cpu_4040_microcode.pas}
  else
    inherited RunOpCode(AOC);
  end;
end;

// ---- PUBLIC METHODS ----

// CREATING A CPU INSTANCE 
constructor T4040CPU.Create;
var
  b: Byte;
begin
  inherited Create;
  // CPU identity information
  FModname := '4040';
  FDescription := 'Intel 4040 microprocessor';
  // CPU features
  FArchitecture := arHarvard;
  FAddressWidth := 13;
  FEndianness := enLittle;
  FMaxMemAddress := $FF;
  FMaxCodeAddress := $1FFF;
  FMaxIOPortAddress := $000F;
  FHasSeparateIOBus := true;
  FDefaultClockFreq := 500000; {500 kHz}
  FTestPin := True;
  // base sets
  FRegCount := 24;
  SetLength(FRegs.R, FRegCount);
  FStackSize := 7;
  SetLength(FStack.Regs, FStackSize);
  FPCMask := $1FFF;
  // set pointers
  SetLength(RegPointers, FRegCount + 1);
  for b := 0 to FRegCount - 1 do RegPointers[b] := @FRegs.R[b];
  RegPointers[FRegCount] := @FRegs.A;
  Reset;
end;

// RESET CPU
procedure T4040CPU.Reset;
begin
  inherited Reset;
  FROMBank := 0;
  FRegBank := 0;
  FInterruptEnabled := False;
  ApplyRegBank;
end;

// LOAD SAVED STATE
function T4040CPU.LoadState(AStream: TStream): Boolean;
begin
  if not inherited LoadState(AStream) then exit(False);
  Result := False;
  with AStream do
    try
      ReadBuffer(FROMBank, SizeOf(FROMBank));
      ReadBuffer(FRegBank, SizeOf(FRegBank));
      ReadBuffer(FInterruptEnabled, SizeOf(FInterruptEnabled));
      FROMBank := FROMBank and 1;
      FRegBank := FRegBank and 1;
      ApplyRegBank;
      Result := True;
    except
      Result := False;
    end;
end;

// SAVE ACTUAL STATE
function T4040CPU.SaveState(AStream: TStream): Boolean;
begin
  if not inherited SaveState(AStream) then exit(False);
  Result := False;
  with AStream do
    try
      WriteBuffer(FROMBank, SizeOf(FROMBank));
      WriteBuffer(FRegBank, SizeOf(FRegBank));
      WriteBuffer(FInterruptEnabled, SizeOf(FInterruptEnabled));
      Result := True;
    except
      Result := False;
    end;
end;

// EXECUTING AN INSTRUCTION
procedure T4040CPU.Step;
begin
  if (not FEnabled) or (not Assigned(FBus)) then exit;
  CheckInterrupts;
  if FHalted then exit;
  inherited Step;
end;

// QUERYING NUMBER OF THE ALL REGISTERS
function T4040CPU.GetRegisterCount: Byte;
begin
  Result := Length(PubRegNames4040);
end;

// QUERYING REGISTER NAME
function T4040CPU.GetRegisterName(AIndex: Byte): PChar;
begin
  if AIndex < Length(PubRegNames4040)
    then Result := PubRegNames4040[AIndex]
    else Result := nil;
end;

// QUERYING REGISTER SIZE IN NIBBLES
function T4040CPU.GetRegisterSize(AIndex: Byte): Byte;
begin
  if AIndex < Length(PubRegSize4040)
    then Result := PubRegSize4040[AIndex]
    else Result := 0;
end;

// ---- EXPORTABLE FUNCTIONS AND PROCEDURES ----

function CreateCPU: TCPU; CALLTYPE; export;
begin
  try
    Result := T4040CPU.Create;
  except
    Result := nil;
  end;
end;

procedure DestroyCPU(ACPU: TCPU); CALLTYPE; export;
begin
  try
    if Assigned(ACPU) then ACPU.Free;
  except
  end;
end;

function LoadState(ACPU: TCPU; AStream: TStream): Boolean; CALLTYPE; export;
begin
  Result := False;
  try
    if Assigned(ACPU) then Result := ACPU.LoadState(AStream);
  except
    Result := False;
  end;
end;

function SaveState(ACPU: TCPU; AStream: TStream): Boolean; CALLTYPE; export;
begin
  Result := False;
  try
    if Assigned(ACPU) then Result := ACPU.SaveState(AStream);
  except
    Result := False;
  end;
end;

// ---- EXPORTED FUNCTIONS AND PROCEDURES ----

exports CreateCPU name 'cpu_create';
exports DestroyCPU name 'cpu_destroy';
exports LoadState name 'cpu_loadstate';
exports SaveState name 'cpu_savestate';

end.
