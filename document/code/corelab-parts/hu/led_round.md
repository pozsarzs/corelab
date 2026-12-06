## TLEDRound a TLED osztályból a led_round unitban

A TLEDRound egy, a TLED alaposztályból származtatott virtuális kerek
LED-komponens. Piros, zöld vagy sárga színű kör alakú LED-et rajzol az örökölt
`TLEDColors` struktúrában megadott színcsoportnak megfelelően.

### Védett mezők

A `TLEDRound` nem deklarál további védett mezőket.

### Nyilvános metódusok

|Név                                                                            |Jelző|Leírás                                                                                                                     |
|-------------------------------------------------------------------------------|-----|---------------------------------------------------------------------------------------------------------------------------|
|`constructor Create;`                                                          |Or   |Inicializálja a kerek LED-et, a modulinformációit és a bittérképes pufferét.                                               |
|`procedure DrawToBuffer(AIsOn: Boolean; AColor: TLEDColors; ABGColor: TColor);`|Or   |Törli a hátteret, és be- vagy kikapcsolt állapotban rajzolja ki a LED-et, beleértve a fényudvar- és tükröződéshatásokat is.|
|`procedure RenderTo(ATargetCanvas: TCanvas; Ax, Ay: Integer);`                 |Or   |A belső bittérképes puffert a megadott pozícióba másolja a célvászonra.                                                    |

### Objektumtulajdonságok és örökölt interfész

Az osztály a `TLED` alaposztálytól örökli a LED állapotát, színét és
háttértulajdonságait, beleértve a `ModName`, `Description`, `Enabled`, `Color`,
`BGColor` és `IsOn` elemeket.

Az örökölt `RETRO_COLORS` konstans biztosítja az előre definiált piros, zöld és
sárga színcsoportokat.

### Kirajzolás

|Állapot|Megjelenés                                                                            |
|-------|--------------------------------------------------------------------------------------|
|Be     |`OnColor` színnel kitöltött kerek LED, `Glow` belső területtel és fehér tükröződéssel.|
|Ki     |`OffColor` színnel kitöltött kerek LED, ezüst tükröződéssel.                          |

### Modulinformációk

|Elem            |Érték                                 |
|----------------|--------------------------------------|
|Modulnév        |`Round LED`                           |
|Leírás          |`Red, green or yellow color round LED`|
|Puffer szélesség|29 pixel                              |
|Puffer magasság |29 pixel                              |
|FrameX          |9                                     |
|FrameY          |9                                     |
