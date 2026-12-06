## TDisplayTIL302 a TDisplay osztályból a display_til302 unitban

A TDisplayTIL302 egy, a TDisplay alaposztályból származtatott virtuális
kijelzőkomponens. Az 1971-ben bemutatott Texas Instruments TIL302 hétszegmenses
LED-kijelzőt szimulálja. A komponens hét szegmenst és két tizedespontot rajzol
egy belső bittérképes pufferbe az alaposztály által meghatározott retró vörös
kijelzőszínek használatával.

### Kijelző elrendezése

A hét szegmens bitjeinek kiosztása a következő:

|Bit|Szegmens|Koordináták  |
|---|--------|-------------|
|0  |A       |43,05 - 85,05|
|1  |B       |85,05 - 79,47|
|2  |C       |79,47 - 73,89|
|3  |D       |31,89 - 73,89|
|4  |E       |31,89 - 37,47|
|5  |F       |37,47 - 43,05|
|6  |G       |37,47 - 79,47|
|7  |-       |nem használt |

A bal oldali tizedespont a `(3,91)`, a jobb oldali tizedespont pedig a `(101,91)` pozícióba rajzolódik ki.

### Védett metódusok

|Név                                                              |Jelző|Leírás                                                                                                                                                                                                                        |
|-----------------------------------------------------------------|-----|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
|`procedure DrawDot(AStatus: Boolean; Ax, Ay: Byte);`             |     |Egy tizedespont LED-et rajzol a belső pufferbe.                                                                                                                                                                               |
|`procedure DrawLine(AStatus: Boolean; Ax1, Ay1, Ax2, Ay2: Byte);`|     |Egy aktív hétszegmenses vonalat rajzol. Az aktív szegmensek szaggatott vonalként jelennek meg; a vízszintes szegmensek négy, a függőleges szegmensek három vonalkából állnak. Az inaktív szegmensek nem kerülnek kirajzolásra.|

### Nyilvános metódusok

|Név                                                           |Jelző|Leírás                                                                                                      |
|--------------------------------------------------------------|-----|------------------------------------------------------------------------------------------------------------|
|`constructor Create;`                                         |Or   |Inicializálja a TIL302 kijelzőt, a modulinformációit és a bittérképes pufferét.                             |
|`destructor Destroy;`                                         |Or   |Megsemmisíti a kijelzőobjektumot.                                                                           |
|`procedure DrawToBuffer(AInputData: TDisplayedData);`         |Or   |Törli a puffert, és a megadott megjelenítési adatok alapján kirajzolja a hét szegmenst és a tizedespontokat.|
|`procedure RenderTo(ATargetCanvas: TCanvas; Ax, Ay: Integer);`|Or   |A belső bittérképes puffert a megadott pozícióba másolja a célvászonra.                                     |

### Objektumtulajdonságok és örökölt interfész

Az osztály a `TDisplay` alaposztálytól örökli a kijelző állapotát,
tulajdonságait és vezérlőmetódusait, beleértve a `ModName`, `Description`,
`Enabled`, `SetBlank`, `SetLeftDot`, `SetRightDot`, `SetSegments` és `SetValue`
elemeket.

### Modulinformációk

|Elem            |Érték                                        |
|----------------|---------------------------------------------|
|Modulnév        |`TIL302`                                     |
|Leírás          |`Texas Instruments TIL302 LED display (1971)`|
|Puffer szélesség|118 pixel                                    |
|Puffer magasság |122 pixel                                    |
|FrameX          |14                                           |
|FrameY          |28                                           |
