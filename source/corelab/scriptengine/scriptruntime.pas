{ +--------------------------------------------------------------------------+ }
{ | CoreLAB v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | scriptruntime.pas                                                        | }
{ | Script runtime environment class                                         | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

{ Registers are 'variant' type.

  |registers|description                |access|possible types|
  |:-------:|:--------------------------|:----:|:------------:|
  |R0-9     |general register           | R/W  | dword string |
  |RA       |work register (accumulator)| R/W  | dword,string |
  |RB       |work directory             | RO   | string       |
  |RC       |script instruction counter | RO   | dword        |
  |RD       |CPU instruction counter    | RO   | dword        |
  |RE       |random byte                | RO   | byte         |
  |RF       |Flags (000000CZ)           | RO   | byte         |

  |flag|name    |description        |
  |:--:|--------|-------------------|
  | C  |Carry   |Overflow or carry. |
  | Z  |Zero    |The result is zero.| }

unit scriptruntime;
{$MODE OBJFPC}{$H+}
interface
uses
  SysUtils, Classes, Variants, Generics.Collections;
type
  TCallStack = specialize TStack<Integer>;     // stack type for subroutine call
  TLabelTable = specialize TDictionary<string, Integer>;     // label table type
  { TScriptRuntime }
  TScriptRuntime = class
  private
    FGenRegs:      array['0'..'9'] of Variant;              // general registers
    FSysRegs:      array['A'..'F'] of Variant;               // system registers
    FCallStack:    TCallStack;                                          // stack
    FLabelTable:   TLabelTable;                                        // labels
    FMainEnded:    Boolean;                 // disable inst. execution after END
    FScriptexited: Boolean;                // disable inst. execution after EXIT
  public
    constructor Create; virtual;
    destructor Destroy; override;
    procedure ClearFlags;
    function GetFlag(const ARegName: Char; var ATarget: Boolean): Boolean;
    function SetFlag(const ARegName: Char; AState: Boolean): Boolean;
    procedure ClearRegisters;
    function GetRegister(ARegName: Char; var ATarget: Variant): Boolean;
    function SetRegister(ARegName: Char; AValue: Variant; AForce: Boolean): Boolean;
    procedure ClearLabelTable;
    function AddLabel(const AName: string; ALine: Integer): Boolean;
    function FindLabel(const AName: string; out ALine: Integer): Boolean;
    procedure ClearCallStack;
    function PushCallStack(ALine: Integer): Boolean;
    function PopCallStack(out ALine: Integer): Boolean;
    property MainEnded: Boolean read FMainEnded write FMainEnded;
    property Scriptexited: Boolean read FScriptexited write FScriptexited;
  end;
const
  FlagNames:         string[8] = '000000CZ';
  FGenRegsWriteable: array['0'..'9'] of Boolean = (true, true, true, true,
                                                   true, true, true, true,
                                                   true, true);
  FSysRegsWriteable: array['A'..'F'] of Boolean = (true, false, false, false,
                                                   false, false);

implementation

{ TScriptRuntime }

// CREATE TSCRIPTRUNTIME INSTANCE
constructor TScriptRuntime.Create;
begin
  inherited Create;
  FMainEnded := False;
  FScriptexited := False;
  ClearRegisters;
  FCallStack := TCallStack.Create;
  FLabelTable := TLabelTable.Create;
end;

// DESTROY TSCRIPTRUNTIME INSTANCE
destructor TScriptRuntime.Destroy;
begin
  FLabelTable.Free;
  FCallStack.Free;
  inherited Destroy;
end;

// RESET ALL FLAGS
procedure TScriptRuntime.ClearFlags;
begin
  FSysRegs['F'] := Byte(0);
end;

// GET FLAG
function TScriptRuntime.GetFlag(const ARegName: Char; var ATarget: Boolean): Boolean;
var
  i, bit: Integer;
  v:      Variant;
begin
  Result := False;
  if ARegName = '0' then exit;
  bit := -1;
  // search flag
  for i := 1 to 8 do
  begin
    if FlagNames[i] = UpCase(ARegName) then
    begin
      bit := 8 - i;
      Break;
    end;
  end;
  // no such flag
  if bit < 0 then exit;
  // return with flag status
  if GetRegister('F', v) then
    if VarType(v) in [varByte] then
    begin
      ATarget := (v and (1 shl bit)) <> 0;
      Result := True;
    end;
end;

// SET FLAG
function TScriptRuntime.SetFlag(const ARegName: Char; AState: Boolean): Boolean;
var
  i, bit: Integer;
  v:      Variant;
begin
  Result := False;
  if ARegName = '0' then exit;
  bit := -1;
  // search flag
  for i := 1 to 8 do
  begin
    if FlagNames[i] = UpCase(ARegName) then
    begin
      bit := 8 - i;
      Break;
    end;
  end;
  // no such flag
  if bit < 0 then exit;
  // set flag status
  if GetRegister('F', v) then
    if VarType(v) in [varByte] then
    begin
      if AState
        then v := v or (1 shl bit)
        else v := v and not (1 shl bit);
      if SetRegister('F', Byte(v), True) then Result := True;
    end;
end;

// RESET ALL REGISTER
procedure TScriptRuntime.ClearRegisters;
var
  c: Char;
begin
  // R0-9
  for c := '0' to '9' do FGenRegs[c] := '';
  // RA-F
  for c := 'A' to 'B' do FSysRegs[c] := '';
  for c := 'C' to 'E' do FSysRegs[c] := 0;
  ClearFlags;
end;

// GET REGISTER CONTENT
function TScriptRuntime.GetRegister(ARegName: Char; var ATarget: Variant): Boolean;
var
  c: Char;
begin
  Result := False;
  c := UpCase(ARegName);
  if not (c in ['0'..'9', 'A'..'F']) then exit;
  if c = 'E' then FSysRegs['E'] := Byte(Random(256));
  if c < 'A' then ATarget := FGenRegs[c] else ATarget := FSysRegs[c];
  Result := True;
end;

// SET REGISTER CONTENT
function TScriptRuntime.SetRegister(ARegName: Char; AValue: Variant; AForce: Boolean): Boolean;
var
  c: Char;
begin
  Result := False;
  c := UpCase(ARegName);
  if not (c in ['0'..'9', 'A'..'F']) then exit;
  if c = 'E' then exit;
  if c < 'A' then
  begin
    if AForce or FGenRegsWriteable[c] then
    begin
      FGenRegs[c] := AValue;
      Result := True;
    end;
  end else
  begin
    if AForce or FSysRegsWriteable[c] then
    begin
      FSysRegs[c] := AValue;
      Result := True;
    end;
  end;
end;

// CLEAR LABEL TABLE
procedure TScriptRuntime.ClearLabelTable;
begin
  FLabelTable.Clear;
end;

// ADD NEW LABEL TO TABLE
function TScriptRuntime.AddLabel(const AName: string; ALine: Integer): Boolean;
var
  LabelName: string;
  i:         Integer;
begin
  LabelName := UpperCase(AName);
  Result := not FLabelTable.TryGetValue(LabelName, i);
  if Result then FLabelTable.Add(LabelName, ALine);
end;

// FIND LABEL IN TABLE
function TScriptRuntime.FindLabel(const AName: string; out ALine: Integer): Boolean;
begin
  Result := FLabelTable.TryGetValue(UpperCase(AName), ALine);
  if not Result then ALine := -1;
end;

// PUSH LINE NUMBER TO STACK
function TScriptRuntime.PushCallStack(ALine: Integer): Boolean;
begin
  FCallStack.Push(ALine);
  Result := True;
end;

// POP LINE NUMBER FROM STACK
function TScriptRuntime.PopCallStack(out ALine: Integer): Boolean;
begin
  if FCallStack.Count > 0 then
  begin
    ALine := FCallStack.Pop;
    Result := True;
  end else
  begin
    ALine := -1;
    Result := False;
  end;
end;

// CLEAR CALL STACK
procedure TScriptRuntime.ClearCallStack;
begin
  FCallStack.Clear;
end;

initialization
  Randomize;

end.
