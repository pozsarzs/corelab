## Zilog Z80 mikroprocesszor

### Műszaki paraméterek

|Paraméter                            |Specifikáció                                                                            |
|-------------------------------------|----------------------------------------------------------------------------------------|
|**Megjelenés dátuma**                |1976. július                                                                            |
|**Gyártástechnológia**               |4 µm NMOS szilíciumkapus                                                                |
|**Tranzisztorszám**                  |~8 500                                                                                  |
|**Architektúra**                     |Neumann                                                                                 |
|**Adatbusz szélessége**              |8 bites                                                                                 |
|**Címbusz szélessége**               |16 bites                                                                                |
|**Órajel-frekvencia**                |2,5 MHz (Z80), legfeljebb 4 MHz (Z80A)                                                  |
|**Maximálisan címezhető memória**    |64 KB                                                                                   |
|**Maximálisan címezhető I/O-terület**|256 port (8 bites I/O-címtér)                                                           |
|**Verem**                            |Külső, RAM-alapú, veremmutatón keresztül.                                               |
|**Általános célú regiszterek**       |A, F, B, C, D, E, H, L, A', F', B', C', D', E', H', L'                                  |
|**Speciális regiszterek**            |PC, SP, IX, IY, I, R                                                                    |
|**Megszakításkezelés**               |Maszkolható INT és nem maszkolható NMI; három maszkolható megszakítási mód (IM 0, 1, 2).|

**Jelölések:**

* **S** - Előjeljelző
* **Z** - Zérusjelző
* **Y** - Y jelző, nem dokumentált
* **H** - Félátvitel-jelző
* **X** - X jelző, nem dokumentált
* **P** - Paritás-/túlcsordulásjelző
* **N** - Összeadás/kivonás jelző
* **C** - Átviteljelző

### OpCode-ok

- `/`: a művelet végrehajtódik/nem hajtódik végre.
- `*`: alternatív opkódok; nem használhatók.
- `d8` vagy `d16`: 8 vagy 16 bites közvetlen adat.
- `a16`: 16 bites memória-cím.
- `r8`: 8 bites előjeles adat, amely hozzáadódik a PC, IX vagy IY értékéhez.

### Műveleti kódok

|Műv. kód|Mnemonik|Méret|Ciklus|Jelző|
|:------:|:-------|----:|-----:|-----|

### Megszakításkezelés

Ez a mikroprocesszor egy **NMI** (Nem maszkolható megszakítás) és egy **INT**
bemenettel rendelkezik. Az NMI letilthatatlan, az INT, a `EI` és `DI` utasításokkal
szoftveresen engedélyezhető vagy tiltható. Az INT-nek három üzemmódja van (IM0-2).

**Működési elv**  

- **NMI**: Nincs utasítás- vagy vektorátadás az adatbuszon. A CPU automatikusan a
   verembe menti a PC-t.
- **INT - IM0**: A periféria egy gépi kódú utasítást (opkódot) tesz az adatbuszra.
- **INT - IM1**: A perifériának nem kell adatot tennie a buszra. A CPU automatikusan
  generál egy belső `RST 38H` utasítást.
- **INT - IM2**: A periféria nem opkódot, hanem egy 8-bites **vektort** (alsó
  címtöredéket) ad át az adatbuszon. Ez az érték a hardveres konvenciók miatt
  általában páros szám.

**Átadható opkódok/vektor**  

- **NMI**: nincs
- **INT - IM0**: Bármilyen érvényes utasítás, de szinte kizárólag az egybájtos
  `RST` hívásokat használják.
- **INT - IM1**: nincs
- **INT - IM2**: vektor

**Ugrási címek**  

- **NMI**: Fix `$0066`.
- **INT - IM0**: `$0000`, `$0008`, `$0010`, `$0018`, `$0020`, `$0028`, `$0030`, `$0038`.
- **INT - IM1**: Fix `$0038`.
- **INT - IM2**: A CPU egy 16-bites mutatót képez úgy, hogy a felső bájt a dedikált
  `I` (Interrupt) regiszterből jön, az alsó bájt pedig a buszról kapott vektor. A
  CPU kiolvassa az ezen a 16-bites címen (és a következőn) tárolt értéket, és
  erre a kiolvasott memóriacímre ugrik. Rendelkezésre áll egy teljes, 128 elemű
  megszakítási vektortábla bárhol a memóriában.
