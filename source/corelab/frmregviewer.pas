{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmregviewer.pas                                                         | }
{ | RegViewer form                                                           | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmregviewer;
{$MODE OBJFPC}{$H+}
interface
uses
  Classes, Controls, Dialogs, ExtCtrls, Forms, Graphics, StdCtrls, SysUtils,
  ValEdit, core_cpu, uconfig, ucommon;
type
  { TForm11 }
  TForm11 = class(TForm)
    Bevel1:           TBevel;
    Button1:          TButton;
    Button2:          TButton;
    Button3:          TButton;
    ValueListEditor1: TValueListEditor;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FProcInstance: TCPU;                                          // TCPU object
    FRegNames:     array of PChar;                    // imported register names
    FRegValues:    array of Word;                    // imported register values
    FRegSize:      array of Byte;                    // register size in nibbles
    FRegCount:     Byte;                          // number of the all registers
    procedure ProcInstanceDestroy(Sender: TCPU);      // Processor destroy event
    procedure SetFProcInstance(AProcInstance: TCPU);
  public
    destructor Destroy; override;
    property ProcInstance: TCPU read FProcInstance write SetFProcInstance;
    procedure RefreshContent;
  end;
var
  Form11: TForm11;

implementation

resourcestring
  MSG01 = 'ERROR: ';
  MSG02 = 'Cannot open processor modul.';
  MSG03 = 'Register';
  MSG04 = 'Value';

{$R *.lfm}

{ TForm11 }

// ---- PRIVATE METHODS ----

// PROCESSOR DESTROY EVENT
procedure TForm11.ProcInstanceDestroy(Sender: TCPU);
begin
  if Sender = FProcInstance then
  begin
    FProcInstance := nil;
    FRegCount := 0;
    SetLength(FRegNames, 0);
    SetLength(FRegValues, 0);
    SetLength(FRegSize, 0);
    ValueListEditor1.Clear;
    Hide;
  end;
end;

// SET INSTANCE
procedure TForm11.SetFProcInstance(AProcInstance: TCPU);
var
  b: Byte;
begin
  if Assigned(FProcInstance) then FProcInstance.OnDestroy := nil;
  FProcInstance := AProcInstance;
  if not Assigned(FProcInstance) then
  begin
    FRegCount := 0;
    SetLength(FRegNames, 0);
    SetLength(FRegValues, 0);
    SetLength(FRegSize, 0);
    ValueListEditor1.Clear;
    Exit;
  end;
  FProcInstance.OnDestroy := @ProcInstanceDestroy;
  FRegCount := FProcInstance.GetRegisterCount;
  SetLength(FRegNames, FRegCount);
  SetLength(FRegValues, FRegCount);
  SetLength(FRegSize, FRegCount);
  for b := 0 to FRegCount - 1 do
  begin
    FRegNames[b] := FProcInstance.GetRegisterName(b);
    FRegSize[b] := FProcInstance.GetRegisterSize(b);
  end;
  if Visible then Button3Click(nil);
end;

// ---- PUBLIC METHODS ----

// DESTROY FORM
destructor TForm11.Destroy;
begin
  if Assigned(FProcInstance) then
  begin
    FProcInstance.OnDestroy := nil;
    FProcInstance := nil;
  end;
  if Self = Form11 then Form11 := nil;
  inherited Destroy;
end;

// UPDATE REGISTER CONTENTS
procedure TForm11.RefreshContent;
begin
  Button3Click(nil);
end;

// ---- EVENT HANDLER METHODS ----

// HIDE FORM
procedure TForm11.Button1Click(Sender: TObject);
begin
  Form11.Hide;
end;

// PUT VALUES TO PROCESSOR
procedure TForm11.Button2Click(Sender: TObject);
var
  b:   Byte;
  Val: Integer;
begin
  if not Assigned(FProcInstance) then Exit;
  GlobalSimLock.Acquire;
  try
    for b := 0 to FRegCount - 1 do
      if TryStrToInt('$' + Trim(ValueListEditor1.Values[StrPas(FRegNames[b])]), Val) then
      begin
        FRegValues[b] := Word(Val);
        FProcInstance.SetRegister(FRegNames[b], FRegValues[b]);
      end;
  finally
    GlobalSimLock.Release;
  end;
  Button3Click(nil);
end;

// GET VALUES FROM PROCESSOR
procedure TForm11.Button3Click(Sender: TObject);
var
  b: Byte;
begin
  if not Assigned(FProcInstance) then Exit;
  with ValueListEditor1 do
  begin
    Col := 0;
    Row := 1;
    Clear;
    DefaultRowHeight := 20;
    Strings.BeginUpdate;
    // -- start of the thread safe operation --
    GlobalSimLock.Acquire;
    try
      for b := 0 to FRegCount - 1 do
      begin
        // registers to array
        FRegValues[b] := FProcInstance.GetRegister(FRegNames[b]);
        // array to ValueListEditor1
        Strings.Add(StrPas(FRegNames[b]) + '=' + IntToHex(FRegValues[b], FRegSize[b]));
      end;
    finally
      GlobalSimLock.Release;
    end;
    // -- end of the thread safe operation --
    Strings.EndUpdate;
  end;
end;

// CREATE FORM
procedure TForm11.FormCreate(Sender: TObject);
begin
  ValueListEditor1.TitleCaptions.Add(MSG03);
  ValueListEditor1.TitleCaptions.Add(MSG04);
end;

// SHOW FORM
procedure TForm11.FormShow(Sender: TObject);
begin
  // retrieve settings
  with uconfig.AppConfig.RegViewerConfig do
  begin
    Form11.Top := top;
    Form11.Left := left;
    Form11.Height := height;
    Form11.Width := width;
    ValueListEditor1.ColWidths[0] := column0_width;
  end;
  Button3Click(Sender);
end;

// CLOSE FORM
procedure TForm11.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  // store settings
  with uconfig.AppConfig.RegViewerConfig do
  begin
    top := Form11.Top;
    left := Form11.Left;
    height := Form11.Height;
    width := Form11.Width;
    column0_width := ValueListEditor1.ColWidths[0];
  end;
end;

end.

