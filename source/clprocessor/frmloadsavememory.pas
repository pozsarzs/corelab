{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmloadsavememory.pas                                                    | }
{ | Load/save parameter setting form                                         | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmloadsavememory;
{$MODE OBJFPC}{$H+}
interface
uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  EditBtn, Spin, Buttons, core_cpu, ucommon;
type
  { TForm7 }
  TForm7 = class(TForm)
    Bevel1:      TBevel;
    Button1:     TButton;
    Button5:     TButton;
    EditButton1: TEditButton;
    EditButton2: TEditButton;
    Label1:      TLabel;
    Label2:      TLabel;
    Label3:      TLabel;
    SpeedButton1: TSpeedButton;
    SpeedButton2: TSpeedButton;
    SpinEdit1:   TSpinEdit;
    procedure Button1Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure EditButton1ButtonClick(Sender: TObject);
    procedure EditButton1EditingDone(Sender: TObject);
    procedure EditButton2ButtonClick(Sender: TObject);
    procedure EditButton2EditingDone(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure SpinEdit1Change(Sender: TObject);
  private
    FAddressFrom:  DWord;                                       // Start address
    FAddressTo:    DWord;                                         // End address
    FArchitecture: TArchitecture;     // CPU architecture (arHarvard, arNeumann)
    FBank:         Byte;                            // Number of the memory bank
    FDirection:    Boolean;                                  // 0: save, 1: load
    FLastAddrFrom: string;                                     // Last addresses
    FLastAddrTo:   string;
    FMemSize:      DWord;                             // Size of emulated memory
    procedure SetFArchitecture(AArchitecture: TArchitecture);
    procedure SetFMemSize(AMemSize: DWord);
    procedure SetFDirection(ADirection: Boolean);
    procedure UpdateDifference;
  public
    property AddressFrom: DWord read FAddressFrom;
    property AddressTo: DWord read FAddressTo;
    property Architecture: TArchitecture read FArchitecture write SetFArchitecture;
    property Bank: byte read FBank;
    property Direction: Boolean read FDirection write SetFDirection;
    property MemSize: DWord read FMemSize write SetFMemSize;
  end;
var
  Form7: TForm7;

implementation

resourcestring
  MSG01 = 'ERROR: ';
  MSG02 = 'Only hexadecimal values can be entered for address value!';
  MSG03 = 'Memory address too high! (> %s)';
  MSG04 = '&Save';
  MSG05 = '&Load';
  MSG06 = 'Save parameters';
  MSG07 = 'Load parameters';

{$R *.lfm}

{ TForm7 }

// ---- PRIVATE METHODS ----

// SET FARCHITECTURE FIELD
procedure TForm7.SetFArchitecture(AArchitecture: TArchitecture);
begin
  FArchitecture := AArchitecture;
  SpeedButton1.Enabled := (FArchitecture = arHarvard);
  SpeedButton2.Enabled := SpeedButton1.Enabled;
end;

// SET OPERATION'S DIRECTION
procedure TForm7.SetFDirection(ADirection: Boolean);
begin
  FDirection := ADirection;
  if FDirection then Button5.Caption := MSG05 else Button5.Caption := MSG04;
  if FDirection then Form7.Caption := MSG07 else Form7.Caption := MSG06;
end;

// SET MEMORY SIZE
procedure TForm7.SetFMemSize(AMemSize: DWord);
begin
  if AMemSize > 0 then FMemSize := AMemSize else Exit;
end;

// UPDATE SPINEDIT DIFFERENCE
procedure TForm7.UpdateDifference;
var
  StartAddr, EndAddr: DWord;
begin
  if TryStrToDWord('$' + RemoveSpace(EditButton1.Text), StartAddr) and
     TryStrToDWord('$' + RemoveSpace(EditButton2.Text), EndAddr) then
  begin
    SpinEdit1.OnChange := nil;
    try
      if EndAddr >= StartAddr
        then SpinEdit1.Value := EndAddr - StartAddr + 1
        else SpinEdit1.Value := 1;
    finally
      SpinEdit1.OnChange := @SpinEdit1Change;
    end;
  end;
end;

// ---- EVENT HANDLER METHODS ----

// ZEROIZE START ADDRESS
procedure TForm7.EditButton1ButtonClick(Sender: TObject);
var
  s: string;
begin
  s := '';
  FormatHexValue('0', 6, s);
  EditButton1.Text := s;
  FLastAddrFrom := s;
  UpdateDifference;
end;

// ZEROIZE END ADDRESS
procedure TForm7.EditButton2ButtonClick(Sender: TObject);
var
  s: string;
begin
  s := '';
  FormatHexValue('0', 6, s);
  EditButton2.Text := s;
  FLastAddrTo := s;
  UpdateDifference;
end;

// VALIDATE START ADDRESS
procedure TForm7.EditButton1EditingDone(Sender: TObject);
var
  NewText: string;
begin
  NewText := '';
  if FormatHexValue(EditButton1.Text, 6, NewText) then
  begin
    EditButton1.Text := NewText;
    FLastAddrFrom := NewText;
    UpdateDifference;
  end else
  begin
    ShowMessage(MSG01 + MSG02);
    EditButton1.Text := FLastAddrFrom;
  end;
end;

// VALIDATE END ADDRESS
procedure TForm7.EditButton2EditingDone(Sender: TObject);
var
  NewText: string;
begin
  NewText := '';
  if FormatHexValue(EditButton2.Text, 6, NewText) then
  begin
    EditButton2.Text := NewText;
    FLastAddrTo := NewText;
    UpdateDifference;
  end else
  begin
    ShowMessage(MSG01 + MSG02);
    EditButton2.Text := FLastAddrTo;
  end;
end;

// SPINEDIT CHANGE - UPDATE END ADDRESS
procedure TForm7.SpinEdit1Change(Sender: TObject);
var
  StartAddr, NewEndAddr: DWord;
  s:                     string;
begin
  if (SpinEdit1.Value < 1) or (FMemSize = 0) then Exit;
  if TryStrToDWord('$' + RemoveSpace(EditButton1.Text), StartAddr) then
  begin
    NewEndAddr := StartAddr + DWord(SpinEdit1.Value - 1);
    if NewEndAddr >= FMemSize then NewEndAddr := FMemSize - 1;
    s := '';
    FormatHexValue(IntToHex(NewEndAddr, 1), 6, s);
    EditButton2.Text := s;
    FLastAddrTo := s;
  end;
end;

// CLOSE WITHOUT SET PUBLIC FIELDS
procedure TForm7.Button1Click(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

// SET PUBLIC FIELDS AND CLOSE
procedure TForm7.Button5Click(Sender: TObject);
var
  Swap:    DWord;
  NewText: string;
begin
  if FMemSize = 0 then Exit;
  // validate and convert start address
  NewText := '';
  if not FormatHexValue(EditButton1.Text, 6, NewText) then
  begin
    ShowMessage(MSG01 + MSG02);
    EditButton1.Text := FLastAddrFrom;
    Exit;
  end;
  EditButton1.Text := NewText;
  FLastAddrFrom := NewText;
  FAddressFrom := StrToDWord('$' + RemoveSpace(NewText));
  if FAddressFrom > FMemSize - 1 then
  begin
    ShowMessage(MSG01 + Format(MSG03, [IntToHex(FMemSize - 1, 6)]));
    Exit;
  end;
  // validate and convert end address
  NewText := '';
  if not FormatHexValue(EditButton2.Text, 6, NewText) then
  begin
    ShowMessage(MSG01 + MSG02);
    EditButton2.Text := FLastAddrTo;
    Exit;
  end;
  EditButton2.Text := NewText;
  FLastAddrTo := NewText;
  FAddressTo := StrToDWord('$' + RemoveSpace(NewText));
  if FAddressTo > FMemSize - 1 then
  begin
    ShowMessage(MSG01 + Format(MSG03, [IntToHex(FMemSize - 1, 6)]));
    Exit;
  end;
  // value swap if necessary
  if FAddressFrom > FAddressTo then
  begin
    Swap := FAddressTo;
    FAddressTo := FAddressFrom;
    FAddressFrom := Swap;
  end;
  if FArchitecture = arHarvard then
  begin
    if SpeedButton1.Down then FBank := 0 else FBank := 1;
  end else FBank := 0;
  ModalResult := mrOk;
end;

// ONCREATE
procedure TForm7.FormCreate(Sender: TObject);
begin
  SetFDirection(True);
  SetFArchitecture(arNeumann);
  SetFMemSize(1024);
  FormatHexValue('0', 6, FLastAddrFrom);
  FormatHexValue('0', 6, FLastAddrTo);
  EditButton1.Text := FLastAddrFrom;
  EditButton2.Text := FLastAddrTo;
  SpinEdit1.OnChange := @SpinEdit1Change;
end;

end.
