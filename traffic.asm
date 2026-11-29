
initcars:
    push ax
    push dx
    push si
    mov si,0
    mov ax,120
initcarsloop:
    mov [carpos+si],ax
    mov [carrel+si],ax
    mov word [caracc+si],0
    mov dx,[lanepat+si]
    mov [carlane+si],dx
    mov dx,[spdpat+si]
    mov [carspd+si],dx
    add ax,[carspace]
    add si,2
    cmp si,8
    jb initcarsloop
    mov word [patidx],4
    pop si
    pop dx
    pop ax
    ret

; the car goes behind the farthest car and takes the next lane and speed
; from the pattern tables
respawncar:
    push bp
    mov bp,sp
    push ax
    push bx
    push dx
    push di
    mov ax,-1000
    mov di,0
respawnscan:
    cmp di,[bp+4]
    je respawnskip
    cmp ax,[carrel+di]
    jge respawnskip
    mov ax,[carrel+di]
respawnskip:
    add di,2
    cmp di,8
    jb respawnscan
    add ax,[carspace]
    cmp ax,220
    jl respawnlow
    cmp ax,420
    jle respawnok
respawnlow:
    mov ax,220
respawnok:
    mov bx,[bp+4]
    mov [carrel+bx],ax
    add ax,[dist]
    mov [carpos+bx],ax
    mov word [caracc+bx],0
    mov di,[patidx]
    shl di,1
    mov dx,[lanepat+di]
    mov [carlane+bx],dx
    mov dx,[spdpat+di]
    mov [carspd+bx],dx
    mov di,[patidx]
    inc di
    cmp di,12
    jb respawnkeep
    mov di,0
respawnkeep:
    mov [patidx],di
    pop di
    pop dx
    pop bx
    pop ax
    pop bp
    ret 2

; docrash
; the car stops, the score goes down by 50 and we hear a low sound
; in crash mode the game is over too
docrash:
    push ax
    push cx
    mov word [speed],0
    mov word [distacc],0
    mov ax,[score]
    sub ax,50
    jnc crashscoreok
    mov ax,0
crashscoreok:
    mov [score],ax
    mov word [crashtimer],40
    mov word [hitcool],40
    push word 7955
    cmp byte [crashmode],1
    jne crashshort
    mov byte [state],4
    push word 24
    jmp crashplay
crashshort:
    push word 8
crashplay:
    call playtone
    pop cx
    pop ax
    ret
updatecars:
    push ax
    push cx
    push si
    mov si,0
updatecarsloop:
    mov ax,[caracc+si]
    add ax,[carspd+si]
    cmp ax,2000
    jb carnostep
    sub ax,2000
    inc word [carpos+si]
carnostep:
    mov [caracc+si],ax
    mov ax,[carpos+si]
    sub ax,[dist]
    mov [carrel+si],ax
    cmp ax,-12
    jl carrespawn
    cmp ax,450
    jg carrespawn
    jmp carcollide
carrespawn:
    push si
    call respawncar
    jmp carnext
carcollide:
    cmp word [hitcool],0
    jne carnext
    cmp ax,-3
    jl carnext
    cmp ax,2
    jg carnext
    mov ax,[carlane+si]
    mov cl,6
    shl ax,cl
    sub ax,[camx]
    cmp ax,0
    jge carabs
    neg ax
carabs:
    cmp ax,44
    jge carnext
    call docrash
carnext:
    add si,2
    cmp si,8
    jb updatecarsloop
    pop si
    pop cx
    pop ax
    ret


drawcar:
    push bp
    mov bp,sp
    sub sp,8
    push ax
    push bx
    push cx
    push dx
    mov ax,[bp+8]
    mov cl,3
    shr ax,cl
    cmp ax,1
    jae caruok
    mov ax,1
caruok:
    mov [bp-2],ax
    mov ax,[bp+6]
    mov bx,ax
    mov cl,2
    shr ax,cl
    mov cl,3
    shr bx,cl
    add ax,bx
    cmp ax,1
    jae carcabok
    mov ax,1
carcabok:
    mov [bp-4],ax
    mov ax,[bp+6]
    mov cl,3
    shr ax,cl
    cmp ax,1
    jae carwhok
    mov ax,1
carwhok:
    mov [bp-6],ax
    mov ax,[bp+6]
    sub ax,[bp-4]
    sub ax,[bp-6]
    cmp ax,1
    jae carlowok
    mov ax,1
carlowok:
    mov [bp-8],ax
    mov ax,[bp+12]
    add ax,[bp-2]
    push ax
    push word [bp+10]
    mov ax,[bp+8]
    sub ax,[bp-2]
    sub ax,[bp-2]
    push ax
    push word [bp-4]
    push word [bp+4]
    call drawrect
    mov ax,[bp-4]
    mov cl,2
    shr ax,cl
    mov bx,ax
    mov ax,[bp+12]
    add ax,[bp-2]
    add ax,[bp-2]
    push ax
    mov ax,[bp+10]
    add ax,bx
    push ax
    mov ax,[bp+8]
    mov cx,[bp-2]
    shl cx,1
    shl cx,1
    sub ax,cx
    push ax
    mov ax,[bp-4]
    sub ax,bx
    push ax
    push word cwindow
    call drawrect
    push word [bp+12]
    mov ax,[bp+10]
    add ax,[bp-4]
    push ax
    push word [bp+8]
    push word [bp-8]
    push word [bp+4]
    call drawrect
    mov ax,[bp-8]
    mov cl,2
    shr ax,cl
    mov bx,[bp+10]
    add bx,[bp-4]
    add bx,ax
    mov ax,[bp-8]
    shr ax,1
    cmp ax,1
    jae carlightok
    mov ax,1
carlightok:
    mov dx,ax
    mov cx,[bp-2]
    shl cx,1
    push word [bp+12]
    push bx
    push cx
    push dx
    push word cred
    call drawrect
    mov ax,[bp+12]
    add ax,[bp+8]
    sub ax,cx
    push ax
    push bx
    push cx
    push dx
    push word cred
    call drawrect
    mov ax,[bp-8]
    mov cl,2
    shr ax,cl
    cmp ax,1
    jae carbumpok
    mov ax,1
carbumpok:
    mov dx,ax
    mov bx,[bp+10]
    add bx,[bp-4]
    add bx,[bp-8]
    sub bx,dx
    push word [bp+12]
    push bx
    push word [bp+8]
    push dx
    push word cdgray
    call drawrect
    mov bx,[bp+10]
    add bx,[bp+6]
    sub bx,[bp-6]
    mov ax,[bp+12]
    add ax,[bp-2]
    push ax
    push bx
    push word [bp-2]
    push word [bp-6]
    push word cblack
    call drawrect
    mov ax,[bp+12]
    add ax,[bp+8]
    sub ax,[bp-2]
    sub ax,[bp-2]
    push ax
    push bx
    push word [bp-2]
    push word [bp-6]
    push word cblack
    call drawrect
    pop dx
    pop cx
    pop bx
    pop ax
    mov sp,bp
    pop bp
    ret 10

placecar:
    push bp
    mov bp,sp
    sub sp,6
    push ax
    push bx
    push cx
    push dx
    mov ax,[bp+8]
    mov bx,11
    mul bx
    mov cl,4
    shr ax,cl
    cmp ax,3
    jae placewidthok
    mov ax,3
placewidthok:
    mov [bp-2],ax
    mov bx,5
    mul bx
    mov cl,3
    shr ax,cl
    cmp ax,2
    jae placeheightok
    mov ax,2
placeheightok:
    mov [bp-4],ax
    mov ax,[bp+6]
    sub ax,[camx]
    imul word [bp+8]
    mov cl,6
    sar ax,cl
    add ax,160
    mov [bp-6],ax
    push word [bp+8]
    call curveoff
    add [bp-6],ax
    mov ax,[bp-2]
    shr ax,1
    mov bx,[bp-6]
    sub bx,ax
    mov ax,[bp+8]
    add ax,88
    sub ax,[bp-4]
    push bx
    push ax
    push word [bp-2]
    push word [bp-4]
    push word [bp+4]
    call drawcar
    pop dx
    pop cx
    pop bx
    pop ax
    mov sp,bp
    pop bp
    ret 6

sortcars:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov word [order],0
    mov word [order+2],2
    mov word [order+4],4
    mov word [order+6],6
    mov cx,3
sortpass:
    push cx
    mov di,0
    mov cx,3
sortcompare:
    mov bx,[order+di]
    mov dx,[order+di+2]
    mov si,bx
    mov ax,[carrel+si]
    mov si,dx
    cmp ax,[carrel+si]
    jge sortnoswap
    mov [order+di],dx
    mov [order+di+2],bx
sortnoswap:
    add di,2
    loop sortcompare
    pop cx
    loop sortpass
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; drawplayerroad
; in the outside view the player car is drawn once, between the cars that
; are in front of it and the cars that are next to it or behind it
drawplayerroad:
    push ax
    push bx
    push cx
    push dx
    cmp byte [viewmode],1
    jne playerroaddone
    cmp byte [playerdrawn],1
    je playerroaddone
    mov byte [playerdrawn],1
    mov bx,[viewoff]
    sub bx,4
    mov ax,3000
    mov dx,0
    div bx
    push ax
    mov ax,[lane]
    mov cl,6
    shl ax,cl
    push ax
    push word corange
    call placecar
playerroaddone:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

drawtraffic:
    push ax
    push bx
    push cx
    push dx
    push si
    call sortcars
    mov byte [playerdrawn],0
    mov word [drawidx],0
trafficloop:
    mov bx,[drawidx]
    mov si,[order+bx]
    mov ax,[carrel+si]
    cmp ax,-12
    jl trafficnext
    cmp ax,450
    jg trafficnext
    cmp ax,0
    jge trafficcar
    call drawplayerroad
trafficcar:
    mov bx,ax
    add bx,[viewoff]
    mov ax,3000
    mov dx,0
    div bx
    push ax
    mov ax,[carlane+si]
    mov cl,6
    shl ax,cl
    push ax
    push word [carcolors+si]
    call placecar
trafficnext:
    add word [drawidx],2
    cmp word [drawidx],8
    jb trafficloop
    call drawplayerroad
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
