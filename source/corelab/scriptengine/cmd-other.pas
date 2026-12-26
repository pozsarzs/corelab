{ +--------------------------------------------------------------------------+ }
{ | CoreLAB v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | cmd-other.pas                                                            | }
{ | Other commands                                                           | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

{ CONV PRNT WAIT END EXIT }

procedure TScriptEngine.CmdCONV(AActionContext: TActionContext);
var
  Operandus1: DWord;
  Operandus3: DWord;
  s:          string;
  Temp:       Variant;
begin
  with AActionContext do
  begin
    HasError := True;
    // get accu value
    Temp := 0;
    if not FScriptRuntime.GetRegister('A', Temp) then exit;
    // check value type
    if not TryStrToDWord(VarToStr(Temp), Operandus1) then exit;
    // get target register
    if not ChkRegName(SArg1, False) then exit;
    // get base (2, 8, 16)
    if ChkRegName(SArg2, True) then
    begin
      // value in register
      if not FScriptRuntime.GetRegister(SArg2[3], Temp) then exit;
      // check type
      if not TryStrToDWord(VarToStr(Temp), Operandus3) then exit;
    end else
    begin
      // direct value
      if not TryStrToDWord(SArg2, Operandus3) then exit;
    end;
    // convert value $RA
    case Operandus3 of
      2: s := DezToBin(IntToStr(Operandus1));
      8: s := DezToOkt(IntToStr(Operandus1));
      16: s := DezToHex(IntToStr(Operandus1));
    else
      exit;
    end;
    // store in target register
    if not FScriptRuntime.SetRegister(SArg1[2], s, False) then exit;
    // set flags
    if not FScriptRuntime.SetFlag('C', False) then exit;
    if not FScriptRuntime.SetFlag('Z', False) then exit;
    HasError := False;
  end;
end;

procedure TScriptEngine.CmdPRNT(AActionContext: TActionContext);
var
  Text1, Text2: string;
  Temp:         Variant;
begin
  with AActionContext do
  begin
    HasError := True;
    Temp := '';
    Text1 := '';
    Text2 := '';
    // get and check arguments
    if ChkRegName(SArg1, True) then
    begin
      if not FScriptRuntime.GetRegister(SArg1[3], Temp) then exit;
      Text1 := VarToStr(Temp);
    end else Text1 := SArg1;
    if ChkRegName(SArg2, True) then
    begin
      if not FScriptRuntime.GetRegister(SArg2[3], Temp) then exit;
      Text2 := VarToStr(Temp);
    end else Text2 := SArg2;
    Form12.WriteMessage(Text1 + Text2);
    HasError := False;
  end;
end;

procedure TScriptEngine.CmdWAIT(AActionContext: TActionContext);
var
  Delay:  Variant;
  WDelay: DWord;
begin
  with AActionContext do
  begin
    HasError := True;
    Delay := 0;
    WDelay := 0;
    // get and check arguments
    if ChkRegName(SArg1, True) then
    begin
      // address in register
      if not FScriptRuntime.GetRegister(SArg1[3], Delay) then exit;
      // check type
      if not TryStrToDWord(VarToStr(Delay), WDelay) then exit;
    end else
    begin
      // address in value
      // check type
      if not TryStrToDWord(SArg1, WDelay) then exit;
    end;
    // sleeping
    Sleep(WDelay);
    HasError := False;
  end;
end;

procedure TScriptEngine.CmdEND(AActionContext: TActionContext);
begin
  AActionContext.HasError := False;
  FScriptRuntime.MainEnded := True;
end;

procedure TScriptEngine.CmdEXIT(AActionContext: TActionContext);
begin
  AActionContext.HasError := False;
  FScriptRuntime.Scriptexited := True;
end;
