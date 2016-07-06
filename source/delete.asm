; DELETE.ASM - smaz n¡ cel‚ho disku
; Tento zdrojov˜ k¢d nen¡ p–vodn¡. Program jsem dˆlal nejprve ve strojov‚m k¢du.
; Nyn¡ jsem se v¨ak rozhodl zdroj k udˆlat pomoc¡ dost dobr‚ho disassembleru
; na m‚m PC. P©ekl dejte pomoc¡ PASM.
; Pokud si budete ©¡kat, ‘e program je blbˆ napsanej, tak s t¡m u‘ nic
; neudˆl m. Program chci ponechat v p–vodn¡ podobˆ, a tak jsem ‘ dn‚
; instrukce neupravoval.
;
; a nyn¡ p r konstant
EQU	BDOS,0005H
EQU	BIOS_Dev_Ctl,0C142H
EQU	BIOS_OutChar,0C10CH
EQU	EndProg,0000H
EQU	EurekaId,0007H
	ORG	0100H
; otestuj, zda bˆ‘¡me na Eurece standard
	LD	A,(EurekaId)
	CP	0C0H
	JR	Z,START ; ano, tak pokra‡uj
; zobraz chybu a ukon‡i program
	LD	HL,Msg_StdOnly
	CALL	Message
	JP	EndProg
Start:
	LD	SP,Stack ; no to tady ani nemuselo bejt, stejnˆ je to blbˆ
	LD	C,7 ; na £vod kr tce p¡pni
	CALL	BIOS_OutChar ; teƒ!
	LD	HL,Msg_Intro
	CALL	Message ; a vyslov £vodn¡ hl ¨ku
	CALL	AskUser ; zeptej se u‘ivatele, jestli v˜maz opravdu chce
	CALL	Erase ; no tak to tedy vyma‘
; no tady by sta‡il norm ln¡ JP, ale tak co nadˆl m
; a teƒ trochu hl ¨ek
MSG_INTRO: DB	'Tento program vyma‘e v¨echny soubory na tomto disku.$'
MSG_ERROR: DB	'P©i v˜mazu se objevila chyba.$'
MSG_STDONLY: DB	'bˆ‘¡m pouze na Eurece standard.$'
MSG_CONTINUE: DB	'Chcete pokra‡ovat $'
;
; AskUser: zept  se, jestli chcete v˜maz prov‚st
AskUser:
	LD	HL,Msg_Continue
	CALL	Message
	LD	BC,0B05H ; 0BH je ‡¡slo za©¡zen¡, 05H pak ‡¡slo funkce
	CALL	BIOS_Dev_Ctl ; vyvolej dotaz
	JR	NC,AskUser ; pokud u‘ivatel stiskl otazn¡k, opakuj ot zku
	JR	Z,GoBack ; neni mi jasn˜, pro‡ jsem tady neudˆlal rovnou
			 ; JP Z,EndProg, no ale to u‘ je teƒ jedno
	RET ; no a tady se norm lnˆ vraŸ
GoBack:
	JP	EndProg
Erase: ; tak budeme mazat
	LD	DE,FCB ; nastav se na p©edem p©ipraven‚ FCB
	LD	C,13H ; slu‘ba pro smaz n¡ soubor–
	CALL	BDOS ; a ma‘eme!!!
	OR	A ; co‘e, snad nenastala chyba
	JP	Z,EndProg ; ne, je to v po© dku, tak se hned ukon‡¡me
	LD	HL,Msg_Error
	CALL	Message ; jak je to mo‘n˜? No ale tak tedy vyp¡¨eme chybu
	JP	EndProg ; no a ukon‡¡me se
;
; Message: vyp¡¨e hl ¨ku v HL (no taky jsem j¡ mohl d t do DE rovnou)
Message:
	EX	DE,HL ; celkem zbyte‡nost
	LD	C,09H
	CALL	BDOS ; slu‘ba 9 vypisuje ©etˆzec ukon‡en˜ dolarem
	RET
;
; a je¨tˆ to p©ipraven‚ FCB
FCB:
	DB	00H,'???????????',00H,00H,1AH
Stack:
; D©¡v jsem si myslel, ‘e kdy‘ sem nastav¡m stack, tak ‘e jak se budou hodnoty
;na nˆj ukl dat, SP se bude zvˆt¨ovat. No, houby. Stack se v‘dycky nastavuje
;smˆrem dol– a kdy‘ teda ten stack je nastavenej na po‡ tku programu a pak se
;udˆl  CALL, p©ep¡¨ou se posledn¡ dva bajty. Tam je zrovna konec toho p©edem
;p©ipraven˜ho FCB, ale syst‚mu to jak se zd  nevad¡. Teƒ u‘ s tim ale nem–‘u
;hejbat, proto‘e musim zachovat origin ln¡ podobu.
END
