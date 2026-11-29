; basic drawing routines
; all of them draw into the segment saved in drawseg

setpalette:
    push ax
    push cx
    push dx
    push si
    mov dx,0x3C8
    mov al,0
    out dx,al
    inc dx
    mov si,palette
    mov cx,87
palloop:
    lodsb
    out dx,al
    loop palloop
    pop si
    pop dx
    pop cx
    pop ax
    ret

; setgroundpalette (mode) : 0 city sidewalk colors, 1 classic grass colors
setgroundpalette:
    push bp
    mov bp,sp
    push ax
    push cx
    push dx
    push si
    mov si,citypal
    cmp word [bp+4],0
    je groundpalgo
    mov si,grasspal
groundpalgo:
    mov dx,0x3C8
    mov al,2
    out dx,al
    inc dx
    mov cx,3
groundpalfirst:
    lodsb
    out dx,al
    loop groundpalfirst
    dec dx
    mov al,18
    out dx,al
    inc dx
    mov cx,3
groundpalsecond:
    lodsb
    out dx,al
    loop groundpalsecond
    pop si
    pop dx
    pop cx
    pop ax
    pop bp
    ret 2

; drawrect (x, y, width, height, color)
; the rectangle is cut at the edges of the screen
drawrect:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    mov ax,[drawseg]
    mov es,ax
    mov ax,[bp+12]
    mov bx,[bp+10]
    mov cx,[bp+8]
    mov dx,[bp+6]
    cmp ax,0
    jge rectleftok
    add cx,ax
    mov ax,0
rectleftok:
    cmp bx,0
    jge recttopok
    add dx,bx
    mov bx,0
recttopok:
    mov di,ax
    add di,cx
    cmp di,320
    jle rectrightok
    mov cx,320
    sub cx,ax
rectrightok:
    mov di,bx
    add di,dx
    cmp di,200
    jle rectbottomok
    mov dx,200
    sub dx,bx
rectbottomok:
    cmp cx,0
    jle rectdone
    cmp dx,0
    jle rectdone
    mov di,ax
    mov ax,bx
    push dx
    mov bx,320
    mul bx
    pop dx
    add di,ax
    mov ax,[bp+4]
rectrow:
    push cx
    push di
    rep stosb
    pop di
    add di,320
    pop cx
    dec dx
    jnz rectrow
rectdone:
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 10

; isqrt (number) : returns the square root in ax
isqrt:
    push bp
    mov bp,sp
    push bx
    push cx
    push dx
    mov cx,[bp+4]
    mov bx,0
isqrttry:
    mov ax,bx
    inc ax
    mul ax
    cmp ax,cx
    ja isqrtfound
    inc bx
    jmp isqrttry
isqrtfound:
    mov ax,bx
    pop dx
    pop cx
    pop bx
    pop bp
    ret 2

; drawring (center x, center y, outer radius, inner radius, color)
; an inner radius of 0 gives a filled circle
drawring:
    push bp
    mov bp,sp
    sub sp,8
    push ax
    push bx
    push cx
    push dx
    mov ax,[bp+8]
    neg ax
    mov [bp-2],ax
ringrow:
    mov ax,[bp-2]
    imul ax
    mov [bp-4],ax
    mov ax,[bp+8]
    mul ax
    sub ax,[bp-4]
    push ax
    call isqrt
    mov [bp-6],ax
    mov ax,[bp+6]
    mul ax
    cmp [bp-4],ax
    jae ringfull
    sub ax,[bp-4]
    push ax
    call isqrt
    mov [bp-8],ax
    mov ax,[bp+12]
    sub ax,[bp-6]
    push ax
    mov ax,[bp+10]
    add ax,[bp-2]
    push ax
    mov ax,[bp-6]
    sub ax,[bp-8]
    inc ax
    push ax
    push word 1
    push word [bp+4]
    call drawrect
    mov ax,[bp+12]
    add ax,[bp-8]
    push ax
    mov ax,[bp+10]
    add ax,[bp-2]
    push ax
    mov ax,[bp-6]
    sub ax,[bp-8]
    inc ax
    push ax
    push word 1
    push word [bp+4]
    call drawrect
    jmp ringnext
ringfull:
    mov ax,[bp+12]
    sub ax,[bp-6]
    push ax
    mov ax,[bp+10]
    add ax,[bp-2]
    push ax
    mov ax,[bp-6]
    shl ax,1
    inc ax
    push ax
    push word 1
    push word [bp+4]
    call drawrect
ringnext:
    inc word [bp-2]
    mov ax,[bp-2]
    cmp ax,[bp+8]
    jg ringend
    jmp ringrow
ringend:
    pop dx
    pop cx
    pop bx
    pop ax
    mov sp,bp
    pop bp
    ret 10

; drawline (x1, y1, x2, y2, color, thickness)
; Bresenham line, every point is a small square
drawline:
    push bp
    mov bp,sp
    sub sp,14
    push ax
    push bx
    mov ax,[bp+14]
    mov [bp-2],ax
    mov ax,[bp+12]
    mov [bp-4],ax
    mov ax,[bp+10]
    sub ax,[bp+14]
    mov word [bp-10],1
    jge linexok
    neg ax
    mov word [bp-10],-1
linexok:
    mov [bp-6],ax
    mov ax,[bp+8]
    sub ax,[bp+12]
    mov word [bp-12],1
    jge lineyok
    neg ax
    mov word [bp-12],-1
lineyok:
    neg ax
    mov [bp-8],ax
    add ax,[bp-6]
    mov [bp-14],ax
lineplot:
    mov bx,[bp+4]
    shr bx,1
    mov ax,[bp-2]
    sub ax,bx
    push ax
    mov ax,[bp-4]
    sub ax,bx
    push ax
    push word [bp+4]
    push word [bp+4]
    push word [bp+6]
    call drawrect
    mov ax,[bp-2]
    cmp ax,[bp+10]
    jne linestep
    mov ax,[bp-4]
    cmp ax,[bp+8]
    je linedone
linestep:
    mov ax,[bp-14]
    shl ax,1
    mov bx,ax
    cmp bx,[bp-8]
    jl linenox
    mov ax,[bp-14]
    add ax,[bp-8]
    mov [bp-14],ax
    mov ax,[bp-2]
    add ax,[bp-10]
    mov [bp-2],ax
linenox:
    cmp bx,[bp-6]
    jg lineplot
    mov ax,[bp-14]
    add ax,[bp-6]
    mov [bp-14],ax
    mov ax,[bp-4]
    add ax,[bp-12]
    mov [bp-4],ax
    jmp lineplot
linedone:
    pop bx
    pop ax
    mov sp,bp
    pop bp
    ret 12
