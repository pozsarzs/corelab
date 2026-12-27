{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmscripteditor.pas                                                      | }
{ | ScriptEditor form                                                        | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmscripteditor;
{$MODE OBJFPC}{$H+}
interface
uses
  Classes, ComCtrls, Controls, Dialogs, ExtCtrls, Forms, Graphics,
  MODSynHighlighterAny, SynEdit, SynEditTypes, SysUtils, uconfig;
type
  { TForm6 }
  TForm6 = class(TForm)
    StatusBar1: TStatusBar;
    SynAnySyn1: TSynAnySyn;
    SynEdit1:   TSynEdit;
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure SynEdit1Exit(Sender: TObject);
    procedure SynEdit1StatusChange(Sender: TObject; Changes: TSynStatusChanges);
  private
    // colors
    FBGColor:         TColor;
    FFontColor:       TColor;
    FGutterFontColor: TColor;
    // others
    FExtBuffer:  TStringList;
    FLineNumber: Boolean;
    FSyntax:     Boolean;
    function GetModified: Boolean;
    procedure SetExtBuffer(AExtBuffer: TStringList);
  public
    property Modified: Boolean read GetModified;
    procedure ClearModified;
    procedure CopyBufferToEditor;
    procedure CopyEditorToBuffer;
    procedure RefreshColors;
    procedure SetFilename(AFilename: string);
    property ExtBuffer: TStringList write SetExtBuffer;
  end;
  const
    SEConstants: array[0..15] of string = (
      'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7',
      'R8', 'R9', 'RA', 'RB', 'RC', 'RD', 'RE', 'RF');
    SEKeyWords: array[0..90] of string = (
    'ATIO', 'ATME', 'ATPU', 'CRIO', 'CFIO', 'CFME', 'CFPU', 'CHWD', 'CRME',
    'CRPU', 'DIIO', 'DIME', 'DIPU', 'DSIO', 'DSME', 'DSPU', 'DTIO', 'DTME',
    'DTPU', 'EDME', 'ENIO', 'ENME', 'ENPU', 'EXAP', 'LDME', 'LDPR', 'LDSC',
    'LDSS', 'NMI',  'NWPR', 'NWSC', 'RNIO', 'RSAP', 'RSIO', 'RSME', 'RSPU',
    'RST',  'RUN',  'RUSC', 'RWIO', 'SESC', 'SHBL', 'SHBM', 'SHHV', 'SHIL',
    'SHIO', 'SHME', 'SHRL', 'SHRV', 'SHSC', 'SHSE', 'STEP', 'STOP', 'STSC',
    'SVME', 'SVPR', 'SVSC', 'SVSS', 'ADD',  'AND',  'BIT',  'CALL', 'COMP',
    'CONV', 'DEC',  'DEPO',  'END',  'EXAM', 'EXIT', 'HELP', 'INC', 'INRG',
    'JPEQ', 'JPZR', 'JPGE', 'JPGT', 'JPLE', 'JPLT', 'JPNE', 'JPNZ', 'MUL',
    'NOT',  'OR',   'PRNT', 'RTRN', 'SHL',  'SHR',  'SUB',  'SWAP', 'WAIT',
    'XOR');
var
  Form6: TForm6;

implementation

{$R *.lfm}

{ TForm6 }

// ---- PRIVATE METHODS ----

// GET SYNEDIT1 MODIFIED FLAG
function TForm6.GetModified: Boolean;
begin
  Result := SynEdit1.Modified;
end;

// SET EXTERNAL BUFFER
procedure TForm6.SetExtBuffer(AExtBuffer: TStringList);
begin
  if Assigned(AExtBuffer) then FExtBuffer := AExtBuffer else FExtBuffer := nil;
end;

// ---- PUBLIC METHODS ----

// CLEAR MODIFIED FLAG
procedure TForm6.ClearModified;
begin
  If Assigned(SynEdit1) and Assigned(StatusBar1) then
  begin
    SynEdit1.Modified := False;
    if SynEdit1.Modified
      then StatusBar1.Panels[0].Text := '*'
      else StatusBar1.Panels[0].Text := '';
  end;
end;

// COPY LINES FROM BUFFER
procedure TForm6.CopyBufferToEditor;
begin
  if FExtBuffer <> nil then SynEdit1.Lines.Assign(FExtBuffer);
end;

// COPY LINES TO BUFFER
procedure TForm6.CopyEditorToBuffer;
begin
  if FExtBuffer <> nil then FExtBuffer.Assign(SynEdit1.Lines);
end;

// REFRESH COLORS
procedure TForm6.RefreshColors;
begin
  with uconfig.AppConfig.ScriptEditorConfig do
  begin
    Form6.FBGColor := bg_color;
    Form6.FFontColor := font_color;
    Form6.FGutterFontColor := gutterfont_color;
    Form6.FLineNumber := linenumber;
    Form6.FSyntax := syntax;
    with SynEdit1 do
    begin
      Color := FBGColor;
      Font.Color := FFontColor;
      Gutter.Color := FBGColor;
      Gutter.LineNumberPart.MarkupInfo.Background := FBGColor;
      Gutter.LineNumberPart.MarkupInfo.Foreground := FGutterFontColor;
      Gutter.Visible := FLineNumber;
      if FSyntax
        then HighLighter := SynAnySyn1
        else HighLighter := nil;
      Invalidate;
    end;
  end;
end;

// SET FILENAME ON STATUSBAR
procedure TForm6.SetFilename(AFilename: string);
begin
  StatusBar1.Panels[3].Text := AFilename;
end;

// ---- EVENT HANDLER METHODS ----

// COPY LINES TO BUFFER
procedure TForm6.SynEdit1Exit(Sender: TObject);
begin
    CopyEditorToBuffer;
end;

// DISPLAY INSERT/OVERWRITE MODE
procedure TForm6.SynEdit1StatusChange(Sender: TObject; Changes: TSynStatusChanges);
begin
  // modified
  if SynEdit1.Modified
    then StatusBar1.Panels[0].Text := '*'
    else StatusBar1.Panels[0].Text := '';
  // cursor position
  StatusBar1.Panels[1].Text := IntToStr(SynEdit1.CaretY) + ':' + IntToStr(SynEdit1.CaretX);
  // inser/overwrite mode
  if scInsertMode in Changes then
    if SynEdit1.InsertMode
      then StatusBar1.Panels[2].Text := 'INS'
      else StatusBar1.Panels[2].Text := 'OVR';
end;

// CREATE FORM
procedure TForm6.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  // other default settings
  FLineNumber := True;
  FSyntax := True;
  FExtBuffer := nil;
  // set syntax highlighting for the script editor
  with SynAnySyn1 do
  begin
    ActiveDot := False;
    Comments := [csAsmStyle];
    CommentAttri.Foreground := clLime;
    for i := 0 to Length(SEConstants) - 1 do Constants.Add(SEConstants[i]);
    ConstantAttri.Foreground := clRed;
    DetectPreprocessor := False;
    DollarVariables := True;
    KeyAttri.Foreground := clWhite;
    for i := 0 to Length(SEKeyWords) - 1 do KeyWords.Add(SEKeyWords[i]);
    Markup := False;
    StringAttri.Foreground := clYellow;
    StringAttri.Style := [fsItalic];
    StringDelim := sdDoubleQuote;
    VariableAttri.Foreground := clRed;
  end;
end;

// SHOW FORM
procedure TForm6.FormShow(Sender: TObject);
begin
  // retrieve settings
  with uconfig.AppConfig.ScriptEditorConfig do
  begin
    Form6.Top := top;
    Form6.Left := left;
    Form6.Height := height;
    Form6.Width := width;
  end;
  RefreshColors;
  StatusBar1.Panels[1].Text := IntToStr(SynEdit1.CaretY) + ':' + IntToStr(SynEdit1.CaretX);
  if SynEdit1.InsertMode
    then StatusBar1.Panels[2].Text := 'INS'
    else StatusBar1.Panels[2].Text := 'OVR';
end;

//HIDE FORM
procedure TForm6.FormHide(Sender: TObject);
begin
  CopyEditorToBuffer;
end;

// CLOSE FORM
procedure TForm6.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CopyEditorToBuffer;
  // store changeable setting
  with uconfig.AppConfig.ScriptEditorConfig do
  begin
    top := Form6.Top;
    left := Form6.Left;
    height := Form6.Height;
    width := Form6.Width;
  end;
end;

end.

