; pc speaker

; playtone (timer divisor, ticks) : divisor = 1193182 / frequency
playtone:
    push bp
    mov bp,sp
    push ax
    mov al,0xB6
    out 0x43,al
    mov ax,[bp+6]
    out 0x42,al
    mov al,ah
    out 0x42,al
    in al,0x61
    or al,3
    out 0x61,al
    mov ax,[bp+4]
    mov [soundticks],ax
    pop ax
    pop bp
    ret 4

soundoff:
    push ax
    in al,0x61
    and al,0xFC
    out 0x61,al
    pop ax
    ret

; called once every game tick
soundtick:
    cmp word [soundticks],0
    je soundtickdone
    dec word [soundticks]
    jnz soundtickdone
    call soundoff
soundtickdone:
    ret
