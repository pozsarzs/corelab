{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmhexviewer.pas                                                         | }
{ | HexViewer form                                                           | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmhexviewer;
{$MODE OBJFPC}{$H+}
interface
uses
  Buttons, Classes, Controls, Dialogs, EditBtn, ExtCtrls, Forms, Graphics,
  Grids, StdCtrls, SysUtils, Types, core_memory, ucommon, uconfig;
type
  { TForm3 }
  TForm3 = class(TForm)
    Bevel1:      TBevel;
    Button1:     TButton;
    DrawGrid1:   TDrawGrid;
    EditButton1: TEditButton;
    procedure Button1Click(Sender: TObject);
    procedure DrawGrid1DrawCell(Sender: TObject; aCol, aRow: Integer; aRect: TRect; aState: TGridDrawState);
    procedure EditButton1ButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FMemInstance:       TMemory;                               // TMemory object
    FMemSize:           DWord;
    // colors
    FAddressColor:      TColor;                                // Address column
    FDataColor:         TColor;                                 // Opcode column
    FLineSelectorColor: TColor;                                 // Selector line
    FBGColorOddLines:   TColor;                                     // Odd lines
    FBGColorEvenLines:  TColor;                                    // Even lines
    procedure MemInstanceDestroy(Sender: TMemory);       // Memory destroy event
    procedure SetFMemInstance(AMemInstance: TMemory);
  public
    destructor Destroy; override;
    procedure RefreshColors;
    procedure RefreshContent;
    property MemInstance: TMemory read FMemInstance write SetFMemInstance;
  end;
var
  Form3: TForm3;

implementation

resourcestring
  MSG01 = 'ERROR: ';
  MSG02 = 'Address';
  MSG03 = 'Cannot open memory modul.';

{$R *.lfm}

{ TForm3 }

// ---- PRIVATE METHODS ----

// MEMORY DESTROY EVENT
procedure TForm3.MemInstanceDestroy(Sender: TMemory);
begin
  if Sender = FMemInstance then
  begin
    FMemInstance := nil;
    FMemSize := 0;
    Hide;
  end;
end;

// SET INSTANCE AND MEMORY SIZE (16 BYTES PER ROW)
procedure TForm3.SetFMemInstance(AMemInstance: TMemory);
begin
  if Assigned(FMemInstance) then FMemInstance.OnDestroy := nil;
  FMemInstance := AMemInstance;
  if not Assigned(FMemInstance) then
  begin
    FMemSize := 0;
    DrawGrid1.RowCount := 1;
    DrawGrid1.Invalidate;
    Exit;
  end;
  FMemInstance.OnDestroy := @MemInstanceDestroy;
  FMemSize := FMemInstance.AddressRangeSize;
  if FMemSize = 0
    then DrawGrid1.RowCount := 1
    else DrawGrid1.RowCount := ((FMemSize + 15) div 16) + 1;
  DrawGrid1.Invalidate;
end;

// ---- PUBLIC METHODS ----

// DESTROY FORM
destructor TForm3.Destroy;
begin
  if Assigned(FMemInstance) then
  begin
    FMemInstance.OnDestroy := nil;
    FMemInstance := nil;
  end;
  if Self = Form3 then Form3 := nil;
  inherited Destroy;
end;

// REFRESH COLORS
procedure TForm3.RefreshColors;
begin
  with uconfig.AppConfig.HexViewerConfig do
  begin
    Form3.FAddressColor := address_color;
    Form3.FDataColor := data_color;
    Form3.FLineSelectorColor := lineselector_color;
    Form3.FBGColorOddLines := bgodd_color;
    Form3.FBGColorEvenLines := bgeven_color;
    DrawGrid1.Color := FBGColorOddLines;
    DrawGrid1.Invalidate;
  end;
end;

// REFRESH GRID CONTENT
procedure TForm3.RefreshContent;
begin
  if Visible then DrawGrid1.Invalidate;
end;

// ---- EVENT HANDLER METHODS ----

// HIDE LOG WINDOW
procedure TForm3.Button1Click(Sender: TObject);
begin
  Form3.Hide;
end;

// DRAW RECORDS INTO THE GRID
procedure TForm3.DrawGrid1DrawCell(Sender: TObject; aCol, aRow: Integer; aRect: TRect; aState: TGridDrawState);
var
  BaseAddress:   DWord;
  CellAddress:   DWord;
  CurrentStatus: Boolean;
  BData:         Byte;
  SText:         string;
  Style:         TTextStyle;
begin
  if (aRow = 0) or (not Assigned(FMemInstance)) then Exit;

  BaseAddress := DWord(aRow - 1) * 16;
  SText := '';

  if aCol = 0 then
  begin
    FormatHexValue(IntToHex(BaseAddress, 6), 6, SText);
  end
  else if (aCol >= 1) and (aCol <= 16) then
  begin
    CellAddress := BaseAddress + DWord(aCol - 1);
    if CellAddress < FMemSize then
    begin
      GlobalSimLock.Acquire;
      try
        CurrentStatus := FMemInstance.Enabled;
        FMemInstance.Enabled := True;
        try
          BData := FMemInstance.ReadMemory(CellAddress);
        finally
          FMemInstance.Enabled := CurrentStatus;
        end;
      finally
        GlobalSimLock.Release;
      end;
      FormatHexValue(IntToHex(BData, 2), 2, SText);
    end;
  end;

  with DrawGrid1.Canvas do
  begin
    // background
    if Odd(aRow)
      then Brush.Color := FBGColorOddLines
      else Brush.Color := FBGColorEvenLines;
    if gdSelected in aState then Brush.Color := FLineSelectorColor;
    FillRect(aRect);

    // text color
    if aCol = 0 then Font.Color := FAddressColor
    else Font.Color := FDataColor;

    // text alignment
    Style := TextStyle;
    Style.Layout := tlCenter;
    Style.Alignment := taCenter;
    TextStyle := Style;

    // write content
    TextRect(aRect, aRect.Left, aRect.Top, SText);
  end;
end;

// SEARCH IN DUMP (WRAP-AROUND)
procedure TForm3.EditButton1ButtonClick(Sender: TObject);
var
  CurrentStatus:              Boolean;
  BaseAddress, CellAddress:   DWord;
  BData:                      Byte;
  r, c, Step, RowCnt:         Integer;
  s, SAddress, SData, Needle: string;
begin
  Needle := LowerCase(Trim(EditButton1.Text));
  RowCnt := DrawGrid1.RowCount - 1;
  if (not Assigned(FMemInstance)) or (Needle = '') or (RowCnt <= 0) then Exit;

  for Step := 1 to RowCnt do
  begin
    r := ((DrawGrid1.Row - 1 + Step) mod RowCnt) + 1;
    BaseAddress := DWord(r - 1) * 16;
    SAddress := '';
    FormatHexValue(IntToHex(BaseAddress, 6), 6, SAddress);
    s := SAddress;

    GlobalSimLock.Acquire;
    try
      CurrentStatus := FMemInstance.Enabled;
      FMemInstance.Enabled := True;
      try
        for c := 0 to 15 do
        begin
          CellAddress := BaseAddress + DWord(c);
          if CellAddress < FMemSize then
          begin
            BData := FMemInstance.ReadMemory(CellAddress);
            SData := '';
            FormatHexValue(IntToHex(BData, 2), 2, SData);
            s := s + #9 + SData;
          end;
        end;
      finally
        FMemInstance.Enabled := CurrentStatus;
      end;
    finally
      GlobalSimLock.Release;
    end;

    if Pos(Needle, LowerCase(s)) > 0 then
    begin
      DrawGrid1.Row := r;
      DrawGrid1.TopRow := r;
      Exit;
    end;
  end;
end;

// ONACTIVATE
procedure TForm3.FormActivate(Sender: TObject);
begin
  DrawGrid1.Invalidate;
end;

// CREATE FORM
procedure TForm3.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  with DrawGrid1 do
  begin
    Columns.Clear;
    // Address column
    with Columns.Add do
    begin
      Width := 64;
      Title.Caption := MSG02;
      Title.Alignment := taCenter;
    end;
    // Data columns (0-F)
    for i := 0 to 15 do
    begin
      with Columns.Add do
      begin
        Width := 24;
        Title.Caption := IntToHex(i, 1);
        Title.Alignment := taCenter;
      end;
    end;
    Color := FBGColorOddLines;
  end;
  FMemSize := 0;
  DrawGrid1.RowCount := 1;
end;

// SHOW FORM
procedure TForm3.FormShow(Sender: TObject);
begin
  // retrieve settings
  with uconfig.AppConfig.HexViewerConfig do
  begin
    Form3.Top := top;
    Form3.Left := left;
    Form3.Height := height;
    Form3.Width := width;
  end;
  RefreshColors;
end;

// CLOSE FORM
procedure TForm3.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  // store settings
  with uconfig.AppConfig.HexViewerConfig do
  begin
    top := Form3.Top;
    left := Form3.Left;
    height := Form3.Height;
    width := Form3.Width;
  end;
end;

end.
