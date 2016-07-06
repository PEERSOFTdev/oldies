
**************** KNIHOVNA A4LIB PRO TURBO PASCAL ****************
                           verze 1.3



     Tato knihovna byla vytvo©ena pro Turbo Pascal pro Eureku A4
. Naleznete v n¡ rutiny s ¨irok˜m v˜bˆrem a uplatnˆn¡m.


Jak pou‘¡vat knihovnu?

     Tuto knihovnu m–‘ete volnˆ roz¨i©ovat, av¨ak pouze v
nezmˆnˆn‚ podobˆ, tedy ve formˆ bal¡ku s p©¡ponou .ARC.


Co v knihovnˆ naleznete?

V knihovnˆ jsou um¡stˆny jak knihovny, jejich‘ p©¡pona je v‘dy
.INC a demonstra‡n¡ programy s obvyklou p©¡ponou .PAS.
N sleduje kompletn¡ v˜‡et s popisem:


A4      .PAS: tento soubor je demonstra‡n¡ program vyu‘¡vaj¡c¡
t‚mˆ© v¨echny knihovny. Rutiny v nˆm obsa‘en‚ jsou v¨ak vyjmut‚ z
ostatn¡ch knihoven. Ani vy nemus¡te p©ekl dat celou knihovnu,
kdy‘ v ¨ program vyu‘¡v  t©eba jen dvˆ rutiny z n¡. Prostˆ je
vyjmˆte!

A4HIST  .TXT: tento soubor obsahuje kompletn¡ historii t‚to
knihovny. Doporu‡uji jej ‡¡st jako prvn¡ po rozbalen¡ nov‚ verze
knihovny A4LIB.

A4PROC  .INC: sada procedur a funkc¡ pro A4      .PAS.

BASUTIL.INC: programovali jste nˆkdy v bejziku? Jestli‘e ano, jistˆ
ocen¡te rutiny v t‚to knihovnˆ. Zde uveden‚ procedury a funkce jsou
sp¡¨e typick‚ pro QBASIC, ale najdete zde i zn m‚
obdoby funkc¡ TAN, Left$ a RIGHT$.

CCPCS   .COM: tento bonus byl na tuto disketu p©ilo‘en jako
spest©en¡. Nen¡ to nic jin‚ho, ne‘ program CCP.COM, kter˜ jste
dostali na prvn¡ disketˆ s Eurekou, av¨ak s tˆmito odli¨nostmi:
     a) v¨echny p©¡kazy a hl ¨en¡ jsou ‡esk‚.
     b) pokud se v m to zd  hloup‚ a jste zvykl¡ na anglick‚
p©¡kazy, nemus¡te je pou‘¡vat. Zkuste si po zaveden¡ programu
prozkou¨et n povˆdu funk‡n¡ch kl ves.
     c) jak ji‘ bylo v˜¨e nep©¡mo zm¡nˆno, v¨echny pou‘¡van‚
p©¡kazy naleznete na funk‡n¡ch kl ves ch. Program v m dokonce i
napov¡, jak‚ parametry m te za stiskem kl vesy zadat.

CONLIB  .INC: knihovna umo‘¤uj¡c¡ pr ci s ovl dac¡m panelem
Eureky, tj. s kl vesnic¡, virtu ln¡ obrazovkou a hlasov˜m
v˜stupem.

DISKUTL .INC: knihovna nab¡z¡ nˆkolik rutin sp¡¨e pro
n¡zko£rov¤ov‚ operace s diskem. Jsou zde v¨ak i dva podprogramy,
kter‚ ocen¡ snad ka‘d˜ program tor.

EPSNTST .PAS: demonstra‡n¡ program ke knihovnˆ EPSON.

EPSON   .INC: umo‘¤uje i u‘ivateli Eureky tisknout na tisk rnˆ
grafiku. Knihovna je ur‡ena v˜hradnˆ tisk rn m Epson, kter‚ v¨ak
jsou s Eurekami dod van‚ bˆ‘nˆ. Knihovna poch z¡ od autora Naoto
Kimury, stejnˆ tak i demonstra‡n¡ program v˜¨e uveden˜. Druh˜
demonstra‡n¡ program je ode mne.

FIOLIB  .INC: knihovna nab¡z¡ sadu procedur a funkc¡ pro pr ci se
soubory. Tyto rutiny jsou stavˆny na b zi ‡ sti opera‡n¡ho
syst‚mu Eureky FileIO, kter˜ se spr vou soubor– v˜hradnˆ zab˜v .
Tato knihovna je velmi vylep¨enou verz¡ standardn¡ch procedur a
funkc¡ v Turbo Pascalu. T¡mto v¨ak nevyz˜v m, abyste je
zatratili. Sp¡¨e to bude tak, ‘e obˆ sady se navz jem dopl¤uj¡.

IOERROR .TXT: tento textov˜ soubor obsahuje popis a k¢dy chyb
vstupu a v˜stupu. V Pascalu je jistˆ zn te jako I/O error.

LDECL   .INC: tento soubor i p©es svou malinkou velikost obsahuje
deklarace typ–, kter‚ jsou nezbytn‚ pro u‘¡v n¡ ostatn¡ch
knihoven. V knihovn ch, kter‚ jeho typy u‘¡vaj¡, je zm¡nka, ‘e
p©ed za‡lenˆn¡m dan‚ knihovny byste mˆli za‡lenit nejprve tento
soubor. Zkou¨el jsem tento soubor za‡lenit v‘dy v ka‘d‚ knihovnˆ
automaticky, jen‘e potom jsem zjistil, ‘e za‡le¤ov n¡ soubor–
nem–‘e b˜t vno©en‚. Pokud nev¡te, jak za‡lenit aŸ u‘ knihovny
nebo tyto deklarace do va¨ich program–, ‡tˆte pros¡m dal¨¡ text!

MATHUTIL.INC: rutiny v t‚to knihovnˆ jsou opˆt z vˆt¨¡ ‡ sti z
programov‚ho bal¡ku autora Naoto Kimury p–vodnˆ pro po‡¡ta‡e IBM
PC. Nab¡z¡ ©adu u‘ite‡n˜ch matematick˜ch rutin jednoduch‚ a‘ po
vˆdeck‚.

MSRLIB  .INC: tuto knihovnu ocen¡ asi ka‘d˜, kdo se k
programov n¡ dostal. Najde v n¡ z kladn¡ mˆ©ic¡ rutiny, kter‚
vyu‘¡v  ve vlastn¡ podobˆ i samotn  Eureka ve sv˜ch funkc¡ch.
Uveƒme nap©¡klad mˆ©en¡ ‡asu, data, teploty atd. Ani trocha
pobaven¡ nechyb¡.

PREDECL .TXT: tento text se zmi¤uje o nˆkter˜ch p©eddeklarovan˜ch
promˆnn˜ch a za©¡zen¡ch v Turbo Pascalu. Je docela mo‘n‚, ‘e
vˆt¨inu jich nezn te a budou se v m v programov n¡ hodit.

README  .TXT: tento soubor.

REDIR   .PAS: tento program je vlastnˆ demonstra‡n¡ program
vyu‘¡vaj¡c¡ nˆkter‚ p©eddeklarovan‚ promˆnn‚ uveden‚ v p©edchoz¡m
dokumentu. Nˆkter‚ jeho ‡ sti jsou velmi obt¡‘nˆ
naprogramovateln‚.

RUNTIME .TXT: tento text uv d¡ tabulku kritick˜ch programov˜ch
chyb i s k¢dy. Tyto chyby jsou v Pascalu ozna‡ov ny jako Run-time
error. K¢dy tˆchto chyb v Pascalu Eureky mnoho u‘ivatel– nezn  a
je pak obt¡‘n‚ ladit program, kter˜ je obsahuje. Vˆ©¡m, ‘e i
tento text pom–‘e.

SMLSRC  .COM: toto je jeden ze ‡ty© spustiteln˜ch program– v t‚to
knihovnˆ. Pro v s je v¨ak nezbytnˆ nutn˜. Po prozkoum n¡ prvn¡
knihovny si v¨imnete, ‘e knihovna neobsahuje pouze programov‚
© dky, ale i koment ©e k rutin m a mezery uveden‚ nav¡c pro
p©ehlednost. Tyto koment ©e a p©ebyte‡n‚ mezery jsou pr vˆ t¡mto
programem odstra¤ov ny z dan‚ho souboru. V˜sledn˜ zmen¨en˜ soubor
se ulo‘¡ do souboru pod stejn˜m jm‚nem. Proto doporu‡uji, abyste
si knihovnu schovali alespo¤ ve formˆ p–vodn¡ho bal¡ku jako
z lohu. M–‘ete tak kdykoli nahl‚dnout do t‚to z lohy pro
informace o novˆ pou‘¡van˜ch rutin ch. Ka‘dou knihovnu v¨ak
doporu‡uji po vyjmut¡ z bal¡ku pro‡¡st a p©ed p©ekladem
zkomprimovat t¡mto programem. Tato operace je nezbytnˆ nutn ,
proto‘e knihovna obsahuj¡c¡ koment ©e se ¨patnˆ p©ekl d .
Nap©¡klad v˜¨e uveden  knihovna FIOLIB  .INC je p©¡li¨ velk  a
nelze ji celou p©elo‘it.

SMLSRC  .DOC: dokumentace k programu.

STRUTIL .INC: tato knihovna umo‘¤uje velmi kvalitnˆ pracovat s
©etˆzci. Je vhodn  jako doplnˆk standardn¡ch procedur a funkc¡ v
Turbo Pascalu.

SYSLIB  .INC: nab¡z¡ nˆkolik syst‚mov˜ch procedur. Nechyb¡ zde
v¨ak ani ochrana proti kritick˜m chyb m.

TESTFN  .COM: tento program v m umo‘n¡ optimalizovat va¨e
programy. Pokud zn te Pascal dob©e, budete si moci vybrat z
nˆkolika test–, ve kter˜ch se srovn vaj¡ nˆkter‚ p©¡kazy, zejm‚na
v rychlosti proveden¡ operace s nimi.

TESTGR  .PAS: dal¨¡ demonstra‡n¡ program ke knihovnˆ EPSON,
tentokr t ode mne.

TPA     .COM: tento program je vlastnˆ vylep¨en  verze programu
TP.COM. Vylep¨en  je do t‚ m¡ry, ‘e je plnˆ ‡esk . Nav¡c, jakmile
se ozve hl ¨en¡ "Vlo‘ jm‚no p©ekl dan‚ho programu", m–‘ete m¡sto
jm‚na souboru zapsat otazn¡k. T¡m zp–sob¡te, jako u v¨ech
aplikac¡ Eureky, p©echod do adres ©e disku, kde si m–‘ete horn¡m,
resp. doln¡m kurzorem vybrat p©ekl dan˜ program a na z vˆr
stisknout funk‡n¡ kl vesu 8 .

TURBO   .MSG: pokud budete cht¡t pou‘¡vat program TPA.COM nam¡sto
standardn¡ho TP.COM, resp. TPS.COM, mˆli byste si p©ekop¡rovat i
tento soubor. Od p–vodn¡ho souboru TURBO.MSG se v¨ak li¨¡ opˆt
po‡e¨tˆn¡m chybov˜ch hl ¨en¡.



Jsou v¨echny knihovny ps ny jen v Pascalu?

Jistˆ ‘e nejsou. P©¡kladem je t©eba knihovna FIOLIB, kter  je
ps na skoro cel  vˆt¨inou ve strojov‚m k¢du formou p©¡kazu
INLINE. M–‘ete si tak‚ v¨imnout, ‘e za slovem INLINE n sleduj¡ v
z vork ch strojov‚ instrukce a vedle v koment ©ov˜ch z vork ch
prapodivn  slova a ‡¡sla. Co to jen proboha je? Je to jen
ekvivalentn¡ p©epis tˆchto instrukc¡ v jazyku Assembler. Pokud
byste tyto ‡ sti vyjmuli ze z vorek, mˆly by v m tyto rutiny j¡t
s mal˜mi £pravami p©elo‘it.


Jak pou‘¡t knihovny ve sv˜ch programech?

Je to velmi jednoduch‚. Buƒ si m–‘ete nahr t do textov‚ho
procesoru celou knihovnu, ur‡it‚ rutiny si ozna‡it jako blok a na
ur‡it‚ m¡sto je p©ekop¡rovat do sv‚ho zdrojov‚ho textu. M–‘ete
tak‚ pou‘¡t druhou variantu, pomoc¡ n¡‘ nep©¡mo v‡len¡te knihovnu
celou do va¨eho programu. Knihovna nebude v tomto p©¡padˆ p©¡mo
sou‡ st¡ va¨eho textu, ale bude na‡¡tan  a p©ekl dan  ze
samostatn‚ho souboru. Budete-li cht¡t nap©¡klad vyu‘¡vat rutiny
knihovny SYSLIB, na m¡sto v‡lenˆn¡ napi¨te do sv‚ho programu
© dek ve tvaru:
{$I syslib.inc}
V tomto p©¡kladˆ uveden‚ jm‚no mus¡te nahradit t¡m jm‚nem
knihovny, kterou pou‘¡v te. P©¡ponu .INC mus¡te v¨ak uchovat.
I kdy‘ je tento © dek v koment ©ov˜ch z vork ch, nen¡ to
koment ©, ale direktiva. Tyto direktivy v˜¨e zmi¤ovan˜ program
SMLSRC p©i komprimaci koment ©– neodstra¤uje.


A co z vˆrem?

Snad jen to, ‘e tato knihovna bude jistˆ ‡asem roz¨i©ov na. Pokud
tomu tak bude, dal¨¡ verze budou ozna‡ov ny po©adov˜m ‡¡slem. €¡m
vy¨¨¡, t¡m lep¨¡.
M m-li se jen sl–vkem zm¡nit o v˜¨e uveden‚m programu A4.PAS, pak
mohu jen upozornit, ‘e poda©¡-li se v m p©eklad programu bez chyby
(chyby tam nem–‘ou b˜t), po spu¨tˆn¡ programu se nedivte,
usly¨¡te-li sign l obvykl˜ pro vstup do hlavn¡ho menu. Nebojte
se, program nen¡ vadn˜, jen napodobuje va¨¡ Eureku. Jedin  cesta,
jak z nˆj vyj¡t, je buƒ resetem Eureky nebo stiskem v¨ech ‡ty©
kurzorov˜ch kl ves.

Z rove¤ vˆ©¡m v £spˆ¨nost tˆchto rutin. AŸ vyu‘ijete z t‚to
knihovny v¨echny soubory a rutiny, jedno procento, jednu rutinu,
jeden program nebo alespo¤ jedin˜ znak, budu velice potˆ¨en.
V¨echny va¨e n mˆty, v˜hrady nebo i vlastn¡ knihovny m–‘ete
zas¡lat na tuto adresu:

Petr žeh k
Na Vypichu 174
417 25  Laho¨Ÿ


Konec souboru.

