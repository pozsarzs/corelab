{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | frmclasslist.pas                                                         | }
{ | Class list for instantiate                                               | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmclasslist;
{$MODE OBJFPC}{$H+}
interface
uses
  Classes, Controls, Dialogs, ExtCtrls, Forms, Graphics, StdCtrls, SysUtils;
type
  { TForm16 }
  TForm16 = class(TForm)
    Bevel1:   TBevel;
    Button1:  TButton;
    Button5:  TButton;
    Edit1:    TEdit;
    Label1:   TLabel;
    Label2:   TLabel;
    ListBox1: TListBox;
    procedure Button5Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FPluginList: TStringList;
    FSelectedKey: string;
    FSelectedName: string;
    procedure SetFPluginList(AStringList: TStringList);
  public
    property PluginList: TStringList write SetFPluginList;
    property SelectedKey: string read FSelectedKey;
    property SelectedName: string read FSelectedName;
  end;
var
  Form16: TForm16;

implementation

{$R *.lfm}

{ TForm16 }

// ---- PRIVATE METHODS ----

// LOAD PLUGIN LIST TO LISTBOX
procedure TForm16.SetFPluginList(AStringList: TStringList);
begin
  ListBox1.Clear;
  if Assigned(AStringList) then ListBox1.Items.Assign(AStringList);
  Button5.Enabled := ListBox1.Items.Count > 0;
  if ListBox1.Items.Count > 0 then ListBox1.ItemIndex := 0;
end;

// ---- EVENT HANDLER METHODS ----

// SELECT ITEM
procedure TForm16.Button5Click(Sender: TObject);
var
  InstName: string;
begin
  InstName := Trim(Edit1.Text);
  if (ListBox1.ItemIndex > -1) and (Length(InstName) > 0) then
  begin
    FSelectedKey := ListBox1.Items[ListBox1.ItemIndex];
    FSelectedName := InstName;
    ModalResult := mrOk;
  end;
end;

// SHOW FORM
procedure TForm16.FormShow(Sender: TObject);
begin
  FSelectedKey := '';
  FSelectedName := '';
  Edit1.Clear;
end;

end.
