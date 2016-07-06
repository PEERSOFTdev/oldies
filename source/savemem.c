/*
Savemem - save memory
verze 1.0

Ulozi hodnoty na adresach v danem rozsahu. Zpristupni celou pamet
RAM a vy muzete ulozit i virtualni obrazovku.
Prvnich xxxx bajtu od zacatku TPA je prepsano programem.
*/

#include iolib.h
#include printf1.h

int staddr; /* pocatecni adresa*/
char *p, /*ukazatel na dalsi adresu*/
     *fname[12],*buf[6];
int handle; /*cislo souboru*/

main()
{
int count;
puts("Program SAVEMEM verze 1.0\n");
puts("utilita doplnujici MEM.COM\n");
puts("(C) 1997 PEERSOFT.\n");
getfilename();
staddr=getvalue("Vloz pocatecni adresu: ");
count=getvalue("Vloz pocet bajtu: ");
p=staddr;
if((handle=fopen(fname,"w"))==0) err("Nelze vytvorit soubor.\n");
while (count) {
putb(*p,handle);
p++;
count--;
}
fclose(handle);
puts("oukej.\n");
}

getfilename()
{
puts("Vloz jmeno souboru: ");
gets(fname);
if(*fname==0) cpm(0,0);
}

getvalue(text) char *text;
{
int *tmp;
puts(text);
gets(buf);
if(utoi(buf,tmp)==ERR) err("Chybne cislo.\n");
return *tmp;
}
lue