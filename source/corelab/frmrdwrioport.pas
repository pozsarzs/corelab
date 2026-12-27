{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmrdwrioport.pas                                                        | }
{ | Examine/deposit form                                                     | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmrdwrioport;
{$MODE OBJFPC}{$H+}
interface
uses
  Classes, Controls, Dialogs, ExtCtrls, Forms, Graphics, SysUtils, core_ioport,
  frmexdepmemory, ucommon;
type
  { TForm51 }
  TForm51 = class(TForm5)
    procedure Button3Click(Sender: TObject); override;
    procedure Button4Click(Sender: TObject); override;
  private
    FPortInstance: TIOPort;
    procedure SetPortInstance(APortInstance: TIOPort);
  public
    property PortInstance: TIOPort write SetPortInstance;
  end;
var
  Form51: TForm51;

implementation

resourcestring
  MSG01 = 'ERROR: ';
  MSG02 = 'Only hexadecimal values can be entered for address value.';
  MSG03 = 'Only hexadecimal values can be entered for data value.';
  MSG06 = 'Port address too high. (> %s)';
  MSG07 = 'Cannot open I/O port module.';

{$R *.lfm}

{ TForm19 }

// ----  PRIVATE METHODS ----

procedure TForm51.SetPortInstance(APortInstance: TIOPort);
begin
  FPortInstance := APortInstance;
  if not Assigned(FPortInstance) then
    ShowMessage(MSG01 + MSG07);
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

// READ DATA FROM PORT
procedure TForm51.Button3Click(Sender: TObject);
var
  Address, MaxAddress: DWord;
  Data:                Byte;
  NewText:             string;
begin
  if (not Assigned(FPortInstance)) or (FPortInstance.AddressRangeSize = 0) then Exit;
  MaxAddress := FPortInstance.AddressRangeSize - 1;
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
    ShowMessage(MSG01 + Format(MSG06, [IntToHex(MaxAddress, 6)]));
    Exit;
  end;
  GlobalSimLock.Acquire;
  try
    Data := FPortInstance.ReadPort(Address);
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

// WRITE DATA TO PORT
procedure TForm51.Button4Click(Sender: TObject);
var
  Address, MaxAddress: DWord;
  Data:                Byte;
  NewText:             string;
begin
  if (not Assigned(FPortInstance)) or (FPortInstance.AddressRangeSize = 0) then Exit;
  MaxAddress := FPortInstance.AddressRangeSize - 1;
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
    ShowMessage(MSG01 + Format(MSG06, [IntToHex(MaxAddress, 6)]));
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
    FPortInstance.WritePort(Address, Data);
  finally
    GlobalSimLock.Release;
  end;
end;

end.
