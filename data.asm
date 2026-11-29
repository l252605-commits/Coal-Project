; colors, variables, tables and strings

cblack    equ 0
csky      equ 1
cgrass    equ 2
croad     equ 3
cwhite    equ 4
corange   equ 5
cdash     equ 6
cred      equ 7
cblue     equ 8
cteal     equ 9
cyellow   equ 10
cgreen    equ 11
cwheel    equ 12
clgray    equ 13
cdgray    equ 14
cdorange  equ 15
cwindow   equ 16
chub      equ 17
cgrass2   equ 18
cwinlite  equ 23
cskyline  equ 24
cspoke    equ 25
cdimarrow equ 26
cbay      equ 27
chedge    equ 28
bayz0     equ 624
bayz1     equ 752
gaptime   equ 350

state      db 0
crashmode  db 1
speed      dw 0
dist       dw 0
distacc    dw 0
maxdist    dw 0
score      dw 0
lane       dw 1
camx       dw 64
phase16    dw 0
fuel       dw 60
fuelacc    dw 0
timeleft   dw 2100
crashtimer dw 0
hitcool    dw 0
soundticks dw 0
prevleft   db 0
prevright  db 0
showhelp   db 1
gactive    db 0
glane      dw 0
gpos       dw 0
gtimer     dw 350
gmsg       dw 0
seed       dw 1234
indtick    dw 0
inddir     dw 0
level      dw 1
goal       dw 1000
lvltimer   dw 0
bonus      dw 0
carspace   dw 70
curve16    dw 0
curvetarget dw 0
curveacc   dw 0
skyoff     dw 0
skyfrac    dw 0
scene      db 0
classic    db 0
crashpref  db 1
turnval    dw 0
wheelidx   dw 0
ppos       dw 0
pacc       dw 0
latacc     dw 0
touching   db 0
sensordist dw 255
gapz       dw 0
beepcnt    dw 0
viewmode   db 0
viewoff    dw 38
viewoff16  dw 608
playerdrawn db 0

ticks      dw 0
lastticks  dw 0
oldtimeroff dw 0
oldtimerseg dw 0
oldkeyoff  dw 0
oldkeyseg  dw 0
bgseg      dw 0
bg2seg     dw 0
bufseg     dw 0
drawseg    dw 0
keys       times 128 db 0
latch      times 128 db 0

textcolor  dw 15
textscale  dw 1
glyph      times 8 db 0

zoff   dw 0
rowd   dw 0
rowy   dw 0
rowz   dw 0
rowc   dw 0
rowhw  dw 0
third  dw 0
dashw  dw 0
dysq   dw 0
xo     dw 0
xi     dw 0

bi     dw 0
bimin  dw 0
bside  dw 0
bhash  dw 0
bh4    dw 0
bcol   dw 0
bwcol  dw 0
brel1  dw 0
brel2  dw 0
bd1    dw 0
bd2    dw 0
bd     dw 0
bprev  dw 0
bcur   dw 0
bsx    dw 0
bsw    dw 0
bsy    dw 0
bph    dw 0
bk     dw 0

gx     dw 0
gy     dw 0
gw     dw 0
gh     dw 0
cd     dw 0
drawidx dw 0
pcx    dw 0

carpos   times 4 dw 0
caracc   times 4 dw 0
carlane  times 4 dw 0
carspd   times 4 dw 0
carrel   times 4 dw 0
order    dw 0,2,4,6
carcolors dw cblue,cteal,cred,cwhite
patidx   dw 0
lanepat  dw 1,0,2,2,0,1,1,2,0,0,2,1
spdpat   dw 480,640,560,720,600,520,680,560,640,480,720,600

curvetab dw 0,0,3,4,2,0,-3,-4,-2,0,5,3,-5,-4,0,0
bldcolors dw 19,20,21,22
skyline  db 22,14,30,18,26,12,34,20,16,28,24,10,32,18,22,26

wheeldx dw 36,36,35,34,33,31,29,27,24
wheeldy dw 0,4,7,11,15,18,21,24,27
markdx  dw 0,4,9,13,17,21,25,28,31
markdy  dw 42,42,41,40,38,36,34,31,28

objkind dw 0,0,0,1,1
objx    dw 64,-38,166,10,118
objz    dw 752,640,640,576,576
objlen  dw 64,64,64,8,8
objcol  dw cblue,cwhite,cred,corange,corange

citypal  db 35,34,32,31,30,28
grasspal db 27,41,24,23,36,20

bontab   times 23 dw 0
wheeltab times 104 dw 0
curvet   times 81 dw 0

strtime   db 'TIME',0
strdist   db 'DIST ',0
strof     db ' / ',0
strm      db ' m',0
strlevel  db 'LEVEL ',0
strscore  db 'SCORE ',0
strkmh    db 'km/h',0
strfuel   db 'FUEL',0
strE      db 'E',0
strF      db 'F',0
strcrash  db 'CRASH! -50',0
strlowfuel db 'LOW FUEL!',0
strfuelplus db '+FUEL!',0
strwin    db 'LEVEL COMPLETE',0
strtimeup db 'TIME UP!',0
strnofuel db 'OUT OF FUEL!',0
strcrashed db 'YOU CRASHED!',0
strbonus  db 'TIME BONUS +',0
strnext   db 'GET READY FOR LEVEL ',0
strrestart db 'R = RETRY   ENTER = MENU',0
strparked db 'CAR PARKED!',0
strhelp1  db 'UP = GAS    SPACE = BRAKE',0
strhelp2  db 'LEFT RIGHT = LANE   DOWN = REVERSE',0
strhelp3  db 'V = CHANGE VIEW   ESC = MENU',0
strphelp2 db 'LEFT RIGHT = STEER   DOWN = REVERSE',0
strphelp3 db 'STOP INSIDE THE P BAY, TOUCH NOTHING',0
strsensor db 'SENSOR ',0
strparking db 'PARKING - LEVEL 2',0
strview   db 'V = VIEW',0
stresc    db 'ESC = MENU',0
strtitle  db 'DR. DRIVING LITE',0
strmenu1  db '1 = HIGHWAY',0
strmenu2  db '2 = PARKING',0
strmodecity db 'M = MODE : CITY (OUR VERSION)',0
strmodeclassic db 'M = MODE : CLASSIC (DOC RULES)',0
strcrashon db 'C = CRASH ENDS THE GAME : ON',0
strcrashoff db 'C = CRASH ENDS THE GAME : OFF',0
strclassicnote db 'CLASSIC: NO TURNS, CRASH = -50',0
strescexit db 'ESC = EXIT',0

palette db 0,0,0
        db 33,51,58
        db 35,34,32
        db 24,24,25
        db 63,63,63
        db 57,30,6
        db 7,7,10
        db 55,12,10
        db 8,17,50
        db 8,40,38
        db 63,50,10
        db 15,50,20
        db 5,5,6
        db 42,42,44
        db 10,10,11
        db 47,22,5
        db 6,9,15
        db 27,27,29
        db 31,30,28
        db 46,40,30
        db 38,18,14
        db 24,30,42
        db 52,50,44
        db 40,52,60
        db 24,36,48
        db 22,22,26
        db 14,26,14
        db 10,36,20
        db 16,38,18
