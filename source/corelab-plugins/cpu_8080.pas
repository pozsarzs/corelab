{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | cpu_8080.pas                                                             | }
{ | Intel 8080 CPU module                                                    | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

{$IFDEF NOT_A_LIBRARY_BUT_A_UNIT}
unit cpu_8080;
interface
{$ELSE}
library cpu_8080;
{$ENDIF}

{$MODE OBJFPC}{$H+}{$Q-}{$R-}
{$I define.pas}
uses
  CMem, Classes, SysUtils, core_cpu, core_bus;
type
  // Register set
  T8080Registers = record
    case boolean of
      true: (
        BC, DE, HL, AF: Word;
        PC, SP:         Word;
      );
      false: (
        C, B, E, D, L, H, F, A: Byte;
        PCL, PCH, SPL, SPH:     Byte;
      );
  end;
  { T8080CPU }
  T8080CPU = class(TCPU)
  private
  protected
    RegPointers: array[0..7] of PByte;         // Pointers to register variables
    FBus:        IStandardBus;                         // Connected external bus
    FRegs:       T8080Registers;
    procedure UpdateFlags(Value16: Word; OldValue, ValueToAdd: Byte);
    procedure DoInterrupt(AEvent: TCPUEvent; AMode: Byte = 0); override;
    procedure RunOpCode(AOC: Byte); virtual;
  public
    constructor Create; override;
    procedure Reset; override;
    function ConnectBus(const ABus: IInterface): Boolean; override;
    function LoadState(AStream: TStream): Boolean; override;
    function SaveState(AStream: TStream): Boolean; override;
    procedure Step; override;
    function GetCurrentInstruction: TLogRec; override;
    function GetCurrentInterrupt(AMode: Byte = 0): TIntLogRec; override;
    function GetRegister(const RegName: PChar): Word; override;
    procedure SetRegister(const RegName: PChar; Value: Word); override;
    function GetRegisterCount: Byte; override;
    function GetRegisterName(AIndex: Byte): PChar; override;
    function GetRegisterSize(AIndex: Byte): Byte; override;
  end;
const
  RegNames:    array[0..7] of char = ('B', 'C', 'D', 'E', 'H', 'L', 'M', 'A');
  PubRegNames: array[0..9] of PChar = ('A', 'B', 'C', 'D', 'E', 'H', 'L',
                                        'F', 'PC','SP');
  PubRegSize: array[0..9] of Byte = (2, 2, 2, 2, 2, 2, 2, 2, 4, 4);

{$IFDEF NOT_A_LIBRARY_BUT_A_UNIT}
implementation
{$ELSE}
{$ENDIF}

{ T8080CPU }
                                           
// ---- PROTECTED METHODS ----

// UPDATE REGISTER F (SZ0A 0P1C)
procedure T8080CPU.UpdateFlags(Value16: Word; OldValue, ValueToAdd: Byte);
var
  b:      Byte;
  l:      Boolean;
  Value8: Byte;
begin
  Value8 := Value16 and $FF;
  // 7. Sign:            Sxxx xxxx
  if (Value8 and $80) <> 0
    then FRegs.F := FRegs.F or $80
    else FRegs.F := FRegs.F and $7F;
  // 6. Zero:            xZxx xxxx
  if Value8 = 0
    then FRegs.F := FRegs.F or $40
    else FRegs.F := FRegs.F and $BF;
  // 5. Constant:        xx0x xxxx
  // 4. Auxiliary Carry: xxxA xxxx
  if ((Value8 xor OldValue xor ValueToAdd) and $10) <> 0
    then FRegs.F := FRegs.F or $10
    else FRegs.F := FRegs.F and $EF;
  // 3. Constant:        xxxx 0xxx
  // 2. Parity:          xxxx xPxx
  l := true;
  for b := 0 to 7 do
    if (Value8 and (1 shl b)) <> 0 then l := not l;
  if l 
    then FRegs.F := FRegs.F or $04
    else FRegs.F := FRegs.F and $FB;
  // 1. Constant:        xxxx xx1x
  // 0. Carry:           xxxx xxxC
  if (Value16 and $0100) <> 0
    then FRegs.F := FRegs.F or $01
    else FRegs.F := FRegs.F and $FE;
  // Constants:          xx0x 0x1x
  FRegs.F := (FRegs.F and $D5) or $02;
end;

// INTERRUPT HANDLER
procedure T8080CPU.DoInterrupt(AEvent: TCPUEvent; AMode: Byte = 0);
begin
  // send event to host
  inherited DoInterrupt(AEvent, AMode); 
  if AEvent = ceInterrupt then
  begin
    // prohibit further interruption
    FInterruptEnabled := false; 
    // execute the injected instruction (RST, CALL, etc.)
    RunOpCode(FIRQVector[AMode]);
  end;
end;

// RUN SPECIFIED OPCODE
procedure T8080CPU.RunOpCode(AOC: Byte);
var
  SourceRegIndex, DestRegIndex: Byte;
  dw1:                          Cardinal;
  w1, w2:                       Word;
  b1, b2:                       Byte;
begin
  {$I cpu_8080_microcode.pas}
end;

// ---- PUBLIC METHODS ----

// CREATING A CPU INSTANCE 
constructor T8080CPU.Create;
begin
  inherited Create;
  // CPU identity information
  FModname := '8080';
  FDescription := 'Intel 8080 microprocessor';
  // CPU features
  FArchitecture := arNeumann;                            // type of architecture
  FAddressWidth := 16;                              // address bus width in bits
  FEndianness := enLittle;                                         // byte order
  FMaxMemAddress := $FFFF;                  // the highest (data) memory address
  FMaxCodeAddress := $FFFF;                   // the highest code memory address
  FMaxIOPortAddress := $00FF;                    // the highest I/O port address
  FHasSeparateIOBus := true;          // indicates separate memory and I/O buses
  FDefaultClockFreq := 2000000; {2 MHz}              // original clock frequency
  // set register pointers
  RegPointers[0] := @FRegs.B;
  RegPointers[1] := @FRegs.C;
  RegPointers[2] := @FRegs.D;
  RegPointers[3] := @FRegs.E;
  RegPointers[4] := @FRegs.H;
  RegPointers[5] := @FRegs.L;
  RegPointers[6] := nil;
  RegPointers[7] := @FRegs.A;
  // Reset CPU
  Reset;
end;

// RESET CPU
procedure T8080CPU.Reset;
var
  b: Byte;
begin
  // Initial execution state
  FRunning := false;
  FHalted := false;
  FInterruptEnabled := false;
  // interrupts
  for b := 0 to Length(FIRQPending) - 1 do FIRQPending[b] := false;
  FNMIPending := false;
  // Clear counters
  FTotalCycles := 0;
  FTotalInstructions := 0;
  // Others
  FillChar(FRegs, SizeOf(FRegs), 0);
  FRegs.F := $02;
  FRegs.PC := 0;
  FRegs.SP := $FFFF;
  EmitEvent(ceReset);
end;

// CONNECT CPU TO EXTERNAL SYSTEM BUS
function T8080CPU.ConnectBus(const ABus: IInterface): Boolean;
begin
  Result := Supports(ABus, IStandardBus, FBus);
end;

// LOAD SAVED STATE
function T8080CPU.LoadState(AStream: TStream): Boolean;
begin
  if not Assigned(AStream) then Exit(False);
  Result := true;
  with AStream do
    try
      // common fields
      ReadBuffer(FEnabled, SizeOf(FEnabled));
      // common fields related to CPU
      ReadBuffer(FRegs, SizeOf(FRegs));
      ReadBuffer(FLastInstruction, SizeOf(FLastInstruction));
      ReadBuffer(FRunning, SizeOf(FRunning));
      ReadBuffer(FHalted, SizeOf(FHalted));
      ReadBuffer(FInterruptEnabled, SizeOf(FInterruptEnabled));
      ReadBuffer(FIRQPending, SizeOf(FIRQPending));
      ReadBuffer(FNMIPending, SizeOf(FNMIPending));
      ReadBuffer(FIRQVector, SizeOf(FIRQVector));
      ReadBuffer(FTotalCycles, SizeOf(FTotalCycles));
      ReadBuffer(FTotalInstructions, SizeOf(FTotalInstructions));
    except
      Result := false;
    end;
end;
  
// SAVE ACTUAL STATE
function T8080CPU.SaveState(AStream: TStream): Boolean;
begin
  if not Assigned(AStream) then Exit(False);
  Result := false;
  with AStream do
    try
      // common fields
      WriteBuffer(FEnabled, SizeOf(FEnabled));
      // common fields related to CPU
      WriteBuffer(FRegs, SizeOf(FRegs));
      WriteBuffer(FLastInstruction, SizeOf(FLastInstruction));
      WriteBuffer(FRunning, SizeOf(FRunning));
      WriteBuffer(FHalted, SizeOf(FHalted));
      WriteBuffer(FInterruptEnabled, SizeOf(FInterruptEnabled));
      WriteBuffer(FIRQPending, SizeOf(FIRQPending));
      WriteBuffer(FNMIPending, SizeOf(FNMIPending));
      WriteBuffer(FIRQVector, SizeOf(FIRQVector));
      WriteBuffer(FTotalCycles, SizeOf(FTotalCycles));
      WriteBuffer(FTotalInstructions, SizeOf(FTotalInstructions));
      Result := true;
    except
      Result := False;
    end;
end;

// EXECUTING AN INSTRUCTION
procedure T8080CPU.Step;
var
  OC: Byte;
begin
  if (not FEnabled) or (not Assigned(FBus)) then exit;
  if CheckInterrupts or FHalted then exit;
  OC := FBus.ReadMemory(FRegs.PC);                     // Fetch opcode from (PC)
  with FLastInstruction do
  begin
    Address := FRegs.PC;
    Cycles := 0;
    Opcode := OC;
    NumOperand := 0;
  end;
  Inc(FRegs.PC);                                    // Increment Program Counter
  RunOpcode(OC);
  FTotalCycles := FTotalCycles + FLastInstruction.Cycles;
  Inc(FTotalInstructions);                      // Increment Instruction Counter
  EmitEvent(ceInstructionBoundary);              // Notify debugger/trace system
end;

// QUERY FOR THE LAST STATEMENT
function T8080CPU.GetCurrentInstruction: TLogRec;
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

// QUERY FOR THE LAST INTERRUPT DATA
function T8080CPU.GetCurrentInterrupt(AMode: Byte = 0): TIntLogRec;
begin
  with Result do
  begin
    Sender := '';
    if FInterruptEnabled then Flag := 'EI' else Flag := 'DI';
    if AMode < Length(FIRQVector) then
    begin
      Vector := IntToHex(FIRQVector[AMode], 2);
      if FIRQPending[AMode] then Status := 'Pending' else Status := '';
    end else
    begin
      Vector := '';
      Status := '';
    end;
  end;
end;

// QUERYING REGISTERS
function T8080CPU.GetRegister(const RegName: PChar): Word;
begin
  Result := 0;
  if (RegName = nil) or (RegName^ = #0) then Exit;
  case UpperCase(StrPas(RegName)) of
    'A':  Result := FRegs.A;
    'B':  Result := FRegs.B;
    'C':  Result := FRegs.C;
    'D':  Result := FRegs.D;
    'E':  Result := FRegs.E;
    'H':  Result := FRegs.H;
    'L':  Result := FRegs.L;
    'F':  Result := FRegs.F;
    'PC': Result := FRegs.PC;
    'SP': Result := FRegs.SP;
  end;
end;

// SETTING REGISTERS
procedure T8080CPU.SetRegister(const RegName: PChar; Value: Word);
begin
  if (RegName = nil) or (RegName^ = #0) then Exit;
  case UpperCase(StrPas(RegName)) of
    'A':  FRegs.A := Value and $FF;
    'B':  FRegs.B := Value and $FF;
    'C':  FRegs.C := Value and $FF;
    'D':  FRegs.D := Value and $FF;
    'E':  FRegs.E := Value and $FF;
    'H':  FRegs.H := Value and $FF;
    'L':  FRegs.L := Value and $FF;
    'F':  FRegs.F := Value and $FF;
    'PC': FRegs.PC := Value and $FFFF;
    'SP': FRegs.SP := Value and $FFFF;
  end;
end;

// QUERYING NUMBER OF THE ALL REGISTERS
function T8080CPU.GetRegisterCount: Byte;
begin
  Result := Length(PubRegNames);
end;

// QUERYING REGISTER NAME
function T8080CPU.GetRegisterName(AIndex: Byte): PChar;
begin
  if AIndex < Length(PubRegNames)
    then Result := PubRegNames[AIndex]
    else Result := nil;
end;

// QUERYING REGISTER SIZE IN NIBBLES
function T8080CPU.GetRegisterSize(AIndex: Byte): Byte;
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
    Result := T8080CPU.Create;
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
