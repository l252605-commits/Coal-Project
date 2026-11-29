
random:
    push bx
    push dx
    mov ax,[seed]
    mov bx,25173
    mul bx
    add ax,13849
    mov [seed],ax
    mov al,ah
    mov ah,0
    mov dx,0
    mov bx,3
    div bx
    mov ax,dx
    pop dx
    pop bx
    ret

updategallon:
    push ax
    push cx
    dec word [gtimer]
    jnz gallonmove
    mov word [gtimer],gaptime
    call random
    mov [glane],ax
    mov ax,[dist]
    add ax,180
    mov [gpos],ax
    mov byte [gactive],1
gallonmove:
    cmp byte [gactive],0
    je gallonmsg
    mov ax,[gpos]
    sub ax,[dist]
    cmp ax,-8
    jl gallongone
    cmp ax,-3
    jl gallonmsg
    cmp ax,2
    jg gallonmsg
    mov ax,[glane]
    mov cl,6
    shl ax,cl
    sub ax,[camx]
    cmp ax,0
    jge gallonabs
    neg ax
gallonabs:
    cmp ax,44
    jge gallonmsg
    mov ax,[fuel]
    add ax,20
    cmp ax,60
    jbe gallonfuelok
    mov ax,60
gallonfuelok:
    mov [fuel],ax
    mov byte [gactive],0
    mov word [gmsg],40
    push word 1808
    push word 10
    call playtone
    jmp gallonmsg
gallongone:
    mov byte [gactive],0
gallonmsg:
    cmp word [gmsg],0
    je gallondone
    dec word [gmsg]
gallondone:
    pop cx
    pop ax
    ret

drawgallon:
    push ax
    push bx
    push cx
    push dx
    cmp byte [gactive],0
    je gdrawdone
    mov bx,[gpos]
    sub bx,[dist]
    cmp bx,-10
    jl gdrawdone
    cmp bx,450
    jg gdrawdone
    add bx,[viewoff]
    mov ax,3000
    mov dx,0
    div bx
    mov [cd],ax
    mov bx,3
    mul bx
    mov cl,3
    shr ax,cl
    cmp ax,4
    jae gdrawwok
    mov ax,4
gdrawwok:
    mov [gw],ax
    mov bx,ax
    shr bx,1
    shr bx,1
    add ax,bx
    mov [gh],ax
    mov ax,[glane]
    mov cl,6
    shl ax,cl
    sub ax,[camx]
    imul word [cd]
    mov cl,6
    sar ax,cl
    add ax,160
    push ax
    push word [cd]
    call curveoff
    pop bx
    add ax,bx
    mov bx,[gw]
    shr bx,1
    sub ax,bx
    mov [gx],ax
    mov ax,[cd]
    add ax,88
    sub ax,[gh]
    mov [gy],ax
    test word [ticks],8
    jz gdrawnoglow
    mov ax,[gx]
    sub ax,2
    push ax
    mov ax,[gy]
    sub ax,2
    push ax
    mov ax,[gw]
    add ax,4
    push ax
    mov ax,[gh]
    add ax,4
    push ax
    push word cyellow
    call drawrect
gdrawnoglow:
    push word [gx]
    push word [gy]
    push word [gw]
    push word [gh]
    push word cred
    call drawrect
    mov dx,[gh]
    shr dx,1
    shr dx,1
    cmp dx,1
    jae gdrawlabelok
    mov dx,1
gdrawlabelok:
    mov bx,[gh]
    shr bx,1
    add bx,[gy]
    mov ax,dx
    shr ax,1
    sub bx,ax
    mov ax,[gw]
    shr ax,1
    shr ax,1
    shr ax,1
    mov cx,[gw]
    sub cx,ax
    sub cx,ax
    add ax,[gx]
    push ax
    push bx
    push cx
    push dx
    push word cwhite
    call drawrect
    mov dx,[gh]
    shr dx,1
    shr dx,1
    shr dx,1
    cmp dx,1
    jae gdrawtopok
    mov dx,1
gdrawtopok:
    mov bx,[gy]
    sub bx,dx
    mov cx,[gw]
    shr cx,1
    shr cx,1
    cmp cx,1
    jae gdrawcapok
    mov cx,1
gdrawcapok:
    mov ax,[gw]
    shr ax,1
    shr ax,1
    shr ax,1
    add ax,[gx]
    push ax
    push bx
    push cx
    push dx
    push word cyellow
    call drawrect
    mov ax,[gx]
    add ax,[gw]
    sub ax,cx
    push ax
    push bx
    push cx
    push dx
    push word cdgray
    call drawrect
gdrawdone:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
