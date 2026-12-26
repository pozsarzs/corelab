{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | cpu_z80_microcode_ddxx.pas                                               | }
{ | Microcode for Zilog Z80 CPU module                                       | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

// store prefix for log
  with FLastInstruction do
  begin
    NumPrefix := 1;
    Prefixes[1] := $DD;
  end;
  // redirect H/L to IXH/IXL
  RegPointers[4] := @FRegs.IXH;
  RegPointers[5] := @FRegs.IXL;
  // instructions
  case AOC of
    // ADD IX, rp
    $09, $19, $29, $39:
         begin
           SourceRegIndex := (AOC shr 4) and $03;
           case SourceRegIndex of
             0: begin FLastInstruction.Mnemonic := 'ADD IX, BC'; w1 := FRegs.BC; end;
             1: begin FLastInstruction.Mnemonic := 'ADD IX, DE'; w1 := FRegs.DE; end;
             2: begin FLastInstruction.Mnemonic := 'ADD IX, IX'; w1 := FRegs.IX; end;
             3: begin FLastInstruction.Mnemonic := 'ADD IX, SP'; w1 := FRegs.SP; end;
           end;
           w2 := FRegs.IX;
           dw1 := Cardinal(w2) + Cardinal(w1);
           FRegs.IX := dw1 and $FFFF;
           FRegs.F := (FRegs.F and $C4) or
                      (((w2 xor w1 xor dw1) shr 8) and $10) or
                      ((dw1 shr 8) and $28) or
                      ((dw1 shr 16) and $01);
           FLastInstruction.Cycles := 15;
         end;
    // LD IX, d16
    $21: begin
           FLastInstruction.Mnemonic := 'LD IX,';
           FRegs.IXL := FBus.ReadMemory(FRegs.PC);
           Inc(FRegs.PC);
           FRegs.IXH := FBus.ReadMemory(FRegs.PC);
           Inc(FRegs.PC);
           FLastInstruction.NumOperand := 1;
           FLastInstruction.Operands[1] := FRegs.IX;
           FLastInstruction.Cycles := 14;
         end;
    // LD (a16), IX
    $22: begin
           FLastInstruction.Mnemonic := 'LD (%.4X), IX';
           w1 := FBus.ReadMemory(FRegs.PC);
           Inc(FRegs.PC);
           w1 := w1 + FBus.ReadMemory(FRegs.PC) * 256;
           Inc(FRegs.PC);
           FLastInstruction.NumOperand := 1;
           FLastInstruction.Operands[1] := w1;
           FBus.WriteMemory(w1, FRegs.IXL);
           FBus.WriteMemory((w1 + 1) and $FFFF, FRegs.IXH);
           FLastInstruction.Cycles := 20;
         end;
    // INC IX
    $23: begin
           FLastInstruction.Mnemonic := 'INC IX';
           Inc(FRegs.IX);
           FLastInstruction.Cycles := 10;
         end;
    // INC IXH; INC IXL; INC (IX+r8)
    $24, $2C, $34:
         begin
           DestRegIndex := (AOC shr 3) and $07;
           b1 := FRegs.F and $01;                                { store Carry }
           if DestRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'INC (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
             end;
             w2 := (FRegs.IX + ShortInt(offset)) and $FFFF;
             b2 := FBus.ReadMemory(w2);
             w1 := (b2 + 1) and $FF;
             FBus.WriteMemory(w2, w1);
             UpdateFlags(w1, b2, 1, False, False);
             FLastInstruction.Cycles := 23;
           end else
           begin
             FLastInstruction.Mnemonic := 'INC ' + XRegNames[DestRegIndex];
             b2 := RegPointers[DestRegIndex]^;
             Inc(RegPointers[DestRegIndex]^);
             UpdateFlags(RegPointers[DestRegIndex]^, b2, 1, False, False);
             FLastInstruction.Cycles := 8;
           end;
           FRegs.F := (FRegs.F and $FE) or b1;                 { restore Carry }
         end;
    // DEC IXH; DEC IXL; DEC (IX+r8)
    $25, $2D, $35:
         begin
           DestRegIndex := (AOC shr 3) and $07;
           b1 := FRegs.F and $01;                                { store Carry }
           if DestRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'DEC (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
             end;
             w2 := (FRegs.IX + ShortInt(offset)) and $FFFF;
             b2 := FBus.ReadMemory(w2);
             w1 := Word(b2) - 1;
             FBus.WriteMemory(w2, w1 and $FF);
             UpdateFlags(w1, b2, 1, True, False);
             FLastInstruction.Cycles := 23;
           end else
           begin
             FLastInstruction.Mnemonic := 'DEC ' + XRegNames[DestRegIndex];
             b2 := RegPointers[DestRegIndex]^;
             w1 := Word(b2) - 1;
             RegPointers[DestRegIndex]^ := w1 and $FF;
             UpdateFlags(w1, b2, 1, True, False);
             FLastInstruction.Cycles := 8;
           end;
           FRegs.F := (FRegs.F and $FE) or b1;                 { restore Carry }
         end;
    // LD IXH, d8; LD IXL, d8; LD (IX+r8), d8
    $26, $2E, $36:
         begin
           DestRegIndex := (AOC shr 3) and $07;
           if DestRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             b1 := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'LD (IX+%.2X), %.2X';
               NumOperand := 2;
               Operands[1] := offset;
               Operands[2] := b1;
             end;
             FBus.WriteMemory((FRegs.IX + ShortInt(offset)) and $FFFF, b1);
             FLastInstruction.Cycles := 19;
           end else
           begin
             b1 := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             FLastInstruction.Mnemonic := 'LD ' + XRegNames[DestRegIndex];
             FLastInstruction.NumOperand := 1;
             FLastInstruction.Operands[1] := b1;
             RegPointers[DestRegIndex]^ := b1;
             FLastInstruction.Cycles := 11;
           end;
         end;
    // LD IX, (a16)
    $2A: begin
           FLastInstruction.Mnemonic := 'LD IX, (%.4X)';
           w1 := FBus.ReadMemory(FRegs.PC);
           Inc(FRegs.PC);
           w1 := w1 + FBus.ReadMemory(FRegs.PC) * 256;
           Inc(FRegs.PC);
           FLastInstruction.NumOperand := 1;
           FLastInstruction.Operands[1] := w1;
           FRegs.IXL := FBus.ReadMemory(w1);
           FRegs.IXH := FBus.ReadMemory((w1 + 1) and $FFFF);
           FLastInstruction.Cycles := 20;
         end;
    // DEC IX
    $2B: begin
           FLastInstruction.Mnemonic := 'DEC IX';
           Dec(FRegs.IX);
           FLastInstruction.Cycles := 10;
         end;
    // LD r, (IX+r8); LD (IX+r8), r  (H and L stay H and L!)
    $46, $4E, $56, $5E, $66, $6E, $7E,
    $70..$75, $77:
         begin
           RegPointers[4] := @FRegs.H;
           RegPointers[5] := @FRegs.L;
           DestRegIndex := (AOC shr 3) and $07;
           SourceRegIndex := AOC and $07;
           offset := FBus.ReadMemory(FRegs.PC);
           Inc(FRegs.PC);
           with FLastInstruction do
           begin
             if DestRegIndex = 6
               then Mnemonic := 'LD (IX+%.2X), ' + RegNames[SourceRegIndex]
               else Mnemonic := 'LD ' + RegNames[DestRegIndex] + ', (IX+%.2X)';
             NumOperand := 1;
             Operands[1] := offset;
           end;
           w1 := (FRegs.IX + ShortInt(offset)) and $FFFF;
           if DestRegIndex = 6
             then FBus.WriteMemory(w1, RegPointers[SourceRegIndex]^)
             else RegPointers[DestRegIndex]^ := FBus.ReadMemory(w1);
           FLastInstruction.Cycles := 19;
         end;
    // Undocumented LD with IXH / IXL
    $44, $45, $4C, $4D, $54, $55, $5C, $5D,
    $60..$65, $67..$6D, $6F, $7C, $7D:
         begin
           DestRegIndex := (AOC shr 3) and $07;
           SourceRegIndex := AOC and $07;
           FLastInstruction.Mnemonic := 'LD ' + XRegNames[DestRegIndex] + ', ' +
                                                XRegNames[SourceRegIndex];
           RegPointers[DestRegIndex]^ := RegPointers[SourceRegIndex]^;
           FLastInstruction.Cycles := 8;
         end;
    // ADD A, IXH/IXL/(IX+r8)
    $84, $85, $86:
         begin
           SourceRegIndex := AOC and $07;
           if SourceRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'ADD (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
               Cycles := 19;
             end;
             w1 := FBus.ReadMemory((FRegs.IX + ShortInt(offset)) and $FFFF);
           end else
           begin
             FLastInstruction.Mnemonic := 'ADD ' + XRegNames[SourceRegIndex];
             FLastInstruction.Cycles := 8;
             w1 := RegPointers[SourceRegIndex]^;
           end;
           b1 := FRegs.A;
           w2 := b1 + w1;
           FRegs.A := w2 and $00FF;
           UpdateFlags(w2, b1, w1, False, False);
         end;
    // ADC A, IXH/IXL/(IX+r8)
    $8C, $8D, $8E:
         begin
           SourceRegIndex := AOC and $07;
           if SourceRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'ADC (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
               Cycles := 19;
             end;
             w1 := FBus.ReadMemory((FRegs.IX + ShortInt(offset)) and $FFFF);
           end else
           begin
             FLastInstruction.Mnemonic := 'ADC ' + XRegNames[SourceRegIndex];
             FLastInstruction.Cycles := 8;
             w1 := RegPointers[SourceRegIndex]^;
           end;
           b1 := FRegs.A;
           b2 := FRegs.F and $01;
           w2 := b1 + w1 + b2;
           FRegs.A := w2 and $00FF;
           UpdateFlags(w2, b1, w1, False, False);
         end;
    // SUB IXH/IXL/(IX+r8)
    $94, $95, $96:
         begin
           SourceRegIndex := AOC and $07;
           if SourceRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'SUB (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
               Cycles := 19;
             end;
             w1 := FBus.ReadMemory((FRegs.IX + ShortInt(offset)) and $FFFF);
           end else
           begin
             FLastInstruction.Mnemonic := 'SUB ' + XRegNames[SourceRegIndex];
             FLastInstruction.Cycles := 8;
             w1 := RegPointers[SourceRegIndex]^;
           end;
           b1 := FRegs.A;
           w2 := Word(b1) - w1;
           FRegs.A := w2 and $00FF;
           UpdateFlags(w2, b1, w1, True, False);
         end;
    // SBC A, IXH/IXL/(IX+r8)
    $9C, $9D, $9E:
         begin
           SourceRegIndex := AOC and $07;
           if SourceRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'SBC (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
               Cycles := 19;
             end;
             w1 := FBus.ReadMemory((FRegs.IX + ShortInt(offset)) and $FFFF);
           end else
           begin
             FLastInstruction.Mnemonic := 'SBC ' + XRegNames[SourceRegIndex];
             FLastInstruction.Cycles := 8;
             w1 := RegPointers[SourceRegIndex]^;
           end;
           b1 := FRegs.A;
           b2 := FRegs.F and $01;
           w2 := Word(b1) - w1 - b2;
           FRegs.A := w2 and $00FF;
           UpdateFlags(w2, b1, w1, True, False);
         end;
    // AND IXH/IXL/(IX+r8)
    $A4, $A5, $A6:
         begin
           SourceRegIndex := AOC and $07;
           if SourceRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'AND (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
               Cycles := 19;
             end;
             b1 := FBus.ReadMemory((FRegs.IX + ShortInt(offset)) and $FFFF);
           end else
           begin
             FLastInstruction.Mnemonic := 'AND ' + XRegNames[SourceRegIndex];
             FLastInstruction.Cycles := 8;
             b1 := RegPointers[SourceRegIndex]^;
           end;
           b2 := FRegs.A;
           FRegs.A := FRegs.A and b1;
           UpdateFlags(FRegs.A, b2, b2, False, True);
           FRegs.F := (FRegs.F and $FE) or $10;
         end;
    // XOR IXH/IXL/(IX+r8)
    $AC, $AD, $AE:
         begin
           SourceRegIndex := AOC and $07;
           if SourceRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'XOR (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
               Cycles := 19;
             end;
             b1 := FBus.ReadMemory((FRegs.IX + ShortInt(offset)) and $FFFF);
           end else
           begin
             FLastInstruction.Mnemonic := 'XOR ' + XRegNames[SourceRegIndex];
             FLastInstruction.Cycles := 8;
             b1 := RegPointers[SourceRegIndex]^;
           end;
           b2 := FRegs.A;
           FRegs.A := FRegs.A xor b1;
           UpdateFlags(FRegs.A, b2, b2, False, True);
           FRegs.F := FRegs.F and $EE;
         end;
    // OR IXH/IXL/(IX+r8)
    $B4, $B5, $B6:
         begin
           SourceRegIndex := AOC and $07;
           if SourceRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'OR (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
               Cycles := 19;
             end;
             b1 := FBus.ReadMemory((FRegs.IX + ShortInt(offset)) and $FFFF);
           end else
           begin
             FLastInstruction.Mnemonic := 'OR ' + XRegNames[SourceRegIndex];
             FLastInstruction.Cycles := 8;
             b1 := RegPointers[SourceRegIndex]^;
           end;
           b2 := FRegs.A;
           FRegs.A := FRegs.A or b1;
           UpdateFlags(FRegs.A, b2, b2, False, True);
           FRegs.F := FRegs.F and $EE;
         end;
    // CP IXH/IXL/(IX+r8)
    $BC, $BD, $BE:
         begin
           SourceRegIndex := AOC and $07;
           if SourceRegIndex = 6 then
           begin
             offset := FBus.ReadMemory(FRegs.PC);
             Inc(FRegs.PC);
             with FLastInstruction do
             begin
               Mnemonic := 'CP (IX+%.2X)';
               NumOperand := 1;
               Operands[1] := offset;
               Cycles := 19;
             end;
             w1 := FBus.ReadMemory((FRegs.IX + ShortInt(offset)) and $FFFF);
           end else
           begin
             FLastInstruction.Mnemonic := 'CP ' + XRegNames[SourceRegIndex];
             FLastInstruction.Cycles := 8;
             w1 := RegPointers[SourceRegIndex]^;
           end;
           b1 := FRegs.A;
           w2 := Word(b1) - w1;
           UpdateFlags(w2, b1, w1, True, False);
         end;
    // PREFIX DD CB
    $CB: begin
           RegPointers[4] := @FRegs.H;
           RegPointers[5] := @FRegs.L;
           offset := FBus.ReadMemory(FRegs.PC);
           Inc(FRegs.PC);
           b1 := FBus.ReadMemory(FRegs.PC);
           Inc(FRegs.PC);
           RunOpCode(b1, prDDCB, offset);
         end;
    // POP IX
    $E1: begin
           FLastInstruction.Mnemonic := 'POP IX';
           FRegs.IXL := FBus.ReadMemory(FRegs.SP);
           Inc(FRegs.SP);
           FRegs.IXH := FBus.ReadMemory(FRegs.SP);
           Inc(FRegs.SP);
           FLastInstruction.Cycles := 14;
         end;
    // EX (SP), IX
    $E3: begin
           FLastInstruction.Mnemonic := 'EX (SP), IX';
           b1 := FBus.ReadMemory(FRegs.SP);
           FBus.WriteMemory(FRegs.SP, FRegs.IXL);
           FRegs.IXL := b1;
           b2 := FBus.ReadMemory((FRegs.SP + 1) and $FFFF);
           FBus.WriteMemory((FRegs.SP + 1) and $FFFF, FRegs.IXH);
           FRegs.IXH := b2;
           FLastInstruction.Cycles := 23;
         end;
    // PUSH IX
    $E5: begin
           FLastInstruction.Mnemonic := 'PUSH IX';
           Dec(FRegs.SP);
           FBus.WriteMemory(FRegs.SP, FRegs.IXH);
           Dec(FRegs.SP);
           FBus.WriteMemory(FRegs.SP, FRegs.IXL);
           FLastInstruction.Cycles := 15;
         end;
    // JP (IX)
    $E9: begin
           FLastInstruction.Mnemonic := 'JP (IX)';
           FRegs.PC := FRegs.IX;
           FLastInstruction.Cycles := 8;
         end;
    // PREFIX ED (DD prefix ignored, +4 cycles)
    $ED: begin
           RegPointers[4] := @FRegs.H;
           RegPointers[5] := @FRegs.L;
           b1 := FBus.ReadMemory(FRegs.PC);
           Inc(FRegs.PC);
           RunOpCode(b1, prED);
           Inc(FLastInstruction.Cycles, 4);
         end;
    // LD SP, IX
    $F9: begin
           FLastInstruction.Mnemonic := 'LD SP, IX';
           FRegs.SP := FRegs.IX;
           FLastInstruction.Cycles := 10;
         end;
  else
    begin
      RegPointers[4] := @FRegs.H;
      RegPointers[5] := @FRegs.L;
      RunOpCode(AOC, prNone);
      Inc(FLastInstruction.Cycles, 4);
    end;
  end;
  // restore redirection
  RegPointers[4] := @FRegs.H;
  RegPointers[5] := @FRegs.L;
