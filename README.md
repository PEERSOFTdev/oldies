# Peer's Oldies

> **In English.** A collection of programs, games, libraries, tools and
> documents I wrote in the 1990s and early 2000s for the Eureka A4, a
> portable CP/M computer for blind people with a Braille keyboard and
> speech output. Most programs are written in Turbo Pascal 3.0, Z80/Z180
> assembler and the Eureka's BASIC, and nearly all come with source code.
> The documentation is in Czech. The original text files use the
> Kamenický code page (KEYBCS2); UTF-8 copies are provided for reading on
> GitHub. My own work is released under the MIT licence; see
> [THIRD-PARTY.md](THIRD-PARTY.md) for parts written by others.
> To write your own Eureka programs, on your own or with a coding agent,
> start at [devkit/README.md](devkit/README.md) (in English).

Peer's Oldies je kolekce programů, které jsem převážně v letech 1995
až 2003 napsal pro počítač Eureka A4: kompenzační pomůcku pro nevidomé
s braillskou klávesnicí, syntézou řeči a operačním systémem CP/M. Jsou
tu užitečné nástroje, hry, hudba, knihovna pro programátory
i dokumentace nezdokumentovaných částí systému. U většiny programů je
přiložen zdrojový kód.

Kolekce byla vždy volně šiřitelná a většinou se zdrojovými kódy, dosud
jsem ji spravoval ve svém repozitáři Subversion. Na GitHub ji dávám
proto, aby měla stálé a důstojné místo, kde může dál žít. Impulzem byl
projekt [Eureka A4 Emulator](https://github.com/lpintes/EurekaA4Emulator),
díky kterému se programy pro Eureku dají znovu spouštět na dnešních
počítačích. Tato kolekce ale není jeho součástí, je to samostatný
projekt.

## Dokumentace

- [list.utf8.txt](list.utf8.txt): úplný popis všech adresářů
  a programů. Je to hlavní dokumentace kolekce a stojí za to ji přečíst
  celou.
- [whatsnew.utf8.txt](whatsnew.utf8.txt): historie změn verzí 1.1
  až 1.3.
- Mnohé programy mají vlastní návod (`.doc` nebo `.txt`) ve svém
  adresáři v `comprog/`.

Soubory `list.txt` a `whatsnew.txt` jsou originály v kódování
Kamenických s konci řádků CRLF, tak jak je čte Eureka. Kopie s příponou
`.utf8.txt` slouží jen ke čtení na GitHubu a v dnešních editorech. Pokud
se od originálu liší, platí originál. Ostatní textové soubory
v repozitáři jsou většinou také v kódování Kamenických.

## Obsah

### devkit

Sada pro vývoj vlastních programů pro Eureku v Turbo Pascalu, PASMu nebo
GNU assembleru, ručně nebo s pomocí programovacího agenta: popis rozhraní
Eureky, příklady, zásady, jak se má program na Eurece chovat, a nástroje
pro překlad a ověření v emulátoru. Je v angličtině, začněte souborem
[devkit/README.md](devkit/README.md).

### a4lib_13

Knihovna A4LIB 1.3 pro Turbo Pascal: podprogramy pro práci s obrazovkou,
soubory, diskem, tiskárnou, Basicem a měřicími funkcemi Eureky.
Podrobnosti jsou v `a4lib_13/readme.txt`. Najdete zde také `tpa.com`,
mou počeštěnou verzi překladače Turbo Pascal, a `ccpcs.com`,
počeštěný CCP.COM.

### comprog

Hotové programy `.COM`. Program, který potřebuje dokumentaci nebo data,
má vlastní podadresář. Mezi nejzajímavější patří:

- DUPDISK: fyzické kopírování celých disket. Ve verzi 3.1 umí využít
  přídavný modul paměti RAM.
- FUTIL: práce se soubory a obnova smazaných souborů.
- PASM: assembler pro Z80 a Z180, překládá do `.COM` nebo do `.INC` pro
  Pascal.
- DASM: disassembler programů `.COM`.
- EUR: příkazový systém pro Eureku po vzoru MS-DOSu, s dávkovými soubory.
- EUREKA: Eureka uvnitř Eureky, napůl hra a napůl ukázka.
- KKS: konvertor kódových stránek (Kamenických, Latin 2, Windows
  a bez diakritiky).
- MEM: editor paměti RAM i EPROM.
- STATUS: zjišťování všemožných nastavení Eureky.
- GRAPH: kreslení čárových obrázků z braillské klávesnice.
- HOCKEY: hokejový komentátor, ve kterém si sestavíte vlastní zápas.
- PS: Peerův spreadsheet, tabulkový kalkulátor.
- MAT: zápisník pro hodiny matematiky s tiskem řádek po řádce.
- KLAVIR, SING a SM: hra na externí klávesnici, zpěv Eureky a dělení
  skladeb.
- TIMETEMP: záznam teploty s časem a alarmy.
- ITEXT: knihovna a nástroj TXT2PAS pro interaktivní texty v Pascalu.

Dále jsou tu například ASC2BAS, KONV a KOMB pro práci s programy
v Basicu, ED, DDISK, DELETE a BORDEL pro práci s disketou na nízké úrovni
nebo READ a RD pro čtení souborů. Ke každému je odstavec v `list.txt`.

### source

Zdrojové kódy téměř všech programů, většinou v Turbo Pascalu 3.0,
některé v assembleru pro PASM a jeden v Small C. Zajímavosti:

- `dumprom.pas`: uložení obsahu EPROM Eureky na disk.
- `tp.diff` a `tpa.diff`: rozdíly mezi původním překladačem Turbo Pascal
  a mou upravenou verzí `tpa.com`.
- `ASMHELP`: zárodek nikdy nedokončeného disassembleru jedné instrukce.

### doc

Dokumenty, které nepatří k žádnému programu. V `doc/undoc` jsou
nezdokumentované systémové proměnné, rutiny a textové řetězce
z EPROM Eureky, které jsem kdysi vyzkoumal v paměťovém editoru.

### std_bas

Programy a hry pro standardní Basic Eureky, například TENIS, BUBNY,
POLE, NAPOLEON, EURTEST a MEDZA, můj vůbec první program.

### m_bas

Programy pro Microsoft BASIC (MBASIC.COM je v `comprog`), například
hudební editor EDITOR, generátor strojového kódu MCODE a dělič DIVIDE.
Spustíte je příkazem `RUN "SOUBOR.MBS"` v MBASICu.

### music

Melodie pro hudební editor Eureky (`.MEL`), skladby pro program SING
(`.SNG`) a akordy pro KLAVIR (`.SAV`).

### graphics

Obrázky nakreslené programem GRAPH.

### icons

Ikony pro Windows, na kterých lze vyzkoušet tisk programem ICO97.

## Přenos na Eureku

Soubory se na Eureku přenášejí programem pro výměnu disket mezi PC
a Eurekou, například EDISK, nebo se dají použít v emulátoru. Soubory
v repozitáři jsou uloženy bajt po bajtu tak, jak byly na disketě. Git je
nijak nepřevádí (viz `.gitattributes`).

## Licence

Mé programy, zdrojové kódy a dokumentace jsou šířeny pod licencí MIT,
viz [LICENSE](LICENSE). Tato licence nahrazuje dřívější licenční
podmínky firmy PEERSOFT i texty „všechna práva vyhrazena“, které
programy vypisují při spuštění nebo jsou uvedeny v jejich dokumentaci.

Část kolekce napsali jiní autoři, a na ty se licence MIT nevztahuje.
Jejich soupis je v [THIRD-PARTY.md](THIRD-PARTY.md).

## Kontakt

Nápady, opravy a dotazy pište do Issues na GitHubu nebo na adresu
peersoft@seznam.cz.

Petr Řehák (PEERSOFT)
