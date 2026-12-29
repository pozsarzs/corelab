unit ModLCLTranslator;

{ 2004/10/09 Sent as is to Lazarus Team - VVI
  Copyright (C) 2004 V.I.Volchenko and Lazarus Developers Team

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 59 Temple Place - Suite 330, Boston, MA 02111-1307, USA.

This unit is needed for using translated form strings made by Lazarus IDE.
It seeks for localized .mo file in some common places. If you want to find
.mo file anywhere else, don't use this unit but initialize LRSMoFile variable
from LResources in your project by yourself. If you need standard translation,
just use this unit in your project and enable i18n in project options.

Another reason for including this unit may be using localized LCL stuff. This
unit localizes LCL too, if it finds lcl.xxx.mo at that place, where main
localization found.

Modified for CoreLAB by Zsolt Pozsár in 2026. }

{$MODE OBJFPC}{$H+}
interface
uses
  Classes, SysUtils, LResources, GetText, Controls, typinfo, LCLProc, LazUTF8,
  LazFileUtils, Translations;
type
  { TDefaultTranslator }
  TDefaultTranslator = class(TAbstractTranslator)
  private
    FMOFile: TMOFile;
  public
    constructor Create(MOFileName: string);
    destructor Destroy; override;
    procedure TranslateStringProperty(Sender: TObject; const Instance: TPersistent;
      PropInfo: PPropInfo; var Content: string); override;
  end;

implementation
uses Menus;
var
  lcfn:    string;
  Dot1:    Integer;
  LCLPath: string;

function FindLocaleFileName: string;
var
  Lang, FallbackLang: string;

  function GetLocaleFileName(const LangID: string): string;
  var
    LangShortID: string;
  begin
    if LangID <> '' then
    begin
      // exepath/message/*/appname.mo
      Result := ExtractFilePath(ParamStrUTF8(0)) + 'message' + DirectorySeparator + LangID +
        DirectorySeparator + ChangeFileExt(ExtractFileName(ParamStrUTF8(0)), '.mo');
      if FileExistsUTF8(Result) then Exit;
      {$IFDEF UNIX}
        Result := '/usr/share/locale/' + LangID + '/LC_MESSAGES/' +
          ChangeFileExt(ExtractFileName(ParamStrUTF8(0)), '.mo');
        if FileExistsUTF8(Result) then Exit;
        Result := '/usr/local/share/locale/' + LangID + '/LC_MESSAGES/'
          + ChangeFileExt(ExtractFileName(ParamStrUTF8(0)), '.mo');
        if FileExistsUTF8(Result) then Exit;
      {$ENDIF}

      LangShortID := copy(LangID, 1, 2);
      // exepath/message/??/appname.mo
      Result := ExtractFilePath(ParamStrUTF8(0)) + 'message' + DirectorySeparator +
        LangShortID + DirectorySeparator + ChangeFileExt(
        ExtractFileName(ParamStrUTF8(0)), '.mo');
      if FileExistsUTF8(Result) then Exit;
      {$IFDEF UNIX}
        Result := '/usr/share/locale/' + LangShortID + '/LC_MESSAGES/' +
          ChangeFileExt(ExtractFileName(ParamStrUTF8(0)), '.mo');
        if FileExistsUTF8(Result) then Exit;
        Result := '/usr/local/share/locale/' + LangShortID + '/LC_MESSAGES/'
          + ChangeFileExt(ExtractFileName(ParamStrUTF8(0)), '.mo');
        if FileExistsUTF8(Result) then Exit;
      {$ENDIF}
    end;
    Result := '';
  end;

begin
  Result := '';
  Lang := GetEnvironmentVariableUTF8('LANG');
  if Lang = '' then
  begin
    FallbackLang := '';
    GetLanguageIDs(Lang, FallbackLang);
    if Length(FallbackLang) >= 2
      then Lang := LowerCase(Copy(FallbackLang, 1, 2))
      else
        if Length(Lang) >= 2
          then Lang := LowerCase(Copy(Lang, 1, 2))
          else Lang := 'en';
  end;
  Result := GetLocaleFileName(Lang);
  if Result <> '' then Exit;
  Result := '';
end;

{ TDefaultTranslator }

constructor TDefaultTranslator.Create(MOFileName: string);
begin
  inherited Create;
  FMOFile := TMOFile.Create(UTF8ToSys(MOFileName));
end;

destructor TDefaultTranslator.Destroy;
begin
  FMOFile.Free;
  inherited Destroy;
end;

procedure TDefaultTranslator.TranslateStringProperty(Sender: TObject;
  const Instance: TPersistent; PropInfo: PPropInfo; var Content: string);
var
  s:         string;
  Section:   string;
  Component: TComponent;
begin
  if not Assigned(FMOFile) then Exit;
  if not Assigned(PropInfo) then Exit;
  // do not translate at design time
  if Instance is TComponent then
    if csDesigning in (Instance as TComponent).ComponentState then Exit;

  if (UpperCase(PropInfo^.PropType^.Name) <> 'TTRANSLATESTRING') then Exit;
  s := FMOFile.Translate(Content);
  if s = '' then
  begin
    if Instance is TComponent then
    begin
      Component := Instance as TComponent;
      if Component.Owner <> nil then
        Section := UpperCase(Component.Owner.Name) + '.';
      Section := 'T' + Section + UpperCase(Component.Name) + '.' +
        UpperCase(PropInfo^.Name);
      s := FMoFile.Translate(Section + #4 + Content);
    end;
  end;
  if s <> '' then Content := s;
end;


initialization
try
  lcfn := FindLocaleFileName;
except
  lcfn := '';
end;

  if lcfn <> '' then
  begin
    TranslateResourceStrings(UTF8ToSys(lcfn));
    LCLPath := ExtractFileName(lcfn);
    Dot1 := pos('.', LCLPath);
    if Dot1 > 1 then
    begin
      Delete(LCLPath, 1, Dot1 - 1);
      LCLPath := ExtractFilePath(lcfn) + 'lcl' + LCLPath;
      if FileExistsUTF8(LCLPath) then
        TranslateResourceStrings(UTF8ToSys(LCLPath));
    end;
    LRSTranslator := TDefaultTranslator.Create(lcfn);
  end;

finalization
  LRSTranslator.Free;
end.

