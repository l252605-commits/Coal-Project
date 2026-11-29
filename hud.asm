
drawarrow:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push di
    mov di,-5
arrowrow:
    mov ax,di
    cmp ax,0
    jge arrowabs
    neg ax
arrowabs:
    mov cx,6
    sub cx,ax
    mov ax,[bp+8]
    cmp word [bp+6],0
    jg arrowhead
    sub ax,cx
arrowhead:
    push ax
    mov ax,182
    add ax,di
    push ax
    push cx
    push word 1
    push word [bp+4]
    call drawrect
    inc di
    cmp di,5
    jle arrowrow
    mov ax,[bp+8]
    cmp word [bp+6],0
    jl arrowtail
    sub ax,7
arrowtail:
    push ax
    push word 180
    push word 7
    push word 5
    push word [bp+4]
    call drawrect
    pop di
    pop cx
    pop bx
    pop ax
    pop bp
    ret 6

drawhudstatic:
    push ax
    push word 97
    push word 169
    push word 60
    push word 30
    push word cwhite
    call drawrect
    push word 99
    push word 171
    push word 56
    push word 26
    push word cblack
    call drawrect
    mov word [textscale],1
    mov word [textcolor],clgray
    push word strkmh
    push word 111
    push word 190
    call drawstring
    push word strfuel
    push word 172
    push word 168
    call drawstring
    push word 172
    push word 177
    push word 62
    push word 12
    push word cwhite
    call drawrect
    push word 173
    push word 178
    push word 60
    push word 10
    push word cblack
    call drawrect
    push word strE
    push word 173
    push word 191
    call drawstring
    push word strF
    push word 226
    push word 191
    call drawstring
    push word strview
    push word 6
    push word 174
    call drawstring
    push word stresc
    push word 6
    push word 186
    call drawstring
    push word 88
    push word -1
    push word cdimarrow
    call drawarrow
    push word 246
    push word 1
    push word cdimarrow
    call drawarrow
    pop ax
    ret

; drawtophud
; the top left of the screen different for highway and parking
drawtophud:
    push ax
    push bx
    cmp byte [scene],2
    jne tophighway
    push word 38
    push word 2
    push word 90
    push word 14
    push word cdash
    call drawrect
    push word 134
    push word 2
    push word 148
    push word 14
    push word cdash
    call drawrect
    mov word [textscale],1
    mov word [textcolor],cyellow
    push word strscore
    push word 42
    push word 5
    call drawstring
    mov bx,ax
    push word [score]
    push word 1
    push bx
    push word 5
    call drawnumber
    mov word [textcolor],cwhite
    push word strparking
    push word 142
    push word 5
    call drawstring
    jmp tophuddone
tophighway:
    push word 38
    push word 2
    push word 178
    push word 24
    push word cdash
    call drawrect
    mov word [textscale],1
    mov word [textcolor],cwhite
    push word strdist
    push word 42
    push word 4
    call drawstring
    mov bx,ax
    push word [dist]
    push word 1
    push bx
    push word 4
    call drawnumber
    mov bx,ax
    push word strof
    push bx
    push word 4
    call drawstring
    mov bx,ax
    push word [goal]
    push word 1
    push bx
    push word 4
    call drawnumber
    mov bx,ax
    push word strm
    push bx
    push word 4
    call drawstring
    push word 222
    push word 2
    push word 96
    push word 14
    push word cdash
    call drawrect
    push word strlevel
    push word 234
    push word 5
    call drawstring
    mov bx,ax
    push word [level]
    push word 1
    push bx
    push word 5
    call drawnumber
    mov word [textcolor],cyellow
    push word strscore
    push word 42
    push word 15
    call drawstring
    mov bx,ax
    push word [score]
    push word 1
    push bx
    push word 15
    call drawnumber
tophuddone:
    pop bx
    pop ax
    ret

drawhuddynamic:
    push ax
    push bx
    push cx
    push dx
    mov word [textscale],1
    push word 1
    push word 2
    push word 36
    push word 12
    push word cdash
    call drawrect
    mov word [textcolor],cwhite
    push word strtime
    push word 3
    push word 4
    call drawstring
    push word 7
    push word 15
    push word 9
    push word 122
    push word cwhite
    call drawrect
    push word 8
    push word 16
    push word 7
    push word 120
    push word cblack
    call drawrect
    mov ax,[timeleft]
    mov dx,0
    mov bx,18
    div bx
    cmp ax,120
    jbe hudtimeok
    mov ax,120
hudtimeok:
    mov bx,136
    sub bx,ax
    push word 8
    push bx
    push word 7
    push ax
    push word cred
    call drawrect
    call drawtophud
    mov ax,[speed]
    cmp ax,0
    jge hudspeedpos
    neg ax
hudspeedpos:
    mov cl,4
    shr ax,cl
    mov word [textscale],2
    mov word [textcolor],cyellow
    push ax
    push word 3
    push word 104
    push word 172
    call drawnumber
    mov word [textscale],1
    mov ax,[fuel]
    mov bx,cgreen
    cmp ax,15
    jae hudfuelcolor
    mov bx,cred
hudfuelcolor:
    push word 173
    push word 178
    push ax
    push word 10
    push bx
    call drawrect
    cmp word [indtick],0
    je hudnoind
    test word [ticks],4
    jnz hudnoind
    mov ax,88
    mov bx,-1
    cmp word [inddir],0
    jl hudindgo
    mov ax,246
    mov bx,1
hudindgo:
    push ax
    push bx
    push word cgreen
    call drawarrow
hudnoind:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; drawmessages
; crash text fuel messages help text at the start and the end of level box
drawmessages:
    push ax
    push bx
    push cx
    push dx
    cmp byte [state],0
    jne msgnocrash
    cmp word [crashtimer],0
    je msgnocrash
    mov word [textscale],2
    mov word [textcolor],cred
    push word strcrash
    push word 36
    call drawcentered
msgnocrash:
    cmp word [gmsg],0
    je msgnogot
    mov word [textscale],2
    mov word [textcolor],cgreen
    push word strfuelplus
    push word 56
    call drawcentered
msgnogot:
    cmp word [fuel],15
    jae msgnolow
    test word [ticks],8
    jz msgnolow
    mov word [textscale],1
    mov word [textcolor],cred
    push word strlowfuel
    push word 28
    call drawcentered
msgnolow:
    cmp byte [state],0
    jne msgnohelp
    cmp byte [showhelp],1
    jne msgnohelp
    mov ax,46
    cmp byte [scene],2
    jne msghelpbox
    mov ax,58
msghelpbox:
    push word 16
    push word 50
    push word 288
    push ax
    push word cdash
    call drawrect
    mov word [textscale],1
    mov word [textcolor],cwhite
    push word strhelp1
    push word 56
    call drawcentered
    mov bx,strhelp2
    cmp byte [scene],2
    jne msghelp2
    mov bx,strphelp2
msghelp2:
    push bx
    push word 68
    call drawcentered
    mov word [textcolor],cyellow
    mov bx,strhelp3
    cmp byte [scene],2
    jne msghelp3
    mov bx,strphelp3
msghelp3:
    push bx
    push word 82
    call drawcentered
    cmp byte [scene],2
    jne msgnohelp
    push word strhelp3
    push word 94
    call drawcentered
msgnohelp:
    cmp byte [state],0
    je msgdone
    push word 36
    push word 44
    push word 248
    push word 70
    push word cwhite
    call drawrect
    push word 38
    push word 46
    push word 244
    push word 66
    push word cblack
    call drawrect
    mov word [textscale],2
    mov word [textcolor],cred
    mov bx,strtimeup
    cmp byte [state],2
    je msgtitle
    mov bx,strnofuel
    cmp byte [state],3
    je msgtitle
    mov bx,strcrashed
    cmp byte [state],4
    je msgtitle
    mov bx,strwin
    cmp byte [scene],2
    jne msgwintitle
    mov bx,strparked
msgwintitle:
    mov word [textcolor],cgreen
msgtitle:
    push bx
    push word 54
    call drawcentered
    mov word [textscale],1
    cmp byte [state],1
    jne msgoverlines
    cmp byte [scene],2
    je msgoverlines
    cmp byte [classic],1
    je msgoverlines
    mov word [textcolor],cyellow
    push word strbonus
    push word 104
    push word 78
    call drawstring
    mov bx,ax
    push word [bonus]
    push word 1
    push bx
    push word 78
    call drawnumber
    mov word [textcolor],cwhite
    push word strnext
    push word 72
    push word 96
    call drawstring
    mov bx,ax
    mov ax,[level]
    inc ax
    push ax
    push word 1
    push bx
    push word 96
    call drawnumber
    jmp msgdone
msgoverlines:
    mov word [textcolor],cyellow
    push word strscore
    push word 112
    push word 78
    call drawstring
    mov bx,ax
    push word [score]
    push word 1
    push bx
    push word 78
    call drawnumber
    mov word [textcolor],cwhite
    push word strrestart
    push word 96
    call drawcentered
msgdone:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
