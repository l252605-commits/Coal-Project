

[org 0x0100]
cpu 186
jmp start

%include "data.asm"
%include "video.asm"
%include "font.asm"
%include "input.asm"
%include "sound.asm"
%include "road.asm"
%include "traffic.asm"
%include "city.asm"
%include "fuel.asm"
%include "park.asm"
%include "menu.asm"
%include "hud.asm"

startlevel:
    push ax
    push bx
    push cx
    push dx
    mov byte [state],0
    mov word [dist],0
    mov word [distacc],0
    mov word [maxdist],0
    mov word [timeleft],2100
    mov word [crashtimer],0
    mov word [hitcool],0
    mov word [curve16],0
    mov word [curveacc],0
    mov byte [gactive],0
    mov word [gtimer],gaptime
    mov word [gmsg],0
    mov ax,[level]
    dec ax
    mov bx,250
    mul bx
    add ax,1000
    mov [goal],ax
    mov ax,[level]
    dec ax
    mov cl,3
    shl ax,cl
    mov bx,70
    sub bx,ax
    cmp bx,40
    jge startspaceok
    mov bx,40
startspaceok:
    mov [carspace],bx
    call initcars
    pop dx
    pop cx
    pop bx
    pop ax
    ret

initgame:
    mov word [level],1
    mov word [speed],0
    mov word [score],0
    mov word [lane],1
    mov word [camx],64
    mov word [phase16],0
    mov word [fuel],60
    mov word [fuelacc],0
    mov word [skyoff],0
    mov word [skyfrac],0
    mov byte [prevleft],0
    mov byte [prevright],0
    mov byte [showhelp],1
    mov word [indtick],0
    call startlevel
    ret

nextlevel:
    push ax
    inc word [level]
    mov ax,[fuel]
    add ax,15
    cmp ax,60
    jbe nextfuelok
    mov ax,60
nextfuelok:
    mov [fuel],ax
    call startlevel
    pop ax
    ret


hwupdate:
    push ax
    push bx
    push cx
    push dx
    call soundtick
    cmp byte [state],0
    je hwplaying
    cmp byte [state],1
    jne hwgameover
    cmp byte [classic],1
    je hwgameover
    dec word [lvltimer]
    jnz hwexitnear
    call nextlevel
hwexitnear:
    jmp hwexit
hwgameover:
    call overkeys
    jmp hwexit
hwplaying:
    call checkviewkey
    mov al,[keys+0x4B]
    mov ah,[prevleft]
    mov [prevleft],al
    cmp al,1
    jne hwnoleft
    cmp ah,0
    jne hwnoleft
    cmp word [lane],0
    je hwnoleft
    dec word [lane]
    mov word [indtick],45
    mov word [inddir],-1
hwnoleft:
    mov al,[keys+0x4D]
    mov ah,[prevright]
    mov [prevright],al
    cmp al,1
    jne hwnoright
    cmp ah,0
    jne hwnoright
    cmp word [lane],2
    je hwnoright
    inc word [lane]
    mov word [indtick],45
    mov word [inddir],1
hwnoright:
    mov ax,[speed]
    cmp byte [keys+0x39],1
    je hwbrake
    cmp byte [keys+0x48],1
    je hwgas
    cmp byte [keys+0x50],1
    je hwdown
    jmp hwcoast
hwbrake:
    cmp ax,0
    jg hwbrakefwd
    jl hwbrakerev
    jmp hwspeeddone
hwbrakefwd:
    sub ax,24
    jge hwspeeddone
    mov ax,0
    jmp hwspeeddone
hwbrakerev:
    add ax,24
    jle hwspeeddone
    mov ax,0
    jmp hwspeeddone
hwgas:
    cmp word [fuel],0
    je hwcoast
    add ax,8
    cmp ax,1920
    jle hwspeeddone
    mov ax,1920
    jmp hwspeeddone
hwdown:
    cmp ax,0
    jg hwcoast
    sub ax,6
    cmp ax,-160
    jge hwspeeddone
    mov ax,-160
    jmp hwspeeddone
hwcoast:
    cmp ax,0
    jg hwcoastfwd
    jl hwcoastrev
    jmp hwspeeddone
hwcoastfwd:
    mov bx,3
    cmp word [fuel],0
    jne hwcoastsub
    mov bx,10
hwcoastsub:
    sub ax,bx
    jge hwspeeddone
    mov ax,0
    jmp hwspeeddone
hwcoastrev:
    add ax,12
    jle hwspeeddone
    mov ax,0
hwspeeddone:
    mov [speed],ax
    cmp ax,0
    je hwnohelpoff
    mov byte [showhelp],0
hwnohelpoff:
    mov ax,[distacc]
    add ax,[speed]
    cmp ax,2000
    jl hwnotfwd
    sub ax,2000
    mov [distacc],ax
    mov bx,[goal]
    cmp [dist],bx
    jae hwdistdone
    inc word [dist]
    mov bx,[dist]
    cmp bx,[maxdist]
    jbe hwdistdone
    mov [maxdist],bx
    add word [score],10
    jmp hwdistdone
hwnotfwd:
    cmp ax,-2000
    jg hwstore
    add ax,2000
    cmp word [dist],0
    je hwstore
    dec word [dist]
hwstore:
    mov [distacc],ax
hwdistdone:
    cmp word [dist],0
    jne hwstartok
    cmp word [speed],0
    jge hwstartok
    mov word [speed],0
    mov word [distacc],0
hwstartok:
    mov ax,[speed]
    cmp ax,0
    jge hwabs1
    neg ax
hwabs1:
    add ax,60
    add ax,[fuelacc]
    cmp ax,34000
    jb hwfuelstore
    sub ax,34000
    cmp word [fuel],0
    je hwfuelstore
    dec word [fuel]
hwfuelstore:
    mov [fuelacc],ax
    cmp word [timeleft],0
    je hwtimedone
    dec word [timeleft]
hwtimedone:
    mov ax,[lane]
    mov cl,6
    shl ax,cl
    mov bx,[camx]
    cmp bx,ax
    je hwcamdone
    jl hwcamright
    sub bx,8
    cmp bx,ax
    jge hwcamstore
    mov bx,ax
    jmp hwcamstore
hwcamright:
    add bx,8
    cmp bx,ax
    jle hwcamstore
    mov bx,ax
hwcamstore:
    mov [camx],bx
hwcamdone:
    mov ax,[lane]
    mov cl,6
    shl ax,cl
    sub ax,[camx]
    mov [turnval],ax
    mov ax,[speed]
    add [phase16],ax
    cmp byte [classic],1
    je hwclassicroad
    call updatecurve
    call updategallon
hwclassicroad:
    call updatecars
    cmp word [crashtimer],0
    je hwnocrashtimer
    dec word [crashtimer]
hwnocrashtimer:
    cmp word [hitcool],0
    je hwnohitcool
    dec word [hitcool]
hwnohitcool:
    cmp word [indtick],0
    je hwnoindtick
    dec word [indtick]
hwnoindtick:
    cmp byte [state],0
    jne hwexit
    mov ax,[goal]
    cmp [dist],ax
    jb hwnotwon
    mov byte [state],1
    mov word [speed],0
    mov word [lvltimer],105
    mov ax,[timeleft]
    mov dx,0
    mov bx,35
    div bx
    mov bx,10
    mul bx
    mov [bonus],ax
    add [score],ax
    push word 1356
    push word 12
    call playtone
    jmp hwexit
hwnotwon:
    cmp byte [classic],1
    jne hwnolimit
    cmp word [timeleft],0
    jne hwnolimit
    mov byte [state],2
    push word 5965
    push word 20
    call playtone
    jmp hwexit
hwnolimit:
    cmp word [fuel],0
    jne hwexit
    cmp byte [classic],1
    je hwnofuel
    cmp word [speed],0
    jne hwexit
hwnofuel:
    mov byte [state],3
    push word 5965
    push word 20
    call playtone
hwexit:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

copybg:
    push ax
    push bx
    push cx
    push si
    push di
    push ds
    push es
    mov ax,[bgseg]
    cmp byte [viewmode],0
    je copybgsegok
    mov ax,[bg2seg]
copybgsegok:
    mov bx,[bufseg]
    mov es,bx
    mov ds,ax
    mov si,0
    mov di,0
    mov cx,14240
    rep movsw
    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret

copydash:
    push ax
    push bx
    push cx
    push si
    push di
    push ds
    push es
    mov ax,[bgseg]
    cmp byte [viewmode],0
    je copydashsegok
    mov ax,[bg2seg]
copydashsegok:
    mov bx,[bufseg]
    mov es,bx
    mov ds,ax
    mov si,53120
    mov di,53120
    mov cx,5440
    rep movsw
    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret

; flip
; copies the back buffer to the screen
flip:
    push ax
    push cx
    push si
    push di
    push ds
    push es
    mov ax,[bufseg]
    mov ds,ax
    mov ax,0xA000
    mov es,ax
    mov si,0
    mov di,0
    mov cx,32000
    rep movsw
    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop ax
    ret

; hwrender
; draws one frame of the highway in the back buffer and shows it
hwrender:
    push ax
    mov ax,[bufseg]
    mov [drawseg],ax
    call copybg
    cmp byte [classic],1
    je hwclassicview
    call drawskyline
    call drawground
    call drawcity
    call drawgallon
    jmp hwviewdone
hwclassicview:
    call drawground
hwviewdone:
    call drawtraffic
    cmp byte [viewmode],0
    jne hwoutside
    call drawbonnet
    call drawwheeltop
hwoutside:
    call copydash
    cmp byte [viewmode],0
    jne hwnosteer
    call drawsteer
hwnosteer:
    call drawhuddynamic
    call drawmessages
    call flip
    pop ax
    ret

; buildbackground 
; draws the parts that never change into the segment in drawseg
buildbackground:
    push bp
    mov bp,sp
    push word 0
    push word 0
    push word 320
    push word 88
    push word csky
    call drawrect
    push word 0
    push word 88
    push word 320
    push word 112
    push word cgrass
    call drawrect
    push word 0
    push word 166
    push word 320
    push word 34
    push word cdash
    call drawrect
    call drawhudstatic
    cmp word [bp+4],1
    jne bgnowheel
    call drawwheel
bgnowheel:
    pop bp
    ret 2

; update and render choose the scene
update:
    cmp byte [scene],1
    je updatehighway
    cmp byte [scene],2
    je updatepark
    call menuupdate
    ret
updatehighway:
    call hwupdate
    ret
updatepark:
    call parkupdate
    ret

render:
    cmp byte [scene],1
    je renderhighway
    cmp byte [scene],2
    je renderpark
    call menurender
    ret
renderhighway:
    call hwrender
    ret
renderpark:
    call parkrender
    ret

start:
    push cs
    pop ds
    mov ax,0x0013
    int 0x10
    cld
    mov ax,cs
    add ax,0x1000
    mov [bgseg],ax
    add ax,0x1000
    mov [bg2seg],ax
    add ax,0x1000
    mov [bufseg],ax
    call setpalette
    mov ax,[bgseg]
    mov [drawseg],ax
    push word 1
    call buildbackground
    mov ax,[bg2seg]
    mov [drawseg],ax
    push word 0
    call buildbackground
    call initbonnet
    call initcurve
    call initwheel
    in al,0x40
    mov ah,al
    in al,0x40
    mov [seed],ax
    call entermenu
    call installhooks

mainloop:
waittick:
    mov ax,[ticks]
    cmp ax,[lastticks]
    je waittick
    mov cx,ax
    sub cx,[lastticks]
    mov [lastticks],ax
    cmp cx,4
    jbe runupdates
    mov cx,4
runupdates:
    push cx
    call update
    pop cx
    loop runupdates
    call render
    cmp byte [latch+1],1
    jne mainloop
    mov byte [latch+1],0
    cmp byte [scene],0
    je quit
    call entermenu
    jmp mainloop

quit:
    call removehooks
    call soundoff
    mov ax,0x0003
    int 0x10
    mov ax,0x4C00
    int 0x21
