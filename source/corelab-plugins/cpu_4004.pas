{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | cpu_4004.pas                                                             | }
{ | Intel 4004 CPU module                                                    | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

{$IFDEF NOT_A_LIBRARY_BUT_A_UNIT}
unit cpu_4004;
interface
{$ELSE}
library cpu_4004;
{$ENDIF}

{$MODE OBJFPC}{$H+}{$Q-}{$R-}
{$I define.pas}
uses
  CMem, Classes, SysUtils, core_cpu, core_bus;
type
  // Register set
  T4004Registers = record
    R:   array of Byte;        // 4 bit general registers
    A:   Byte;                 // 4 bit Accumulator
    PC:  Word;                 // 12 bit Program Counter
    CCR: Byte;                 // 3 bit Command Control Register
  end;
  // Flags
  T4004Flags = record
    C: Boolean;
  end;
  // Internal 3-level hardware stack for PC
  T4004Stack = record
    Pointer: Byte; 
    Regs:    array of Word;
  end;
type
  { T4004CPU }
  T4004CPU = class(TCPU)
  private
  protected
    RegPointers: array of PByte;
    FBus:        IMCS4Bus;                             // Connected external bus
    FFlags:      T4004Flags;
    FPCMask:     Word;
    FRegCount:   Byte;
    FRegs:       T4004Registers;
    FROMBank:    Byte;                                               // ROM bank
    FStackSize:  Byte;
    FStack:      T4004Stack;
    FTestPin:    Boolean;                                  // simulated TEST pin
    procedure RunOpCode(AOC: Byte); virtual;
  public
    constructor Create; override;
    procedure Reset; override;
    function ConnectBus(const ABus: IInterface): Boolean; override;
    function LoadState(AStream: TStream): Boolean; override;
    function SaveState(AStream: TStream): Boolean; override;
    procedure Step; override;
    function GetCurrentInstruction: TLogRec; override;
    function GetRegister(const RegName: PChar): Word; override;
    procedure SetRegister(const RegName: PChar; Value: Word); override;
    function GetRegisterCount: Byte; override;
    function GetRegisterName(AIndex: Byte): PChar; override;
    function GetRegisterSize(AIndex: Byte): Byte; override;
  end;
const
  PubRegNames: array[0..17] of PChar = ('R0',  'R1',  'R2',  'R3',
                                        'R4',  'R5',  'R6',  'R7',
                                        'R8',  'R9',  'R10', 'R11',
                                        'R12', 'R13', 'R14', 'R15',
                                        'A',   'PC');
  PubRegSize:  array[0..17] of Byte  = (1, 1, 1, 1, 1, 1, 1, 1,
                                        1, 1, 1, 1, 1, 1, 1, 1,
                                        1, 3);

{$IFDEF NOT_A_LIBRARY_BUT_A_UNIT}
implementation
{$ELSE}
{$ENDIF}

{ T4004CPU }

// ---- PROTECTED METHODS ----

// RUN SPECIFIED OPCODE
procedure T4004CPU.RunOpCode(AOC: Byte);
var
  SourceRegIndex, DestRegIndex: Byte;
  w1:                           Word;
  b1, b2:                       Byte;
  bool1:                        Boolean;
begin
  {$I cpu_4004_microcode.pas}
end;

// ---- PUBLIC METHODS ----

// CREATING A CPU INSTANCE 
constructor T4004CPU.Create;
var
  b: Byte;
begin
  inherited Create;
  // CPU identity information
  FModname := '4004';
  FBusType := btMCS4;
  FDescription := 'Intel 4004 microprocessor';
  FAPIVersion := APIVERSION;
  // CPU features
  FArchitecture := arHarvard;                            // Type of architecture
  FAddressWidth := 12;                              // Address bus width in bits
  FEndianness := enLittle;                                         // Byte order
  FMaxMemAddress := $FF;                    // The highest (data) memory address
  FMaxCodeAddress := $FFF;                    // The highest code memory address
  FMaxIOPortAddress := $000F;                    // The highest I/O port address
  FHasSeparateIOBus := True;          // Indicates separate memory and I/O buses
  FDefaultClockFreq := 500000; {500 kHz}             // original clock frequency
  FTestPin := True;                                      // active low input pin
  // base sets
  FRegCount := 16; 
  SetLength(FRegs.R, FRegCount);
  FStackSize := 3;
  SetLength(FStack.Regs, FStackSize);
  FPCMask := $0FFF;
  FROMBank := 0;
  // set register pointers
  SetLength(RegPointers, FRegCount + 1);
  for b := 0 to FRegCount - 1 do RegPointers[b] := @FRegs.R[b];
  RegPointers[FRegCount] := @FRegs.A;
  // reset
  Reset;
end;

// RESET CPU
procedure T4004CPU.Reset;
var
  b: Byte;
begin
  FRunning := False;
  FHalted := False;
  FTotalCycles := 0;
  FTotalInstructions := 0;
  FFlags.C := False;
  // registers
  for b := 0 to FRegCount - 1 do FRegs.R[b] := 0;
  FRegs.A := 0;
  FRegs.PC := 0;
  FRegs.CCR := 0;
  // stack
  for b := 0 to FStackSize - 1 do FStack.Regs[b] := 0;
  FStack.Pointer := 0;
  // send event 
  EmitEvent(ceReset);
end;

// CONNECT CPU TO EXTERNAL SYSTEM BUS
function T4004CPU.ConnectBus(const ABus: IInterface): Boolean;
begin
  Result := Supports(ABus, IMCS4Bus, FBus);
end;

// LOAD SAVED STATE
function T4004CPU.LoadState(AStream: TStream): Boolean;
begin
  if not Assigned(AStream) then Exit(False);
  Result := False;
  with AStream do
    try
      ReadBuffer(FEnabled, SizeOf(FEnabled));
      // registers and Carry flag
      if FRegCount > 0 then ReadBuffer(FRegs.R[0], FRegCount * SizeOf(Byte));
      ReadBuffer(FRegs.A, SizeOf(FRegs.A));
      ReadBuffer(FRegs.PC, SizeOf(FRegs.PC));
      ReadBuffer(FRegs.CCR, SizeOf(FRegs.CCR));
      ReadBuffer(FFlags, SizeOf(FFlags));
      // stack
      ReadBuffer(FStack.Pointer, SizeOf(FStack.Pointer));
      if FStack.Pointer >= FStackSize then FStack.Pointer := 0;
      if FStackSize > 0 then ReadBuffer(FStack.Regs[0], FStackSize * SizeOf(Word));
      // others
      ReadBuffer(FLastInstruction, SizeOf(FLastInstruction));
      ReadBuffer(FRunning, SizeOf(FRunning));
      ReadBuffer(FHalted, SizeOf(FHalted));
      ReadBuffer(FTotalCycles, SizeOf(FTotalCycles));
      ReadBuffer(FTotalInstructions, SizeOf(FTotalInstructions));
      Result := True;
    except
      Result := False;
    end;
end;

// SAVE ACTUAL STATE
function T4004CPU.SaveState(AStream: TStream): Boolean;
begin
  if not Assigned(AStream) then Exit(False);
  Result := False;
  with AStream do
    try
      WriteBuffer(FEnabled, SizeOf(FEnabled));
      // registers and Carry flag
      if FRegCount > 0 then WriteBuffer(FRegs.R[0], FRegCount * SizeOf(Byte));
      WriteBuffer(FRegs.A, SizeOf(FRegs.A));
      WriteBuffer(FRegs.PC, SizeOf(FRegs.PC));
      WriteBuffer(FRegs.CCR, SizeOf(FRegs.CCR));
      WriteBuffer(FFlags, SizeOf(FFlags));
      // stack
      WriteBuffer(FStack.Pointer, SizeOf(FStack.Pointer));
      if FStackSize > 0 then WriteBuffer(FStack.Regs[0], FStackSize * SizeOf(Word));
      // others
      WriteBuffer(FLastInstruction, SizeOf(FLastInstruction));
      WriteBuffer(FRunning, SizeOf(FRunning));
      WriteBuffer(FHalted, SizeOf(FHalted));
      WriteBuffer(FTotalCycles, SizeOf(FTotalCycles));
      WriteBuffer(FTotalInstructions, SizeOf(FTotalInstructions));
      Result := True;
    except
      Result := False;
    end;
end;

// EXECUTING AN INSTRUCTION
procedure T4004CPU.Step;
var
  OC: Byte;
begin
  if (not FEnabled) or FHalted or (not Assigned(FBus)) then Exit;
  OC := FBus.ReadROM(FRegs.PC);
  with FLastInstruction do
  begin
    Address := FRegs.PC;
    Cycles := 0;
    Opcode := OC;
    NumOperand := 0;
  end;
  Inc(FRegs.PC);
  FRegs.PC := FRegs.PC and FPCMask;
  RunOpCode(OC);
  FTotalCycles := FTotalCycles + FLastInstruction.Cycles;
  Inc(FTotalInstructions);
  EmitEvent(ceInstructionBoundary);
end;

// QUERY FOR THE LAST STATEMENT
function T4004CPU.GetCurrentInstruction: TLogRec;
var
  RawCode, AsmText: string;
begin
  with FLastInstruction do
  begin
    RawCode := IntToHex(Opcode, 2);
    if NumOperand > 0 then RawCode := RawCode + ' ' + IntToHex(Operands[1], 2);
    if NumOperand > 1 then RawCode := RawCode + ' ' + IntToHex(Operands[2], 2);
    AsmText := Mnemonic;
    if NumOperand > 0 then AsmText := AsmText + ' ' + IntToHex(Operands[1], 2);
    if NumOperand > 1 then AsmText := AsmText + ', ' + IntToHex(Operands[2], 2);
  end;
  with Result do
  begin
    InstCount := FTotalInstructions;
    Address := IntToHex(FLastInstruction.Address, 4);
    Opcode := RawCode;
    Mnemonic := AsmText;
    Cycles := FLastInstruction.Cycles;
    TotalCycles := FTotalCycles;
  end;
end;

// QUERYING REGISTERS
function T4004CPU.GetRegister(const RegName: PChar): Word;
var
  Idx: Integer;
  s:   string;
begin
  Result := 0;
  if (RegName = nil) or (RegName^ = #0) then Exit;
  s := UpperCase(StrPas(RegName));
  if s = 'A' then Result := FRegs.A
  else if s = 'PC' then Result := FRegs.PC
  else if (Length(s) >= 2) and (s[1] = 'R') then
  begin
    Delete(s, 1, 1);
    if TryStrToInt(s, Idx) and (Idx >= 0) and (Idx < FRegCount) then
      Result := FRegs.R[Idx];
  end;
end;

// SETTING REGISTERS
procedure T4004CPU.SetRegister(const RegName: PChar; Value: Word);
var
  Idx: Integer;
  s:   string;
begin
  if (RegName = nil) or (RegName^ = #0) then Exit;
  s := UpperCase(StrPas(RegName));
  if s = 'A' then FRegs.A := Byte(Value) and $0F
  else if s = 'PC' then FRegs.PC := Value and FPCMask
  else if (Length(s) >= 2) and (s[1] = 'R') then
  begin
    Delete(s, 1, 1);
    if TryStrToInt(s, Idx) and (Idx >= 0) and (Idx < FRegCount) then
      FRegs.R[Idx] := Byte(Value) and $0F;
  end;
end;

// QUERYING NUMBER OF THE ALL REGISTERS
function T4004CPU.GetRegisterCount: Byte;
begin
  Result := Length(PubRegNames);
end;

// QUERYING REGISTER NAME
function T4004CPU.GetRegisterName(AIndex: Byte): PChar;
begin
  if AIndex < Length(PubRegNames)
    then Result := PubRegNames[AIndex]
    else Result := nil;
end;

// QUERYING REGISTER SIZE IN NIBBLES
function T4004CPU.GetRegisterSize(AIndex: Byte): Byte;
begin
  if AIndex < Length(PubRegSize)
    then Result := PubRegSize[AIndex]
    else Result := 0;
end;

{$IFDEF NOT_A_LIBRARY_BUT_A_UNIT}
{$ELSE}

// ---- EXPORTABLE FUNCTIONS AND PROCEDURES ----

function CreateCPU: TCPU; CALLTYPE; export;
begin
  try
    Result := T4004CPU.Create;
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

{$ENDIF}

end.
