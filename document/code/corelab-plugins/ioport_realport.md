## TREALPort from TIOPort class in ioport_realport unit

Redirect to a real I/O port.

### I/O behaviour

|Port |Description                                                      |
|-----|-----------------------------------------------------------------|
|APort|Reads from or writes to the corresponding real hardware I/O port.|

### Private fields

|Name      |Type     |Description                        |Default|
|----------|---------|-----------------------------------|-------|
|`InpOut32`|`THandle`|Device-specific state or GUI object|       |
|`Inp32`   |`TInp32` |Device-specific state or GUI object|       |
|`Out32`   |`TOut32` |Device-specific state or GUI object|       |

### Private methods

|Name                                           |Flags|Description                                           |
|-----------------------------------------------|-----|------------------------------------------------------|
|`function LoadIODLL(ALibDir: string): Boolean;`|     |Loads the platform-specific real-I/O access library.  |
|`function UnLoadIODLL: Boolean;`               |     |Unloads the platform-specific real-I/O access library.|

### Protected methods

|Name                                                                    |Flags|Description                                  |
|------------------------------------------------------------------------|-----|---------------------------------------------|
|`function ReadByteFromIOPort(AAddress: Word; var AData: Byte): Boolean;`|     |Reads one byte from a real hardware I/O port.|
|`function WriteByteToIOPort(AAddress: Word; AData: Byte): Boolean;`     |     |Writes one byte to a real hardware I/O port. |

### Public methods

|Name                                                       |Flags|Description                                          |
|-----------------------------------------------------------|-----|-----------------------------------------------------|
|`constructor Create; override;`                            |Or   |Initialises the object and its device-specific state.|
|`destructor Destroy; override;`                            |Or   |Releases the object and its allocated resources.     |
|`procedure Reset; override;`                               |Or   |Resets the device state.                             |
|`function ReadPort(APort: Word): Byte; override;`          |Or   |Reads the selected virtual I/O port.                 |
|`procedure WritePort(APort: Word; AValue: Byte); override;`|Or   |Writes the selected virtual I/O port.                |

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
