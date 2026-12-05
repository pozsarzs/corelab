## TSwitch16MUX from TGIOPort class in ioport_switch16mux unit

Select the column and read the row status.

### I/O behaviour

|Port|Description                                                                                                                   |
|----|------------------------------------------------------------------------------------------------------------------------------|
|0   |Returns the bit pattern of the currently selected column; `FDataInNegation` may invert the result.                            |
|1   |Selects a column according to `FSelMode`: direct mode uses the highest set bit after optional negation; BCD mode accepts 0..3.|

### Protected fields

|Name     |Type                                     |Description                        |Default|
|---------|-----------------------------------------|-----------------------------------|-------|
|`FSB`    |`array[0..MAXX, 0..MAXY] of TSpeedButton`|Switches                           |       |
|`SelLine`|`Integer`                                |Device-specific state or GUI object|0      |

### Protected methods

|Name                                    |Flags|Description                                                |
|----------------------------------------|-----|-----------------------------------------------------------|
|`procedure AllRelease(mx, my: Byte);`   |     |Releases all buttons or switches in the specified range.   |
|`procedure FSBOnClick(Sender: TObject);`|     |Handles a button or switch click and requests an interrupt.|

### Public methods

|Name                                                      |Flags|Description                                          |
|----------------------------------------------------------|-----|-----------------------------------------------------|
|`constructor Create; override;`                           |Or   |Initialises the object and its device-specific state.|
|`destructor Destroy; override;`                           |Or   |Releases the object and its allocated resources.     |
|`procedure Reset; override;`                              |Or   |Resets the device state.                             |
|`function ReadPort(APort: Word): Byte; override;`         |Or   |Reads the selected virtual I/O port.                 |
|`procedure WritePort(APort: Word; Value: Byte); override;`|Or   |Writes the selected virtual I/O port.                |
|`function LoadState(AStream: TStream): Boolean; override;`|Or   |Loads the device state from a stream.                |
|`function SaveState(AStream: TStream): Boolean; override;`|Or   |Saves the device state to a stream.                  |
|`procedure CreatePanel; override;`                        |Or   |Creates the graphical user-interface panel.          |

### Exported functions and procedures

**Calling mode:**  

- on Windows: `stdcall`,
- on Unix-like OS: `cdecl`.

|Name                                                                                    |Exported Name       |Description                                     |
|----------------------------------------------------------------------------------------|--------------------|------------------------------------------------|
|`function CreatePort: TIOPort;`                                                         |ioport_create       |Create a new device object.                     |
|`procedure DestroyPort(APort: TIOPort);`                                                |ioport_destroy      |Destroy the device object.                      |
|`procedure SetIntHandler(APort: TIOPort; AIntProc: TInterruptCallback; AIntVect: Byte);`|ioport_setinthandler|Set the interrupt callback and interrupt vector.|
|`function LoadState(APort: TIOPort; AStream: TStream): Boolean;`                        |ioport_loadstate    |Load the device state from a stream.            |
|`function SaveState(APort: TIOPort; AStream: TStream): Boolean;`                        |ioport_savestate    |Save the device state to a stream.              |
|`procedure CreatePanel(APort: TIOPort);`                                                |ioport_createpanel  |Create the graphical user-interface panel.      |
|`procedure FreePanel(APort: TIOPort);`                                                  |ioport_freepanel    |Destroy the graphical user-interface panel.     |
|`procedure ShowPanel(APort: TIOPort);`                                                  |ioport_showpanel    |Show the graphical user-interface panel.        |
|`procedure HidePanel(APort: TIOPort);`                                                  |ioport_hidepanel    |Hide the graphical user-interface panel.        |
|`procedure RenamePanel(APort: TIOPort; ACaption: PChar);`                               |ioport_renamepanel  |Change the GUI panel caption.                   |
|`function ResizePanel(APort: TIOPort; AWidth, AHeight: Integer): Boolean;`              |ioport_resizepanel  |Resize the GUI panel.                           |
|`function MovePanel(APort: TIOPort; ALeft, ATop: Integer): Boolean;`                    |ioport_movepanel    |Move the GUI panel.                             |
