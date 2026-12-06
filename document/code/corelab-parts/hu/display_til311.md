## TDisplayTIL311 a TDisplay osztályból a display_til311 unitban

A TDisplayTIL311 egy, a TDisplay alaposztályból származtatott virtuális
kijelzőkomponens. Az 1972-ben bemutatott Texas Instruments TIL311 hexadecimális
LED-kijelzőt szimulálja. A komponens a 0–F hexadecimális értékeket 4x7-es
pontmátrixként jeleníti meg, és két tizedespont LED-del rendelkezik.

### Karaktertábla

A kijelző egy beépített, 16 karakteres táblát használ a `0`-`9` hexadecimális
számjegyekhez és az `A`-`F` betűkhöz. Minden karakter hét sorból és soronként
négy LED-pozícióból áll.

A megvalósítás az 1., 2., 4. és 5. sorban elnyomja a két belső pontot a TIL311
karakterformájának visszaadása érdekében.

### Védett tagok

|Név                                                 |Jelző|Leírás                                                                                               |
|----------------------------------------------------|-----|-----------------------------------------------------------------------------------------------------|
|`procedure DrawDot(AStatus: Boolean; Ax, Ay: Byte);`|     |Egyetlen kijelzőpontot rajzol a belső pufferbe.                                                      |
|`CHARMAP_TIL311`                                    |Co   |16 elemű hexadecimális karaktertábla; minden elem hét 4 bites sort tartalmaz a `0`-`F` karakterekhez.|

### Nyilvános metódusok

|Név                                                           |Jelző|Leírás                                                                                   |
|--------------------------------------------------------------|-----|-----------------------------------------------------------------------------------------|
|`constructor Create;`                                         |Or   |Inicializálja a TIL311 kijelzőt, a modulinformációit és a bittérképes pufferét.          |
|`destructor Destroy;`                                         |Or   |Megsemmisíti a kijelzőobjektumot.                                                        |
|`procedure DrawToBuffer(AInputData: TDisplayedData);`         |Or   |Törli a puffert, és kirajzolja a kiválasztott hexadecimális értéket és a tizedespontokat.|
|`procedure RenderTo(ATargetCanvas: TCanvas; Ax, Ay: Integer);`|Or   |A belső bittérképes puffert a megadott pozícióba másolja a célvászonra.                  |

### Objektumtulajdonságok és örökölt interfész

Az osztály a `TDisplay` alaposztálytól örökli a kijelző állapotát,
tulajdonságait és vezérlőmetódusait, beleértve a `ModName`, `Description`,
`Enabled`, `SetBlank`, `SetLeftDot`, `SetRightDot`, `SetSegments` és `SetValue`
elemeket.

A TIL311 kirajzolásánál a `Value` mező a 16 karakteres hexadecimális tábla
indexeként szolgál. A hétszegmenses `Segments` mezőt ez a megvalósítás nem
használja.

### Modulinformációk

|Elem            |Érték                                        |
|----------------|---------------------------------------------|
|Modulnév        |`TIL311`                                     |
|Leírás          |`Texas Instruments TIL311 LED display (1972)`|
|Puffer szélesség|118 pixel                                    |
|Puffer magasság |122 pixel                                    |
|FrameX          |14                                           |
|FrameY          |28                                           |
