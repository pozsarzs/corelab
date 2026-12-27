{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmrunlogger.pas                                                         | }
{ | RunLogger form                                                           | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmrunlogger;
{$MODE OBJFPC}{$H+}
interface
uses
  Buttons, Classes, Controls, Dialogs, EditBtn, ExtCtrls, Forms, Graphics,
  Grids, StdCtrls, SyncObjs, SysUtils, Types, core_cpu, uconfig, ucommon;
const
  MAX_LOG = 32768;
type
  { TForm4 }
  TForm4 = class(TForm)
    Bevel1:      TBevel;
    Button1:     TButton;
    Button2:     TButton;
    Button3:     TButton;
    DrawGrid1:   TDrawGrid;
    EditButton1: TEditButton;
    SaveDialog1: TSaveDialog;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure DrawGrid1DrawCell(Sender: TObject; aCol, aRow: Integer; aRect: TRect; aState: TGridDrawState);
    procedure EditButton1ButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    // colors
    FInstCountColor:    TColor;                    // Instruction counter column
    FAddressColor:      TColor;                                // Address column
    FOpCodeColor:       TColor;                                 // Opcode column
    FMnemonicColor:     TColor;                               // Mnemonic column
    FCyclesColor:       TColor;                                 // Cycles column
    FTotalCyclesColor:  TColor;                            // TotalCycles column
    FLineSelectorColor: TColor;                                 // Selector line
    FBGColorOddLines:   TColor;                                     // Odd lines
    FBGColorEvenLines:  TColor;                                    // Even lines
    // others
    FDirty:             Boolean;
    FLogLock:           TCriticalSection;
    FRecordCount:       Integer;          // Number of valid items in the buffer
    FRingBuffer:        array[0..MAX_LOG - 1] of TLogRec;   // Log record buffer
    FWriteMarker:       Integer;         // Next empty place for write to buffer
    procedure Reset;
    function ReadBuffer(ALine: Integer): TLogRec;
    procedure WriteBuffer(ALogRec: TLogRec);
  public
    destructor Destroy; override;
    procedure AppendRecord(ALogRec: TLogRec);
    procedure ClearContent;
    procedure RefreshColors;
    procedure RefreshContent;
  end;
var
  Form4: TForm4;

implementation

resourcestring
  MSG01 = 'ERROR: ';
  MSG02 = 'Save log to file';
  MSG03 = 'Cannot save ''%s'' log file.';
  MSG04 = 'Log file|*.log|All file|*.*';
  MSG05 = 'Counter';
  MSG06 = 'Address';
  MSG07 = 'Opcode';
  MSG08 = 'Mnemonic';
  MSG09 = 'Cycles';
  MSG10 = 'Total cycles';

{$R *.lfm}

{ TForm4 }

// ---- PRIVATE METHODS ----

// RESET RINGBUFFER
procedure TForm4.Reset;
var
  i: Integer;
begin
  FLogLock.Acquire;
  try
    for i := 0 to MAX_LOG - 1 do
      with FRingBuffer[i] do
      begin
      InstCount := -1;
      Address := '';
      OpCode := '';
      Mnemonic := '';
      Cycles := 0;
      TotalCycles := 0;
    end;
    FRecordCount := 0;
    FWriteMarker := 0;
    FDirty := True;
  finally
    FLogLock.Release;
  end;
end;

// READ A RECORD FROM RINGBUFFER
function TForm4.ReadBuffer(ALine: Integer): TLogRec;
var
  PhysicalIndex: Integer;
begin
  FLogLock.Acquire;
  try
    if (ALine < 0) or (ALine >= FRecordCount) then
    with Result do
    begin
      Address := '';
      InstCount := -1;
      Mnemonic := '';
      OpCode := '';
      Cycles := 0;
      TotalCycles := 0;
    end else
    begin
      if FRecordCount < MAX_LOG
        then PhysicalIndex := ALine
        else PhysicalIndex := (FWriteMarker + ALine) mod MAX_LOG;
      Result := FRingBuffer[PhysicalIndex];
    end;
  finally
    FLogLock.Release;
  end;
end;

// WRITE RECORD TO RINGBUFFER
procedure TForm4.WriteBuffer(ALogRec: TLogRec);
begin
  FLogLock.Acquire;
  try
    FRingBuffer[FWriteMarker] := ALogRec;
    FWriteMarker := (FWriteMarker + 1) mod MAX_LOG;
    if FRecordCount < MAX_LOG then Inc(FRecordCount);
    FDirty := True;
  finally
    FLogLock.Release;
  end;
end;

// ---- PUBLIC METHODS ----

// DESTROY FORM
destructor TForm4.Destroy;
begin
  FreeAndNil(FLogLock);
  inherited Destroy;
end;

// APPEND A RECORD TO LOG
procedure TForm4.AppendRecord(ALogRec: TLogRec);
begin
  WriteBuffer(ALogRec);
end;

// CLEAR LOGS
procedure TForm4.ClearContent;
begin
  Button2Click(Nil);
end;

// REFRESH COLORS
procedure TForm4.RefreshColors;
begin
  with uconfig.AppConfig.RunLoggerConfig do
  begin
    Form4.FInstCountColor := instcount_color;
    Form4.FAddressColor := address_color;
    Form4.FOpCodeColor := opcode_color;
    Form4.FMnemonicColor := mnemonic_color;
    Form4.FCyclesColor := cycles_color;
    Form4.FTotalCyclesColor := totalcycles_color;
    Form4.FLineSelectorColor := lineselector_color;
    Form4.FBGColorOddLines := bgodd_color;
    Form4.FBGColorEvenLines := bgeven_color;
    DrawGrid1.Color := FBGColorOddLines;
    DrawGrid1.Invalidate;
  end;
end;

// REFRESH CONTENT
procedure TForm4.RefreshContent;
var
  RecCount: Integer;
  NeedDraw: Boolean;
begin
  if not Visible then Exit;
  FLogLock.Acquire;
  try
    NeedDraw := FDirty;
    RecCount := FRecordCount;
    FDirty := False;
  finally
    FLogLock.Release;
  end;
  if not NeedDraw then Exit;
  DrawGrid1.RowCount := RecCount + 1;
  if DrawGrid1.RowCount > 1 then DrawGrid1.Row := DrawGrid1.RowCount - 1;
  DrawGrid1.Invalidate;
end;

// ---- EVENT HANDLER METHODS ----

// HIDE LOG WINDOW
procedure TForm4.Button1Click(Sender: TObject);
begin
  // store settings
  with uconfig.AppConfig.RunLoggerConfig do
  begin
    top := Form4.Top;
    left := Form4.Left;
    height := Form4.Height;
    width := Form4.Width;
    with DrawGrid1.Columns do
    begin
      column0_width := Items[0].Width;
      column1_width := Items[1].Width;
      column2_width := Items[2].Width;
      column3_width := Items[3].Width;
      column4_width := Items[4].Width;
      column5_width := Items[5].Width;
    end;
  end;
  Form4.Hide;
end;

// CLEAR LOG
procedure TForm4.Button2Click(Sender: TObject);
begin
  Reset;
  DrawGrid1.RowCount := 1;
  DrawGrid1.Invalidate;
end;

// SAVE LOG TO FILE
procedure TForm4.Button3Click(Sender: TObject);
var
  Filename:    string;
  i, RecCount: Integer;
  StringList1: TStringList;
begin
  with SaveDialog1 do
  begin
    InitialDir := GetUserDir;
    Title := MSG02;
    Filter := MSG04;
  end;
  if SaveDialog1.Execute then
  begin
    Filename := SaveDialog1.FileName;
    FLogLock.Acquire;
    try
      RecCount := FRecordCount;
    finally
      FLogLock.Release;
    end;
    StringList1 := TStringList.Create;
    try
      try
        for i := 0 to RecCount - 1 do
          with ReadBuffer(i) do
            StringList1.Add(
            Format('%*.*d',[5, 5, InstCount]) + #9 +
            Address + #9 +
            OpCode + #9 +
            Mnemonic + #9 +
            Format('%u', [Cycles]) + #9 +
            Format('%u', [TotalCycles]));
          StringList1.SaveToFile(Filename);
      except
        ShowMessage(MSG01 + Format(MSG03, [Filename]));
      end;
    finally
      StringList1.Free;
    end;
  end;
end;

// DRAW RECORDS INTO THE GRID
procedure TForm4.DrawGrid1DrawCell(Sender: TObject; aCol, aRow: Integer; aRect: TRect; aState: TGridDrawState);
var
  LogRec: TLogRec;
  Style:  TTextStyle;
begin
  if aRow = 0 then Exit else LogRec := ReadBuffer(aRow - 1);
  with DrawGrid1.Canvas do
  begin
    // background
    if Odd(aRow)
      then Brush.Color := FBGColorOddLines
      else Brush.Color := FBGColorEvenLines;
    if gdSelected in aState then Brush.Color := FLineSelectorColor;
    FillRect(aRect);
    // text color
    case ACol of
      0: Font.Color := FInstCountColor;
      1: Font.Color := FAddressColor;
      2: Font.Color := FOpCodeColor;
      3: Font.Color := FMnemonicColor;
      4: Font.Color := FCyclesColor;
      5: Font.Color := FTotalCyclesColor;
    end;
    // text alignment
    Style := TextStyle;
    Style.Layout := tlCenter;
    case ACol of
      0: Style.Alignment := taCenter;
      1: Style.Alignment := taCenter;
      2: Style.Alignment := taLeftJustify;
      3: Style.Alignment := taLeftJustify;
      4: Style.Alignment := taCenter;
      5: Style.Alignment := taCenter;
    end;
    TextStyle := Style;
    // write content
    case ACol of
      0: TextRect(aRect, aRect.Left, aRect.Top, Format('%*.*d',[5, 5, LogRec.InstCount]));
      1: TextRect(aRect, aRect.Left, aRect.Top, LogRec.Address);
      2: TextRect(aRect, aRect.Left + 4, aRect.Top, LogRec.OpCode);
      3: TextRect(aRect, aRect.Left + 4, aRect.Top, LogRec.Mnemonic);
      4: TextRect(aRect, aRect.Left, aRect.Top, Format('%u',[LogRec.Cycles]));
      5: TextRect(aRect, aRect.Left, aRect.Top, Format('%u',[LogRec.TotalCycles]));
    end;
  end;
end;

// SEARCH IN LOG
procedure TForm4.EditButton1ButtonClick(Sender: TObject);
var
  i, Step, StartIdx, RecCount: Integer;
  Needle, s:                   string;
begin
  Needle := LowerCase(Trim(EditButton1.Text));
  if Needle = '' then Exit;
  FLogLock.Acquire;
  try
    RecCount := FRecordCount;
  finally
    FLogLock.Release;
  end;
  if RecCount <= 0 then Exit;
  if DrawGrid1.Row > 0 then StartIdx := DrawGrid1.Row else StartIdx := 0;
  for Step := 0 to RecCount - 1 do
  begin
    i := (StartIdx + Step) mod RecCount;
    with ReadBuffer(i) do
      s := LowerCase(
             Format('%*.*d',[5, 5, InstCount]) + #9 +
             Address + #9 +
             OpCode + #9 +
             Mnemonic + #9 +
             Format('%u', [Cycles]) + #9 +
             Format('%u', [TotalCycles]));
    if Pos(Needle, s) > 0 then
    begin
      DrawGrid1.Row := i + 1;
      DrawGrid1.TopRow := i + 1;
      Exit;
    end;
  end;
end;

// ONACTIVATE
procedure TForm4.FormActivate(Sender: TObject);
begin
  DrawGrid1.Invalidate;
end;

// CREATE FORM
procedure TForm4.FormCreate(Sender: TObject);
begin
  FLogLock := TCriticalSection.Create;
  Reset;
  with DrawGrid1 do
  begin
    with Columns do
    begin
      Items[0].Title.Caption := MSG05;
      Items[1].Title.Caption := MSG06;
      Items[2].Title.Caption := MSG07;
      Items[3].Title.Caption := MSG08;
      Items[4].Title.Caption := MSG09;
      Items[5].Title.Caption := MSG10;
    end;
    Color := FBGColorOddLines;
    RowCount := 1;
    Invalidate;
  end;
end;

// SHOW FORM
procedure TForm4.FormShow(Sender: TObject);
begin
  // retrieve settings
  with uconfig.AppConfig.RunLoggerConfig do
  begin
    Form4.Top := top;
    Form4.Left := left;
    Form4.Height := height;
    Form4.Width := width;
    with DrawGrid1.Columns do
    begin
      Items[0].Width := column0_width;
      Items[1].Width := column1_width;
      Items[2].Width := column2_width;
      Items[3].Width := column3_width;
      Items[4].Width := column4_width;
      Items[5].Width := column5_width;
    end;
  end;
  RefreshColors;
  FDirty := True;
  RefreshContent;
end;

// CLOSE FORM
procedure TForm4.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  // store settings
  with uconfig.AppConfig.RunLoggerConfig do
  begin
    top := Form4.Top;
    left := Form4.Left;
    height := Form4.Height;
    width := Form4.Width;
    with DrawGrid1.Columns do
    begin
      column0_width := Items[0].Width;
      column1_width := Items[1].Width;
      column2_width := Items[2].Width;
      column3_width := Items[3].Width;
      column4_width := Items[4].Width;
      column5_width := Items[5].Width;
    end;
  end;
end;

end.

