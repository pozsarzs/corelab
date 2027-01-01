{ +--------------------------------------------------------------------------+ }
{ | CoreLAB v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | core_cpu.pas                                                             | }
{ | CPU abstraction module                                                   | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit core_cpu;
{$MODE OBJFPC}{$H+}
{$MODESWITCH TYPEHELPERS}
interface
uses
  CMem, Classes, SysUtils, TypInfo, core_bus;
type
  TCPU = class;
  // Destroy event type
  TProcessorDestroyEvent = procedure(Sender: TCPU) of object;
  // Defines type of architecture
  TArchitecture = (arHarvard, arNeumann);
  TArchitectureHelper = type helper for TArchitecture
    function ToString: string;
    function FromString(const Value: string): TArchitecture;
  end;
  // Defines CPU Byte order
  TEndianness = (enLittle, enBig);
  TEndiannessHelper = type helper for TEndianness
    function ToString: string;
    function FromString(const Value: string): TEndianness;
  end;
  // Generic CPU events used by debugger and trace systems
  TCPUEvent = (ceInstructionBoundary, ceInterrupt, ceHalt, ceReset);
  TCPUEventHelper = type helper for TCPUEvent
    function ToString: string;
    function FromString(const Value: string): TCPUEvent;
  end;
  // Event callback type
  TCPUEventHandler = procedure(Sender: TObject; Event: TCPUEvent) of object;
  // Version info
  TSemanticVersion = record
    Major: Integer;
    Minor: Integer;
    Patch: Integer;
  end;
  TSemanticVersionHelper = type helper for TSemanticVersion
    function ToString: string;
    function Compare(AOther: TSemanticVersion): Integer;
  end;
  // Last executed instruction
  TLastInstruction = record
    Address:     Word;
    Opcode:      Byte;
    NumPrefix:   Byte;
    Prefixes:    array[1..2] of Word;
    NumOperand:  Byte;
    Operands:    array[1..2] of Word;
    Mnemonic:    string[32];
    Cycles:      Byte;
  end;
  // Last executed instruction record for RunLogger
  TLogRec = record
    InstCount:   Integer;
    Address:     string[32];
    OpCode:      string[32];
    Mnemonic:    string[32];
    Cycles:      Byte;
    TotalCycles: QWord;
  end;
  // Last interrupt record for IntLogger
  TIntLogRec = record
    Sender: string[32];
    Vector: string[32];
    Status: string[32];
    Flag:   string[32];
  end;
  { TCPU }
  TCPU = class
  protected
    FOnEvent:           TCPUEventHandler;                      // Event callback
    // CPU identity information
    FModname:           PChar;
    FDescription:       PChar;                              // Short description
    FVersion:           TSemanticVersion;                      // Module version
    FAPIVersion:        Byte;                                     // API version
    // CPU features
    FAddressWidth:      Byte;                       // Address bus width in bits
    FArchitecture:      TArchitecture;                   // Type of architecture
    FBusType:           TBusType;                          // Type of system bus
    FDefaultClockFreq:  DWord;            // Clock frequency of the original CPU
    FEnabled:           Boolean;        // Enable device without detach from bus
    FEndianness:        TEndianness;                               // Byte order
    FLastInstruction:   TLastInstruction;            // Data of last instruction
    FMaxCodeAddress:    DWord;                // The highest code memory address
    FMaxIOPortAddress:  DWord;                   // The highest I/O port address
    FMaxMemAddress:     DWord;              // The highest (data) memory address
    FHasSeparateIOBus:  Boolean;      // Indicates separate memory and I/O buses
    // Runtime state
    FRunning:           Boolean;                          // CPU execution state
    FHalted:            Boolean;                               // CPU HALT state
    FInterruptEnabled:  Boolean;                 // Global interrupt enable flag
    FIRQPending:        array[0..7] of Boolean;   // Pending maskable interrupts
    FIRQVector:         array[0..7] of Byte;       // Received interrupt vectors
    FNMIPending:        Boolean;               // Pending non-maskable interrupt
    // Execution statistics
    FTotalCycles:       QWord;                                   // Total cycles
    FTotalInstructions: QWord;                    // Total executed instructions
    FOnDestroy:         TProcessorDestroyEvent;
    var FRegPtr:        array of ^Word;
    procedure EmitEvent(AEvent: TCPUEvent); virtual;
    procedure DoInterrupt(AEvent: TCPUEvent; AMode: Byte = 0); virtual;
  public
    function ConnectBus(const ABus: IInterface): Boolean; virtual; abstract;
    // Public methods
    constructor Create; virtual;
    destructor Destroy; override;
    function CheckInterrupts: Boolean; virtual;
    function GetCurrentInstruction: TLogRec; virtual; abstract;
    function GetCurrentInterrupt(AMode: Byte = 0): TIntLogRec; virtual;
    function GetRegister(const RegName: PChar): Word; virtual; abstract;
    function GetRegisterCount: Byte; virtual; abstract;
    function GetRegisterName(AIndex: Byte): PChar; virtual; abstract;
    function GetRegisterSize(AIndex: Byte): Byte; virtual; abstract;
    function LoadState(AStream: TStream): Boolean; virtual; abstract;
    function SaveState(AStream: TStream): Boolean; virtual; abstract;
    procedure IRQ(AVector: Byte; AMode: Byte = 0); virtual;
    procedure NMI; virtual;
    procedure Reset; virtual; abstract;
    procedure Run; virtual;
    procedure SetRegister(const RegName: PChar; AValue: Word); virtual; abstract;
    procedure Step; virtual; abstract;
    procedure Stop; virtual;
    // properties
    property AddressWidth: Byte read FAddressWidth;
    property Architecture: TArchitecture read FArchitecture;
    property BusType: TBusType read FBusType;
    property DefaultClockFreq: DWord read FDefaultClockFreq;
    property TotalCycles: QWord read FTotalCycles;
    property Description: PChar read FDescription;
    property Enabled: Boolean read FEnabled write FEnabled;
    property Endianness: TEndianness read FEndianness;
    property Halted: Boolean read FHalted;
    property HasSeparateIOBus: Boolean read FHasSeparateIOBus;
    property TotalInstructions: QWord read FTotalInstructions;
    property InterruptEnabled: Boolean read FInterruptEnabled;
    property MaxCodeAddress: DWord read FMaxCodeAddress;
    property MaxIOPortAddress: DWord read FMaxIOPortAddress;
    property MaxMemAddress: DWord read FMaxMemAddress;
    property Modname: PChar read FModname;
    property OnEvent: TCPUEventHandler read FOnEvent write FOnEvent;
    property Running: Boolean read FRunning;
    property Version: TSemanticVersion read FVersion;
    property OnDestroy: TProcessorDestroyEvent read FOnDestroy write FOnDestroy;
  end;

implementation

// ---- HELPER FOR OWN TYPES ----

function TArchitectureHelper.ToString: string;
begin
  WriteStr(Result, Self);
end;

function TArchitectureHelper.FromString(const Value: string):  TArchitecture;
begin
  Result :=  TArchitecture(GetEnumValue(TypeInfo(TArchitecture), Value));
end;

function TEndiannessHelper.ToString: string;
begin
  WriteStr(Result, Self);
end;

function TEndiannessHelper.FromString(const Value: string): TEndianness;
begin
  Result := TEndianness(GetEnumValue(TypeInfo(TEndianness), Value));
end;

function TCPUEventHelper.ToString: string;
begin
  WriteStr(Result, Self);
end;

function TCPUEventHelper.FromString(const Value: string): TCPUEvent;
begin
  Result := TCPUEvent(GetEnumValue(TypeInfo(TCPUEvent), Value));
end;

function TSemanticVersionHelper.ToString: string;
begin
  Result := Format('%d.%d.%d', [Major, Minor, Patch]);
end;

function TSemanticVersionHelper.Compare(AOther: TSemanticVersion): Integer;
begin
  Result := 0;
  if AOther.Major > Major then Result := -1 else
    if AOther.Major < Major then Result := 1;
  if Result = 0 then
    if AOther.Minor > Minor then Result := -1 else
      if AOther.Minor < Minor then Result := 1;
  if Result = 0 then
    if AOther.Patch > Patch then Result := -1 else
      if AOther.Patch < Patch then Result := 1;
end;

{ TCPU }

// ---- PROTECTED METHODS ----

// SENDS A CPU EVENT TO THE HOST APPLICATION
procedure TCPU.EmitEvent(AEvent: TCPUEvent);
begin
  if Assigned(FOnEvent) then FOnEvent(Self, AEvent);
end;

// INTERRUPT HANDLER
procedure TCPU.DoInterrupt(AEvent: TCPUEvent; AMode: Byte = 0);
begin
  EmitEvent(AEvent); 
end;

// ---- PUBLIC METHODS ----

// CREATE CPU INSTANCE
constructor TCPU.Create;
var
  b: Byte;
begin
  inherited Create;
  FEnabled := False;
  // initial execution state
  FRunning := False;
  FHalted := False;
  FInterruptEnabled := False;
  // interrupts
  for b := 0 to Length(FIRQVector) - 1  do FIRQVector[b] := 0;
  for b := 0 to Length(FIRQPending) - 1 do FIRQPending[b] := False;
  FNMIPending := False;
  // clear counters
  FTotalCycles := 0;
  FTotalInstructions := 0;
  // others
  FBusType := btStandard;
  FDefaultClockFreq := 1000000;
  with FVersion do
  begin
    Major := 0;
    Minor := 1;
    Patch := 0;
  end;
  FAPIVersion := 1;
end;

// DESTROY TCPU INSTANCE
destructor TCPU.Destroy;
begin
  if Assigned(FOnDestroy) then FOnDestroy(Self);
  inherited Destroy;
end;

// START CPU EXECUTION
procedure TCPU.Run;
begin
  if not FEnabled then Exit;
  FRunning := True;
end;

// STOP CPU EXECUTION
procedure TCPU.Stop;
begin
  FRunning := False;
end;

// SIGNAL MASKABLE INTERRUPT
procedure TCPU.IRQ(AVector: Byte; AMode: Byte = 0);
begin
  if not FEnabled then Exit;
  FIRQVector[AMode] := AVector;
  FIRQPending[AMode] := True;                            // Set pending IRQ flag
  EmitEvent(ceInterrupt);                             // Notify host application
end;

// SIGNAL NON-MASKABLE INTERRUPT
procedure TCPU.NMI;
begin
  if not FEnabled then Exit;
  FNMIPending := True;                                   // Set pending NMI flag
  EmitEvent(ceInterrupt);                             // Notify host application
end;

// CHECK PENDING INTERRUPT
function TCPU.CheckInterrupts: Boolean;
var
  b: Byte;
begin
  Result := False;
  if FNMIPending then
  begin
    FNMIPending := False;                                          // Accept NMI
    FHalted := False;                                             // Wake-up CPU
    DoInterrupt(ceInterrupt);                     // Call the instance's handler
    Result := True;
    Exit;
  end;
  for b := 0 to Length(FIRQPending) - 1 do
  begin
    if FIRQPending[b] and FInterruptEnabled then
    begin
      FIRQPending[b] := False;                                     // Accept IRQ
      FHalted := False;                                           // Wake-up CPU
      DoInterrupt(ceInterrupt, b);                                  // b = AMode
      Result := True;
      Exit;                                 // One check - one interrupt calling
    end;
  end;
end;

// QUERY FOR THE LAST INTERRUPT DATA
function TCPU.GetCurrentInterrupt(AMode: Byte = 0): TIntLogRec;
begin
  Result.Sender := '';
end;

end.
