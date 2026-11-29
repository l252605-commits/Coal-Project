
drawchar:
    push bp
    mov bp,sp
    push bx
    push cx
    push dx
    push si
    push di
    push ds
    push es
    mov ax,[bp+8]
    mov cl,3
    shl ax,cl
    add ax,0xFA6E
    mov si,ax
    mov ax,cs
    mov es,ax
    mov di,glyph
    mov ax,0xF000
    mov ds,ax
    mov cx,8
    rep movsb
    pop es
    pop ds
    mov ax,[drawseg]
    mov es,ax
    mov ax,[bp+4]
    mov bx,320
    mul bx
    add ax,[bp+6]
    mov di,ax
    mov ax,[textcolor]
    mov bx,0
charrow:
    mov cx,[textscale]
charrepeat:
    push cx
    push di
    mov dl,[glyph+bx]
    mov cx,8
charcol:
    shl dl,1
    jnc charblank
    push cx
    mov cx,[textscale]
    rep stosb
    pop cx
    jmp charnext
charblank:
    add di,[textscale]
charnext:
    loop charcol
    pop di
    add di,320
    pop cx
    loop charrepeat
    inc bx
    cmp bx,8
    jb charrow
    mov ax,[textscale]
    mov cl,3
    shl ax,cl
    add ax,[bp+6]
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop bp
    ret 6

drawstring:
    push bp
    mov bp,sp
    sub sp,2
    push bx
    push si
    mov ax,[bp+6]
    mov [bp-2],ax
    mov si,[bp+8]
stringloop:
    mov al,[si]
    cmp al,0
    je stringdone
    mov ah,0
    push ax
    push word [bp-2]
    push word [bp+4]
    call drawchar
    mov [bp-2],ax
    inc si
    jmp stringloop
stringdone:
    mov ax,[bp-2]
    pop si
    pop bx
    mov sp,bp
    pop bp
    ret 6

drawnumber:
    push bp
    mov bp,sp
    sub sp,2
    push bx
    push cx
    push dx
    push si
    mov ax,[bp+6]
    mov [bp-2],ax
    mov ax,[bp+10]
    mov cx,0
    mov si,10
numdivide:
    mov dx,0
    div si
    push dx
    inc cx
    cmp ax,0
    jne numdivide
numpad:
    cmp cx,[bp+8]
    jae numprint
    mov ax,0
    push ax
    inc cx
    jmp numpad
numprint:
    pop ax
    add al,'0'
    push ax
    push word [bp-2]
    push word [bp+4]
    call drawchar
    mov [bp-2],ax
    loop numprint
    mov ax,[bp-2]
    pop si
    pop dx
    pop cx
    pop bx
    mov sp,bp
    pop bp
    ret 8

drawcentered:
    push bp
    mov bp,sp
    push bx
    push cx
    push dx
    mov bx,[bp+6]
    mov cx,0
centercount:
    cmp byte [bx],0
    je centercounted
    inc bx
    inc cx
    jmp centercount
centercounted:
    mov ax,cx
    mul word [textscale]
    shl ax,1
    shl ax,1
    mov bx,160
    sub bx,ax
    push word [bp+6]
    push bx
    push word [bp+4]
    call drawstring
    pop dx
    pop cx
    pop bx
    pop bp
    ret 4
