; TB - TinyBrowser - malink˜ prohl¡‘e‡ v¨eho mo‘n‚ho
; (demo pro PASM)
; TB je tak nabouchanej, ‘e byste to do t‚ velikosti nikdy ne©ekli.
; (C) 2000 PEERSOFT
; Tento program ukazuje, ‘e nen¡ vˆt¨¡ho boucha‡e
; v Assembleru a ‘e m–j PASM je £plnˆ skvˆlej :-)
; zde za‡¡naj¡ konstanty (jedna ze z kladn¡ch vˆc¡, kterou by mˆl
; assembler zvl dnout)
; jm‚na kl ves
Equ Esc,27
Equ Left,132 ; lev  ¨ipka
Equ Right,136 ; prav  ¨ipka
Equ Up,129 ; horn¡ ¨ipka
Equ Down,130 ; doln¡ ¨ipka
Equ Enter,13 ; kl vesa Enter
Equ K_F2,$C1 ; funk‡n¡ kl vesa 2
Equ K_F8,$C7 ; funk‡n¡ kl vesa 8
; jm‚na znak–
Equ CR,13 ; n vrat vozu
Equ LF,10 ; posuv v lce
Equ Null,0 ; ukon‡en¡ textov˜ch ©etˆzc–
Equ EOS,'$' ; ukon‡ovac¡ znak pro BDOS ©etˆzce
; konstanty BIOSu
Equ BIOS_OutChar,0C10CH ; v˜stup znaku
Equ BIOS_GetKey,0C109H ; na‡ten¡ znaku z kl vesnice
Equ BIOS_SetTrk,0C11EH ; slu‘ba nastaven¡ stopy
Equ BIOS_SetSec,0C121H ; slu‘ba nastaven¡ sektoru
Equ BIOS_SetDMA,0C124H ; slu‘ba nastaven¡ adresy bufferu
Equ BIOS_ReadSec,0C127H ; slu‘ba na‡ten¡ sektoru
Equ BIOS_ConSt,0C106H ; test na stisk kl vesy
Equ BIOS_Dev_Control,0C142H ; ovl d n¡ za©¡zen¡
Equ Con_Ctl_Str,0B00H ; vyslov ©etˆzec
Equ Con_Ctl_SpChar,0B0CH ; vysloven¡ znaku
; konstanty pro spr vu pamˆti
Equ RAM_Visible,70H ; hodnota pro zviditelnˆn¡ zbytku RAM
Equ CBR,38H ; jeden z pamˆŸov˜ch registr–
; konstanty BDOSu
Equ BDOS,0005H ; vstup do BDOSu
Equ Terminate,00H ; ukon‡en¡ programu
Equ SpeakChar,02H
Equ SayStr,09H
; Konstanty syst‚mu FileIO
Equ FileIO,0008H ; vstup do syst‚mu
Equ FIO_Init,00H
Equ FIO_ScanDir,01H ; ‡¡slo slu‘by
Equ FIO_Close,0AH
Equ FIO_Open,0CH
Equ FIO_Read,0DH
Equ O_RdOnly,00000001B ; otev©en¡ souboru jen pro ‡ten¡
; syst‚mov‚ promˆnn‚
Equ Fk_Table,0C622H ; tabulka akc¡ pro kl vesy
Equ QHelp_Ptr,0C628H ; tabulka pro n povˆdu (mezern¡k + FK)
Equ Auto_Browse,0C62AH ; p©¡stup do virtu ln¡ obrazovky
; ostatn¡ konstanty
Equ MenuItemCount,4 ; po‡et polo‘ek menu
Equ NewLoc,0B800H ; adresa nov‚ho m¡sta programu
Equ SP_Addr,0BF80H ; sice jsem dal stack konstantn¡, ale to je
; snad jedno - Robotroni taky t©eba v EPROMce zad vali konstanty
Equ TPA_Start,0100H ; za‡ tek TPA
Equ BufAd,0080H ; adresa bufferu
Equ LastSec,40 ; ‡¡slo posledn¡ho logick‚ho sektoru + 1
Equ LastTrk,160 ; ‡¡slo posledn¡ stopy + 1
Org NewLoc ; v t‚to oblasti 2K od Sysram s¡dl¡ t©eba program
; CCP.COM a pro TB to bude taky dobr˜
; £kol t‚to £vodn¡ sekce je inicializovat stack a hlavnˆ
; p©em¡stit program ze za‡ tku na konec TPA.
Init:
Ld SP,SP_Addr
Ld HL,TPA_Start
Ld De,NewLoc
Ld BC,EndProg-Init ; spo‡¡tej d‚lku programu
LdIR ; a p©esu¤ ho
Jp NewJump ; za‡ni vykon vat k¢d v nov‚m s¡dle programu
NewJump:
; teƒ n sleduje inicializace syst‚mov˜ch promˆnn˜ch
SbC HL,HL ; efektivnˆ vynulujeme HL
Ld (Fk_Table),HL ; inicializuj tabulku akc¡ pro kl vesy
Ld HL,QHelpStr ; tabulka n povˆdy je tak‚ po© d stejn 
Ld (Qhelp_Ptr),HL ; tak ji tak‚ nahraj
Ld A,0FFH
Ld (Auto_Browse),A ; zaka‘ virtu ln¡ obrazovku
Call Print ; vyslov £vodn¡ hl ¨en¡
DB 'TinyBrowser verze 1.1',CR,LF
DB 'Copyright (C) 2000-2002 PEERSOFT.',CR,LF
DB 'Co chce¨ prohl¡‘et?',CR,LF,Null
MainMenu:
Call Menu ; zavolej menu
Ld A,(CurrItem) ; vylov ‡¡slo polo‘ky
Cp 1 ; Zvolil polo‘ku 1?
Jp Z,MemStart ; ano, za‡ni prohl¡‘e‡ pamˆti
Cp 2 ; A nebo snad dvojku?
Jp Z,DiskStart ; ano, tak jdi prohl¡‘et disk po sektorech
Cp 3 ; No a co trojka?
Jp Z,DirStart
Jp IntRegStart ; tak to byla ‡ty©ka - prohl¡‘e‡ intern¡ch registr– 64180
; oblast podprogram–
; Menu - vytvo©¡ jednoduch‚ menu
Menu:
Ld IX,(CurrItemPtr) ; nahraj adresu aktu ln¡ polo‘ky
; Tak u tohoto probl‚mu jsem sedˆl asi dvˆ hodiny. Kdy‘ jsem
; vlezl do menu, ©eklo to PamˆŸ jako prvn¡ polo‘ku, ale pak to
; t©eba p©i pohybu v menu ©ikalo sam˜ divn˜ ©etˆzce. Tak jsem si
; myslel, jestli se to HL nˆkde nep©ep¡¨e, a tak jsem pou‘il
; registr IX a hned to funguje. Ale to p©ece nevad¡. Aspo¤ vid¡te,
; co v¨echno PASM podporuje.
; Tak‚ byl zde probl‚m, ‘e kdy‘ jsem vlezl t©eba do druh‚ polo‘ky
; a vr til se zp tky, tak v p©edchoz¡ instrukci se na‡etl
; ukazatel na prvn¡ polo‘ku, ale promˆnn  CurrItem obsahovala
; ‡¡slo 2, tak‘e kdy‘ jsem hejbnul ¨ipkou nahoru, ukazatel se
; p©em¡stil jakoby na nult˜ ukazatel a vyslovovaly se nesmysly.
; Tak‘e teƒ se budou z lohovat obˆ vˆci a bude to OK.
MenuLoop:
Ld E,(IX) ; nahraj postupnˆ adresu ©etˆzce
Ld D,(IX+1) ; a dal¨¡ byte
; Vid¡te, i Displacement je podporov n (Displacement je "+1").
Ld C,SayStr ; vyslov ©etˆzec (polo‘ku menu)
Call BDOS
Call BIOS_GetKey ; ‡ekej na kl vesu
Cp Esc ; Je to Esc?
Ld C,Terminate ; mo‘n , tak se p©iprav
Jp Z,BDOS ; Ano, tak ukon‡i program
Cp Enter ; Zvolil u‘ivatel tu polo‘ku?
Ret Z ; U‘ ano.
Cp K_F8 ; a nebo F8, to je to sam‚ jako Enter
Ret Z ; ano
Cp Up ; Je to horn¡ ¨ipka?
JR Nz,Menu1 ; ne, tak testuj d l
; Tak mus¡me sn¡‘it po‡et polo‘ek a zjistit co a jak
Ld A,(CurrItem) ; vezmi ‡¡slo aktu ln¡ polo‘ky
Dec A ; dop©edu jej sni‘
; Je to prvn¡ polo‘ka?
JR Z,MenuLoop ; ano, bˆ‘ zas na za‡ tek menu
Dec IX ; sni‘ ukazatel na ©etˆzec
Dec IX
SaveItem: ; sem se pak bude sk kat
Ld (CurrItem),A ; polo‘ka je sn¡‘ena u‘ i v pamˆti
Ld (CurrItemPtr),IX
JR MenuLoop ; jdi na za‡ tek
Menu1: ; testujeme d le
Cp Down ; Je to doln¡ ¨ipka?
JR NZ,Menu2 ; ne, jdeme je¨tˆ d l
; a teƒ tedy zpracujeme doln¡ ¨ipku
Ld A,(CurrItem)
Inc A ; zvy¨ ji u‘ dop©edu
Cp MenuItemCount+1 ; Dos hli jsme za posledn¡ polo‘ku?
JR NC,MenuLoop ; u‘ ano, tak na za‡ tek
Inc IX ; zvy¨ ukazatel na ©etˆzec
Inc IX
JR SaveItem ; Vyu‘ijeme toho, ‘e o p r © dek v˜¨ se prov dˆj¡ dvˆ £plnˆ
; stejn‚ instrukce. K¢d se t¡m tro¨ku zkr t¡.
Menu2: ; je¨tˆ zb˜v  test na kl vesu F2
Cp K_F2 ; Tak co, je tam?
JR NZ,MenuLoop ; ne, tak jdeme zp tky
; F2 v‘dycky ©¡k , kde jsem
Call Print
DB 'Hlavn¡ menu',CR,LF,Null
JR MenuLoop ; a taky bˆ‘ zp tky
; Convert - vyslov¡ HL jako ‡¡slo
; Tuto rutinu jsem vzal zase z Epromky, tentokr t z Diskov˜ch
; funkc¡. Abych pravdu p©iznal, moc j¡ zat¡m obsahovˆ nerozum¡m. Je
; to takovej zvl ¨tn¡ algoritmus, kterej asi museli vymej¨let
; dlouho. No ale hlavnˆ ‘e funguje.
Convert:
Push BC
Push De
Push HL
Ld BC,0FFF6H
Ld De,0FFFFH
AddLoop:
Add HL,BC
Inc De
JR C,AddLoop
SbC HL,BC
Ex De,HL
Ld A,H
Or L
Call NZ,Convert
Ld A,E
Or '0'
Ld E,A
Ld C,SpeakChar
Call BDOS
Pop HL
Pop De
Pop BC
Ret
; Print: vyslov ©etˆzec
; —plnˆ stejn  rutina se nach z¡ na adrese $F091, kdy‘ je
; namapovan  ROM Basicu.
Print:
Pop HL ; vylov n vratovou adresu
Push DE ; ulo‘ registry
Push BC
Ld BC,Con_Ctl_Str ; slu‘ba vysloven¡ ©etˆzce
Call BIOS_Dev_Control ; zavolej ji
Pop BC ; obnov registry
Pop De
Jp (HL) ; sko‡ na adresu za ©etˆzcem
Beep: ; p¡pnut¡
Push AF ; z lohuj registry
Push HL
Call Print ; p¡pni pomoc¡ p©ep¡na‡e
DB '!%T3500/20*1',Null
Pop HL ; obnov registry
Pop AF
Ret ; a vraŸ se
; OutChar - vysloven¡ znaku
OutChar:
Ld A,E ; znak okop¡ruj do A
Cp 7FH ; Je to znak Delete?
JR NZ,OutCh0 ; ne, jdi d l
Call Print
DB 'Dyl¡t',CR,LF,Null
Ret
Outch0:
Cp '!' ; Je to ©¡d¡c¡ znak nebo mezera?
JR NC,OutCh1 ; ne, rovnou ho vyslov
; nyn¡ se budou vyb¡rat znaky, kter‚ se ozvou zvukem
Cp ' ' ; Je to mezera?
Ld E,3 ; slu‘ba Outchar udˆl  p©i znaku 3 zvuk mezery
JR Z,OutCh1
Cp CR ; Je to CTRL-M neboli CR?
Jr NZ,OutCh2 ; ne, jdi d le
; n sleduje sekvence dvou zvuk– pro interpretaci CR
Call Print
DB '!%t130:165:196/70*6',CR,LF
DB '!%t130:165:196/70*6',CR,LF,Null
Ret
OutCh2:
Cp Null ; Je to Null?
JR NZ,OutCh3 ; ne, jdi d le
Call Print
DB 'Null',CR,LF,Null
Ret
OutCh3: ; je to jin˜ znak
Or 01000000B ; p©eveƒ na p¡smeno  (nastav bit 6)
Ld (CChar),A ; a um¡sti ho do vyslovovan‚ho ©etˆzce
Call Print ; a vyslov ho
DB 'kontrol '
CChar: DB Null,CR,LF,Null
Ret ; a vraŸ se
OutCh1: ; znak je vysloviteln˜
Ld BC,Con_Ctl_SpChar ; slu‘ba vysloven¡ znaku
Jp BIOS_Dev_Control ; vyslov znak v A
; Pozn mka: Pokud v m na tomto m¡stˆ chyb¡ instrukce RET, tak
; vˆ©te, ‘e je tu zbyte‡n . T¡m, ‘e ten BIOS nezavol m, ale sko‡¡m
; na nˆj, tak se na stack nezaznamen  dal¨¡ n vratov  adresa, tak‘e
; kdy‘ BIOS udˆl  RET, tak vylov¡ n vratovou adresu rutiny, kter 
; zavolala OutChar. Fikan˜, co?
; WhereAmI - vyslov¡ adresu, na kter‚ je kurzor
WhereAmI:
Call Print
DB 'Adresa',Null
Ld HL,(Addr) ; na‡ti adresu
Call Convert ; vyslov j¡ jako ‡¡slo
Call Print
DB CR,Null
JR MemLoop
RightArrow: ; tady je k¢d pro pravou ¨ipku
Ld HL,(Addr) ; na‡ti adresu
Inc HL ; kdy‘ bude adresa 65535, tak teƒ bude 0
Ld A,H
Or L ; porovnej, jestli je adresa > 65535
JR Z,RightMargin ; Ano, dos hli jsme prav‚ho okraje
Ld (Addr),HL ; adresu u‘ jsme zv˜¨ili, tak u‘ jen uschovat
JR EndL ; sko‡ na spole‡n˜ bod
RightMargin: ; adresa > 65535
Call Beep ; p¡pni na okraji pamˆti
JR EndL ; sko‡ na to, co je oboum rutin m spole‡n‚
LeftArrow: ; a tady pro levou ¨ipku
Ld HL,(Addr) ; na‡ti adresu
Ld A,H
Or L ; Nen¡ 0?
JR NZ,Decr ; ne, m–‘e se sn¡‘it
Call Beep ; p¡pni na okraji pamˆti
JR EndL ; a jdi na konec rutiny
Decr:
Dec HL ; sni‘ adresu
Ld (Addr),HL ; a zapi¨ ji zp tky
EndL: ; tady u‘ jsou spole‡n‚ akce pro obˆ varianty podm¡nky
Ld E,(HL) ; na‡ti znak na t‚to adrese
Call OutChar ; a interpretuj ho
; Tady byla mal  zrada. V manu lu psali, ‘e rutinˆ SpChar se d v 
; znak v A, ale mus¡ b˜t v E. Ale tak to se ob‡as st v .
JR MemLoop ; jdi zas prohl¡‘et
MemStart: ; tady je za‡ tek pro prohl¡‘en¡ pamˆti
Call Print ; ©ekni £vodn¡ hl ¨en¡
DB 'Prohl¡‘¡m pamˆŸ',Null
Ld A,RAM_Visible
Out0 (CBR),A ; namapuj v¨echnu RAM do 64K
; OUT0 je jedna z dvan cti instrukc¡ nov˜ch pro procesor 64180,
; kter˜m je osazena Eureka. Pasm je podporuje v¨echny.
MemLoop:
Call BIOS_GetKey ; na‡ti znak z kl vesnice
Cp Esc ; Chce u‘ivatel ukon‡it prohl¡‘e‡?
JP Z,MainMenu ; ano, jdi zas do menu
Cp Left ; Je to lev  ¨ipka?
JR Z,LeftArrow ; ano, tak tam sko‡
Cp Right ; Je to prav  ¨ipka?
JR Z,RightArrow ; ano, tak tam sko‡
Cp K_F2 ; je to F2 - Kde jsem?
Jr Z,WhereAmI ; Ano, vyslov adresu.
JR MemLoop ; sko‡ na za‡ tek
; DiskRead: nastav¡ diskovou hlavu a na‡te sektor
DiskRead:
Ld BC,(Track)
Call BIOS_SetTrk ; nastav stopu na disku
Ld BC,(Sector)
Call BIOS_SetSec ; nastaven¡ sektoru
Ld BC,BufAd ; nastaven¡ adresy "er rn¡ho" bufferu
Call BIOS_SetDMA
Call BIOS_ReadSec ; na‡ti sektor
Or A ; nastala chyba?
Ret Z ; ne, jdi zpˆt
Call Print ; napi¨ o n¡ hl ¨en¡
DB 'Chyba na disku',CR,LF,Null
Ret
; SayPos: ©ekne ‡¡slo pozice, stopy a sektoru
SayPos:
Call Print
DB 'Pozice',Null
Ld HL,(SecPos)
Call Convert ; vyslov pozici
Call Print
DB 'sektor',Null
Ld HL,(Sector)
Call Convert ; vyslov ‡¡slo sektoru
Call Print
DB 'stopa',Null
Ld HL,(Track)
Call Convert ; vyslov ‡¡slo stopy
Ld C,CR ; od© dkuj
Call BIOS_OutChar
JR DiskLoop ; a honem zp tky
; NextSec: p©ejde na n sleduj¡c¡ sektor
NextSec:
Ld HL,Sector
Ld A,(HL) ; na‡ti ‡¡slo sektoru
Inc A ; zvy¨ ho
Cp LastSec ; Je to v¡c ne‘ posledn¡ sektor?
JR C,SaveSec ; ne, jdi ulo‘it sektor
; nyn¡ nastav sektor na 1 a zvy¨ stopu
Ld (HL),0 ; Vid¡te, jak je nˆkdy v˜hodn‚ dˆlat p©es registr HL?
Dec HL ; jdeme na ‡¡slo stopy, tentokr t pomoc¡ DEC
Dec HL ; dvakr t "Dec HL" se‘ere m¡¤ pamˆti ne‘ "Ld HL,(Track)"
Ld A,(HL) ; tak a m me ‡¡slo stopy
Inc A ; zv˜¨¡me
Cp LastTrk ; Tak co, nen¡ to n hodou posledn¡ stopa?
JR C,SaveSec ; ne, bˆ‘ ulo‘it stopu
Ld (HL),0 ; tak a jsme na za‡ tku disku
JR ReadNext
SaveSec:
Ld (HL),A ; a je to
ReadNext:
Call DiskRead ; kdy‘ u‘ jsme ‡¡slo sektoru zmˆnili, tak ho taky na‡teme
JR DiskLoop ; a honem zas do cyklu
; PrevSec: p©ejde na p©edchoz¡ sektor
PrevSec:
Ld HL,Sector
Ld A,(HL) ; na‡ti ‡¡slo sektoru
Dec A ; sni‘ ho
Jp P,SaveSec ; sektor >=0, jdi ho ulo‘it
; P©edchoz¡ dvˆ instrukce udˆlaly toto:
; DEC A - sn¡‘ila ‡¡slo sektoru, proto‘e jdeme na p©edchoz¡ sektor
; Vlajka P v instrukci Jp znamen  plus a tedy testuje, zda je po
; sn¡‘en¡ ‡¡slo sektoru je¨tˆ kladn‚. Nejni‘¨¡ ‡¡slo sektoru je 0,
; tak‘e pokud sn¡‘¡me jeho ‡¡slo, hodnota v A bude m¡nus 1 a to
; zna‡¡, ‘e m me p©ej¡t na sektor 40 a p©edchoz¡ stopu. Opakem
; vlajky P (plus) je vlajka M (minus).
; nyn¡ nastav sektor na 40 a sni‘ stopu
Ld (HL),LastSec-1 ; Nemysl¡te, ‘e v˜razy s konstantami dˆlaj¡ k¢d p©ehlednˆj¨¡m?
Dec HL ; jdeme na ‡¡slo stopy, tentokr t pomoc¡ DEC
Dec HL ; dvakr t "Dec HL" se‘ere m¡¤ pamˆti ne‘ "Ld HL,(Track)"
Ld A,(HL) ; tak a m me ‡¡slo stopy
Dec A ; sn¡‘¡me
; Zde u‘ ani nemus¡ b˜t testov n¡ pomoc¡ Cp, proto‘e pokud je
; stopa 0 a my d me "Dec A", v A nastane podte‡en¡ a hodnota v nˆm
; bude m¡nus 1. A proto‘e do¨lo k podte‡en¡, nastav¡ se SF (vlajka
; znam‚nka) na 1. Tak‘e m–‘eme rovnou otestovat.
Jp P,SaveSec ; k podte‡en¡ nedo¨lo, tak‘e ulo‘¡me stopu
Ld (HL),LastTrk-1 ; tak a jsme na konci disku
JR ReadNext
; NextChar: jdi na dal¨¡ znak
NextChar:
Ld A,(SecPos) ; vylov pozici v sektoru
Cp 80H ; Jsme u‘ na konci?
JR NZ,PIncr ; ne, zvy¨ pozici
Call Beep ; p¡pni
JR Saychar ; a vyslov znak
PIncr:
Inc A ; zvy¨ pozici
JR SavePos ; ulo‘ ji a ©ekni znak na n¡
; PrevChar: jde na p©edchoz¡ znak
PrevChar:
Ld A,(SecPos) ; na‡ti pozici v sektoru
Dec A ; u‘ nap©ed ji sni‘
; Jsme na za‡ tku sektoru?
JR NZ,SavePos ; ne, jdi ulo‘it pozici
; tak, jsme na za‡ tku, nazna‡¡me to zvukem
Inc A ; tak zase zvy¨ pozici
Call Beep ; p¡pni
Jr SayChar ; a ©ekni znak na n¡
; tady je spole‡n˜ bod pro obˆ ¨ipky
SavePos:
Ld (SecPos),A ; ulo‘, na kter‚m jsme znaku
; teƒ se mus¡me co nejjednodu¨eji dostat ke znaku, na kter‚m jsme
SayChar:
Ld H,0 ; pro jistotu vynuluj vy¨¨¡ byte adresy
Add A,Bufad-1 ; dosta¤ se na pozici
Ld L,A
Ld E,(HL) ; u‘ p©¡mo do E p©iprav znak
Call OutChar ; a vyslov ho
JR DiskLoop ; a jdi zpˆt
DiskStart: ; tady je prohl¡‘e‡ disket
Call Print ; vypi¨ £vodn¡ hl ¨ku
DB 'prohl¡‘¡m disk',CR,Null
Call DiskRead ; na‡ti prvn¡ sektor
DiskLoop: ; cyklus na‡¡t n¡ kl ves
Call BIOS_GetKey ; na‡ti znak
Cp Esc ; Chce u‘ivatel skon‡it?
Jp Z,MainMenu ; ano, jdi si vybrat jinou polo‘ku
Cp Left ; nyn¡ otestuj v¨echny ¨ipky
JR Z,PrevChar ; jdi na p©edchoz¡ znak v sektoru
Cp Right
JR Z,NextChar ; dal¨¡ znak v sektoru
Cp Up
JR Z,PrevSec ; p©edchoz¡ sektor
Cp Down
Jp Z,NextSec ; n sleduj¡c¡ sektor
Cp K_F2
Jp Z,SayPos ; Kde Jsem?
JR DiskLoop ; jdi na za‡ tek
; ViewFile - ‡ten¡ souboru
ViewFile:
Push HL
Call Print ; ©ekni £vodn¡ hl ¨en¡
DB '€ten¡ zastav mezern¡kem, p©eru¨ p©¡kazem "Ahoj".',CR,LF,Null
Pop DE ; p©edt¡m bylo jm‚no souboru v HL, teƒ je pot©eba v De
Ld A,O_RdOnly ; otev¡r me soubor jen pro ‡ten¡
Call Open ; tak teƒ ho otev©eme
Ld (FD),A ; schov me A, mo‘n  je v nˆm File Descriptor
Inc A ; A nebo chyba?
Ret Z ; ano, tak jdi zp tky
ReadLoop: ; tak tady za‡¡n  ‡ten¡
Ld A,(FD) ; mus¡me vylovit FD
Ld De,0080H ; to, ‘e buffer je v rezervovan‚ oblasti snad nebude vadit
Push De ; n hodou i po‡et ‡ten˜ch bajt– je 80H
Pop BC ; a kopie p©es stack jsou jen 2 bajty, zat¡mco Ld BC,xxxx jsou 3
Call Read ; tak kone‡nˆ jdeme ‡¡st
Inc A ; Tak co, je chyba?
JR Z,ReadLoop ; ano, zkus ‡¡st znovu
Dec A
Ld B,L ; po‡et p©e‡ten˜ch bajt– hod¡me do B, no pro‡ asi
Or B ; Jsme na konci souboru?
JR Z,EndOfFile ; ano, jdi to ozn mit
Ld HL,0080H ; HL = adresa bufferu
SpeakChars:
Push BC ; schovej registry
Push HL
; Tak tohle byl dal¨¡ o©¡¨ek. Asi p©es dvˆ hodiny jsem b dal nad
; t¡m, pro‡ to ‡te nesmysly a nebo ne‡te v–bec. V prvn¡ ©adˆ byl
; ¨patnˆ test stisku kl ves. Kdy‘ v manu lu napsali "A Nonzero",
; tak jak m m vˆdˆt, ‘e t¡m myslej vlajku NZ a ne registr A
; nenulov˜. No a pak jsem zjistil, ‘e BIOS asi v–bec nic
; nez lohuje, tak‘e musim furt z lohovat ty dva registry s m.
Ld C,(HL) ; znak rovnou do C
Call BIOS_OutChar
Call BIOS_ConSt ; zjisti, zda byla stisknuta kl vesa
JR Z,GoNext ; ne, jenom zvy¨ ‡tec¡ ukazatel
; j‚‘i¨, to mˆ tak nebav¡, furt sam˜ CP
Call BIOS_GetKey ; tak na‡ti tu kl vesu
Cp Esc ; Tak co, kon‡¡me?
JR NZ,NextKey ; ne, jdi d l
Pop HL
Pop BC
Ret ; No kone‡nˆ!
NextKey:
Cp ' ' ; Tak co, udˆl me si pauzu?
JR NZ,GoNext ; to sou ale u‘ivatel‚, ma‡kaj v¨echno mo‘n˜, ale ne
; to, co jim program ©ekne
; no tak si odpo‡inem
Call Print
DB 'P©eru¨eno. Pokra‡uj stiskem kter‚koli kl vesy',CR,LF,Null
Call BIOS_GetKey ; a jen tak ‡ekej
GoNext: ; spole‡n  sekce
Pop HL ; obnov registry
Pop BC
Inc HL ; zvy¨ ukazatel
DJNZ SpeakChars ; je¨tˆ m me nˆco na ‡ten¡, tak honem bˆ‘
; teda ta p©edchoz¡ instrukce, DJNZ, to je teda dal¨¡ bombov 
; instrukce osmibitov˜ch procesor–. To se nejprv sn¡‘¡ B, pak se
; otestuje, jestli je nula, a kdy‘ je, tak sko‡¡ relativnˆ. Je to
; stejn˜ jako:
; LD A,B
; Or A
; JR NZ,Loop
; akor t ‘e DJNZ je mnohokr t rychlej¨¡. ›koda ‘e se tak ‡asto
; nepou‘¡v . Ale hlavnˆ, ‘e j¡ PASM podporuje.
Jr ReadLoop ; tak jdeme je¨tˆ ‡¡st
; Tady byla p–vodnˆ instrukce JP, ale nov  verze PASM mi ©ekla,
; ‘e bych tam v kl¡dku mohl d t JR. Chtˆl jsem to udˆlat tak, ‘e
; by to udˆlal s m, ale zp–sobovalo to probl‚my, a tak na to jenom
; upozor¤uje.
EndOfFile:
Call Print
DB '!%W20 Konec Souboru.',CR,LF,Null
Ret
; DirStart - tady za‡¡n  t©et¡ program
DirStart:
Call FInit ; mus¡me inicializovat cel˜ syst‚m
Ld De,0 ; budeme prohl¡‘et soubory zadan‚ masky
Push De
Pop HL
Xor A ; chceme vyslovovat p©¡pony, tak‘e 0
Call ScanDir ; vstup do adres ©e disku
Inc A ; zjisti vr cen˜ k¢d
Call Z,ViewFile ; u‘ivatel chce prohl¡‘et soubor
; zav©eme soubor, pokud byl otev©en
Ld A,(FD) ; a pokud ne, tak se vr t¡ chyba.
Call Close ; To je ale jedno.
Jp MainMenu ; a je konec
PrevPort: ; jdeme na p©edchoz¡ port
Ld A,(IRNum) ; nahraj ‡¡slo registru
Or A ; otestujeme, zda je A 0
JR Z,SayPort ; ano, jdi rovnou vyslovit port
; Tady pozor: mohli byste nam¡tat, ‘e p©edt¡m jsem v‘dycky udˆlal
; nap©ed "DEC A", abych dop©edu sn¡‘il hodnotu a mˆl u‘ j¡
; p©ipravenou k ulo‘en¡. Jen‘e tam ten pohyb byl v‘dycky kruhov˜,
; tak‘e t©eba sektor 0 se zmˆnil na 39. Ale kdy‘ se dostaneme na
; port m¡nus 1 (samoz©ejmˆ takov˜ neexistuje), tak z–staneme na
; portu 0 a znovu ho vyslov¡me. Tady je ten test s ORov n¡m A
; v˜hodnˆj¨¡, proto‘e jinak bych musel m¡sto toho udˆlat toto:
; Or A ; otestuje, zda je A 0
; Jp M,SayPort ; a jdi vyslovit port, kdy‘ hodnota podtekla na
; m¡nus 1
; No, tak se nad t¡m zkuste zamyslet. Co se‘ere m¡¤ bajt– k¢du?
; No tak u‘ ale nechme toho kraf n¡ a rad¨i jdeme ulo‘it port!
Dec A ; tak, kone‡nˆ teƒ
; a u‘ nikam nesk ‡eme, proto‘e tady u‘ je SayPort
SayPort: ; vysloven¡ hodnoty na portu
Ld (IRNum),A ; to, ‘e se ukl d  hodnota tady, je kv–li optimalizaci
Ld C,A ; do C dej port
Ld B,0 ; mus¡me zajistit, ‘e se nebude ‡¡st port > 255
In L,(C) ; na‡teme nep©¡mo port pomoc¡ dal¨¡ho adresovac¡ho m¢du
Ld H,B ; vyu‘ijeme toho, ‘e v B je 0
Call Convert ; vyslov¡me hodnotu
Call Print
DB CR,LF,Null ; od© dkujeme
JR IntRegLoop ; a jdeme zp tky
NextPort: ; dal¨¡ port
Ld A,(IRNum)
Cp 3FH ; Je port u‘ > 63?
JR NC,SayPort ; ano, jdi rovnou na SayPort
Inc A ; hodnotu zvy¨
JR SayPort ; no tak u‘ jdeme zase pry‡
SayName:
; No a teƒ je to slo‘itˆj¨¡, proto‘e m me tabulku ©etˆzc– port–.
; Nejd©¡v jsem si myslel, ‘e to prostˆ vezmu od za‡ tku a budu
; scanovat v¨echny ©etˆzce, a‘ dorazim k tomu spr vn˜mu, ale teƒ si
; uvˆdomuju, ‘e bych mohl vlastnˆ udˆlat tabulku ukazatel– na ty
; ©etˆzce. I kdy‘, co je del¨¡: 64 ukazatel– a k¢d, kterej je
; snadno na‡te, a nebo slo‘itˆj¨¡ k¢d? Ale p©ece jen asi udˆl m ten
; slo‘itˆj¨¡ k¢d. A on tak slo‘itej ani nebude!
Ld HL,RegTbl ; ukazujeme na tu tabulku
Ld A,(IRNum)
Or A ; no kdyby byl port 0, nemus¡me nic dˆlat
JR Z,SayName1 ; no samoz©ejmˆ ‘e je, tak ho rovnou jdeme vyslovit
Ld C,A ; tak v C bude ten port
FindStr: ; cyklus hled n¡ ©etˆzce za‡¡n 
StrLoop: ; vno©en˜ cyklus hled  konec ©etˆzce
Ld A,(HL) ; na‡teme znak
Cp EOS ; Tak co, kon‡¡ ©etˆzec?
JR Z,FindStr1 ; ano, vysko‡ odtud
Inc HL ; tak zvy¨ adresu
JR StrLoop ; no a jdi znovu
FindStr1:
Inc HL ; bˆ‘ pry‡ ze znaku konce ©etˆzce
Dec C ; Tak co, p–jdeme je¨tˆ?
JR NZ,FindStr ; no samoz©ejmˆ
; Tady znovu pozor: mo‘n  se div¡te, ‘e jsem udˆlal Dec a u‘
; ‘ dn˜ jin˜ vˆci p©ed skokem, jako t©eba "Or" nebo "CP". No to je
; tak: kdy‘ dˆl te Dec 8-bitov˜ho registru jako t©eba A, B, C, tak
; se vlajky nastav¡ hned. Ale pokud sni‘ujete (nebo i zvy¨ujete)
; p ry, t©eba HL, tak to vlajky hned neovlivn¡ a mus¡te to
; otestovat zvl ¨Ÿ. Proto tak‚ nesni‘uju BC cel‚!
SayName1: ; tak, skon‡ili jsme
Ex De,HL ; Ex se‘ere m¡¤ k¢du ne‘ "Push HL", "Pop De"
Ld C,SayStr
Call BDOS ; tak a ©etˆzec je vysloven˜
Call Print
DB CR,LF,Null ; a od© dkujeme
JR IntRegLoop ; a jdeme znovu zp tky
IntRegStart: ; prohl¡‘¡m intern¡ registry
Call Print
DB 'Prohl¡‘¡m intern¡ registry',CR,LF,Null
IntRegLoop:
Call BIOS_GetKey ; tak zase na‡ti kl vesu
Cp Esc
Jp Z,MainMenu
Cp Left
Jr Z,PrevPort
Cp Right
Jr Z,NextPort
Cp K_F2
JR Z,SayName ; F2 vyslov¡ jm‚no portu
Jr IntRegLoop
; zde je struktura slu‘eb pro FileIO
FInit:
; V n sleduj¡c¡ instrukci je mnemonick  chybi‡ka. Za druh˜m z
; dvojice registr– m  b˜t apostrof, proto‘e se jedn  o registr AF'
; z druh‚ sady registr–. Ale v dobˆ, kdy jsem PAsm dˆlal, jsem
; nevˆdˆl, ‘e se za n¡m p¡¨e apostrof a teƒ u‘ se mi to nechce
; p©edˆl vat, tak‘e jsem tam ten apostrof nedal. Kdy‘ ho tam d te,
; PAsm se kousne.
Ex AF,AF
Ld A,FIO_Init
FioJump:
ExX
Jp FileIO
ScanDir:
Ex AF,AF
Ld A,FIO_ScanDir
JR FIOJump
Close:
Ex AF,AF
Ld A,FIO_Close
JR FIOJump
Open:
Ex AF,AF
Ld A,FIO_Open
JR FioJump
Read:
Ex AF,AF
Ld A,FIO_Read
JR FIOJump
; tady jsou data programu
Addr: DW 0000H ; adresa v pamˆti
QHelpStr: DB Null
DB 'Kde jsem',Null
DB Null
DB Null
DB Null
DB Null
DB Null
DB Null
DB Null
DB Null
DB Null
DB Null
DB Null
DB Null
DB Null
DB Null
FD: DB 00H ; File Descriptor - ‡¡slo souboru pro syst‚m FileIO
IRNum: DB 00H ; ‡¡slo intern¡ho registru
; N sleduj¡c¡ promˆnn‚ se pou‘¡vaj¡ p©¡mo pro na‡ten¡ do registru
; BC a proto jsou deklarovan‚ jako slovo. Kdyby byly jako byte,
; musela by se jejich hodnota na‡¡st nejprv do registru A a pak
; teprv d t do registru C. Je¨tˆ k tomu by se musel registr B
; nulovat.
Track: DW 0000H ; ‡¡slo stopy
Sector: DW 0000H ; ‡¡slo logick‚ho sektoru
SecPos: DW 01H ; pozice v logick‚m sektoru
; N sleduj¡c¡ tabulka je seznam intern¡ch registr–
RegTbl: DB 'cntla0$','cntla1$','cntlb0$','cntlb1$'
DB 'stat0$','stat1$','tdr0$','tdr1$'
DB 'rdr0$','rdr1$','cntr$','trdr$'
DB 'tmdr0l$','tmdr0h$','rldr0l$','rldr0h$'
DB 'tcr$','$','$','$'
DB 'tmdr1l$','tmdr1h$','rldr1l$','rldr1h$'
DB 'frc$','$','$','$'
DB '$','$','$','$'
DB 'sar0l$','sar0h$','sar0b$','dar0l$'
DB 'dar0h$','dar0b$','bcr0l$','bcr0h$'
DB 'mar1l$','mar1h$','mar1b$','iar1l$'
DB 'iar1h$','$','bcr1l$','bcr1h$'
DB 'dstat$','dmode$','dcntl$','il$'
DB 'itc$','$','rcr$','$'
DB 'cbr$','bbr$','cbar$','$'
DB '$','$','$','icr$'
; N sleduj¡c¡ struktura tvo©¡ menu. Ka‘d  polo‘ka je ukazatelem
; na ©etˆzec, kter˜ je opod l a kter˜ se vyslov¡. žetˆzec je pro
; funkci 9 BDOSu.
MenuItems:
DW Item1
DW Item2
DW Item3
DW Item4
CurrItem: DB 01H ; aktu ln¡ polo‘ka, na kter‚ je kurzor
CurrItemPtr: DW MenuItems ; ukazatel na ukazatel v menu
Item1: DB 'PamˆŸ',CR,LF,EOS
Item2: DB 'Disk jako sektory',CR,LF,EOS
Item3: DB 'Disk jako soubory',CR,LF,EOS
Item4: DB 'Intern¡ registry CPU',CR,LF,EOS
EndProg: ; to je zde kv–li propo‡tu d‚lky programu
End ; u‘ £plnej!
