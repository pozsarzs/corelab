{ +--------------------------------------------------------------------------+ }
{ | CoreLAB v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | scriptengine.pas                                                         | }
{ | Script handler engine class                                              | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit scriptengine;
{$MODE OBJFPC}{$H+}
interface
uses
  Classes, SysUtils, Variants, command, commandengine, scriptruntime,
  frmscriptconsole, uactcontext, ucommon, token, convert;
type
  // type of read/write functions
  TReadFunc = function(AAddress: DWord): Byte of object;
  TWriteProc = procedure(AAddress: DWord; AValue: Byte) of object;
  { TScriptEngine }
  TScriptEngine = class(TCommandEngine)
  private
    function ChkRegName(var ARegName: string; ARepr: Boolean): Boolean;
    function StripInlineComment(const ALine: string): string;
  protected
    // access
    procedure CmdRDIO(AActionContext: TActionContext);
    procedure CmdWRIO(AActionContext: TActionContext);
    procedure CmdRDME(AActionContext: TActionContext);
    procedure CmdWRME(AActionContext: TActionContext);
    procedure CmdLDRG(AActionContext: TActionContext);
    procedure CmdSWAP(AActionContext: TActionContext);
    // arithmetic
    procedure CmdADD(AActionContext: TActionContext);
    procedure CmdSUB(AActionContext: TActionContext);
    procedure CmdMUL(AActionContext: TActionContext);
    procedure CmdINC(AActionContext: TActionContext);
    procedure CmdDEC(AActionContext: TActionContext);
    // control
    procedure CmdCOMP(AActionContext: TActionContext);
    procedure CmdINRG(AActionContext: TActionContext);
    procedure CmdJUMP(AActionContext: TActionContext);
    procedure CmdJPZE(AActionContext: TActionContext);
    procedure CmdJPNZ(AActionContext: TActionContext);
    procedure CmdJPCA(AActionContext: TActionContext);
    procedure CmdJPNC(AActionContext: TActionContext);
    procedure CmdCALL(AActionContext: TActionContext);
    procedure CmdRTRN(AActionContext: TActionContext);
    // logic
    procedure CmdAND(AActionContext: TActionContext);
    procedure CmdOR(AActionContext: TActionContext);
    procedure CmdXOR(AActionContext: TActionContext);
    procedure CmdNOT(AActionContext: TActionContext);
    procedure CmdSHL(AActionContext: TActionContext);
    procedure CmdSHR(AActionContext: TActionContext);
    procedure CmdBIT(AActionContext: TActionContext);
    // other
    procedure CmdCONV(AActionContext: TActionContext);
    procedure CmdPRNT(AActionContext: TActionContext);
    procedure CmdWAIT(AActionContext: TActionContext);
    procedure CmdEND(AActionContext: TActionContext);
    procedure CmdEXIT(AActionContext: TActionContext);
  public
    FScriptRuntime: TScriptRuntime;                       // runtime environment
    FReadPortFunc: TReadFunc;                 // read port function from outside
    FReadMemoryFunc: TReadFunc;             // read memory function from outside
    FWritePortProc: TWriteProc;             // write port procedure from outside
    FWriteMemoryProc: TWriteProc;         // write memory procedure from outside
    constructor Create; override;
    destructor Destroy; override;
    function ExecuteLine(const ALine: string): Integer; override;
    function PrepareScript(AScriptBuffer: TStringList; out BadLabel: string): Boolean;
  end;

implementation
uses frmmain, simulationthread;
{ TScriptEngine }

// ---- PRIVATE METHODS ----

// CHECK REGISTER NAME
function TScriptEngine.ChkRegName(var ARegName: string; ARepr: Boolean): Boolean;
const
  NL = 2;
  NP = 'R';
var
  s: string;
begin
  Result := False;
  s := UpperCase(ARegName);
  if ARepr then
  begin
    if Length(s) = (NL + 1) then
      if (s[1] = '$') and (s[2] = NP) and (s[3] in ['0'..'9', 'A'..'F']) then
        Result := True;
  end else
  begin
    if Length(s) = NL then
      if (s[1] = NP) and (s[2] in ['0'..'9', 'A'..'F']) then
        Result := True;
  end;
end;

// REMOVE INLINE COMMENT OUTSIDE QUOTES
function TScriptEngine.StripInlineComment(const ALine: string): string;
var
  i:           Integer;
  InQuote:     Boolean;
  InQuoteChar: Char;
begin
  Result := ALine;
  InQuote := False;
  InQuoteChar := #0;
  for i := 1 to Length(Result) do
  begin
    if InQuote then
    begin
      if Result[i] = InQuoteChar then
      begin
        InQuote := False;
        InQuoteChar := #0;
      end;
    end else
    begin
      if (Result[i] = '''') or (Result[i] = '"') then
      begin
        InQuote := True;
        InQuoteChar := Result[i];
      end else if Result[i] = ';' then
      begin
        Delete(Result, i, MaxInt);
        Break;
      end;
    end;
  end;
end;

// ---- PROTECTED METHODS ----

{$I cmd-access.pas}
{$I cmd-arithmetic.pas}
{$I cmd-control.pas}
{$I cmd-logic.pas}
{$I cmd-other.pas}

// ---- PUBLIC METHODS ----

// CREATE TSCRIPTENGINE INSTANCE
constructor TScriptEngine.Create;
begin
  inherited Create;
  FScriptRuntime := TScriptRuntime.Create;
  // commands
  with FRegistry do
  begin
    {$I reg-access.pas}
    {$I reg-arithmetic.pas}
    {$I reg-control.pas}
    {$I reg-logic.pas}
    {$I reg-other.pas}
  end;
end;

// DESTROY TSCRIPTENGINE INSTANCE
destructor TScriptEngine.Destroy;
begin
  FScriptRuntime.Free;
  inherited Destroy;
end;

// EXECUTE COMMAND WITH PARAMETERS
function TScriptEngine.ExecuteLine(const ALine: string): Integer;
var
  ActionContext: TActionContext;
  Command:       TCommand;
  CommandName:   string;
  i:             Integer;
  InfoText:      string;
  InfoList:      TStringList;
  Line:          string;
  Tokens:        TTokenList;
begin
  Result := 0;
  try
    // empty line or full-line comment
    Line := Trim(ALine);
    if (Line = '') or (Line[1] = '#') or (Line[1] = ';') then exit;
    // remove inline comment outside quotes
    Line := StripInlineComment(Line);
    // get tokens to a TTokenList instance
    Tokens := FParser.Tokenize(Line);
    try
      // if no any token
      if Tokens.Count = 0 then exit;
      // get name of command
      CommandName := LowerCase(Tokens[0].RawText);
      // LABEL: labels
      if CommandName[Length(CommandName)] = ':' then
      begin
        Result := 0;
        exit;
      end;
      // HELP command
      if CommandName = 'help' then
      begin
        // command list
        if Tokens.Count = 1 then
        begin
          InfoList := TStringList.Create;
          try
            for Command in FRegistry.Commands.Values do
              InfoList.Add(Format('%-10s %s', [Command.Name, Command.Description]));
            InfoList.Sort;
            for i := 0 to InfoList.Count - 1 do
              Form12.WriteMessage(InfoList.Strings[i]);
            Result := 0;
            exit;
          finally
            InfoList.Free;
          end;
        end;
        // command info
        Command := FRegistry.FindCommand(Tokens[1].RawText);
        if Command = nil then
        begin
          Result := -1;
          exit;
        end;
        with Command do
        begin
          InfoText := Name + LineEnding +
                      '  ' + Description + LineEnding +
                      '  Syntax: ' + Syntax + LineEnding;
          if Scope = [csCommandLine, csScript]
            then InfoText := InfoText + '  Scope:  Everywhere'
            else if Scope = [csScript]
              then InfoText := InfoText + '  Scope:  Script only'
              else if Scope = [csCommandLine]
                then InfoText := InfoText + '  Scope:  Interactive only';
        end;
        Form12.WriteMessage(InfoText);
        Result := 0;
        exit;
      end;
      // find command object in CommandRegistry
      Command := FRegistry.FindCommand(CommandName);
      // unknown command
      if Command = nil then
      begin
        Result := -1;
        exit;
      end;
      // cannot be used in script
      if not (csScript in Command.Scope) then
      begin
        Result := -3;
        exit;
      end;
      // argument number error
      if (Tokens.Count - 1) < Command.RequiredArgs then
      begin
        Result := -4;
        exit;
      end;
      // cannot run under simulation
      if not ((Form1.SimulationThread1.Mode = smNone) or
             ((Form1.SimulationThread1.Mode <> smNone) and Command.AllowedUnderCPURun)) then
      begin
        Result := -5;
        exit;
      end;
      // cannot be used in script operation mode
      if not (omScript in Command.AllowedOpModes) then
      begin
        Result := -7;
        exit;
      end;
      // arguments and calling
      ActionContext := TActionContext.Create;
      try
        // set caller
        ActionContext.ActionSource := asScript;
        // arguments
        with ActionContext do
        begin
          SArg1 := '';
          SArg2 := '';
          DArg1 := 0;
          DArg2 := 0;
          if Tokens.Count > 1 then SArg1 := Tokens[1].RawText;
          if Tokens.Count > 2 then SArg2 := Tokens[2].RawText;
          if Assigned(Command.Operation) then
            Command.Operation(ActionContext)
          else
            HasError := True;
          // command run error
          if HasError then Result := -8 else Result := 0;
        end;
      finally
        ActionContext.Free;
      end;
    finally
      Tokens.Free;
    end;
  finally
    FLastexitCode := Result;
  end;
end;

// PREPARE RUNNING
function TScriptEngine.PrepareScript(AScriptBuffer: TStringList; out BadLabel: string): Boolean;
var
  i: Integer;
  s: string;
begin
  Result := True;
  BadLabel := '';
  FScriptRuntime.ClearLabelTable;
  // collecting labels
  for i := 0 to AScriptBuffer.Count - 1 do
  begin
    s := Trim(AScriptBuffer[i]);
    if (s = '') or (s[1] = '#') or (s[1] = ';') then Continue;
    s := UpperCase(Trim(StripInlineComment(s)));
    if (s <> '') and (Pos(':', s) = Length(s)) then
    begin
      if (Length(s) = 1) or (Pos(#32, s) > 0) or (Pos(#9, s) > 0) then
      begin
        // bad label name
        BadLabel := s;
        Result := False;
        exit;
      end;
      if not FScriptRuntime.AddLabel(Copy(s, 1, Length(s) - 1), i) then
      begin
        // duplicated label name
        BadLabel := Copy(s, 1, Length(s) - 1);
        Result := False;
        exit;
      end;
    end;
  end;
end;

end.
