{ +--------------------------------------------------------------------------+ }
{ | CoreLAB v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | cmd-arithmetic.pas                                                       | }
{ | Arithmetic commands                                                      | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

{ ADD SUB MUL INC DEC }

procedure TScriptEngine.CmdADD(AActionContext: TActionContext);
var
  Operandus1: DWord;
  Operandus2: DWord;
  Overflow:   Boolean;
  Temp:       Variant;
begin
  with AActionContext do
  begin
    HasError := True;
    Overflow := False;
    // get accu value
    Temp := 0;
    if not FScriptRuntime.GetRegister('A', Temp) then exit;
    // check type
    if not TryStrToDWord(VarToStr(Temp), Operandus1) then exit;
    if ChkRegName(SArg1, True) then
    begin
      // value in register
      if not FScriptRuntime.GetRegister(SArg1[3], Temp) then exit;
      // check type
      if not TryStrToDWord(VarToStr(Temp), Operandus2) then exit;
    end else
    begin
      // direct value
      if not TryStrToDWord(SArg1, Operandus2) then exit;
    end;
    // control and operation
    {$PUSH}{$Q-}
      Overflow := Operandus2 > High(DWord) - Operandus1;
      Operandus1 := Operandus1 + Operandus2;
    {$POP}    
    // set accu and flags
    if not FScriptRuntime.SetRegister('A', Operandus1, True) then exit;
    if not FScriptRuntime.SetFlag('C', Overflow) then exit;
    if not FScriptRuntime.SetFlag('Z', Operandus1 = 0) then exit;
    HasError := False;
  end;
end;

procedure TScriptEngine.CmdSUB(AActionContext: TActionContext);
var
  Operandus1: DWord;
  Operandus2: DWord;
  Overflow:   Boolean;
  Temp:       Variant;
begin
  with AActionContext do
  begin
    HasError := True;
    Overflow := False;
    // get accu value
    Temp := 0;
    if not FScriptRuntime.GetRegister('A', Temp) then exit;
    // check type
    if not TryStrToDWord(VarToStr(Temp), Operandus1) then exit;
    if ChkRegName(SArg1, True) then
    begin
      // value in register
      if not FScriptRuntime.GetRegister(SArg1[3], Temp) then exit;
      // check type
      if not TryStrToDWord(VarToStr(Temp), Operandus2) then exit;
    end else
    begin
      // direct value
      if not TryStrToDWord(SArg1, Operandus2) then exit;
    end;
    // control and operation
    {$PUSH}{$Q-}
      Overflow := Operandus2 > Operandus1;
      Operandus1 := Operandus1 - Operandus2;
    {$POP}  
    // set flags
    if not FScriptRuntime.SetRegister('A', Operandus1, True) then exit;
    if not FScriptRuntime.SetFlag('C', Overflow) then exit;
    if not FScriptRuntime.SetFlag('Z', Operandus1 = 0) then exit;
    HasError := False;
  end;
end;

procedure TScriptEngine.CmdMUL(AActionContext: TActionContext);
var
  Operandus1: DWord;
  Operandus2: DWord;
  Overflow:   Boolean;
  Temp:       Variant;
begin
  with AActionContext do
  begin
    HasError := True;
    Overflow := False;
    // get accu value
    Temp := 0;
    if not FScriptRuntime.GetRegister('A', Temp) then exit;
    // check type
    if not TryStrToDWord(VarToStr(Temp), Operandus1) then exit;
    if ChkRegName(SArg1, True) then
    begin
      // value in register
      if not FScriptRuntime.GetRegister(SArg1[3], Temp) then exit;
      // check type
      if not TryStrToDWord(VarToStr(Temp), Operandus2) then exit;
    end else
    begin
      // direct value
      if not TryStrToDWord(SArg1, Operandus2) then exit;
    end;
    // control and operation
    if (Operandus1 <> 0) and (Operandus2 > High(DWord) div Operandus1)
      then Overflow := True
      else Operandus1 := DWord(QWord(Operandus1) * QWord(Operandus2));
    // set accu and flags
    if not FScriptRuntime.SetRegister('A', Operandus1, True) then exit;
    if not FScriptRuntime.SetFlag('C', Overflow) then exit;
    if not FScriptRuntime.SetFlag('Z', Operandus1 = 0) then exit;
    HasError := False;
  end;
end;

procedure TScriptEngine.CmdINC(AActionContext: TActionContext);
var
  Accu:       Variant;
  Operandus1: DWord;
  Overflow:   Boolean;
begin
  with AActionContext do
  begin
    HasError := True;
    OverFlow := False;
    // get accu value
    Accu := 0;
    if not FScriptRuntime.GetRegister('A', Accu) then exit;
    // check type
    if not TryStrToDWord(VarToStr(Accu), Operandus1) then exit;
    // control and operation
    {$PUSH}{$Q-}
      Overflow := Operandus1 = High(DWord);
      Operandus1 := Operandus1 + 1;
    {$POP}  
    // set accu and flags
    if not FScriptRuntime.SetRegister('A', Operandus1, True) then exit;
    if not FScriptRuntime.SetFlag('C', Overflow) then exit;
    if not FScriptRuntime.SetFlag('Z', Operandus1 = 0) then exit;
    HasError := False;
  end;
end;

procedure TScriptEngine.CmdDEC(AActionContext: TActionContext);
var
  Accu:       Variant;
  Operandus1: DWord;
  Overflow:   Boolean;
begin
  with AActionContext do
  begin
    HasError := True;
    OverFlow := False;
    // get accu value
    Accu := 0;
    if not FScriptRuntime.GetRegister('A', Accu) then exit;
    // check type
    if not TryStrToDWord(VarToStr(Accu), Operandus1) then exit;
    // control and operation
    {$PUSH}{$Q-}
      Overflow := Operandus1 = 0;
      Operandus1 := Operandus1 - 1;
    {$POP}  
    // set accu and flags
    if not FScriptRuntime.SetRegister('A', Operandus1, True) then exit;
    if not FScriptRuntime.SetFlag('C', Overflow) then exit;
    if not FScriptRuntime.SetFlag('Z', Operandus1 = 0) then exit;
    HasError := False;
  end;
end;

