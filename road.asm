; ground, road, bends, bonnet and steering wheel
; the horizon is at row 88 and the dashboard starts at row 166

; drawground
; every row below the horizon gets grass stripes, the road, white edges
; and lane dashes. rowd is the number of rows below the horizon.
; one lane is rowd pixels wide, half the road is rowd * 1.5
; z = 2750 / rowd tells how far away the row is, phase16 makes it move
drawground:
    push ax
    push bx
    push cx
    push dx
    mov ax,[phase16]
    mov al,ah
    mov ah,0
    mov [zoff],ax
    mov word [rowd],1
groundrow:
    mov ax,2750
    mov dx,0
    mov bx,[rowd]
    div bx
    add ax,[zoff]
    mov [rowz],ax
    mov ax,[rowd]
    add ax,88
    mov [rowy],ax
    mov bx,cgrass
    test word [rowz],16
    jz groundstripe
    mov bx,cgrass2
groundstripe:
    push word 0
    push word [rowy]
    push word 320
    push word 1
    push bx
    call drawrect
    mov ax,[camx]
    sub ax,64
    imul word [rowd]
    mov cl,6
    sar ax,cl
    mov bx,160
    sub bx,ax
    mov [rowc],bx
    push word [rowd]
    call curveoff
    add [rowc],ax
    mov ax,[rowd]
    mov dx,ax
    shr dx,1
    add ax,dx
    mov [rowhw],ax
    mov ax,[rowc]
    sub ax,[rowhw]
    push ax
    push word [rowy]
    mov ax,[rowhw]
    shl ax,1
    push ax
    push word 1
    push word croad
    call drawrect
    mov ax,[rowc]
    sub ax,[rowhw]
    push ax
    push word [rowy]
    push word 2
    push word 1
    push word cwhite
    call drawrect
    mov ax,[rowc]
    add ax,[rowhw]
    sub ax,2
    push ax
    push word [rowy]
    push word 2
    push word 1
    push word cwhite
    call drawrect
    test word [rowz],8
    jnz groundnodash
    mov ax,[rowd]
    shr ax,1
    mov [third],ax
    mov ax,[rowd]
    mov cl,5
    shr ax,cl
    inc ax
    mov [dashw],ax
    mov ax,[rowc]
    sub ax,[third]
    push ax
    push word [rowy]
    push word [dashw]
    push word 1
    push word cwhite
    call drawrect
    mov ax,[rowc]
    add ax,[third]
    push ax
    push word [rowy]
    push word [dashw]
    push word 1
    push word cwhite
    call drawrect
groundnodash:
    inc word [rowd]
    cmp word [rowd],77
    ja grounddone
    jmp groundrow
grounddone:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; initcurve
; for a row d the road is 3000 / d - 38 meters away. a bend moves the road
; sideways by about (meters squared) / 512 * bend / 256
; the squares are worked out once and kept in curvet
initcurve:
    push ax
    push bx
    push cx
    push dx
    push di
    mov di,2
    mov bx,1
curveinitloop:
    mov ax,3000
    mov dx,0
    div bx
    sub ax,38
    jge curveinitpos
    mov ax,0
curveinitpos:
    cmp ax,330
    jbe curveinitclamp
    mov ax,330
curveinitclamp:
    mov cl,3
    shr ax,cl
    mul ax
    mov cl,3
    shr ax,cl
    mov [curvet+di],ax
    add di,2
    inc bx
    cmp bx,80
    jbe curveinitloop
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; curveoff (row) : returns the sideways shift of the road in ax
curveoff:
    push bp
    mov bp,sp
    push bx
    push cx
    push dx
    mov bx,[bp+4]
    cmp bx,80
    jbe curveoffok
    mov bx,80
curveoffok:
    shl bx,1
    mov ax,[curvet+bx]
    imul word [curve16]
    mov cl,8
    sar ax,cl
    pop dx
    pop cx
    pop bx
    pop bp
    ret 2

; updatecurve
; every 160 meters of road have their own bend and the road slowly moves to it
; it also scrolls the far buildings
updatecurve:
    push ax
    push bx
    push cx
    push dx
    mov ax,[dist]
    mov dx,0
    mov bx,160
    div bx
    and ax,15
    shl ax,1
    mov bx,ax
    mov ax,[curvetab+bx]
    mov cx,[level]
    shl cx,1
    shl cx,1
    add cx,8
    cmp cx,24
    jbe curvescaleok
    mov cx,24
curvescaleok:
    imul cx
    mov [curvetarget],ax
    mov ax,[speed]
    cmp ax,0
    jge curveabs
    neg ax
curveabs:
    add [curveacc],ax
curveagain:
    cmp word [curveacc],700
    jb curvescroll
    sub word [curveacc],700
    mov ax,[curve16]
    cmp ax,[curvetarget]
    je curveagain
    jl curveup
    dec ax
    jmp curvestore
curveup:
    inc ax
curvestore:
    mov [curve16],ax
    jmp curveagain
curvescroll:
    mov ax,[speed]
    mov cl,4
    sar ax,cl
    imul word [curve16]
    sub [skyfrac],ax
curveskyloop:
    cmp word [skyfrac],8192
    jl curveskyneg
    sub word [skyfrac],8192
    inc word [skyoff]
    jmp curveskyloop
curveskyneg:
    cmp word [skyfrac],-8192
    jg curveskydone
    add word [skyfrac],8192
    dec word [skyoff]
    jmp curveskyloop
curveskydone:
    cmp word [skyoff],320
    jl curveskylow
    sub word [skyoff],320
curveskylow:
    cmp word [skyoff],0
    jge curveend
    add word [skyoff],320
curveend:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; initbonnet
; the edge of the bonnet is a curve. on row 143 + i the half width is the
; square root of 1113 * (i + 1). it is worked out once and kept in bontab
initbonnet:
    push ax
    push bx
    push dx
    push di
    mov di,0
    mov bx,1
bonnetinitloop:
    mov ax,1113
    mul bx
    push ax
    call isqrt
    mov [bontab+di],ax
    add di,2
    inc bx
    cmp bx,23
    jbe bonnetinitloop
    pop di
    pop dx
    pop bx
    pop ax
    ret

drawbonnet:
    push ax
    push bx
    push cx
    push dx
    push di
    mov di,0
bonnetloop:
    mov bx,di
    shr bx,1
    add bx,143
    mov ax,160
    sub ax,[bontab+di]
    mov cx,[bontab+di]
    shl cx,1
    cmp di,4
    jb bonnetdark
    push ax
    push bx
    push cx
    push word 1
    push word corange
    call drawrect
    push ax
    push bx
    push word 3
    push word 1
    push word cdorange
    call drawrect
    mov ax,160
    add ax,[bontab+di]
    sub ax,3
    push ax
    push bx
    push word 3
    push word 1
    push word cdorange
    call drawrect
    jmp bonnetnext
bonnetdark:
    push ax
    push bx
    push cx
    push word 1
    push word cdorange
    call drawrect
bonnetnext:
    add di,2
    cmp di,46
    jb bonnetloop
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; drawwheel
; the ring of the steering wheel, drawn once into the background
; the spoke and the hub are drawn every frame by drawsteer so they can turn
drawwheel:
    push word 298
    push word 186
    push word 46
    push word 38
    push word cwheel
    call drawring
    ret

; drawsteer
; the wheel turns by turnval, from -64 to 64
; turnval / 8 picks an angle (0 to 48 degrees) from the tables in data.asm
drawsteer:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov ax,[turnval]
    mov di,1
    cmp ax,0
    jge steerpos
    neg ax
    mov di,-1
steerpos:
    cmp ax,64
    jbe steerturnok
    mov ax,64
steerturnok:
    mov cl,3
    shr ax,cl
    shl ax,1
    mov [wheelidx],ax
    mov bx,ax
    mov ax,[wheeldy+bx]
    cmp di,0
    jg steerdyok
    neg ax
steerdyok:
    mov dx,ax
    mov cx,[wheeldx+bx]
    mov ax,298
    sub ax,cx
    push ax
    mov ax,186
    sub ax,dx
    push ax
    mov ax,298
    add ax,cx
    push ax
    mov ax,186
    add ax,dx
    push ax
    push word cspoke
    push word 5
    call drawline
    mov si,[wheelidx]
    mov ax,[markdx+si]
    cmp di,0
    jg steermarkok
    neg ax
steermarkok:
    add ax,295
    push ax
    mov ax,183
    sub ax,[markdy+si]
    push ax
    push word 6
    push word 6
    push word corange
    call drawrect
    push word 298
    push word 186
    push word 12
    push word 0
    push word chub
    call drawring
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; initwheel
; the top of the wheel (rows 140 to 165) is covered by the road every frame,
; so the left and right piece of every row are kept in wheeltab
initwheel:
    push ax
    push bx
    push di
    mov di,wheeltab
    mov bx,-46
wheelinitrow:
    mov ax,bx
    imul ax
    mov [dysq],ax
    mov ax,2116
    sub ax,[dysq]
    push ax
    call isqrt
    mov [xo],ax
    mov ax,1444
    cmp [dysq],ax
    jae wheelinitfull
    sub ax,[dysq]
    push ax
    call isqrt
    mov [xi],ax
    mov ax,298
    sub ax,[xo]
    mov [di],ax
    mov ax,[xo]
    sub ax,[xi]
    inc ax
    mov [di+2],ax
    mov ax,298
    add ax,[xi]
    mov [di+4],ax
    mov ax,[di+2]
    mov [di+6],ax
    jmp wheelinitnext
wheelinitfull:
    mov ax,298
    sub ax,[xo]
    mov [di],ax
    mov ax,[xo]
    shl ax,1
    inc ax
    mov [di+2],ax
    mov word [di+4],0
    mov word [di+6],0
wheelinitnext:
    add di,8
    inc bx
    cmp bx,-20
    jl wheelinitrow
    pop di
    pop bx
    pop ax
    ret

drawwheeltop:
    push ax
    push bx
    push di
    mov di,wheeltab
    mov bx,140
wheeltoploop:
    push word [di]
    push bx
    push word [di+2]
    push word 1
    push word cwheel
    call drawrect
    push word [di+4]
    push bx
    push word [di+6]
    push word 1
    push word cwheel
    call drawrect
    add di,8
    inc bx
    cmp bx,165
    jbe wheeltoploop
    pop di
    pop bx
    pop ax
    ret
