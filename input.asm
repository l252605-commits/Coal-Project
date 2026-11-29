
keyhandler:
    push ax
    push bx
    push ds
    mov ax,cs
    mov ds,ax
    in al,0x60
    cmp al,0xE0
    je keydone
    mov bl,al
    and bl,0x7F
    mov bh,0
    test al,0x80
    jnz keyrelease
    mov byte [keys+bx],1
    mov byte [latch+bx],1
    jmp keydone
keyrelease:
    mov byte [keys+bx],0
keydone:
    in al,0x61
    mov ah,al
    or al,0x80
    out 0x61,al
    mov al,ah
    out 0x61,al
    mov al,0x20
    out 0x20,al
    pop ds
    pop bx
    pop ax
    iret

; the timer handler counts game ticks 35 times a second
timerhandler:
    push ax
    push ds
    mov ax,cs
    mov ds,ax
    inc word [ticks]
    mov al,0x20
    out 0x20,al
    pop ds
    pop ax
    iret

installhooks:
    push ax
    push bx
    push dx
    push es
    mov ax,0x3509
    int 0x21
    mov [oldkeyoff],bx
    mov [oldkeyseg],es
    mov ax,0x3508
    int 0x21
    mov [oldtimeroff],bx
    mov [oldtimerseg],es
    mov dx,keyhandler
    mov ax,0x2509
    int 0x21
    mov dx,timerhandler
    mov ax,0x2508
    int 0x21
    cli
    mov al,0x36
    out 0x43,al
    mov al,0x2B
    out 0x40,al
    mov al,0x85
    out 0x40,al
    sti
    pop es
    pop dx
    pop bx
    pop ax
    ret

; must run before the program ends or dosbox will hang
removehooks:
    push ax
    push dx
    push ds
    cli
    mov al,0x36
    out 0x43,al
    mov al,0
    out 0x40,al
    out 0x40,al
    sti
    mov dx,[oldtimeroff]
    mov ax,[oldtimerseg]
    mov ds,ax
    mov ax,0x2508
    int 0x21
    pop ds
    push ds
    mov dx,[oldkeyoff]
    mov ax,[oldkeyseg]
    mov ds,ax
    mov ax,0x2509
    int 0x21
    pop ds
    pop dx
    pop ax
    ret
