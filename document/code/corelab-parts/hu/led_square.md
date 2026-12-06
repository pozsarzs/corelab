## TLEDSquare a TLED osztályból a led_square unitban

A TLEDSquare egy, a TLED alaposztályból származtatott virtuális négyzet alakú
LED-komponens. Piros, zöld vagy sárga színű négyzet alakú LED-et rajzol az
örökölt `TLEDColors` struktúrában megadott színcsoportnak megfelelően.

### Védett mezők

A `TLEDSquare` nem deklarál további védett mezőket.

### Nyilvános metódusok

|Név                                                                            |Jelző|Leírás                                                                                                                     |
|-------------------------------------------------------------------------------|-----|---------------------------------------------------------------------------------------------------------------------------|
|`constructor Create;`                                                          |Or   |Inicializálja a négyzet alakú LED-et, a modulinformációit és a bittérképes pufferét.                                       |
|`procedure DrawToBuffer(AIsOn: Boolean; AColor: TLEDColors; ABGColor: TColor);`|Or   |Törli a hátteret, és be- vagy kikapcsolt állapotban rajzolja ki a LED-et, beleértve a fényudvar- és tükröződéshatásokat is.|
|`procedure RenderTo(ATargetCanvas: TCanvas; Ax, Ay: Integer);`                 |Or   |A belső bittérképes puffert a megadott pozícióba másolja a célvászonra.                                                    |

### Objektumtulajdonságok és örökölt interfész

Az osztály a `TLED` alaposztálytól örökli a LED állapotát, színét és
háttértulajdonságait, beleértve a `ModName`, `Description`, `Enabled`, `Color`,
`BGColor` és `IsOn` elemeket.

Az örökölt `RETRO_COLORS` konstans biztosítja az előre definiált piros, zöld és
sárga színcsoportokat.

### Kirajzolás

|Állapot|Megjelenés                                                                                    |
|-------|----------------------------------------------------------------------------------------------|
|Be     |`OnColor` színnel kitöltött négyzet alakú LED, `Glow` belső területtel és fehér tükröződéssel.|
|Ki     |`OffColor` színnel kitöltött négyzet alakú LED, ezüst tükröződéssel.                          |

### Modulinformációk

|Elem            |Érték                                  |
|----------------|---------------------------------------|
|Modulnév        |`Square LED`                           |
|Leírás          |`Red, green or yellow color square LED`|
|Puffer szélesség|15 pixel                               |
|Puffer magasság |15 pixel                               |
|FrameX          |1                                      |
|FrameY          |1                                      |
