{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmiomapping.pas                                                         | }
{ | Mapping I/O port to MCS-4 bus type memory module (4001 and 4002)         | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmiomapping;
{$MODE OBJFPC}{$H+}
interface
uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ucommon;
type
  { TForm19 }
  TForm19 = class(TForm)
    Bevel1:    TBevel;
    Button1:   TButton;
    Button5:   TButton;
    Edit1:     TEdit;
    Label2:    TLabel;
    Label3:    TLabel;
    Label4:    TLabel;
    ListBox1:  TListBox;
    ListBox2:  TListBox;
    Panel1:    TPanel;
    Panel2:    TPanel;
    Panel3:    TPanel;
    Splitter1: TSplitter;
    procedure Button5Click(Sender: TObject);
    procedure Edit1EditingDone(Sender: TObject);
  private
    FIOAddress:      string;
    FIOModuleList:   TStringList;
    FIOSelectedKey:  string;
    FMemModuleList:  TStringList;
    FMemSelectedKey: string;
    procedure SetOKButtonCaption(ACaption: string);
    procedure SetFIOModuleList(AStringList: TStringList);
    procedure SetFMemModuleList(AStringList: TStringList);
  public
    property IOAddress: string read FIOAddress;
    property IOModuleList: TStringList write SetFIOModuleList;
    property IOSelectedKey: string read FIOSelectedKey;
    property MemModuleList: TStringList write SetFMemModuleList;
    property MemSelectedKey: string read FMemSelectedKey;
    property OKButtonCaption: string write SetOKButtonCaption;
  end;
var
  Form19: TForm19;

implementation

resourcestring
  MSG01 = 'ERROR: ';
  MSG02 = 'Only hexadecimal values can be entered for address value!';

{$R *.lfm}

{ TForm19 }

// ---- PRIVATE METHODS ----

// SET OK BUTTON CAPTION
procedure TForm19.SetOKButtonCaption(ACaption: string);
begin
  Button5.Caption := ACaption;
end;

// LOAD PLUGIN LIST TO LISTBOXES
procedure TForm19.SetFMemModuleList(AStringList: TStringList);
begin
  FMemModuleList := AStringList;
  ListBox1.Clear;
  ListBox1.Items.Assign(FMemModuleList);
  if (ListBox1.Items.Count > 0) and
     (ListBox2.Items.Count > 0) and
     (Length(Edit1.Text) > 0)
    then Button5.Enabled := True
    else Button5.Enabled := False;
end;

procedure TForm19.SetFIOModuleList(AStringList: TStringList);
begin
  FIOModuleList := AStringList;
  ListBox2.Clear;
  ListBox2.Items.Assign(FIOModuleList);
  if (ListBox1.Items.Count > 0) and
     (ListBox2.Items.Count > 0) and
     (Length(Edit1.Text) > 0)
    then Button5.Enabled := True
    else Button5.Enabled := False;
end;

// ---- EVENT HANDLER METHODS ----

// SELECT ITEMS
procedure TForm19.Button5Click(Sender: TObject);
begin
  if ListBox1.ItemIndex > -1 then
  begin
    FMemSelectedKey := ListBox1.Items[ListBox1.ItemIndex];
    if ListBox2.ItemIndex > -1 then
    begin
      FIOSelectedKey := ListBox2.Items[ListBox2.ItemIndex];
      if Length(Edit1.Text) > 0 then
      begin
        FIOAddress := StringReplace(Edit1.Text, ' ', '', [rfReplaceAll]);
        ModalResult := mrOk;
      end;
    end;
  end;
end;

// VALIDATE ADDRESS VALUE
procedure TForm19.Edit1EditingDone(Sender: TObject);
var
  PrevText, NewText: string;
begin
  PrevText := Edit1.Text;
  NewText := '';
  if FormatHexValue(Edit1.Text, 6, NewText) then
  begin
    Edit1.Text := NewText;
  end else
  begin
    ShowMessage(MSG01 + MSG02);
    Edit1.Text := PrevText;
  end;
end;

end.

