; funkce ScanPage se‡te v¨echny bajty na str nce pamˆti EPROM.
; Pou‘¡v no funkc¡ ScanROM na otestov n¡ ROM–.
;
; Pozn mka: kompilujte m˜m PASMem s pou‘it¡m parametru /i, jinak
; bude hl ¨ena chyba o nenalezen˜ch symbolech ChkSum a Page. Ty tu toti‘
; z mˆrnˆ nejsou, proto‘e se p©edpokl d  kompilace pro Turbo Pascal
; a pokud se zad  parametr /i, PASM symboly ignoruje a pouze
; zap¡¨e jejich jm‚na do v˜sledn‚ho souboru.
; nejprve jedna konstanta pro p©ehlednost
Equ CBR,38H ; jeden pamˆŸov˜ registr

; tady za‡¡n  funkce
 DI ; zaka‘ p©eru¨en¡
 In0 A,(CBR) ; z lohuj CBR
 Push AF ; z lohuj AF, BC a HL
 Push BC
 Push HL
 Ld A,(Page) ; dej ‡¡slo str nky do A
 Out0 (CBR),A ; nahraj str nku EPROMky
 Ld BC,0FFFH ; nastav po‡et bajt– dop©edu sn¡‘en˜ o 1
 Ld HL,0D000H ; nastav HL na po‡ tek str nky
 XOr A ; vynuluj A
 Loop: ; a jedeme
  Add A,(HL) ; rychle p©i‡ti jeden byte
  Inc HL ; zvy¨ ukazatel
  Dec BC ; sni‘ BC
  Bit 7,B ; U‘ je konec?
  JR Z,Loop ; ne, jdeme d l
 Ld (ChkSum),A ; nahraj kontroln¡ sou‡et do promˆnn‚ ChkSum
 ; zase d me v¨e do po© dku
 Pop HL ; zas obnov HL, BC a AF
 Pop BC
 Pop AF
 Out0 (CBR),A ; zas vr t¡me CBR z A
 EI ; a povol p©eru¨en¡
