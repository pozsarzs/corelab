{ +--------------------------------------------------------------------------+ }
{ | CoreLAB v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | core_memory.pas                                                          | }
{ | Memory abstraction module                                                | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit core_memory;
{$MODE OBJFPC}{$H+}
{$MODESWITCH TYPEHELPERS}
interface
uses
  CMem, Classes, SysUtils, TypInfo, core_bus;
type
  TMemory = class;
  // Destroy event type
  TMemoryDestroyEvent = procedure(Sender: TMemory) of object;
  // Operation mode
  TMemoryMode = (mmRAM, mmROM);
  TMemoryModeHelper = type helper for TMemoryMode
    function ToString: string;
    function FromString(const Value: string): TMemoryMode;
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
  { TMemory }
  TMemory = class
  protected
    FAddressRangeSize: DWord;                              // Address range size
    FAPIVersion:       Byte;                                      // API version
    FBaseAddress:      DWord;                                    // Base address
    FBusType:          TBusType;                           // Type of system bus
    FDescription:      PChar;                               // Short description
    FEnabled:          Boolean;         // Enable memory without detach from bus
    FMemoryMode:       TMemoryMode;                      //Memory operation mode
    FMemCells:         array of Byte;                            // Memory cells
    FModname:          PChar;                                     // Module name
    FVersion:          TSemanticVersion;                       // Module version
    FOnDestroy:        TMemoryDestroyEvent;
    procedure SetFAddressRangeSize(AAddressRangeSize: DWord); virtual;
    procedure SetFBaseAddress(ABaseAddress: DWord); virtual;
    procedure SetFMemoryMode(AMemoryMode: TMemoryMode); virtual;
  public
    constructor Create; virtual;
    destructor Destroy; override;
    function ReadMemory(AAddress: DWord): Byte; virtual;
    procedure WriteMemory(AAddress: DWord; AValue: Byte); virtual;
    procedure Reset; virtual;
    function LoadState(AStream: TStream): Boolean; virtual;
    function SaveState(AStream: TStream): Boolean; virtual;
    procedure LoadFromStream(AStream: TStream; AAddress, ACount: DWord); virtual;
    procedure SaveToStream(AStream: TStream; AAddress, ACount: DWord); virtual;
    // properties
    property AddressRangeSize: DWord read FAddressRangeSize write SetFAddressRangeSize;
    property BaseAddress: DWord read FBaseAddress write SetFBaseAddress;
    property BusType: TBusType read FBusType;
    property Description: PChar read FDescription;
    property Enabled: Boolean read FEnabled write FEnabled;
    property MemoryMode: TMemoryMode read FMemoryMode write SetFMemoryMode;
    property ModName: PChar read FModname;
    property Version: TSemanticVersion read FVersion;
    property OnDestroy: TMemoryDestroyEvent read FOnDestroy write FOnDestroy;
  end;

implementation

// ---- HELPER FOR OWN TYPES ----

function TMemoryModeHelper.ToString: string;
begin
  WriteStr(Result, Self);
end;

function TMemoryModeHelper.FromString(const Value: string): TMemoryMode;
var
  EnumVal: Integer;
begin
  EnumVal := GetEnumValue(TypeInfo(TMemoryMode), Value);
  if EnumVal < 0 then
    raise EConvertError.CreateFmt('Invalid TMemoryMode value: "%s"', [Value]);
  Result := TMemoryMode(EnumVal);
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

{ TMemory }

// ---- PROTECTED METHODS ----

// SET MEMORY SIZE
procedure TMemory.SetFAddressRangeSize(AAddressRangeSize: DWord);
var
  dw: DWord;
begin
  if AAddressRangeSize >= 16 then
  begin
    FAddressRangeSize := AAddressRangeSize;
    dw := 1 shl 24;
    if FAddressRangeSize > dw then FAddressRangeSize := dw;
    SetLength(FMemCells, FAddressRangeSize);
  end;
end;

// SET BASE ADDRESS
procedure TMemory.SetFBaseAddress(ABaseAddress: DWord);
begin
  FBaseAddress := ABaseAddress;
end;

// SET MEMORY MODE
procedure TMemory.SetFMemoryMode(AMemoryMode: TMemoryMode);
begin
  FMemoryMode := AMemoryMode;
end;

// ---- PUBLIC METHODS ----

// CREATE TMEMORY INSTANCE
constructor TMemory.Create;
begin
  inherited Create;
  // Initial state
  SetFAddressRangeSize(1024);
  FBaseAddress := 0;
  FBusType := btStandard;
  FEnabled := False;
  FMemoryMode := mmRAM;
  FModname := PChar('RAM/ROM');
  FDescription := PChar('Standard memory with 8 bit data width.');
  with FVersion do
  begin
    Major := 0;
    Minor := 1;
    Patch := 0;
  end; 
  FAPIVersion := 1;
  Reset;
end;

// DESTROY TMEMORY INSTANCE
destructor TMemory.Destroy;
begin
  if Assigned(FOnDestroy) then FOnDestroy(Self);
  inherited Destroy;
end;

// READ VIRTUAL MEMORY
function TMemory.ReadMemory(AAddress: DWord): Byte;
begin
  Result := 0;
  if FEnabled then
    if AAddress < FAddressRangeSize
      then Result := FMemCells[AAddress]
      else Result := 0;
end;

// WRITE VIRTUAL MEMORY
procedure TMemory.WriteMemory(AAddress: DWord; AValue: Byte);
begin
  if FEnabled and (FMemoryMode = mmRAM) then
    if AAddress < FAddressRangeSize then FMemCells[AAddress] := AValue;
end;

// FILL MEMORY WITH ZERO
procedure TMemory.Reset;
var
  dw: DWord;
begin
  if FAddressRangeSize > 0 then
    for dw := 0 to FAddressRangeSize - 1 do FMemCells[dw] := 0;
end;

// LOAD SAVED STATE
function TMemory.LoadState(AStream: TStream): Boolean;
var
  NewEnabled: Boolean;
  NewMode: TMemoryMode;
  NewSize: DWord;
begin
  if not Assigned(AStream) then Exit(False);
  Result := False;
  try
    AStream.ReadBuffer(NewEnabled, SizeOf(NewEnabled));
    AStream.ReadBuffer(NewMode, SizeOf(NewMode));
    AStream.ReadBuffer(NewSize, SizeOf(NewSize));
    if (NewSize < 16) or (NewSize > (1 shl 24)) then Exit(False);
    if AStream.Size - AStream.Position < NewSize then Exit(False);
    SetFAddressRangeSize(NewSize);
    FEnabled := NewEnabled;
    FMemoryMode := NewMode;
    AStream.ReadBuffer(FMemCells[0], FAddressRangeSize);
    Result := True;
  except
    Result := False;
  end;
end;

// SAVE ACTUAL STATE
function TMemory.SaveState(AStream: TStream): Boolean;
begin
  if not Assigned(AStream) then Exit(False);
  Result := False;
  try
    AStream.WriteBuffer(FEnabled, SizeOf(FEnabled));
    AStream.WriteBuffer(FMemoryMode, SizeOf(FMemoryMode));
    AStream.WriteBuffer(FAddressRangeSize, SizeOf(FAddressRangeSize));
    if (FAddressRangeSize > 0) and (Length(FMemCells) >= FAddressRangeSize) then
      AStream.WriteBuffer(FMemCells[0], FAddressRangeSize);
    Result := True;
  except
    Result := False;
  end;
end;

// LOAD MEMORY CONTENT FROM STREAM
procedure TMemory.LoadFromStream(AStream: TStream; AAddress, ACount: DWord);
begin
  if (not FEnabled) or (not Assigned(AStream)) or (ACount = 0) then Exit;
  if (AAddress > FAddressRangeSize) or (ACount > FAddressRangeSize - AAddress) then Exit;
  if AStream.Size - AStream.Position < ACount then Exit;
  AStream.ReadBuffer(FMemCells[AAddress], ACount);
end;

// SAVE MEMORY CONTENT TO STREAM
procedure TMemory.SaveToStream(AStream: TStream; AAddress, ACount: DWord);
begin
  if (not FEnabled) or (not Assigned(AStream)) or (ACount = 0) then Exit;
  if (AAddress > FAddressRangeSize) or (ACount > FAddressRangeSize - AAddress) then Exit;
  AStream.WriteBuffer(FMemCells[AAddress], ACount);
end;

end.
