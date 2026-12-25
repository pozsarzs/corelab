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
  Classes, Forms, LCLIntf, SysUtils, TypInfo, Types, core_ioport;
type
  { TGIOPort }
  TGIOPort = class(TIOPort)
  private
    SPanelCaption: String;                // Internal variable for panel caption
  protected
    FPanelForm:    TForm;                                               // Panel
    FPanelCaption: PChar;                                       // Panel caption
    FPanelHeight:  Integer;                                      // Panel height
    FPanelLeft:    Integer;                               // Panel left position
    FPanelTop:     Integer;                                // Panel top position
    FPanelWidth:   Integer;                                       // Panel width
    procedure SyncPanelBounds(Sender: TObject = nil);            // Syncronizing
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
    procedure GetPanelBounds;
    property PanelCaption: PChar read FPanelCaption;
    property PanelHeight: Integer read FPanelHeight;
    property PanelLeft: Integer read FPanelLeft;
    property PanelTop: Integer read FPanelTop;
    property PanelWidth: Integer read FPanelWidth;
  end;

implementation
{$IFDEF LCLGTK2}
uses
  glib2, gdk2, gtk2;
{$ENDIF}

{ TGIOPort }

// --- PROTECTED METHODS ----

// SYNCRONIZE PANEL SIZE AND POSITION
procedure TGIOPort.SyncPanelBounds(Sender: TObject = nil);
var
  {$IFDEF LCLGTK2}
  W: PGdkWindow;
  GX, GY: gint;
  {$ELSE}
  R: TRect;
  {$ENDIF}
begin
  if Assigned(FPanelForm) and FPanelForm.Visible then
  begin
    {$IFDEF LCLGTK2}
    if FPanelForm.HandleAllocated then
    begin
      W := PGtkWidget(FPanelForm.Handle)^.window;
      if Assigned(W) then
      begin
        gdk_window_get_root_origin(W, @GX, @GY);
        FPanelLeft := GX;
        FPanelTop := GY;
      end else
      begin
        FPanelLeft := FPanelForm.Left;
        FPanelTop := FPanelForm.Top;
      end;
    end;
    {$ELSE}
    if FPanelForm.HandleAllocated and (GetWindowRect(FPanelForm.Handle, R) <> 0) then
    begin
      FPanelLeft := R.Left;
      FPanelTop := R.Top;
    end else
    begin
      FPanelLeft := FPanelForm.Left;
      FPanelTop := FPanelForm.Top;
    end;
    {$ENDIF}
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

// LOAD SAVED STATE
function TGIOPort.LoadState(AStream: TStream): Boolean;
var
  l: Byte;
  NewHeight, NewLeft, NewTop, NewWidth: Integer;
begin
  Result := inherited LoadState(AStream);
  if Result then
    with AStream do
      try
        ReadBuffer(l, SizeOf(l));
        SetLength(SPanelCaption, l);
        if l > 0 then
          ReadBuffer(SPanelCaption[1], l);
        FPanelCaption := PChar(SPanelCaption);

        ReadBuffer(NewHeight, SizeOf(NewHeight));
        ReadBuffer(NewLeft, SizeOf(NewLeft));
        ReadBuffer(NewTop, SizeOf(NewTop));
        ReadBuffer(NewWidth, SizeOf(NewWidth));

        RenamePanel(FPanelCaption);
        ResizePanel(NewWidth, NewHeight);
        MovePanel(NewLeft, NewTop);
      except
        Result := False;
      end;
end;

// SAVE ACTUAL STATE
function TGIOPort.SaveState(AStream: TStream): Boolean;
var
  l: Byte;
  SaveCaption: string;
begin
  if not Assigned(AStream) then Exit(False);
  Result := inherited SaveState(AStream);
  SyncPanelBounds;
  if Result then
    with AStream do
      try
        SaveCaption := SPanelCaption;
        if Length(SaveCaption) = 0 then SaveCaption := 'MyIO';
        if Length(SaveCaption) > 255 then SetLength(SaveCaption, 255);
        l := Length(SaveCaption);
        WriteBuffer(l, SizeOf(l));
        WriteBuffer(SaveCaption[1], l);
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
    if not Assigned(FPanelForm.OnChangeBounds) then
      FPanelForm.OnChangeBounds := @SyncPanelBounds;
    if not Assigned(FPanelForm.OnResize) then
      FPanelForm.OnDeactivate := @SyncPanelBounds;
    FPanelForm.Show;
    SyncPanelBounds;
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
var
  WasVisible: Boolean;
begin
  Result := False;
  SyncPanelBounds;
  if (AWidth >= 0) and (AHeight >= 0) then
  begin
    FPanelHeight := AHeight;
    FPanelWidth := AWidth;
    if Assigned(FPanelForm) then
    begin
      WasVisible := FPanelForm.Visible;
      if Assigned(FPanelForm) then
      begin
        if WasVisible then FPanelForm.Hide;
        FPanelForm.SetBounds(FPanelLeft, FPanelTop, FPanelWidth, FPanelHeight);
        if WasVisible then FPanelForm.Show;
        Result := True;
      end;
    end;
  end;
end;

// MOVE PANEL
function TGIOPort.MovePanel(ALeft, ATop: Integer): Boolean;
var
  WasVisible: Boolean;
begin
  Result := False;
  FPanelLeft := ALeft;
  FPanelTop := ATop;
  if Assigned(FPanelForm) then
  begin
    WasVisible := FPanelForm.Visible;
    if WasVisible then FPanelForm.Hide;
    FPanelForm.SetBounds(FPanelLeft, FPanelTop, FPanelWidth, FPanelHeight);
    if WasVisible then FPanelForm.Show;
    Result := True;
  end;
end;

// GET PANEL BOUNDS AND WRITE TO THE FIELDS
procedure TGIOPort.GetPanelBounds;
begin
  SyncPanelBounds;
end;

end.
