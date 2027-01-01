{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | clprocessor.lpr                                                          | }
{ | Processor plugin tester application                                      | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

program clprocessor;
{$MODE OBJFPC}{$H+}
uses
  CMem, {$IFDEF WINDOWS}Windows,{$ENDIF} Dialogs, Interfaces, Forms,
  LHelpControlPkg, ModLCLTranslator, StdCtrls, SysUtils, frmabout, frmmain,
  frmhexviewer, frmrunlogger, frmexdepmemory, frmloadsavememory;
const
  PRGCOPY = 'Copyright (C) 2026 Pozsar Zsolt';
  PRGHOME = 'https://pozsarzs.github.io/corelab';
  AUTMAIL = 'pozsarzs@gmail.com';
  PRGNAME = 'CLProcessor';
  PRGVERS = '0.1.0';
  APIVERS = '1';
  PARAMS: array[1..4, 1..3] of string =
    (
    ('-h', '--help', 'show help'),
    ('-v', '--version', 'show version and build information'),
    ('-d', '--dir', 'set plugin directory'),
    ('-i', '--ignore-help', 'ignore missing help file or viewer')
    );
var
  AboutLabels: TAboutLabels;
  i:           Byte;
  ExeName:     string;
  IgnoreHelp:  Boolean;
  InvalidArg:  Boolean;
  PluginDir:   string;

{$R *.res}

resourcestring
  MSG01 = 'CoreLAB Processor plugin tester';
  MSG02 = 'Build date:  ';
  MSG03 = 'Builder:     ';
  MSG04 = 'FPC version: ';
  MSG05 = 'Target OS:   ';
  MSG06 = 'Target CPU:  ';
  MSG07 = 'There are one or more bad arguments in command line.';
  MSG08 = 'Usage';
  MSG09 = '[argument]';
  MSG10 = '[directory]';
  MSG11 = 'arguments:';

// SHOW USAGE
procedure Help(Mode: Boolean);
var
  b: Byte;
  {$IFNDEF UNIX}
    Caption: string;
  {$ENDIF}
  Message: string;
begin
  if Mode then Message := MSG07 else
  begin
    Message := MSG08 + ':' + LineEnding;
    Message := Message + ' ' + ExeName + ' ' + MSG09 + ' ' + MSG10 + LineEnding + LineEnding;
    Message := Message + MSG11;
    for b := 1 to 4 do
      Message := Message + LineEnding + '  ' +
                 PARAMS[b, 1] + ', ' + PARAMS[b, 2] + ': ' + PARAMS[b, 3];
  end;
  {$IFDEF UNIX}
    writeln(Message);
  {$ELSE}
    Caption := MSG01;
    MessageBoxW(0, PWideChar(UTF8Decode(Message)), PWideChar(UTF8Decode(Caption)),
      MB_OK or MB_ICONINFORMATION);
  {$ENDIF}
end;

// SHOW VERSION AND BUILD INFORMATION
procedure Version;
var
  Message: string;
  {$IFDEF UNIX}
    Hostname: string = {$I %HOSTNAME%};
    Username: string = {$I %USER%};
  {$ELSE}
    Caption: string;
    Hostname: string = {$I %COMPUTERNAME%};
    Username: string = {$I %USERNAME%};
  {$ENDIF}
begin
  Message := PRGNAME + ' v' + PRGVERS + ' * ' + MSG01 + LineEnding;
  Message := Message + PRGCOPY + '<' + PRGHOME + '>' + LineEnding + LineEnding;
  Message := Message + 'API: v' + APIVERS + LineEnding;
  Message := Message +  MSG02 + {$I %DATE%} + ' ' + {$I %TIME%} + LineEnding;
  if Length(Username) > 0 then
  begin
    if Length(Hostname) > 0
      then Message := Message +  MSG03 + Username + '@' + Hostname + LineEnding
      else Message := Message +  MSG03 + Username + LineEnding;
  end;
  Message := Message +  MSG04 + {$I %FPCVERSION%} + LineEnding;
  Message := Message +  MSG05 + {$I %FPCTARGETOS%} + LineEnding;
  Message := Message +  MSG06 + {$I %FPCTARGETCPU%} + LineEnding;
  {$IFDEF UNIX}
    writeln(Message);
  {$ELSE}
    Caption := MSG01;
    Application.MessageBox(PChar(Message), PChar(Caption));
  {$ENDIF}
end;

begin
  // default values
  IgnoreHelp := False;
  PluginDir := '.';
  ExeName := ExtractFilename(ParamStr(0));
  // arguments and operation modes
  if ParamCount > 0 then
  begin
    InvalidArg := True;
    for i := 1 to ParamCount do
    begin
      if (ParamStr(i) = PARAMS[1, 1]) or (ParamStr(i) = PARAMS[1, 2]) then
      begin
        // show help and halt
        InvalidArg := False;
        Help(False);
        Halt(0);
      end;
      if (ParamStr(i) = PARAMS[2, 1]) or (ParamStr(i) = PARAMS[2, 2]) then
      begin
        // show help and halt
        InvalidArg := False;
        Version;
        Halt(0);
      end;
      if (ParamStr(i) = PARAMS[3, 1]) or (ParamStr(i) = PARAMS[3, 2]) then
      begin
        if i < ParamCount then
        begin
          // set plugin directory
          InvalidArg := False;
          if DirectoryExists(ParamStr(i + 1), True) then PluginDir := ParamStr(i + 1);
        end;
      end;
      if (ParamStr(i) = PARAMS[4, 1]) or (ParamStr(i) = PARAMS[4, 2]) then
      begin
        // set IgnoreHelp variable
        InvalidArg := False;
        IgnoreHelp := True;
      end;
    end;
    if InvalidArg then
    begin
      // show error message and halt
      Help(True);
      Halt(1);
    end;
  end;
  // start application
  RequireDerivedFormResource := True;
  with AboutLabels do
  begin
    Copyright := PRGCOPY;
    Description := MSG01;
    Email := AUTMAIL;
    Homepage := PRGHOME;
    Name := PRGNAME;
    Version := PRGVERS;
  end;
  with Application do
  begin
    Title:='CoreLAB | Processor plugin tester';
    Scaled:=True;
    Initialize;
    CreateForm(TForm1, Form1);
    CreateForm(TForm2, Form2);
    CreateForm(TForm3, Form3);
    CreateForm(TForm4, Form4);
    CreateForm(TForm5, Form5);
    CreateForm(TForm7, Form7);
  end;
  Form2.SetAboutLabels(AboutLabels);
  Form1.PluginDirectory := PluginDir;
  Form1.IgnoreHelp := IgnoreHelp;
  Application.Scaled:=True;
  Application.Title:='CoreLAB | Processor plugin tester';
  Application.ProcessMessages;
  Application.Run;
end.
