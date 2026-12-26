{ +--------------------------------------------------------------------------+ }
{ | CoreLAB v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | commandengine.pas                                                        | }
{ | Command line engine class                                                | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit commandengine;
{$MODE OBJFPC}{$H+}
interface
uses
  Classes, SysUtils, base64, command, commandparser, commandregistry, uactcontext,
  ucommon, token;
type
  { TCommandEngine }
  TCommandEngine = class
  protected
    FexitRequested: Boolean;
    FLastexitCode:  Integer;
    FOpMode:        TOpMode;
    FParser:        TCommandParser;
    FRegistry:      TCommandRegistry;
    FRunningMode:   TCommandScope;
  public
    constructor Create; virtual;
    destructor Destroy; override;
    function ExecuteLine(const ALine: string): Integer; virtual;
    property exitRequested: Boolean read FexitRequested;
    property OpMode: TOpMode write FOpMode;
    property Registry: TCommandRegistry read FRegistry write FRegistry;
    property LastexitCode: Integer read FLastexitCode;
    property RunningMode: TCommandScope read FRunningMode write FRunningMode;
  end;

implementation
uses
  frmmain, simulationthread;

{ TCommandEngine }

// CREATE TCOMMANDENGINE INSTANCE
constructor TCommandEngine.Create;
begin
  inherited Create;
  FexitRequested := False;
  FLastexitCode := 0;
  FOpMode := omInteractive;
  FRegistry := TCommandRegistry.Create;
  // commands
  with FRegistry do
  begin
    {$I reg-f.pas}
    {$I reg-v.pas}
    {$I reg-p.pas}
    {$I reg-m.pas}
    {$I reg-io.pas}
    {$I reg-o.pas}
    {$I reg-s.pas}
  end;
  FParser := TCommandParser.Create;
end;

// DESTROY TCOMMANDENGINE INSTANCE
destructor TCommandEngine.Destroy;
begin
  FParser.Free;
  FRegistry.Free;
  inherited Destroy;
end;

// EXECUTE COMMAND WITH PARAMETERS
function TCommandEngine.ExecuteLine(const ALine: string): Integer;
var
  ActionContext: TActionContext;
  Command:       TCommand;
  CommandName:   string;
  i:             Integer;
  InQuote:       Boolean;
  InQuoteChar:   Char;
  InfoText:      string;
  InfoList:      TStringList;
  Line:          string;
  Tokens:        TTokenList;
const
  line1 = 'SSB3cm90ZSB0aGlzIGFwcGxpY2F0aW9uIGluIGhvbm9yIG9mIG15IGZyaWVuZCwgSmFuaSBLYXRvbmEs';
  line2 = 'IHdobyBkZWRpY2F0ZWQgYSBncmVhdCBkZWFsIG9mIHZhbHVhYmxlIHRpbWUgdG8gbWUgYmVmb3JlIGhpcyByZXRpcmVtZW50Lg==';
begin
  Result := 0;
  try
    // empty line or full-line comment
    Line := Trim(ALine);
    if (Line = '') or (Line[1] = '#') or (Line[1] = ';') then exit;

    // remove inline comment outside quotes
    InQuote := False;
    InQuoteChar := #0;
    for i := 1 to Length(Line) do
    begin
      if InQuote then
      begin
        if Line[i] = InQuoteChar then
        begin
          InQuote := False;
          InQuoteChar := #0;
        end;
      end else
      begin
        if (Line[i] = '''') or (Line[i] = '"') then
        begin
          InQuote := True;
          InQuoteChar := Line[i];
        end else if Line[i] = ';' then
        begin
          Delete(Line, i, MaxInt);
          Break;
        end;
      end;
    end;

    // get tokens to a TTokenList instance
    Tokens := FParser.Tokenize(Line);
    try
      // if no any token
      if Tokens.Count = 0 then exit;
      // get name of command
      CommandName := LowerCase(Tokens[0].RawText);
      // some internal commands
      if CommandName = 'gato' then
      begin
        InfoText := LineEnding + '  /\_/\' + LineEnding + ' ( o.o )' + LineEnding +
                    '  > ^ <' + LineEnding + '  /   \' + LineEnding;
        Form1.SysConsole1.WriteMessage(InfoText);
        Result := 0;
        exit;
      end;
      if CommandName = 'jani' then
      begin
        InfoText := LineEnding +
                    DecodeStringBase64(line1) + LineEnding +
                    DecodeStringBase64(line2) + LineEnding;
        Form1.SysConsole1.WriteMessage(InfoText);
        Result := 0;
        exit;
      end;
      // at HELP command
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
              Form1.SysConsole1.WriteMessage(InfoList.Strings[i]);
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
                then InfoText := InfoText + '  Scope:  Command line only';
        end;
        Form1.SysConsole1.WriteMessage(InfoText);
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
      // cannot be used in command line
      if not (csCommandLine in Command.Scope) then
      begin
        Result := -2;
        exit;
      end;
      // argument number error
      if (Tokens.Count - 1) <> Command.RequiredArgs then
      begin
        Result := -4;
        exit;
      end;
      // cannot run under simulation
      if not ((Form1.SimulationThread1.Mode = smNone) or
             ((Form1.SimulationThread1.Mode <> smNone) and
               Command.AllowedUnderCPURun)) then
      begin
        Result := -5;
        exit;
      end;
      // cannot be used in current operation mode
      if not (FOpMode in Command.AllowedOpModes) then
      begin
        Result := -6;
        exit;
      end;
      // arguments and calling
      ActionContext := TActionContext.Create;
      try
        // set caller
        ActionContext.ActionSource := asSysConsole;
        // arguments
        with ActionContext do
        begin
          SArg1 := '';
          SArg2 := '';
          DArg1 := 0;
          DArg2 := 0;
          if Tokens.Count > 1 then SArg1 := Tokens[1].RawText;
          if Tokens.Count > 2 then SArg2 := Tokens[2].RawText;
          if Assigned(Command.Operation)
            then Command.Operation(ActionContext)
            else HasError := True;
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

end.
