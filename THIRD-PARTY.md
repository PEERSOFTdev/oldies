# Cizí díla v kolekci

> **In English.** The MIT licence in `LICENSE` covers only the work of
> Petr Řehák (PEERSOFT). The items listed below were written, wholly or in
> part, by other people. They are kept for historical completeness and
> are **not** covered by the MIT licence; their original copyright stays
> with their authors. Every compiled `.COM` program also contains the
> Borland Turbo Pascal 3.0 runtime library. The development kit in
> `devkit/` is original work under the MIT licence.

Licence MIT v souboru `LICENSE` se vztahuje jen na mou vlastní práci.
Níže uvedené soubory napsali zcela nebo zčásti jiní autoři. Jsou tu
ponechány proto, aby kolekce zůstala úplná tak, jak kdysi kolovala mezi
uživateli Eureky. Licence MIT se na ně **nevztahuje**, autorská práva
zůstávají jejich autorům.

## Runtime Turbo Pascalu

Většina programů v kolekci je přeložena překladačem Turbo Pascal 3.0
firmy Borland. Každý takový `.COM` soubor obsahuje i běhovou knihovnu
překladače, která patří Borlandu. Licence MIT se týká mého kódu
v těchto programech, nikoli této knihovny.

## Překladače a interprety

- `comprog/mbasic.com`: Microsoft BASIC (MBASIC 5.21) od firmy Microsoft.
- `a4lib_13/tpa.com`, `comprog/itext/tpa.com` a `a4lib_13/turbo.msg`:
  překladač Turbo Pascal 3.0 firmy Borland, který jsem kdysi ručně
  upravil (počeštění a další změny). Úpravy jsou moje, překladač ne.
- `source/tp.diff` a `source/tpa.diff`: hexadecimální rozdíly proti
  překladači Turbo Pascal. Obsahují úryvky jeho kódu.

## Firmware a systémové programy Eureky A4

Firmware Eureky A4 je dílem firmy Robotron P/L (Austrálie).

- `doc/undoc/retezce.txt`: doslovné textové a zvukové řetězce z paměti
  EPROM.
- `doc/undoc/rutiny.txt`: rutiny převzaté z kódu v paměti EPROM.
- `a4lib_13/ccpcs.com`: program CCP.COM (NZCPR 1.7) z diskety dodávané
  s Eurekou, který jsem počeštil.

## Programy jiných autorů, které jsem upravil

- `comprog/diskedit/`: disk editor od Califferon Technology (William
  Taylor a Craig Beard, 1990–91), přizpůsobený standardní české Eurece.
  Český překlad dokumentace pochází od neznámého autora.
- `comprog/dosread/`: Dos-Read od Califferon Technology (William Taylor,
  1993), přizpůsobený standardní české Eurece.
- `comprog/dfmt.com`: Dos-disk formatter od Califferon Technology
  (William Taylor, 1993), přizpůsobený a doplněný o skryté funkce.
- `comprog/unera.com`: program pro obnovu smazaných souborů neznámého
  autora, upravený tak, aby běžel na Eurece.
- `comprog/s.com`: program k anglicko-českému slovníku od Martina
  Šmída (1992–1993), který jsem rozšířil podle jeho zdrojového kódu.
  Zdrojový kód se nedochoval.
- `comprog/okiprn.com` a `source/okiprn.pas`: nastavení tiskáren,
  původně program pro IBM PC, přepsaný pro Eureku.
- `comprog/ico97.com` a `source/ico97.pas`: tisk ikon, původně program
  pro IBM PC.
- `comprog/cspr.com` a `source/cspr.pas`: tisk české diakritiky na
  tiskárnách Epson, sestavený z cizího zdrojového textu v Pascalu.

## Programy a knihovny založené na cizím kódu

- `comprog/ps/` a `source/ps/`: Peerův spreadsheet vychází z ukázkového
  tabulkového kalkulátoru dodávaného s Turbo Pascalem 3.0 pro CP/M.
- `a4lib_13/epson.inc`, `a4lib_13/epsntst.pas` a velká část
  `a4lib_13/mathutil.inc`: rutiny Naoto Kimury.
- `comprog/timetemp/` a `source/timetemp/`: myšlenka a původní program
  v Basicu pocházejí od Keitha Trevenara, tato verze je přepsaná
  v Pascalu.
- `comprog/passwrd.com` a `source/passwrd.pas`: podle programu
  Ondřeje Fránka.
- `std_bas/akord.bas`: podle programu Petra Fabiána pro PC.
- `std_bas/gardner.bas`, `std_bas/karticky.bas` a `std_bas/poznej.bas`:
  opsané z knihy „Programy na počítač IQ151“.
- `m_bas/nfl.mbs`: převedený z Basicu anglické pokročilé Eureky.

## Vývojová sada (devkit)

Texty, příklady a nástroje v adresáři `devkit/` jsou původní a vztahuje se
na ně licence MIT. Technické údaje vycházejí z technické příručky
k Eurece A4 (Robotron), z popisu hardwaru v projektu Eureka A4 Emulator
(`hardware-map.md`) a z ověření v emulátoru; jsou popsány vlastními slovy.
Příručka, vývojářská disketa, ROM, emulátor, GNU binutils ani MZT součástí
repozitáře nejsou.

## Data

- Celý adresář `icons/`: ikony z různých her a programů pro Windows,
  sesbírané jako ukázková data pro program ICO97.
- `comprog/speak/speak.dat`: zvukové vzorky vystřižené z her pro PC.

Pokud jste autorem některého z těchto děl a nepřejete si, aby tu bylo,
napište prosím do Issues na GitHubu a soubor odstraním.
