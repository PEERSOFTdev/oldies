say tento d vkov˜ soubor p©edv d¡, co nap©¡klad Eur dovede a jak
say se v nˆm d  programovat.
sound T500:1000:1500:2000/1000*1
say toto byl zvuk vyprodukovan˜ p©¡kazem SOUND.
say teƒ ti nab¡dnu takov‚ menu.
sound T400:600:8::1200/400
sound T600:1200
sound T1000:1500:2000
sound T2000:2500/1000
say nab¡dka funkc¡:
say p¡smenko "S" = pr ce se soubory,
say p¡smenko "A" = aritmetick‚ operace
say p¡smenko "O" = ostatn¡ operace,
say p¡smenko "K" = konec.
sound T1000/200*3
:menu
say zvol funkci
getkey
if (s) then goto soubory
if (a) then goto aritmetika
if (o) then goto ostatni
if (k) then goto konec
say ¨patn˜ p©¡kaz.
goto menu
:soubory
say chce¨ vytvo©it soubor? Stiskni mezeru jestli ano.
getkey
if not ( ) then goto menu
say tak tedy zadej jeho jm‚no
clear open output
chr 32
strfunc backup
strfunc input
strfunc reti
say tak‘e j  teƒ zkus¡m ten soubor vytvo©it.
strfunc exec
say pokud nem ¨ chr nˆnou disketu, bude na disku.
say no ale to p©ece nem  cenu vytvo©it soubor bez textu. Tak si
say napi¨, co do nˆj napsat.
clear put
chr 32
strfunc backup
strfunc input
strfunc reti
strfunc exec
say pokud se neozvalo nˆjak‚ chybov‚ hl ¨en¡, je to tam.
say a abys vˆdˆl, kdy to bylo napsan˜, tak tam p©ip¡¨eme datum a
say ‡as.
put 5
put 4
say a teƒ ten soubor uzav©eme.
pos
total
close
say to ‡¡slo, kter‚ se ozvalo, znamen , kolik je v souboru © dk–.
goto menu
:aritmetika
clear
say pamˆŸ vymaz na. Zadej ‡¡slo, kter‚ bude do n¡
say na po‡ tku ulo‘eno.
clear msg
say potvrzuji, v pamˆti je ‡¡slo
total
say p©i‡teme 5. V˜sledek je
add 5
total
say ode‡teme 3. V˜sledek je
sub 3
total
say vyn sob¡me pˆti. V˜sledek je
mul 5
total
say vydˆl¡me stem. V˜sledek je
div 100
total
say umocn¡me na druhou. V˜sledek je
pwr 2
total
say t©et¡ odmocnina je
root 3
total
say absolutn¡ hodnota je
abs
total
say Cel  ‡ st ‡¡sla je
int
total
say abys z toho nˆco mˆl, ©eknu ti v‘dy operaci a ty nap¡¨e¨
say ‡¡slo a stiskne¨ funk‡n¡ kl vesu 8.
sound T2500/200*1
say nov‚ ‡¡slo
clear clear
chr 32
strfunc backup
strfunc input
strfunc reti
strfunc exec
say nov‚ ‡¡slo je
total
say p©i‡¡st jak‚ ‡¡slo,
clear add
chr 32
strfunc backup
strfunc input
strfunc reti
strfunc exec
say v˜sledek,
total
say a ‡¡m vyn sobit?
clear mul
chr 32
strfunc backup
strfunc input
strfunc reti
strfunc exec
sound t200/200*1
say ponechat v˜sledek
total
say v pamˆti? napi¨ p¡smenko a pro ano.
getkey
if not (a) then clear
if not (a) then say vynulov no.
goto menu
:ostatni
say ‘e nev¡¨, kolik voln˜ch kilobyte m ¨ na disku. Dozv¡¨ se.
diskfree
val
say z toho plyne, ‘e data ti zabrala
sub 800
abs
total
say kilo, do ‡eho‘ se po‡¡t  i 8 kilo pro adres ©.
say teƒ ti ©eknu nˆjak‚ n hodn‚ ‡¡slo
rnd 100
total
say a teƒ napi¨, kolikr t m m p¡pnout.
rem n sleduj¡c¡ © dky a‘ po SAY by se daly nahradit p©¡kazem
rem "CLEAR BEEP " a "Strfunc copy".
strfunc len=3
strfunc input
strfunc backup
clear beep
chr 32
strfunc return
say a te… ti tedy p¡pnu.
strfunc exec
strfunc len=65
say sly¨els? To je n dhera.
say a teƒ zkus vl‚zt do virtu ln¡ obrazovky, pak z n¡ odejdi
say a stiskni kl vesu.
getkey
auto 1
say a co teƒ?
getkey
say dostal ses tam? J  bych ©ekla, ‘e ne.
say a nedostane¨ se tam, ani kdyby ses postavil na hlavu.
say anebo jen tehdy, pokud si to v syst‚mu za©¡d¡¨.
say a teƒ ti tu obrazovku sma‘u.
say a teƒ se do n¡ pod¡vej, ale u‘ naposledy.
say pak stiskni kl vesu.
auto 0
cls
getkey
auto 1
say J  v¡m, ‘e tˆ ta obrazovka tak l k ,
say no ale teƒ u‘ tam opravdu nep–jde¨.
say ale teƒ jsem zjistila, ‘e ani nev¡¨, jak  verze syst‚mu bˆ‘¡.
say je to
ver
goto menu
:konec
say chce¨ odej¡t do nˆjak‚ funkce hlavn¡ho menu a nebo
say ukon‡it pr ci p©¡kazem konec? Stiskni y pro ano.
getkey
if (y) then call
say a chce¨ odej¡t do hlavn¡ho menu? Napi¨ y jestli ano.
getkey
if (y) then exit
say no tak tedy skon‡¡m v syst‚mu.
