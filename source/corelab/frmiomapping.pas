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
  Classes, Controls, Dialogs, ExtCtrls,Forms, Graphics, StdCtrls, SysUtils,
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
    FIOSelectedKey:  string;
    FLastAddress:    string;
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
  ListBox1.Clear;
  if Assigned(AStringList) then
    ListBox1.Items.Assign(AStringList);
  if ListBox1.Items.Count > 0 then ListBox1.ItemIndex := 0;
  Button5.Enabled := (ListBox1.Items.Count > 0) and (ListBox2.Items.Count > 0);
end;

procedure TForm19.SetFIOModuleList(AStringList: TStringList);
begin
  ListBox2.Clear;
  if Assigned(AStringList) then
    ListBox2.Items.Assign(AStringList);
  if ListBox2.Items.Count > 0 then ListBox2.ItemIndex := 0;
  Button5.Enabled := (ListBox1.Items.Count > 0) and (ListBox2.Items.Count > 0);
end;

// ---- EVENT HANDLER METHODS ----

// SELECT ITEMS
procedure TForm19.Button5Click(Sender: TObject);
var
  NewText: string;
begin
  if (ListBox1.ItemIndex < 0) or (ListBox2.ItemIndex < 0) then Exit;
  NewText := '';
  if not FormatHexValue(Edit1.Text, 6, NewText) then
  begin
    ShowMessage(MSG01 + MSG02);
    Edit1.Text := FLastAddress;
    Exit;
  end;
  Edit1.Text := NewText;
  FLastAddress := NewText;
  FMemSelectedKey := ListBox1.Items[ListBox1.ItemIndex];
  FIOSelectedKey := ListBox2.Items[ListBox2.ItemIndex];
  FIOAddress := RemoveSpace(NewText);
  ModalResult := mrOk;
end;

// VALIDATE ADDRESS VALUE
procedure TForm19.Edit1EditingDone(Sender: TObject);
var
  NewText: string;
begin
  NewText := '';
  if FormatHexValue(Edit1.Text, 6, NewText) then
  begin
    Edit1.Text := NewText;
    FLastAddress := NewText;
  end else
  begin
    ShowMessage(MSG01 + MSG02);
    Edit1.Text := FLastAddress;
  end;
end;

end.
