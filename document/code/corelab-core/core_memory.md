## TMemory from core_memory unit

`TMemory` is the base memory component of the CoreLAB framework. It provides
byte-addressable memory storage with configurable address-space size, RAM/ROM
operation mode, enable state, instance identification and stream-based state
persistence.

### TMemoryMode

`TMemoryMode` defines the memory operation mode:

|Value  |Description                                               |
|-------|----------------------------------------------------------|
|`mmRAM`|Memory contents can be written when the memory is enabled.|
|`mmROM`|Memory contents are read-only through `WriteMemory`.      |

### TMemoryModeHelper

|Name                             |Description                                                      |
|---------------------------------|-----------------------------------------------------------------|
|`ToString`                       |Converts the current `TMemoryMode` value to its enumeration name.|
|`FromString(const Value: string)`|Converts an enumeration name to a `TMemoryMode` value using RTTI.|

### TSemanticVersion

`TSemanticVersion` stores the module version as three integer components.

|Field  |Type     |Description          |
|-------|---------|---------------------|
|`Major`|`Integer`|Major version number.|
|`Minor`|`Integer`|Minor version number.|
|`Patch`|`Integer`|Patch version number.|

### TSemanticVersionHelper

|Name                               |Description                                                                                             |
|-----------------------------------|--------------------------------------------------------------------------------------------------------|
|`ToString`                         |Formats the version as `Major.Minor.Patch`.                                                             |
|`Compare(AOther: TSemanticVersion)`|Compares the other version with the current version. Returns `-1`, `0` or `1` for newer, equal or older.|

### Protected fields

|Name               |Type              |Description                                  |Default                                 |
|-------------------|------------------|---------------------------------------------|----------------------------------------|
|`FAddressRangeSize`|`DWord`           |Number of addressable memory cells.          |`1024`                                  |
|`FBaseAddress`     |`DWord`           |Base address.                                |`0`                                     |
|`FBusType`         |`TBusType`        |Type of system bus.                          |`btStandard`                            |
|`FDescription`     |`PChar`           |Short module description.                    |`Standard memory with 8 bit data width.`|
|`FEnabled`         |`Boolean`         |Enables memory access without bus detachment.|`False`                                 |
|`FMemoryMode`      |`TMemoryMode`     |RAM or ROM operation mode.                   |`mmRAM`                                 |
|`FMemCells`        |`array of Byte`   |Internal byte-addressable memory storage.    |1024 bytes initially                    |
|`FModname`         |`PChar`           |Module name.                                 |`RAM/ROM`                               |
|`FVersion`         |`TSemanticVersion`|Module version.                              |`0.1.0`                                 |

### Protected methods

|Name                                                       |Description                                                                                                               |
|-----------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------|
|`procedure SetFAddressRangeSize(AAddressRangeSize: DWord);`|Sets the address-space size and resizes the memory array. Values below `16` are ignored; the maximum size is `2^24` bytes.|

### Public methods

|Name                                                                  |Flags|Description                                                                                                                        |
|----------------------------------------------------------------------|-----|-----------------------------------------------------------------------------------------------------------------------------------|
|`constructor Create;`                                                 |Vi   |Initializes a 1024-byte RAM memory module, disables it, sets its module information and clears its memory contents.                |
|`destructor Destroy;`                                                 |Or   |Destroys the memory object.                                                                                                        |
|`procedure Reset;`                                                    |Vi   |Fills all allocated memory cells with zero.                                                                                        |
|`function ReadMemory(AAddress: DWord): Byte;`                         |Vi   |Returns the byte at the specified address when enabled and inside the configured range. Otherwise returns `0`.                     |
|`procedure WriteMemory(AAddress: DWord; AValue: Byte);`               |Vi   |Writes a byte when enabled, in `mmRAM` mode and inside the configured range.                                                       |
|`function LoadState(AStream: TStream): Boolean;`                      |Vi   |Loads enabled state, memory mode, address-range size and memory contents from a stream. Returns `False` on a stream read exception.|
|`function SaveState(AStream: TStream): Boolean;`                      |Vi   |Saves enabled state, memory mode, address-range size and memory contents.                                                          |
|`procedure LoadFromStream(AStream: TStream; AAddress, ACount: DWord);`|Vi   |Loads `ACount` bytes from the current stream position into memory when enabled and both memory and stream bounds are valid.        |
|`procedure SaveToStream(AStream: TStream; AAddress, ACount: DWord);`  |Vi   |Writes `ACount` bytes from memory to the current stream position when enabled and memory bounds are valid.                         |

### Public properties

|Name              |Type              |Access|Description                          |
|------------------|------------------|------|-------------------------------------|
|`AddressRangeSize`|`DWord`           |Re/Wr |Configured memory address-space size.|
|`BaseAddress`     |`DWord`           |Re/Wr |Global start address.                |
|`BusType`         |`TBusType`        |Re    |Type of system bus.                  |
|`Description`     |`PChar`           |Re    |Short module description.            |
|`Enabled`         |`Boolean`         |Re/Wr |Enables or disables memory access.   |
|`MemoryMode`      |`TMemoryMode`     |Re/Wr |Selects RAM or ROM operation.        |
|`ModName`         |`PChar`           |Re    |Module name.                         |
|`Version`         |`TSemanticVersion`|Re    |Module version.                      |
