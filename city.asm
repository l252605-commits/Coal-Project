drawskyline:
    push ax
    push bx
    push cx
    push dx
    push di
    mov ax,[skyoff]
    sub ax,320
    mov di,0
skylineloop:
    mov bx,di
    and bx,15
    mov bl,[skyline+bx]
    mov bh,0
    mov dx,88
    sub dx,bx
    push ax
    push dx
    push word 20
    push bx
    push word cskyline
    call drawrect
    add ax,20
    inc di
    cmp di,32
    jb skylineloop
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

wallx:
    push bp
    mov bp,sp
    push bx
    push cx
    push dx
    mov bx,[bp+6]
    mov ax,[camx]
    sub ax,64
    imul bx
    mov cl,6
    sar ax,cl
    mov cx,160
    sub cx,ax
    push bx
    call curveoff
    add cx,ax
    mov ax,bx
    mov dx,9
    mul dx
    shr ax,1
    shr ax,1
    cmp word [bp+4],0
    jne wallxright
    sub cx,ax
    jmp wallxout
wallxright:
    add cx,ax
wallxout:
    mov ax,cx
    pop dx
    pop cx
    pop bx
    pop bp
    ret 4

drawbuilding:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si
    mov ax,[bp+6]
    mov [bi],ax
    mov ax,[bp+4]
    mov [bside],ax
    mov ax,[bi]
    mov bx,40503
    mul bx
    cmp word [bside],0
    je buildleft
    add ax,0x2E91
buildleft:
    mov bx,ax
    mov cl,6
    shr bx,cl
    xor ax,bx
    mov [bhash],ax
    and ax,15
    add ax,10
    mov [bh4],ax
    mov ax,[bhash]
    mov cl,4
    shr ax,cl
    and ax,3
    shl ax,1
    mov si,ax
    mov ax,[bldcolors+si]
    mov [bcol],ax
    mov word [bwcol],cwinlite
    test word [bhash],64
    jz buildwincolor
    mov word [bwcol],cwindow
buildwincolor:
    mov ax,[bi]
    mov bx,30
    mul bx
    sub ax,[dist]
    mov [brel1],ax
    add ax,24
    mov [brel2],ax
    cmp ax,-12
    jl builddone
    add ax,[viewoff]
    mov bx,ax
    mov ax,3000
    mov dx,0
    div bx
    mov [bd1],ax
    mov ax,[brel1]
    cmp ax,-12
    jge buildnearok
    mov ax,-12
buildnearok:
    add ax,[viewoff]
    mov bx,ax
    mov ax,3000
    mov dx,0
    div bx
    cmp ax,77
    jbe buildnearrow
    mov ax,77
buildnearrow:
    mov [bd2],ax
    mov ax,[bd1]
    cmp ax,[bd2]
    jbe buildvisible
    jmp builddone
buildvisible:
    mov bx,[bd1]
    dec bx
    push bx
    push word [bside]
    call wallx
    mov [bprev],ax
    mov ax,[bd1]
    mov [bd],ax
buildstrip:
    push word [bd]
    push word [bside]
    call wallx
    mov [bcur],ax
    mov ax,[bcur]
    mov cx,[bprev]
    cmp ax,cx
    jle buildordered
    mov dx,ax
    mov ax,cx
    mov cx,dx
buildordered:
    sub cx,ax
    inc cx
    mov [bsx],ax
    mov [bsw],cx
    mov ax,[bh4]
    mul word [bd]
    shr ax,1
    shr ax,1
    mov [bph],ax
    mov bx,[bd]
    add bx,88
    sub bx,ax
    mov [bsy],bx
    push word [bsx]
    push bx
    push word [bsw]
    push word [bph]
    push word [bcol]
    call drawrect
    cmp word [bd],9
    jb buildnowin
    mov ax,3000
    mov dx,0
    mov bx,[bd]
    div bx
    sub ax,[viewoff]
    add ax,[dist]
    test ax,4
    jnz buildnowin
    mov word [bk],0
buildfloor:
    mov ax,[bk]
    shl ax,1
    shl ax,1
    add ax,3
    mul word [bd]
    shr ax,1
    shr ax,1
    mov bx,[bd]
    add bx,88
    sub bx,ax
    mov dx,[bd]
    shr dx,1
    push word [bsx]
    push bx
    push word [bsw]
    push dx
    push word [bwcol]
    call drawrect
    inc word [bk]
    mov ax,[bh4]
    shr ax,1
    shr ax,1
    cmp [bk],ax
    jb buildfloor
buildnowin:
    mov ax,[bcur]
    mov [bprev],ax
    inc word [bd]
    mov ax,[bd]
    cmp ax,[bd2]
    ja buildedge
    jmp buildstrip
buildedge:
    push word [bcur]
    push word [bsy]
    push word 1
    push word [bph]
    push word cdash
    call drawrect
builddone:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 4

drawside:
    push bp
    mov bp,sp
    push ax
    push bx
    push dx
    mov ax,[dist]
    mov dx,0
    mov bx,30
    div bx
    mov [bimin],ax
    add ax,11
    mov [bi],ax
sidenext:
    push word [bi]
    push word [bp+4]
    call drawbuilding
    mov ax,[bi]
    cmp ax,[bimin]
    je sidedone
    dec word [bi]
    jmp sidenext
sidedone:
    pop dx
    pop bx
    pop ax
    pop bp
    ret 2

drawcity:
    push word 0
    call drawside
    push word 1
    call drawside
    ret
