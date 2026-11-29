; menu and the switching between menu, highway and parking
; scene : 0 menu, 1 highway, 2 parking

; clearlatch
; forgets the key presses that were not used
clearlatch:
    push ax
    push cx
    push di
    push es
    mov ax,cs
    mov es,ax
    mov di,latch
    mov cx,128
    mov al,0
    rep stosb
    pop es
    pop di
    pop cx
    pop ax
    ret

; setcrashmode
; classic mode never ends the game on a crash, as the project document says
setcrashmode:
    push ax
    mov al,[crashpref]
    cmp byte [classic],1
    jne crashmodeset
    mov al,0
crashmodeset:
    mov [crashmode],al
    pop ax
    ret

; setinsideview
; every level starts with the view from inside the car
setinsideview:
    mov byte [viewmode],0
    mov word [viewoff],38
    mov word [viewoff16],608
    ret

; checkviewkey
; the V key changes between the view inside the car and the view from outside
; viewoff and viewoff16 move the camera back by 12 meters in the outside view
checkviewkey:
    cmp byte [latch+0x2F],1
    jne viewkeydone
    mov byte [latch+0x2F],0
    xor byte [viewmode],1
    mov word [viewoff],38
    mov word [viewoff16],608
    cmp byte [viewmode],1
    jne viewkeydone
    mov word [viewoff],50
    mov word [viewoff16],800
viewkeydone:
    ret

entermenu:
    push ax
    mov byte [scene],0
    mov byte [state],0
    mov word [speed],700
    mov word [dist],0
    mov word [distacc],0
    mov word [level],2
    mov word [curve16],0
    mov word [curveacc],0
    mov word [camx],64
    mov word [lane],1
    mov word [turnval],0
    mov word [indtick],0
    call setinsideview
    push word 0
    call setgroundpalette
    call clearlatch
    call soundoff
    pop ax
    ret

startgame:
    push ax
    mov byte [scene],1
    call setinsideview
    mov al,[classic]
    mov ah,0
    push ax
    call setgroundpalette
    call setcrashmode
    call initgame
    call clearlatch
    pop ax
    ret

startpark:
    call setinsideview
    call setcrashmode
    call initpark
    call clearlatch
    ret

restartscene:
    cmp byte [scene],2
    je restartpark
    call startgame
    ret
restartpark:
    call startpark
    ret

; overkeys
; keys after a level is over : R tries again, enter goes to the menu
overkeys:
    cmp byte [latch+0x13],1
    jne overnoretry
    mov byte [latch+0x13],0
    call restartscene
    ret
overnoretry:
    cmp byte [latch+0x1C],1
    jne overdone
    mov byte [latch+0x1C],0
    call entermenu
overdone:
    ret

; menuupdate
; keys 1 and 2 start a level, M changes the mode, C the crash mode
menuupdate:
    push ax
    cmp byte [latch+2],1
    jne menuno1
    mov byte [latch+2],0
    call startgame
    jmp menudone
menuno1:
    cmp byte [latch+3],1
    jne menuno2
    mov byte [latch+3],0
    call startpark
    jmp menudone
menuno2:
    cmp byte [latch+0x32],1
    jne menunom
    mov byte [latch+0x32],0
    xor byte [classic],1
menunom:
    cmp byte [latch+0x2E],1
    jne menunoc
    mov byte [latch+0x2E],0
    xor byte [crashpref],1
menunoc:
    mov ax,[speed]
    add [phase16],ax
    mov ax,[distacc]
    add ax,[speed]
    cmp ax,2000
    jb menustore
    sub ax,2000
    inc word [dist]
    cmp word [dist],20000
    jb menustore
    mov word [dist],0
menustore:
    mov [distacc],ax
    call updatecurve
menudone:
    pop ax
    ret

drawmenupanel:
    push ax
    push bx
    push word 24
    push word 20
    push word 272
    push word 122
    push word cwhite
    call drawrect
    push word 26
    push word 22
    push word 268
    push word 118
    push word cdash
    call drawrect
    mov word [textscale],2
    mov word [textcolor],corange
    push word strtitle
    push word 28
    call drawcentered
    mov word [textcolor],cyellow
    push word strmenu1
    push word 52
    call drawcentered
    push word strmenu2
    push word 72
    call drawcentered
    mov word [textscale],1
    mov word [textcolor],cwhite
    mov bx,strmodecity
    cmp byte [classic],1
    jne menumode
    mov bx,strmodeclassic
menumode:
    push bx
    push word 98
    call drawcentered
    mov bx,strclassicnote
    cmp byte [classic],1
    je menucrashline
    mov bx,strcrashon
    cmp byte [crashpref],1
    je menucrashline
    mov bx,strcrashoff
menucrashline:
    push bx
    push word 110
    call drawcentered
    mov word [textcolor],clgray
    push word strescexit
    push word 124
    call drawcentered
    pop bx
    pop ax
    ret

menurender:
    push ax
    mov ax,[bufseg]
    mov [drawseg],ax
    call copybg
    call drawskyline
    call drawground
    call drawcity
    call drawbonnet
    call drawwheeltop
    call copydash
    call drawsteer
    call drawmenupanel
    call flip
    pop ax
    ret
