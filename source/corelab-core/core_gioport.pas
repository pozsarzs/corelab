{ +--------------------------------------------------------------------------+ }
{ | CoreLAB v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | core_gioport.pas                                                         | }
{ | Graphical I/O port (device) abstraction module                           | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit core_gioport;
{$MODE OBJFPC}{$H+}
{$MODESWITCH TYPEHELPERS}
interface
uses
  Classes, Forms, SysUtils, TypInfo, core_ioport;
type
  { TGIOPort }
  TGIOPort = class(TIOPort)
  private
    SPanelCaption: String;                // Internal variable for panel caption
    procedure PanelChangeBounds(Sender: TObject);               // Event handler
  protected
    FPanelForm:    TForm;                                               // Panel
    FPanelCaption: PChar;                                       // Panel caption
    FPanelHeight:  Integer;                                      // Panel height
    FPanelLeft:    Integer;                               // Panel left position
    FPanelTop:     Integer;                                // Panel top position
    FPanelWidth:   Integer;                                       // Panel width
    procedure SyncPanelBounds;            // Synchronize panel size and position
  public
    constructor Create; override;
    destructor Destroy; override;
    procedure CreatePanel; virtual; abstract;
    procedure FreePanel; virtual;
    procedure ShowPanel; virtual;
    procedure HidePanel; virtual;
    procedure RenamePanel(ACaption: PChar); virtual;
    function MovePanel(ALeft, ATop: Integer): Boolean; virtual;
    function ResizePanel(AWidth, AHeight: Integer): Boolean; virtual;
    function LoadState(AStream: TStream): Boolean; override;
    function SaveState(AStream: TStream): Boolean; override;
    // properties
    property PanelCaption: PChar read FPanelCaption;
    property PanelHeight: integer read FPanelHeight;
    property PanelLeft: integer read FPanelLeft;
    property PanelTop: integer read FPanelTop;
    property PanelWidth: integer read FPanelWidth;
  end;

implementation

{ TGIOPort }

// --- PRIVATE METHODS ----
procedure TGIOPort.PanelChangeBounds(Sender: TObject);
begin
  SyncPanelBounds;
end;

// --- PROTECTED METHODS ----
procedure TGIOPort.SyncPanelBounds;
begin
  if Assigned(FPanelForm) then
  begin
    FPanelLeft := FPanelForm.Left;
    FPanelTop := FPanelForm.Top;
    FPanelWidth := FPanelForm.Width;
    FPanelHeight := FPanelForm.Height;
  end;
end;

// ---- PUBLIC METHODS ----

// CREATE TGIOPORT INSTANCE
constructor TGIOPort.Create;
begin
  inherited Create;
  // Initial state
  SPanelCaption := 'MyIO';
  FPanelLeft := 0;
  FPanelTop := 0;
  FPanelHeight := 0;
  FPanelWidth := 0;
  FPanelCaption := PChar(SPanelCaption);
end;

// DESTROY TGIOPORT INSTANCE
destructor TGIOPort.Destroy;
begin
  FreePanel;
  inherited Destroy;
end;

// -- ISvcAPI --

// LOAD SAVED STATE
function TGIOPort.LoadState(AStream: TStream): Boolean;
var
  l: Byte;
begin
  Result := inherited LoadState(AStream);
  if Result then
    with AStream do
      try
        ReadBuffer(l, 1);
        SetLength(SPanelCaption, l);
        if l > 0 then 
          ReadBuffer(SPanelCaption[1], l);
        FPanelCaption := PChar(SPanelCaption);

        ReadBuffer(FPanelHeight, SizeOf(FPanelHeight));
        ReadBuffer(FPanelLeft, SizeOf(FPanelLeft));
        ReadBuffer(FPanelTop, SizeOf(FPanelTop));
        ReadBuffer(FPanelWidth, SizeOf(FPanelWidth));

        RenamePanel(FPanelCaption);
        ResizePanel(FPanelWidth, FPanelHeight);
        MovePanel(FPanelLeft, FPanelTop);
      except
        Result := false;
      end;
end;

// SAVE ACTUAL STATE
function TGIOPort.SaveState(AStream: TStream): Boolean;
var
  l: Word;
begin
  if not Assigned(AStream) then exit(False);
  Result := inherited SaveState(AStream);
  SyncPanelBounds;
  if Result then
    with AStream do
    try
      // common fields
      l := Length(SPanelCaption);
      if l = 0 then
      begin
        SPanelCaption := 'MyIO';
        FPanelCaption := PChar(SPanelCaption);
        l := Length(SPanelCaption);
      end;
      WriteBuffer(l, 1);
      WriteBuffer(SPanelCaption[1], l);
      WriteBuffer(FPanelHeight, SizeOf(FPanelHeight));
      WriteBuffer(FPanelLeft, SizeOf(FPanelLeft));
      WriteBuffer(FPanelTop, SizeOf(FPanelTop));
      WriteBuffer(FPanelWidth, SizeOf(FPanelWidth));
    except
      Result := False;
    end;
end;

// DESTROY PANEL
procedure TGIOPort.FreePanel;
begin
  if Assigned(FPanelForm) then FreeAndNil(FPanelForm);
end;

// SHOW PANEL
procedure TGIOPort.ShowPanel;
begin
  if Assigned(FPanelForm) then
  begin
    if not Assigned(FPanelForm.OnChangeBounds)
      then FPanelForm.OnChangeBounds := @PanelChangeBounds;
    SyncPanelBounds;
    FPanelForm.Show;
  end;
end;

// HIDE PANEL
procedure TGIOPort.HidePanel;
begin
  if Assigned(FPanelForm) then FPanelForm.Hide;
end;

// RENAME PANEL
procedure TGIOPort.RenamePanel(ACaption: PChar);
begin
  SPanelCaption := StrPas(ACaption);
  FPanelCaption := PChar(SPanelCaption);
  if Assigned(FPanelForm) then
  begin
    FPanelForm.Caption := SPanelCaption;
    FPanelForm.Invalidate;
    FPanelForm.Update;
  end;
end;

// RESIZE PANEL
function TGIOPort.ResizePanel(AWidth, AHeight: Integer): Boolean;
begin
  Result := False;
  SyncPanelBounds;
  if (AWidth >= 0) and (AHeight >= 0) then
  begin
    FPanelHeight := AHeight;
    FPanelWidth := AWidth;
    if Assigned(FPanelForm) then
    begin
      FPanelForm.SetBounds(FPanelLeft, FPanelTop, FPanelWidth, FPanelHeight);
      Result := True;
    end;
  end;
end;

// MOVE PANEL
function TGIOPort.MovePanel(ALeft, ATop: Integer): Boolean;
begin
  Result := False;
  SyncPanelBounds;
  FPanelLeft := ALeft;
  FPanelTop := ATop;
  if Assigned(FPanelForm) then
  begin
    if FPanelForm.Visible
      then FPanelForm.SetBounds(FPanelLeft, FPanelTop, FPanelWidth, FPanelHeight);
    Result := True;
  end;
end;

end.
