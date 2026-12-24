{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | ucommon.pas                                                              | }
{ | Common procedures and functions                                          | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit ucommon;
{$MODE OBJFPC} {$H+} {$MACRO ON}
interface
uses
  Generics.Collections, {$IFNDEF GO32V2} gettext, {$ENDIF} SysUtils, syncobjs,
  core_cpu, core_memory, core_ioport;
{$IFDEF WINDOWS}
  const
    CSIDL_PROFILE = 40;
    SHGFP_TYPE_CURRENT = 0;
{$ENDIF}
type
  // allocated simulation objects and its types
  TProcInfo = record
    Processor:     TCPU;
    ModuleName:    string;
    AttachedToBus: Boolean;
  end;
  TMemInfo = record
    Memory:        TMemory;
    ModuleName:    string;
    AttachedToBus: Boolean;
    TargetPort:    TIOPort;
    TargetAddress: Word;
  end;
  TPortInfo = record
    Port:          TIOPort;
    ModuleName:    string;
    AttachedToBus: Boolean;
  end;
  TProcInstanceDict = specialize TDictionary<string, TProcInfo>;
  TMemInstanceDict = specialize TDictionary<string, TMemInfo>;
  TPortInstanceDict = specialize TDictionary<string, TPortInfo>;
  // operation mode type
  TOpMode = (omInteractive, omScript);
  TOpModes = set of TOpMode;
  // attached device description record types
  TBusMem = record
    ModuleName:   string;
    Memory:       TMemory;
  end;
  TBusPort = record
    ModuleName:   string;
    IOPort:       TIOPort;
  end;
  TBusProc = record
    ModuleName: string;
    CPU:        TCPU;
  end;
var
  GlobalSimLock: TCriticalSection;        // global locker for simulation thread

function GetLang: string;
function GetExeDir: string;
function GetUserDir: string;
function RemoveSpace(const AString: string): string;
function FormatHexValue(const AValue: string; ADigit: Byte; var AResult: string): Boolean;

implementation

{$IFDEF WINDOWS}
  function SHGetFolderPath(hwndOwner: HWND; nFolder: Integer; hToken: THandle;
           dwFlags: DWORD; pszPath: LPTSTR): HRESULT; stdcall;
           external 'Shell32.dll' name 'SHGetFolderPathA';

  function GetUserProfile: string;
  var
    Buffer: array[0..MAX_PATH] of Char;
  begin
    FillChar(Buffer, SizeOf(Buffer), 0);
    ShGetFolderPath(0, CSIDL_PROFILE, 0, SHGFP_TYPE_CURRENT, buffer);
    Result := string(PChar(@buffer));
  end;
{$ENDIF}

// GET SYSTEM LANGUAGE
function GetLang: string;
var
  Lang, FallbackLang: string;
begin
  {$IFDEF GO32V2}
    Lang := GetEnvironmentVariable('LANG');
    FallbackLang := Copy(Lang, 1, 2);
  {$ELSE}
    Lang := '';
    FallbackLang := '';
    GetLanguageIDs(Lang, FallbackLang);
  {$ENDIF}
  if Length(FallbackLang) >= 2
    then Result := LowerCase(Copy(FallbackLang, 1, 2))
    else
      if Length(Lang) >= 2
        then Result := LowerCase(Copy(Lang, 1, 2))
        else Result := 'en';
end;

// GET DIRECTORY OF THE EXECUTABLE FILE;
function GetExeDir: string;
begin
  Result := ExtractFilePath(ParamStr(0));
end;

// GET USER'S DIRECTORY
function GetUserDir: string;
begin
  {$IFDEF GO32V2}
    Result := GetExeDir;
  {$ELSE}
    Result := SysUtils.GetUserDir;
  {$ENDIF}
end;

// REMOVE ALL SPACE AND TAB
function RemoveSpace(const AString: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(AString) do
    if (AString[i] <> #32) and (AString[i] <> #9) then Result := Result + AString[i];
end;

// FORMAT HEXADECIMAL VALUE
function FormatHexValue(const AValue: string; ADigit: Byte; var AResult: string): Boolean;
var
  i, DigitCount: Integer;
  s: string;
begin
  Result := False;
  DigitCount := ADigit;
  if Odd(DigitCount) then Inc(DigitCount);
  if DigitCount = 0 then exit;

  s := UpperCase(RemoveSpace(AValue));
  for i := 1 to Length(s) do
    if not (s[i] in ['0'..'9', 'A'..'F']) then exit;

  if Length(s) > DigitCount
    then Delete(s, 1, Length(s) - DigitCount)
    else
      if Length(s) < DigitCount
        then s := StringOfChar('0', DigitCount - Length(s)) + s;

  AResult := '';
  for i := 1 to DigitCount do
    if (not Odd(i)) and (i < DigitCount)
      then AResult := AResult + s[i] + ' '
      else AResult := AResult + s[i];
  Result := True;
end;

initialization
  GlobalSimLock := TCriticalSection.Create;

finalization
  GlobalSimLock.Free;

end.
