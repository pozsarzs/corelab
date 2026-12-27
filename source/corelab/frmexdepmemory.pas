{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmexdepmemory.pas                                                       | }
{ | Examine/deposit form                                                     | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmexdepmemory;
{$MODE OBJFPC}{$H+}
interface
uses
  Classes, Controls, Dialogs, EditBtn, ExtCtrls, Forms, Graphics, StdCtrls,
  SysUtils, core_memory, ucommon;
type
  { TForm5 }
  TForm5 = class(TForm)
    Bevel1:      TBevel;
    Button3:     TButton;
    Button4:     TButton;
    Button5:     TButton;
    EditButton1: TEditButton;
    EditButton2: TEditButton;
    Label1:      TLabel;
    Label2:      TLabel;
    procedure Button3Click(Sender: TObject); virtual;
    procedure Button4Click(Sender: TObject); virtual;
    procedure Button5Click(Sender: TObject);
    procedure EditButton1ButtonClick(Sender: TObject);
    procedure EditButton1EditingDone(Sender: TObject);
    procedure EditButton2ButtonClick(Sender: TObject);
    procedure EditButton2EditingDone(Sender: TObject);
  private
    FMemInstance: TMemory;
    procedure SetMemInstance(AMemInstance: TMemory);
  protected
    FLastAddress: string;                                         // Last values
    FLastData:    string;
  public
    property MemInstance: TMemory write SetMemInstance;
  end;
var
  Form5: TForm5;

implementation

resourcestring
  MSG01 = 'ERROR: ';
  MSG02 = 'Only hexadecimal values can be entered for address value.';
  MSG03 = 'Only hexadecimal values can be entered for data value.';
  MSG04 = 'Memory address too high. (> %s)';
  MSG05 = 'Cannot open memory modul.';

{$R *.lfm}

{ TForm5 }

// ----  PRIVATE METHODS ----

procedure TForm5.SetMemInstance(AMemInstance: TMemory);
begin
  FMemInstance := AMemInstance;
  if not Assigned(FMemInstance) then
    ShowMessage(MSG01 + MSG05);
  if FLastAddress = '' then
  begin
    FormatHexValue('0', 6, FLastAddress);
    EditButton1.Text := FLastAddress;
  end;
  if FLastData = '' then
  begin
    FormatHexValue('0', 2, FLastData);
    EditButton2.Text := FLastData;
  end;
end;

// ---- EVENT HANDLER METHODS ----

// ZEROIZE ADDRESS VALUE
procedure TForm5.EditButton1ButtonClick(Sender: TObject);
var
  s: string;
begin
  s := '';
  FormatHexValue('0', 6, s);
  EditButton1.Text := s;
  FLastAddress := s;
end;

// ZEROIZE DATA VALUE
procedure TForm5.EditButton2ButtonClick(Sender: TObject);
var
  s: string;
begin
  s := '';
  FormatHexValue('0', 2, s);
  EditButton2.Text := s;
  FLastData := s;
end;

// VALIDATE ADDRESS VALUE
procedure TForm5.EditButton1EditingDone(Sender: TObject);
var
  NewText: string;
begin
  NewText := '';
  if FormatHexValue(EditButton1.Text, 6, NewText) then
  begin
    EditButton1.Text := NewText;
    FLastAddress := NewText;
  end else
  begin
    ShowMessage(MSG01 + MSG02);
    EditButton1.Text := FLastAddress;
  end;
end;

// VALIDATE DATA VALUE
procedure TForm5.EditButton2EditingDone(Sender: TObject);
var
  NewText: string;
begin
  NewText := '';
  if FormatHexValue(EditButton2.Text, 2, NewText) then
  begin
    EditButton2.Text := NewText;
    FLastData := NewText;
  end else
  begin
    ShowMessage(MSG01 + MSG03);
    EditButton2.Text := FLastData;
  end;
end;

// GET DATA FROM SPECIFIED MEMORY AND ADDRESS
procedure TForm5.Button3Click(Sender: TObject);
var
  Address, MaxAddress: DWord;
  Data:                Byte;
  NewText:             string;
begin
  if (not Assigned(FMemInstance)) or (FMemInstance.AddressRangeSize = 0) then Exit;
  MaxAddress := FMemInstance.AddressRangeSize - 1;
  NewText := '';
  if not FormatHexValue(EditButton1.Text, 6, NewText) then
  begin
    ShowMessage(MSG01 + MSG02);
    EditButton1.Text := FLastAddress;
    Exit;
  end;
  EditButton1.Text := NewText;
  FLastAddress := NewText;
  Address := StrToDWord('$' + RemoveSpace(NewText));
  if Address > MaxAddress then
  begin
    ShowMessage(MSG01 + Format(MSG04, [IntToHex(MaxAddress, 6)]));
    Exit;
  end;
  GlobalSimLock.Acquire;
  try
    Data := FMemInstance.ReadMemory(Address);
  finally
    GlobalSimLock.Release;
  end;
  NewText := '';
  if FormatHexValue(IntToHex(Data, 2), 2, NewText) then
  begin
    EditButton2.Text := NewText;
    FLastData := NewText;
  end else
    EditButton2ButtonClick(Sender);
end;

// SET DATA TO SPECIFIED MEMORY AND ADDRESS
procedure TForm5.Button4Click(Sender: TObject);
var
  Address, MaxAddress: DWord;
  Data:                Byte;
  NewText:             string;
begin
  if (not Assigned(FMemInstance)) or (FMemInstance.AddressRangeSize = 0) then Exit;
  MaxAddress := FMemInstance.AddressRangeSize - 1;
  NewText := '';
  if not FormatHexValue(EditButton1.Text, 6, NewText) then
  begin
    ShowMessage(MSG01 + MSG02);
    EditButton1.Text := FLastAddress;
    Exit;
  end;
  EditButton1.Text := NewText;
  FLastAddress := NewText;
  Address := StrToDWord('$' + RemoveSpace(NewText));
  if Address > MaxAddress then
  begin
    ShowMessage(MSG01 + Format(MSG04, [IntToHex(MaxAddress, 6)]));
    Exit;
  end;
  NewText := '';
  if not FormatHexValue(EditButton2.Text, 2, NewText) then
  begin
    ShowMessage(MSG01 + MSG03);
    EditButton2.Text := FLastData;
    Exit;
  end;
  EditButton2.Text := NewText;
  FLastData := NewText;
  Data := StrToInt('$' + RemoveSpace(NewText));
  GlobalSimLock.Acquire;
  try
    FMemInstance.WriteMemory(Address, Data);
  finally
    GlobalSimLock.Release;
  end;
end;

// CLOSE
procedure TForm5.Button5Click(Sender: TObject);
begin
  ModalResult := mrOk;
end;

end.

