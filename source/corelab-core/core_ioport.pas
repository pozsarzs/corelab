{ +--------------------------------------------------------------------------+ }
{ | CoreLAB v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | core_ioport.pas                                                          | }
{ | I/O port (device) abstraction module                                     | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit core_ioport;
{$MODE OBJFPC}{$H+}
{$MODESWITCH TYPEHELPERS}
interface
uses
  Classes, SysUtils, TypInfo, core_bus;
type
  TIOPort = class;
  // Data mode
  TLineMode = (lmDirect, lmBCD);
  TLineModeHelper = type helper for TLineMode
    function ToString: string;
    function FromString(const Value: string): TLineMode;
  end;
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
  // Callback procedure for interrupt
  TInterruptCallback = procedure(Sender: TIOPort; Vector: Byte) of object;
  { TIOPort }
  TIOPort = class
  protected
    FAddressRangeSize: DWord;                              // Address range size
    FAPIVersion:       Byte;                                      // API version
    FBaseAddress:      DWord;                                    // Base address
    FBusType:          TBusType;                           // Type of system bus
    FDataInMode:       TLineMode;                   // Decoding input data lines
    FDataInNegation:   Boolean;             // Negation of databit (CPU -> port)
    FDataOutMode:      TLineMode;                  // Decoding output data lines
    FDataOutNegation:  Boolean;             // Negation of databit (port -> CPU)
    FDescription:      PChar;                               // Short description
    FEnabled:          Boolean;           // Enable port without detach from bus
    FHasPanel:         Boolean;           // Does the implementation have a GUI?
    FInstanceID:       Integer;                            // Module instance ID
    FIntVector:        Byte;                                 // Interrupt vector
    FLatchedOutput:    Boolean;                                // Latched output
    FModname:          PChar;                                     // Module name
    FOnInterrupt:      TInterruptCallback;   // Callback procedure for interrupt
    FReadBackOutput:   Boolean;         // Output port with read-back capability
    FSelMode:          TLineMode;              // Decoding matrix selector lines
    FSelNegation:      Boolean;              // Negation of matrix selector bits
    FVersion:          TSemanticVersion;                       // Module version
    procedure RequestInterrupt; virtual;    
  public
    constructor Create; virtual;
    destructor Destroy; override;
    function ReadPort(APort: Word): Byte; virtual; abstract;
    procedure WritePort(APort: Word; AValue: Byte); virtual; abstract;
    procedure Reset; virtual; abstract;
    function LoadState(AStream: TStream): Boolean; virtual;
    function SaveState(AStream: TStream): Boolean; virtual;
    // properties
    property AddressRangeSize: DWord read FAddressRangeSize;
    property BaseAddress: DWord read FBaseAddress write FBaseAddress;
    property BusType: TBusType read FBusType;
    property DataInMode: TLineMode read FDataInMode write FDataInMode;
    property DataInNegation: Boolean read FDataInNegation write FDataInNegation;
    property DataOutMode: TLineMode read FDataOutMode write FDataOutMode;
    property DataOutNegation: Boolean read FDataOutNegation write FDataOutNegation;
    property Description: PChar read FDescription;
    property Enabled: Boolean read FEnabled write FEnabled;
    property HasPanel: Boolean read FHasPanel;
    property InstanceID: Integer read FInstanceID write FInstanceID;
    property IntVector: Byte read FIntVector write FIntVector;
    property LatchedOutput: Boolean read FLatchedOutput;
    property ModName: PChar read FModname;
    property OnInterrupt: TInterruptCallback read FOnInterrupt write FOnInterrupt;
    property ReadBackOutput: Boolean read FReadBackOutput;
    property SelMode: TLineMode read FSelMode write FSelMode;
    property SelNegation: Boolean read FSelNegation write FSelNegation;
    property Version: TSemanticVersion read FVersion;
  end;

implementation

// --- HELPER FOR OWN TYPES ---

function TLineModeHelper.ToString: string;
begin
  WriteStr(Result, Self);
end;

function TLineModeHelper.FromString(const Value: string): TLineMode;
var
  EnumVal: Integer;
begin
  EnumVal := GetEnumValue(TypeInfo(TLineMode), Value);
  if EnumVal < 0 then
    raise EConvertError.CreateFmt('Invalid TLineMode value: "%s"', [Value]);
  Result := TLineMode(EnumVal);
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

{ TIOPort }

// ---- PROTECTED METHODS ----

// REQUEST INTERRUPT
procedure TIOPort.RequestInterrupt;
begin
  if FEnabled and Assigned(FOnInterrupt) then
    FOnInterrupt(Self, FIntVector);
end;

// ---- PUBLIC METHODS ----

// CREATE TIOPORT INSTANCE
constructor TIOPort.Create;
begin
  inherited Create;
  // Initial state
  FAddressRangeSize := 1;
  FBaseAddress := 0;
  FBusType := btStandard;
  FDataInMode := lmBCD;
  FDataInNegation := False;
  FDataOutMode := lmBCD;
  FDataOutNegation := False;
  FEnabled := False;
  FHasPanel := False;
  FIntVector := 0;
  FInstanceID := 0;
  FLatchedOutput := False;
  FModname := 'MyIO';
  FReadBackOutput := False;
  FSelMode := lmBCD;
  FSelNegation := False;
  with FVersion do
  begin
    Major := 0;
    Minor := 1;
    Patch := 0;
  end; 
  FAPIVersion := 1;
end;

// DESTROY TIOPORT INSTANCE
destructor TIOPort.Destroy;
begin
  inherited Destroy;
end;

// LOAD SAVED STATE
function TIOPort.LoadState(AStream: TStream): Boolean;
begin
  if not Assigned(AStream) then Exit(False);
  Result := True;
  with AStream do
    try
      // common fields
      ReadBuffer(FEnabled, SizeOf(FEnabled));
      // common fields related to IOPort
      ReadBuffer(FDataInMode, SizeOf(FDataInMode));
      ReadBuffer(FDataInNegation, SizeOf(FDataInNegation));
      ReadBuffer(FDataOutMode, SizeOf(FDataOutMode));
      ReadBuffer(FDataOutNegation, SizeOf(FDataOutNegation));
      ReadBuffer(FSelMode, SizeOf(FSelMode));
      ReadBuffer(FSelNegation, SizeOf(FSelNegation));
      ReadBuffer(FIntVector, SizeOf(FIntVector));
    except
      Result := False;
    end;
end;

// SAVE ACTUAL STATE
function TIOPort.SaveState(AStream: TStream): Boolean;
begin
  if not Assigned(AStream) then Exit(False);
  Result := True;
  if FInstanceID > -1 then
  begin
    with AStream do
    try
      // common fields
      WriteBuffer(FEnabled, SizeOf(FEnabled));
      // common fields related to IOPort
      WriteBuffer(FDataInMode, SizeOf(FDataInMode));
      WriteBuffer(FDataInNegation, SizeOf(FDataInNegation));
      WriteBuffer(FDataOutMode, SizeOf(FDataOutMode));
      WriteBuffer(FDataOutNegation, SizeOf(FDataOutNegation));
      WriteBuffer(FSelMode, SizeOf(FSelMode));
      WriteBuffer(FSelNegation, SizeOf(FSelNegation));
      WriteBuffer(FIntVector, SizeOf(FIntVector));
      // The FOnInterrupt method pointer cannot be saved, it must be set!
    except
      Exit(False);
    end;
  end else Result := False;
end;

end.
