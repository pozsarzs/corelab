{ +--------------------------------------------------------------------------+ }
{ | CoreLab - Modular Processor Simulation Framework                         | }
{ | Copyright (C) 2026-2027 Pozsar Zsolt <pozsarzs@gmail.com>                | }
{ | frmmain.pas                                                              | }
{ | Main form                                                                | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit frmmain;
{$MODE OBJFPC}{$H+}
{$I define.pas}
interface
uses
  ActnList, Buttons, Classes, ComCtrls, Controls, Dialogs, DynLibs, EditBtn,
  ExtCtrls, Forms, Graphics, Grids, HelpIntfs, LazHelpCHM, LazHelpIntf, Menus,
  Process, ShellCtrls, SysUtils, Types, ValEdit, frmabout, frmcaption,
  frmsizepos, core_bus, core_ioport, core_gioport, ucommon;
type
  TPluginAttributes = record
    PFilename:         string;                         // filename of the module
    PAddressRangeSize: DWord;                              // address range size
    PBusType:          TBusType;                           // type of system bus
    PDataInMode:       TLineMode;                   // decoding input data lines
    PDataInNegation:   Boolean;             // negation of databit (port -> CPU)
    PDataOutMode:      TLineMode;                  // decoding output data lines
    PDataOutNegation:  Boolean;             // negation of databit (CPU -> port)
    PDescription:      string;                              // short description
    PEnabled:          Boolean;          // disable port without detach from bus
    PHasPanel:         Boolean;           // does the implementation have a GUI?
    PIntVector:        Byte;                          // plugin interrupt vector
    PLatchedOutput:    Boolean;                                // latched output
    PModname:          string;                                    // module name
    PReadBackOutput:   Boolean;         // output port with read-back capability
    PSelMode:          TLineMode;              // decoding matrix selector lines
    PSelNegation:      Boolean;              // negation of matrix selector bits
    PVersion:          string;                                 // module version
  end;
  // direction pairs for data moving procedures
  TOpDirection =       (opPlugin2Var, opVar2List, opList2Var, opVar2Plugin);
  // procedural types pointing to the plugin entry point
  TGetAPIVersionFunc = function: Byte; CALLTYPE;
  TCreatePortFunc =    function: TIOPort; CALLTYPE;
  TDestroyPortProc =   procedure(APort: TIOPort); CALLTYPE;
  TCreatePanelProc =   procedure(APort: TIOPort); CALLTYPE;
  TShowPanelProc =     procedure(APort: TIOPort); CALLTYPE;
  THidePanelProc =     procedure(APort: TIOPort); CALLTYPE;
  TFreePanelProc =     procedure(APort: TIOPort); CALLTYPE;
  TRenamePanelProc =   procedure(APort: TIOPort; Caption: PChar); CALLTYPE;
  TResizePanelFunc =   function(APort: TIOPort; Width, Height: Integer): Boolean; CALLTYPE;
  TMovePanelFunc =     function(APort: TIOPort; Left, Top: Integer): Boolean; CALLTYPE;
  TSetIntHandlerProc = procedure(APort: TIOPort; IntProc: TInterruptCallback; IntVector: Byte); CALLTYPE;
  TLoadStateFunc  =    function(APort: TIOPort; AStream: TStream): Boolean; CALLTYPE;
  TSaveStateFunc =     function(APort: TIOPort; AStream: TStream): Boolean; CALLTYPE;
  { TForm1 }
  TForm1 = class(TForm)
    About:                       TAction;
    ActionList1:                 TActionList;
    CHMHelpDatabase1:            TCHMHelpDatabase;
    DirectoryEdit1:              TDirectoryEdit;
    Help:                        TAction;
    ImageList1:                  TImageList;
    LHelpConnector1:             TLHelpConnector;
    LoadChangePlugin:            TAction;
    LoadStatus:                  TAction;
    MainMenu1:                   TMainMenu;
    MenuItem10:                  TMenuItem;
    MenuItem11:                  TMenuItem;
    MenuItem12:                  TMenuItem;
    MenuItem13:                  TMenuItem;
    MenuItem19:                  TMenuItem;
    MenuItem1:                   TMenuItem;
    MenuItem20:                  TMenuItem;
    MenuItem21:                  TMenuItem;
    MenuItem22:                  TMenuItem;
    MenuItem23:                  TMenuItem;
    MenuItem24:                  TMenuItem;
    MenuItem2:                   TMenuItem;
    MenuItem3:                   TMenuItem;
    MenuItem4:                   TMenuItem;
    MenuItem5:                   TMenuItem;
    MenuItem6:                   TMenuItem;
    MenuItem7:                   TMenuItem;
    MenuItem8:                   TMenuItem;
    MenuItem9:                   TMenuItem;
    OpenDialog1:                 TOpenDialog;
    Panel1:                      TPanel;
    Quit:                        TAction;
    ReadAByte:                   TAction;
    RefreshPluginList:           TAction;
    RestartApplication:          TAction;
    SaveDialog1:                 TSaveDialog;
    SaveStatus:                  TAction;
    SelectPluginDirectory:       TAction;
    Separator1:                  TMenuItem;
    Separator2:                  TMenuItem;
    Separator3:                  TMenuItem;
    Separator4:                  TMenuItem;
    Separator5:                  TMenuItem;
    Separator6:                  TMenuItem;
    SetPluginWindowCaption:      TAction;
    SetPluginWindowSizePosition: TAction;
    ShellListView1:              TShellListView;
    ShowPluginWindow:            TAction;
    Splitter1:                   TSplitter;
    StatusBar1:                  TStatusBar;
    Timer1:                      TTimer;
    ToolBar1:                    TToolBar;
    ToolButton1:                 TToolButton;
    ToolButton2:                 TToolButton;
    ToolButton3:                 TToolButton;
    ToolButton4:                 TToolButton;
    ToolButton5:                 TToolButton;
    ToolButton6:                 TToolButton;
    ToolButton7:                 TToolButton;
    ValueListEditor1:            TValueListEditor;
    ValueListEditor2:            TValueListEditor;
    WriteAByte:                  TAction;
    procedure AboutExecute(Sender: TObject);
    procedure ClickOnDLLMenu(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure HelpExecute(Sender: TObject);
    procedure LoadChangePluginExecute(Sender: TObject);
    procedure LoadStatusExecute(Sender: TObject);
    procedure QuitExecute(Sender: TObject);
    procedure ReadAByteExecute(Sender: TObject);
    procedure RefreshPluginListExecute(Sender: TObject);
    procedure RestartApplicationExecute(Sender: TObject);
    procedure SaveStatusExecute(Sender: TObject);
    procedure SelectPluginDirectoryExecute(Sender: TObject);
    procedure SetPluginWindowCaptionExecute(Sender: TObject);
    procedure SetPluginWindowSizePositionExecute(Sender: TObject);
    procedure ShowPluginWindowExecute(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure ValueListEditor1DrawCell(Sender: TObject; aCol, aRow: Integer; aRect: TRect; aState: TGridDrawState);
    procedure ValueListEditor1EditingDone(Sender: TObject);
    procedure ValueListEditor2EditingDone(Sender: TObject);
    procedure ValueListEditor2ValidateEntry(Sender: TObject; aCol, aRow: Integer; const OldValue: string; var NewValue: String);
    procedure WriteAByteExecute(Sender: TObject);
  private
    CurrentPort:       TIOPort;               // created object of TIOPort class
    LibHandle:         TLibHandle;                // handle of the loaded module
    LoadedPlugin:      TPluginAttributes;     // properties of the loaded module
    // pointers to the plugin entry point
    GetAPIVersion:     TGetAPIVersionFunc;             // get API version number
    CreatePort:        TCreatePortFunc;                    // create plugin port
    DestroyPort:       TDestroyPortProc;                  // destroy plugin port
    CreatePanel:       TCreatePanelProc;                  // create plugin panel
    ShowPanel:         TShowPanelProc;                      // show plugin panel
    HidePanel:         THidePanelProc;                      // hide plugin panel
    FreePanel:         TFreePanelProc;                   // destroy plugin panel
    RenamePanel:       TRenamePanelProc;                  // rename plugin panel
    ResizePanel:       TResizePanelFunc;                  // resize plugin panel
    MovePanel:         TMovePanelFunc;                      // move plugin panel
    SetIntHandler:     TSetIntHandlerProc;   // set interrupt callback procedure
    LoadState:         TLoadStateFunc;                      // load plugin state
    SaveState:         TSaveStateFunc;                      // save plugin state
    // general variables
    FAppAPIVersion:    Byte;
    FPluginAPIVersion: Byte;
    FIgnoreHelp:       Boolean;
    FLoadCounter:      Integer;
    FEXEDirectory:     string;
    FPluginDirectory:  string;
    FSystemLanguage:   string;
    FUserDirectory:    string;
    procedure ImpExpProperties(Direction: TOpDirection);
    procedure InterruptHandler(Sender: TIOPort; Vector: Byte);
    procedure RefreshProperties(Direction: TOpDirection);
    procedure ResetPluginUI;
    procedure SetIgnoreHelp(AIgnoreHelp: Boolean);
    procedure SetPluginDirectory(APluginDirectory: string);
    procedure UnloadCurrentPlugin(IsDestroying: Boolean = False);
  public
    property AppAPIVersion: Byte read FAppAPIVersion write FAppAPIVersion;
    property IgnoreHelp: Boolean read FIgnoreHelp write SetIgnoreHelp;
    property EXEDirectory: string read FEXEDirectory;
    property PluginDirectory: string read FPluginDirectory write SetPluginDirectory;
    property SystemLanguage: string read FSystemLanguage;
    property UserDirectory: string read FUserDirectory;
  end;
var
  Form1: TForm1;

implementation

resourcestring
  MSG01 = 'ERROR: ';
  MSG02 = 'Data type conversion error.';
  MSG03 = 'Directory ''%s'' does not exist.';
  MSG04 = 'Cannot load ''%s'' plugin%s(%s).';
  MSG05 = 'It is not a CoreLAB IOPort plugin.';
  MSG06 = 'Filename';
  MSG07 = 'Size';
  MSG08 = 'Type';
  MSG09 = 'Property';
  MSG10 = 'Value';
  MSG11 = 'Address';
  MSG12 = 'Data (Hex)';
  MSG13 = ' %sh read from port %sh.';
  MSG14 = ' %sh write to port %sh.';
  MSG15 = 'Only 8-bit hexadecimal values can be entered (00 - FF)!';
  MSG16 = 'Incompatible API (plugin: v%s - host: v%s).';
  MSG17 = 'This is not a graphics plugin.';
  MSG18 = 'Bad or missing help file.';
  MSG19 = 'Missing help viewer.';
  MSG20 = 'Cannot read state data from plugin.';
  MSG21 = 'Save plugin state to file';
  MSG22 = 'Cannot save ''%s'' plugin data.';
  MSG23 = 'Load plugin state from file';
  MSG24 = 'Cannot load ''%s'' plugin data.';
  MSG25 = 'Cannot write state data to plugin.';
  MSG26 = 'CoreLAB plugin status file|*.clpst|All file|*.*';
  MSG27 = 'Interrupt request received with vector %s.';
  MSG28 = 'Only I/O device compatible with the standard bus can be used!';

  {$R *.lfm}

{ TForm1 }

// ---- PRIVATE METHODS ----

// IMPORT/EXPORT PROPERTIES
procedure TForm1.ImpExpProperties(Direction: TOpDirection);
begin
  // import from plugin to variables
  if Direction = opPlugin2Var then
  begin
    // check and read Modname and Description
    with LoadedPlugin do
    begin
      if Assigned(CurrentPort.Modname)
        then PModname := String(CurrentPort.Modname)
        else PModname := '';
      if Assigned(CurrentPort.Description)
        then PDescription := String(CurrentPort.Description)
        else PDescription := '';
      // read port properties
      PAddressRangeSize := CurrentPort.AddressRangeSize;
      PBusType := CurrentPort.BusType;
      PDataInMode := CurrentPort.DataInMode;
      PDataInNegation := CurrentPort.DataInNegation;
      PDataOutMode := CurrentPort.DataOutMode;
      PDataOutNegation := CurrentPort.DataOutNegation;
      PEnabled := CurrentPort.Enabled;
      PHasPanel := CurrentPort.HasPanel;
      PIntVector := CurrentPort.IntVector;
      PLatchedOutput := CurrentPort.LatchedOutput;
      PReadBackOutput := CurrentPort.ReadBackOutput;
      PSelMode := CurrentPort.SelMode;
      PSelNegation := CurrentPort.SelNegation;
      PVersion := CurrentPort.Version.ToString;
    end;
  end;
  // export from variables to plugin
  if Direction = opVar2Plugin then
  begin
    with LoadedPlugin do
    begin
      // only writeable properties
      CurrentPort.DataInMode := PDataInMode;
      CurrentPort.DataInNegation := PDataInNegation;
      CurrentPort.DataOutMode := PDataOutMode;
      CurrentPort.DataOutNegation := PDataOutNegation;
      CurrentPort.Enabled := PEnabled;
      CurrentPort.SelMode := PSelMode;
      CurrentPort.SelNegation := PSelNegation;
    end;
  end;
end;

// INTERRUPT HANDLER
procedure TForm1.InterruptHandler(Sender: TIOPort; Vector: Byte);
begin
  StatusBar1.Panels.Items[2].Text := Format(MSG27, [IntToHex(Vector, 2)]);
  Timer1.Enabled := True;
end;

// REFRESH PROPERTY LIST
procedure TForm1.RefreshProperties(Direction: TOpDirection);
var
  lm: TLineMode;
begin
  if Direction = opVar2List then
  begin
    // variables to ValueListEditor1
    with ValueListEditor1 do
    begin
      Clear;
      DefaultRowHeight := 30;
      InsertRow('Filename', LoadedPlugin.PFilename, True);
      ItemProps['Filename'].ReadOnly := True;
      InsertRow('Modname', LoadedPlugin.PModname, True);
      ItemProps['Modname'].ReadOnly := True;
      InsertRow('Description', LoadedPlugin.PDescription, True);
      ItemProps['Description'].ReadOnly := True;
      InsertRow('Version', LoadedPlugin.PVersion, True);
      ItemProps['Version'].ReadOnly := True;
      InsertRow('API version', FPluginAPIVersion.ToString, True);
      ItemProps['API version'].ReadOnly := True;
      InsertRow('HasPanel', BoolToStr(LoadedPlugin.PHasPanel, 'True', 'False'), True);
      ItemProps['HasPanel'].ReadOnly := True;
      InsertRow('Enabled', BoolToStr(LoadedPlugin.PEnabled, 'True', 'False'), True);
      with ItemProps['Enabled'] do
      begin
        EditStyle := esPickList;
        PickList.CommaText := 'True,False';
        ReadOnly := True;
      end;
      InsertRow('BusType', LoadedPlugin.PBusType.ToString, True);
      ItemProps['BusType'].ReadOnly := True;
      InsertRow('AddressRangeSize', LoadedPlugin.PAddressRangeSize.ToString, True);
      ItemProps['AddressRangeSize'].ReadOnly := True;
      InsertRow('LatchedOutput', BoolToStr(LoadedPlugin.PLatchedOutput, 'True', 'False'), True);
      ItemProps['LatchedOutput'].ReadOnly := True;
      InsertRow('ReadBackOutput', BoolToStr(LoadedPlugin.PReadBackOutput, 'True', 'False'), True);
      ItemProps['ReadBackOutput'].ReadOnly := True;
      InsertRow('DataInMode', LoadedPlugin.PDataInMode.ToString, True);
      with ItemProps['DataInMode'] do
      begin
        EditStyle := esPickList;
        for lm := Low(TLineMode) to High(TLineMode) do PickList.Add(lm.ToString);
        ReadOnly := True;
      end;
      InsertRow('DataInNegation', BoolToStr(LoadedPlugin.PDataInNegation, 'True', 'False'), True);
      with ItemProps['DataInNegation'] do
      begin
        EditStyle := esPickList;
        PickList.CommaText := 'True,False';
        ReadOnly := True;
      end;
      InsertRow('DataOutMode', LoadedPlugin.PDataOutMode.ToString, True);
      with ItemProps['DataOutMode'] do
      begin
        EditStyle := esPickList;
        for lm := Low(TLineMode) to High(TLineMode) do PickList.Add(lm.ToString);
        ReadOnly := True;
      end;
      InsertRow('DataOutNegation', BoolToStr(LoadedPlugin.PDataOutNegation, 'True', 'False'), True);
      with ItemProps['DataOutNegation'] do
      begin
        EditStyle := esPickList;
        PickList.CommaText := 'True,False';
        ReadOnly := True;
      end;
      InsertRow('SelMode', LoadedPlugin.PSelMode.ToString, True);
      with ItemProps['SelMode'] do
      begin
        EditStyle := esPickList;
        for lm := Low(TLineMode) to High(TLineMode) do PickList.Add(lm.ToString);
        ReadOnly := True;
      end;
      InsertRow('SelNegation', BoolToStr(LoadedPlugin.PSelNegation, 'True', 'False'), True);
      with ItemProps['SelNegation'] do
      begin
        EditStyle := esPickList;
        PickList.CommaText := 'True,False';
        ReadOnly := True;
      end;
      InsertRow('Int. vector (Hex)', IntToHex(LoadedPlugin.PIntVector, 2), True);
      ItemProps['Int. vector (Hex)'].ReadOnly := True;
      AutoSizeColumn(0);
      Row := 1;
    end;
  end;
  if Direction = opList2Var then
  begin
    // ValueListEditor1 to variables
    with ValueListEditor1 do
    begin
      try
        LoadedPlugin.PEnabled := StrToBool(Values['Enabled']);
        LoadedPlugin.PDataInMode := lm.fromString(Values['DataInMode']);
        LoadedPlugin.PDataInNegation := StrToBool(Values['DataInNegation']);
        LoadedPlugin.PDataOutMode := lm.fromString(Values['DataOutMode']);
        LoadedPlugin.PDataOutNegation := StrToBool(Values['DataOutNegation']);
        LoadedPlugin.PSelMode := lm.fromString(Values['SelMode']);
        LoadedPlugin.PSelNegation := StrToBool(Values['SelNegation']);
      except
        ShowMessage(MSG01 + MSG02);
      end;
    end;
  end;
end;

//  RESET GUI
procedure TForm1.ResetPluginUI;
begin
  ValueListEditor1.Clear;
  ValueListEditor2.Clear;
  ValueListEditor1.Enabled := False;
  ValueListEditor2.Enabled := False;
  ShowPluginWindow.Enabled := False;
  SetPluginWindowCaption.Enabled := False;
  SetPluginWindowSizePosition.Enabled := False;
  ReadAByte.Enabled := False;
  WriteAByte.Enabled := False;
  LoadStatus.Enabled := False;
  SaveStatus.Enabled := False;
  Form1.Caption := Application.Title;
  StatusBar1.Panels.Items[1].Text := '';
  StatusBar1.Panels.Items[2].Text := '';
end;

// SET HELP SYSTEM
procedure TForm1.SetIgnoreHelp(AIgnoreHelp: Boolean);
var
  CHMFile, CHMViewer: string;
  CHMFileExists, CHMViewerExists: boolean;
begin
  CHMFileExists := False;
  CHMViewerExists := False;
  FIgnoreHelp := AIgnoreHelp;
  if not FIgnoreHelp then
  begin
  // search help file
  {$IFDEF UNIX}
    CHMFile := FileSearch('corelab_' + FSystemLanguage + '.chm',
      GetExeDir +'help/:/usr/share/corelab/help/:/usr/local/share/corelab/help/');
    if Length(CHMFile) = 0 then
      CHMFile := FileSearch('corelab_en.chm',
        GetExeDir +'help/:/usr/share/corelab/help/:/usr/local/share/corelab/help/');
  {$ELSE}
    CHMFile := FileSearch('corelab_' + FSystemLanguage + '.chm', GetExeDir + 'help\');
    if Length(CHMFile) = 0 then
      CHMFile := FileSearch('corelab_en.chm', GetExeDir + 'help\');
  {$ENDIF}
  // - search LHelp application
  {$IFDEF UNIX}
    CHMViewer := FileSearch('lhelp', GetEnvironmentVariable('PATH'));
  {$ELSE}
    CHMViewer := FileSearch('lhelp.exe', GetEnvironmentVariable('PATH'));
  {$ENDIF}
    CHMFileExists := FileExists(CHMFile);
    CHMViewerExists := FileExists(CHMViewer);
    if CHMFileExists and CHMViewerExists then
    begin
      try
        CreateLCLHelpSystem;
        with CHMHelpDatabase1 do
        begin
          Autoregister := True;
          Filename := CHMFile;
          KeywordPrefix := 'html'
        end;
        with LHelpConnector1 do
        begin
          Autoregister := True;
          LHelpPath := CHMViewer;
        end;
      except
        ShowMessage(MSG01 + MSG18);
      end;
    end else
    begin
      if not CHMFileExists then ShowMessage(MSG01 + MSG18);
      if not CHMViewerExists then ShowMessage(MSG01 + MSG19);
    end;
  end;
  Help.Enabled := CHMFileExists and CHMViewerExists and not FIgnoreHelp;
end;

// SET PLUGIN DIRECTORY
procedure TForm1.SetPluginDirectory(APluginDirectory: string);
begin
  FPluginDirectory := APluginDirectory;
  DirectoryEdit1.Directory := FPluginDirectory;
  RefreshPluginList.Execute;
end;

// CLEAN LIBRARY, PORT AND POINTERS
procedure TForm1.UnloadCurrentPlugin(IsDestroying: Boolean = False);
begin
  if LoadedPlugin.PHasPanel and Assigned(CurrentPort) and Assigned(FreePanel) then
  begin
    if Assigned(HidePanel) then HidePanel(CurrentPort);
    FreePanel(CurrentPort);
    if not IsDestroying then Application.ProcessMessages;
  end;
  if Assigned(CurrentPort) then
  begin
    if Assigned(SetIntHandler) then SetIntHandler(CurrentPort, nil, 0);
    if Assigned(DestroyPort) then DestroyPort(CurrentPort);
    CurrentPort := nil;
  end;
  if LibHandle <> NilHandle then
  begin
    if not LoadedPlugin.PHasPanel then UnloadLibrary(LibHandle);
    LibHandle := NilHandle;
  end;
  FPluginAPIVersion := 1;
  GetAPIVersion := nil;
  CreatePort := nil;
  DestroyPort := nil;
  CreatePanel := nil;
  FreePanel := nil;
  ShowPanel := nil;
  HidePanel := nil;
  RenamePanel := nil;
  ResizePanel := nil;
  MovePanel := nil;
  SetIntHandler := nil;
  LoadState := nil;
  SaveState := nil;
  LoadedPlugin := Default(TPluginAttributes);
end;

// ---- EVENT HANDLER METHODS ----

// TIMED STATUS MESSAGE CLEARING
procedure TForm1.Timer1Timer(Sender: TObject);
begin
  Timer1.Enabled := False;
  StatusBar1.Panels.Items[2].Text := '';
end;

// COLORING READ-ONLY PROPERTIES
procedure TForm1.ValueListEditor1DrawCell(Sender: TObject; aCol, aRow: Integer; aRect: TRect; aState: TGridDrawState);
var
  Grid: TValueListEditor;
begin
  Grid := TValueListEditor(Sender);
  if Length(Grid.Cells[0, aRow]) > 0 then
    if (aRow > 0) and
       (aRow <= Grid.RowCount - 1) and
       (Grid.ItemProps[Grid.Keys[aRow]].ReadOnly) and
       (not (Grid.ItemProps[Grid.Keys[aRow]].EditStyle = esPickList)) and
       (aCol = 0) then
      with Grid.Canvas do
      begin
        Brush.Color := clBtnFace;
        Font.Color := clGrayText;
        Font.Style := [fsItalic];
        FillRect(aRect);
        TextRect(aRect, aRect.Left + 4, aRect.Top + 6, Grid.Cells[ACol, ARow]);
     end;
end;

// REFRESH P... VARIABLES
procedure TForm1.ValueListEditor1EditingDone(Sender: TObject);
begin
  RefreshProperties(opList2Var);
  ImpExpProperties(opVar2Plugin);
end;

// VALIDATE DATA
procedure TForm1.ValueListEditor2ValidateEntry(Sender: TObject; aCol,
  aRow: Integer; const OldValue: string; var NewValue: String);
var
  Val: Integer;
begin
  if aCol = 1 then
  begin
    NewValue := Trim(NewValue);
    if NewValue = '' then NewValue := '00';
    // validating hexa value
    if not TryStrToInt('$' + NewValue, Val) or (Val < 0) or (Val > 255) then
    begin
      ShowMessage(MSG01 + MSG15);
      NewValue := OldValue;
    end else NewValue := IntToHex(Val, 2);
  end;
end;

// WRITE TO PORT
procedure TForm1.ValueListEditor2EditingDone(Sender: TObject);
begin
  WriteAByte.Execute;
end;

// --- ACTIONS ---

// SELECT PLUGIN DIRECTORY
procedure TForm1.SelectPluginDirectoryExecute(Sender: TObject);
begin
  DirectoryEdit1.RunDialog;
end;

// REFRESH PLUGIN LIST
procedure TForm1.RefreshPluginListExecute(Sender: TObject);
begin
  with ShellListView1 do
  begin
    {$IFDEF WINDOWS}
    Mask := 'ioport_*.dll';
    {$ELSE}
    Mask := 'libioport_*.so';
    {$ENDIF}
    try
      Root := DirectoryEdit1.Directory;
      LoadChangePlugin.Enabled := True;
      ShellListView1.Sort;
    except
      ShowMessage(MSG01 + Format(MSG03, [DirectoryEdit1.Directory]));
      Root := '.';
      LoadChangePlugin.Enabled := False;
    end;
  end;
end;

// LOAD/CHANGE PLUGIN
procedure TForm1.LoadChangePluginExecute(Sender: TObject);
var
  b: Integer;
  SelectedFile: String;
begin
  if ShellListView1.Selected <> nil then
  begin
    SelectedFile := ShellListView1.GetPathFromItem(ShellListView1.Selected);
    UnloadCurrentPlugin;
    // load new module
    LibHandle := LoadLibrary(SelectedFile);
    if LibHandle = NilHandle then
    begin
      ShowMessage(MSG01 + Format(MSG04, [SelectedFile, LineEnding, GetLoadErrorStr]));
      ResetPluginUI;
      Exit;
    end;
    // search exported function and instantiation
    // check API version
    Pointer(GetAPIVersion) := GetProcedureAddress(LibHandle, 'plugin_getapiversion');
    if not Assigned(GetAPIVersion)
      then FPluginAPIVersion := 1
      else FPluginAPIVersion := GetAPIVersion();
    if (FPluginAPIVersion < 1) or (FPluginAPIVersion > FAppAPIVersion) then
    begin
      ShowMessage(MSG01 + Format(MSG16, [IntToStr(FPluginAPIVersion), IntToStr(FAppAPIVersion)]));
      UnloadCurrentPlugin;
      ResetPluginUI;
      Exit;
    end;
    // port
    Pointer(CreatePort) := GetProcedureAddress(LibHandle, 'ioport_create');
    Pointer(DestroyPort) := GetProcedureAddress(LibHandle, 'ioport_destroy');
    // panel
    Pointer(CreatePanel) := GetProcedureAddress(LibHandle, 'ioport_createpanel');
    Pointer(FreePanel) := GetProcedureAddress(LibHandle, 'ioport_freepanel');
    Pointer(ShowPanel) := GetProcedureAddress(LibHandle, 'ioport_showpanel');
    Pointer(HidePanel) := GetProcedureAddress(LibHandle, 'ioport_hidepanel');
    Pointer(RenamePanel) := GetProcedureAddress(LibHandle, 'ioport_renamepanel');
    Pointer(ResizePanel) := GetProcedureAddress(LibHandle, 'ioport_resizepanel');
    Pointer(MovePanel) := GetProcedureAddress(LibHandle, 'ioport_movepanel');
    // module
    Pointer(SetIntHandler) := GetProcedureAddress(LibHandle, 'ioport_setinthandler');
    Pointer(LoadState) := GetProcedureAddress(LibHandle, 'ioport_loadstate');
    Pointer(SaveState) := GetProcedureAddress(LibHandle, 'ioport_savestate');
    // check instantiating
    if Assigned(CreatePort) and Assigned(DestroyPort) then
    begin
      CurrentPort := CreatePort();
      if not Assigned(CurrentPort) then
      begin
        ShowMessage(MSG01 + Format(MSG04, [SelectedFile, LineEnding, 'CreatePort returned nil']));
        UnloadCurrentPlugin;
        ResetPluginUI;
        Exit;
      end;
      LoadedPlugin.PFilename := SelectedFile;
      // set interrupt handler
      if Assigned(SetIntHandler) then SetIntHandler(CurrentPort, @InterruptHandler, $32);
      // get properties
      ImpExpProperties(opPlugin2Var);
      // show properties
      RefreshProperties(opVar2List);
      // preset address/data table
      ValueListEditor2.Clear;
      if LoadedPlugin.PAddressRangeSize > 0 then
      begin
        ValueListEditor2.Enabled := True;
        for b := 0 to LoadedPlugin.PAddressRangeSize - 1 do
        begin
          ValueListEditor2.InsertRow('BA+' + b.ToString, '', True);
          ValueListEditor2.Cells[1, b + 1] := '0';
        end;
      end;
      // module with non-standard system bus
      if LoadedPlugin.PBusType <> btStandard then
      begin
        ValueListEditor1.Enabled := False;
        ValueListEditor2.Enabled := False;
        ReadAByte.Enabled := False;
        WriteAByte.Enabled := False;
        LoadStatus.Enabled := False;
        SaveStatus.Enabled := False;
        ShowPluginWindow.Enabled := False;
        SetPluginWindowCaption.Enabled := False;
        SetPluginWindowSizePosition.Enabled := False;
        ShowMessage(MSG28);
        Exit;
      end;
      // show panel
      if LoadedPlugin.PHasPanel and
         Assigned(CreatePanel) and Assigned(ShowPanel) and
         Assigned(HidePanel) and Assigned(FreePanel) then
      begin
        CreatePanel(CurrentPort);
        ShowPanel(CurrentPort);
      end;
      ValueListEditor1.Enabled := True;
      // enable plugin relevant actions
      ReadAByte.Enabled := True;
      WriteAByte.Enabled := True;
      LoadStatus.Enabled := Assigned(LoadState);
      SaveStatus.Enabled := Assigned(SaveState);
      // show info
      Form1.Caption := Application.Title + ' - ' + LoadedPlugin.PModname;
      Inc(FLoadCounter);
      with StatusBar1.Panels do
      begin
        Items[0].Text := '#' + FLoadCounter.ToString + ' ';
        Items[1].Text := ' ' + ShellListView1.Selected.Caption;
        Items[2].Text := '';
      end;
      ShowPluginWindow.Enabled := LoadedPlugin.PHasPanel;
      SetPluginWindowCaption.Enabled := LoadedPlugin.PHasPanel;
      SetPluginWindowSizePosition.Enabled := LoadedPlugin.PHasPanel;
    end else
    begin
      ShowMessage(MSG01 + MSG05);
      UnloadCurrentPlugin;
      ResetPluginUI;
    end;
  end;
end;

// RESTART APPLICATION
procedure TForm1.RestartApplicationExecute(Sender: TObject);
var
  NewProcess: TProcess;
begin
  NewProcess := TProcess.Create(nil);
  try
    NewProcess.Executable := ParamStr(0);
    NewProcess.Execute;
  finally
    NewProcess.Free;
  end;
  Application.Terminate;
end;

// EXIT
procedure TForm1.QuitExecute(Sender: TObject);
begin
  Application.Terminate;
end;

// SHOW PLUGIN WINDOW
procedure TForm1.ShowPluginWindowExecute(Sender: TObject);
begin
  if LoadedPlugin.PHasPanel and Assigned(ShowPanel) then
  begin
    ShowPanel(CurrentPort);
  end;
end;

// SET PANEL CAPTION
procedure TForm1.SetPluginWindowCaptionExecute(Sender: TObject);
begin
  if LoadedPlugin.PHasPanel and Assigned(RenamePanel) then
  begin
    with Form3 do
    begin
      PanelCaption := TGIOPort(CurrentPort).PanelCaption;
      if ShowModal =  mrOK then
        RenamePanel(CurrentPort, PChar(PanelCaption));
    end;
  end else ShowMessage(MSG01 + MSG17);
end;

// MOVE AND RESIZE PANEL
procedure TForm1.SetPluginWindowSizePositionExecute(Sender: TObject);
begin
  if LoadedPlugin.PHasPanel and Assigned(CurrentPort) and
     Assigned(ResizePanel) and  Assigned(MovePanel) then
  begin
    with Form4 do
    begin
      TGIOPort(CurrentPort).GetPanelBounds;
      PanelHeight := TGIOPort(CurrentPort).PanelHeight;
      PanelLeft := TGIOPort(CurrentPort).PanelLeft;
      PanelTop := TGIOPort(CurrentPort).PanelTop;
      PanelWidth := TGIOPort(CurrentPort).PanelWidth;
      if ShowModal =  mrOK then
      begin
        ResizePanel(CurrentPort, PanelWidth, PanelHeight);
        MovePanel(CurrentPort, PanelLeft, PanelTop);
      end;
    end;
  end else ShowMessage(MSG01 + MSG17);
end;

// READ A BYTE
procedure TForm1.ReadAByteExecute(Sender: TObject);
var
  InAddr, InData: Byte;
begin
  InData := 0;
  InAddr := ValueListEditor2.Row - 1;
  if Assigned(CurrentPort) then
  begin
    InData := CurrentPort.ReadPort(InAddr);
    StatusBar1.Panels.Items[2].Text := Format(MSG13, [IntToHex(InData, 2), IntToHex(InAddr, 2)]);
    Timer1.Enabled := True;
    ValueListEditor2.Cells[1, ValueListEditor2.Row] := IntToHex(InData, 2);
  end;
end;

// WRITE A BYTE
procedure TForm1.WriteAByteExecute(Sender: TObject);
var
  OutAddr, OutData: Integer;
begin
  OutAddr := ValueListEditor2.Row - 1;
  OutData := 0;
  if TryStrToInt('$' + ValueListEditor2.Cells[1, ValueListEditor2.Row], OutData) then
  begin
    if Assigned(CurrentPort) then
    begin
      CurrentPort.WritePort(OutAddr, OutData);
      StatusBar1.Panels.Items[2].Text := Format(MSG14, [IntToHex(OutData, 2), IntToHex(OutAddr, 2)]);
      Timer1.Enabled := True;
    end;
  end;
end;

// LOAD PLUGIN STATUS
procedure TForm1.LoadStatusExecute(Sender: TObject);
var
  Filename: string;
  LoadStream: TMemoryStream;
begin
  with OpenDialog1 do
  begin
    InitialDir := GetUserDir;
    Title := MSG23;
    Filter := MSG26;
  end;
  if OpenDialog1.Execute then
  begin
    Filename := OpenDialog1.FileName;
    LoadStream := TMemoryStream.Create;
    try
      try
        LoadStream.LoadFromFile(FileName);
      except
        ShowMessage(MSG01 + Format(MSG24, [FileName]));
        Exit;
      end;
      if Assigned(CurrentPort) and Assigned(LoadState) then
        if not LoadState(CurrentPort, LoadStream) then ShowMessage(MSG01 + MSG25) else
        begin
          ImpExpProperties(opPlugin2Var);
          RefreshProperties(opVar2List);
        end;
    finally
      LoadStream.Free;
    end;
  end;
end;

//SAVE PLUGIN STATUS
procedure TForm1.SaveStatusExecute(Sender: TObject);
var
  Filename: string;
  SaveStream: TMemoryStream;
begin
  with SaveDialog1 do
  begin
    InitialDir := GetUserDir;
    Title := MSG21;
    Filter := MSG26;
  end;
  if SaveDialog1.Execute then
  begin
    Filename := SaveDialog1.FileName;
    SaveStream := TMemoryStream.Create;
    try
      if Assigned(CurrentPort) and Assigned(SaveState) then
        if not SaveState(CurrentPort, SaveStream) then ShowMessage(MSG01 + MSG20) else
          try
            SaveStream.SaveToFile(FileName);
          except
            ShowMessage(MSG01 + Format(MSG22, [FileName]));
          end;
    finally
      SaveStream.Free;
    end;
  end;
end;

// HELP
procedure TForm1.HelpExecute(Sender: TObject);
begin
  ShowHelpOrErrorForKeyword('','html/applications/clioport.html');
end;

// ABOUT
procedure TForm1.AboutExecute(Sender: TObject);
begin
  Form2.ShowModal;
end;

// CLICK ON DLL SUBMENU EVENT
procedure TForm1.ClickOnDLLMenu(Sender: TObject);
var
  DLLDir: string;
begin
  DLLDir := TMenuItem(Sender).Hint;
  if DirectoryExists(DLLDir, True)
    then PluginDirectory := DLLDir
    else TMenuItem(Sender).Visible := False;
end;

// ONCREATE EVENT
procedure TForm1.FormCreate(Sender: TObject);
var
  Found:       Boolean;
  DLLDir:      string;
  DLLFound:    TSearchRec;
  DLLMenuItem: TMenuItem;
  UsualDirs:   TStringList;
begin
  UnloadCurrentPlugin;
  // general
  FAppAPIVersion := 1;
  FIgnoreHelp := False;
  FLoadCounter := 0;
  FEXEDirectory := GetExeDir;
  FPluginDirectory := '.';
  FSystemLanguage := GetLang;
  FUserDirectory := GetUserDir;
  Form1.Caption := Application.Title;
  DirectoryEdit1.Directory := FPluginDirectory;
  ResetPluginUI;
  // set headers
  with ShellListView1 do
  begin
    Columns[0].Caption := MSG06;
    Columns[1].Caption := MSG07;
    Columns[2].Caption := MSG08;
  end;
  with ValueListEditor1 do
  begin
    TitleCaptions.Strings[0] := MSG09;
    TitleCaptions.Strings[1] := MSG10;
  end;
  with ValueListEditor2 do
  begin
    TitleCaptions.Strings[0] := MSG11;
    TitleCaptions.Strings[1] := MSG12;
    Cells[0, 1] := 'BA + 0';
    Cells[1, 1] := '0';
  end;
  // search for dll/so libraries
  UsualDirs := TStringList.Create;
  try
    // add dll directory names
    with UsualDirs do
    begin
      {$IFDEF UNIX}
        Add('/usr/lib/' + BASENAME + '/');
        Add('/usr/local/lib/' + BASENAME + '/');
        Add(GetExeDir + 'library/');
        Add(GetUserDir + '.local/lib/'+ BASENAME + '/');
      {$ELSE}
        Add(GetExeDir + 'library\');
        Add(GetEnvironmentVariable('LOCALAPPDATA') + DirectorySeparator + BASENAME + '\library\');
      {$ENDIF}
    end;
    // search directores and add to main menu as submenu
    for DLLDir in UsualDirs do
    begin
      Found := False;
      // CPU plugins
      {$IFDEF UNIX}
        if FindFirst(DLLDir + 'libioport_*.so', faAnyFile, DLLFound) = 0 then Found := True;
      {$ELSE}
        if FindFirst(DLLDir + 'ioport_*.dll', faAnyFile, DLLFound) = 0 then Found := True;
      {$ENDIF}
      FindClose(DLLFound);
      if Found then
      begin
        DLLMenuItem := TMenuItem.Create(MainMenu1);
        DLLMenuItem.Caption := DLLDir;
        DLLMenuItem.Hint := DLLDir;
        DLLMenuItem.OnClick := @ClickOnDLLMenu;
        MenuItem11.Add(DLLMenuItem);
        MenuItem11.Enabled := True;
      end;
    end;
  finally
    UsualDirs.Free;
  end;
  LoadChangePlugin.Enabled := False;
  // disable plugin relevant actions
  ReadAByte.Enabled := False;
  WriteAByte.Enabled := False;
  LoadStatus.Enabled := False;
  SaveStatus.Enabled := False;
  // refresh plugin list
  RefreshPluginList.Execute;
end;

// ONDESTROY EVENT
procedure TForm1.FormDestroy(Sender: TObject);
begin
  UnloadCurrentPlugin(True);
end;

end.
