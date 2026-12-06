## TZ80CPU a TCPU osztályból a cpu_z80 egységben

A `TZ80CPU` a Zilog Z80 processzor megvalósítása a CoreLAB keretrendszerhez.
A `TCPU` osztályból származik, és megvalósítja a Z80 regiszterkészletét, a
flagkezelést, a reset műveletet, az állapot megőrzését, az utasításonkénti
végrehajtást, a megszakításkezelést és -jelentést, az aktuális utasítás
jelentését, valamint a regiszterek elérését.

### CPU-konfiguráció

A konstruktor az örökölt `TCPU` tulajdonságait a következőképpen állítja be:

|elem                             |érték                    |
|---------------------------------|-------------------------|
|Modul neve                       |Z80                      |
|Leírás                           |Zilog Z80 microprocessor |
|Architektúra                     |`arNeumann`              |
|Címszélesség                     |16                       |
|Bájtsorrend                      |`enLittle`               |
|Maximális memória-cím            |$FFFF                    |
|Maximális kód-cím                |$FFFF                    |
|Maximális I/O-port cím           |$00FF                    |
|Külön I/O-busz                   |True                     |
|Alapértelmezett órajel-frekvencia|2500000 Hz (2,5 MHz)     |

### TZ80Registers

A `TZ80Registers` variánsrekord a 16 bites regiszterpárok és az egyedi
8 bites összetevők elérését is biztosítja.

|16 bites regiszter|8 bites reprezentáció|
|------------------|---------------------|
|`BC`              |`B`, `C`             |
|`DE`              |`D`, `E`             |
|`HL`              |`H`, `L`             |
|`AF`              |`A`, `F`             |
|`BC_`             |`B_`, `C_`           |
|`DE_`             |`D_`, `E_`           |
|`HL_`             |`H_`, `L_`           |
|`AF_`             |`A_`, `F_`           |
|`PC`              |`PCH`, `PCL`         |
|`SP`              |`SPH`, `SPL`         |
|`IX`              |`IXH`, `IXL`         |
|`IY`              |`IYH`, `IYL`         |

A rekord tartalmazza továbbá az I 8 bites megszakításvektor-regisztert és
az R frissítőregisztert. Az alternatív regiszterkészletet az aláhúzásos
utótaggal ellátott regiszterpárok és bájtok képviselik.

### Védett mezők és metódusok

|név                 |típus                  |leírás                                                                    |
|--------------------|-----------------------|--------------------------------------------------------------------------|
|`RegPointers`       |`array[0..7] of PByte` |Az utasítás-megvalósítás által használt 8 bites regiszterváltozók mutatói.|
|`FBus`              |`IStandardBus`         |Csatlakoztatott külső rendszerbusz.                                       |
|`FRegs`             |`TZ80Registers`        |A teljes Z80 regiszterkészlet.                                            |
|`FInterruptMode`    |`Byte`                 |A kiválasztott maszkolható megszakítási mód.                              |
|`FInterruptEnabled2`|`Boolean`              |Másodlagos megszakításengedélyezési állapot (`IFF2`).                     |

|metódus                                                                                                    |jelző|leírás                                                                                            |
|-----------------------------------------------------------------------------------------------------------|-----|--------------------------------------------------------------------------------------------------|
|`procedure UpdateFlags(Value16: Word; OldValue, ValueToAdd: Byte; N: Boolean = False; P: Boolean = False);`|     |Frissíti a Z80 flagregisztert, beleértve a paritás/túlcsordulás és az összeadás/kivonás kezelését.|
|`procedure DoInterrupt(AEvent: TCPUEvent; AMode: Byte = 0); override;`                                     |Or   |Elvégzi az NMI és a maszkolható megszakítások kezelését a kiválasztott módban.                    |
|`procedure RunOpCode(AOC: Byte; APrefix: Byte = 0);`                                                       |     |A megfelelő beillesztett mikrokódforráshoz irányítja az opkód végrehajtását.                      |

### Nyilvános metódusok

|név                                                         |jelző|leírás                                                                                                                                                                                                      |
|------------------------------------------------------------|-----|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
|`constructor Create;`                                       |Or   |Létrehoz egy Zilog Z80 CPU-t, beállítja az architektúra-paramétereket és a regisztermutatókat, majd resetet hajt végre.                                                                                     |
|`function CheckInterrupts: Boolean;            `            |Or   |Ellenőrzi a függőben lévő NMI- és maszkolható megszakításokat, és hívásonként legfeljebb egyet fogad el.                                                                                                    |
|`procedure Reset;`                                          |Or   |Törli a regiszterkészletet, a végrehajtási és függőben lévő megszakítási állapotot, nullázza a számlálókat, a PC értékét 0-ra, az SP értékét $FFFF-re állítja, és kiváltja a `ceReset` eseményt.            |
|`function ConnectBus(const ABus: IInterface): Boolean;`     |Or   |Csatlakoztatja a megadott interfészt, ha az támogatja az `IStandardBus` interfészt.                                                                                                                         |
|`function LoadState(AStream: TStream): Boolean;`            |Or   |Betölti az engedélyezési állapotot, a regiszterkészletet, az utolsó utasítás rekordját, a végrehajtási és megszakítási állapotot, valamint a számlálókat.                                                   |
|`function SaveState(AStream: TStream): Boolean;`            |Or   |Elmenti az engedélyezési állapotot, a regiszterkészletet, az utolsó utasítás rekordját, a végrehajtási és megszakítási állapotot, valamint a számlálókat.                                                   |
|`procedure NMI;`                                            |Or   |Függőben lévő nem maszkolható megszakítást állít be, az `IFF2` mezőbe menti a maszkolható megszakítás engedélyezési állapotát, letiltja a maszkolható megszakításokat, és kiváltja a `ceInterrupt` eseményt.|
|`procedure Step;`                                           |Or   |Beolvassa és végrehajtja az utasítást, kezeli a `DD`/`FD` prefixbájtokat, számlálja a ciklusokat, kiváltja az utasításhatár eseményt és növeli az utasításszámot.                                           |
|`function GetCurrentInstruction: TLogRec;`                  |Or   |Strukturált információt ad vissza a legutóbb végrehajtott utasításról.                                                                                                                                      |
|`function GetCurrentInterrupt(AMode: Byte = 0): TIntLogRec;`|Or   |Visszaadja a kiválasztott megszakításvektort, a megszakítás-engedélyezési állapotot és a függőben lévő állapotot.                                                                                           |
|`function GetRegister(const RegName: PChar): Word;`         |Or   |Visszaadja a megadott nyilvános regiszter értékét.                                                                                                                                                          |
|`procedure SetRegister(const RegName: PChar; Value: Word);` |Or   |Beállítja a megadott nyilvános regisztert, a regiszterszélességnek megfelelő maszkolással.                                                                                                                  |
|`function GetRegisterCount: Byte;`                          |Or   |Visszaadja a nyilvánosan felsorolt regiszterek számát.                                                                                                                                                      |
|`function GetRegisterName(AIndex: Byte): PChar;`            |Or   |Érvényes index esetén visszaadja a nyilvános regiszter nevét.                                                                                                                                               |
|`function GetRegisterSize(AIndex: Byte): Byte;`             |Or   |Érvényes index esetén visszaadja a nyilvános regiszter méretét nibble-ben.                                                                                                                                  |

### Exportált plugininterfész

Az egység a `cpu_z80` dinamikus könyvtárként fordul, és négy plugin belépési
pontot exportál:

|exportált név  |függvény    |leírás                                                                                                  |
|---------------|------------|--------------------------------------------------------------------------------------------------------|
|`cpu_create`   |`CreateCPU` |Létrehoz és `TCPU` típusúként visszaad egy új `TZ80CPU` példányt.                                       |
|`cpu_destroy`  |`DestroyCPU`|Megsemmisíti a megadott CPU-példányt, ha az hozzá van rendelve.                                         |
|`cpu_loadstate`|`LoadState` |Állapotot tölt be a megadott `TCPU` referencián keresztül. False értéket ad vissza, ha a referencia nil.|
|`cpu_savestate`|`SaveState` |Állapotot ment a megadott `TCPU` referencián keresztül. False értéket ad vissza, ha a referencia nil.   |
