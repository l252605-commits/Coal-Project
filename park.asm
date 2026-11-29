
initpark:
    mov byte [scene],2
    mov byte [state],0
    mov word [speed],0
    mov word [ppos],0
    mov word [pacc],0
    mov word [latacc],0
    mov word [camx],100
    mov word [score],0
    mov word [fuel],60
    mov word [fuelacc],0
    mov word [timeleft],3150
    mov word [crashtimer],0
    mov word [hitcool],0
    mov word [turnval],0
    mov word [indtick],0
    mov word [gmsg],0
    mov word [curve16],0
    mov word [beepcnt],0
    mov byte [touching],0
    mov byte [prevleft],0
    mov byte [prevright],0
    mov byte [showhelp],1
    call clearlatch
    ret

parkcollide:
    push bx
    push si
    mov si,0
collideloop:
    mov ax,[objz+si]
    cmp [ppos],ax
    jbe collidenext
    mov bx,[ppos]
    sub bx,64
    add ax,[objlen+si]
    cmp bx,ax
    jge collidenext
    mov ax,[objx+si]
    sub ax,[camx]
    cmp ax,0
    jge collideabs
    neg ax
collideabs:
    mov bx,44
    cmp word [objkind+si],0
    je collidelimit
    mov bx,28
collidelimit:
    cmp ax,bx
    jge collidenext
    mov ax,1
    jmp collidedone
collidenext:
    add si,2
    cmp si,10
    jb collideloop
    mov ax,0
collidedone:
    pop si
    pop bx
    ret

; sensorcalc
; sensordist = gap to the nearest object in 1/16 meter
; the gap is the larger of the gap in front and the gap at the side
sensorcalc:
    push ax
    push bx
    push cx
    push dx
    push si
    mov word [sensordist],255
    mov si,0
sensorloop:
    mov ax,[objz+si]
    mov bx,[ppos]
    cmp bx,ax
    ja sensornotahead
    sub ax,bx
    jmp sensorgzdone
sensornotahead:
    mov ax,bx
    sub ax,64
    mov dx,[objz+si]
    add dx,[objlen+si]
    sub ax,dx
    jge sensorgzdone
    mov ax,0
sensorgzdone:
    mov [gapz],ax
    mov ax,[objx+si]
    sub ax,[camx]
    cmp ax,0
    jge sensorabs
    neg ax
sensorabs:
    mov bx,44
    cmp word [objkind+si],0
    je sensorlimit
    mov bx,28
sensorlimit:
    sub ax,bx
    jge sensorgxok
    mov ax,0
sensorgxok:
    mov dx,7
    mul dx
    mov cl,3
    shr ax,cl
    cmp ax,[gapz]
    jae sensormaxok
    mov ax,[gapz]
sensormaxok:
    cmp ax,[sensordist]
    jae sensornext
    mov [sensordist],ax
sensornext:
    add si,2
    cmp si,10
    jb sensorloop
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; parkupdate
; runs once every game tick in the parking level
parkupdate:
    push ax
    push bx
    push cx
    push dx
    call soundtick
    cmp byte [state],0
    je parkplaying
    call overkeys
    jmp parkexit
parkplaying:
    call checkviewkey
    mov al,[keys+0x4B]
    mov ah,[prevleft]
    mov [prevleft],al
    cmp al,1
    jne parknoleft
    cmp ah,0
    jne parknoleft
    mov word [indtick],45
    mov word [inddir],-1
parknoleft:
    mov al,[keys+0x4D]
    mov ah,[prevright]
    mov [prevright],al
    cmp al,1
    jne parknoright
    cmp ah,0
    jne parknoright
    mov word [indtick],45
    mov word [inddir],1
parknoright:
    mov ax,[speed]
    cmp byte [keys+0x39],1
    je parkbrake
    cmp byte [keys+0x48],1
    je parkgas
    cmp byte [keys+0x50],1
    je parkdown
    jmp parkcoast
parkbrake:
    cmp ax,0
    jg parkbrakefwd
    jl parkbrakerev
    jmp parkspeeddone
parkbrakefwd:
    sub ax,16
    jge parkspeeddone
    mov ax,0
    jmp parkspeeddone
parkbrakerev:
    add ax,16
    jle parkspeeddone
    mov ax,0
    jmp parkspeeddone
parkgas:
    cmp word [fuel],0
    je parkcoast
    add ax,5
    cmp ax,384
    jle parkspeeddone
    mov ax,384
    jmp parkspeeddone
parkdown:
    cmp ax,0
    jg parkcoast
    sub ax,5
    cmp ax,-160
    jge parkspeeddone
    mov ax,-160
    jmp parkspeeddone
parkcoast:
    cmp ax,0
    jg parkcoastfwd
    jl parkcoastrev
    jmp parkspeeddone
parkcoastfwd:
    sub ax,6
    jge parkspeeddone
    mov ax,0
    jmp parkspeeddone
parkcoastrev:
    add ax,8
    jle parkspeeddone
    mov ax,0
parkspeeddone:
    mov [speed],ax
    cmp ax,0
    je parknohelpoff
    mov byte [showhelp],0
parknohelpoff:
    mov ax,[pacc]
    add ax,[speed]
parkforward:
    cmp ax,128
    jl parkbackward
    sub ax,128
    inc word [ppos]
    jmp parkforward
parkbackward:
    cmp ax,-128
    jg parkposdone
    add ax,128
    cmp word [ppos],0
    je parkatstart
    dec word [ppos]
    jmp parkbackward
parkatstart:
    mov word [speed],0
    mov ax,0
parkposdone:
    mov [pacc],ax
    mov bx,0
    cmp byte [keys+0x4B],1
    jne parknosl
    dec bx
parknosl:
    cmp byte [keys+0x4D],1
    jne parknosr
    inc bx
parknosr:
    cmp bx,0
    je parksteerdone
    mov ax,[speed]
    cmp ax,0
    je parksteerdone
    jge parksabs
    neg ax
parksabs:
    add [latacc],ax
parklat:
    cmp word [latacc],128
    jb parksteerdone
    sub word [latacc],128
    add [camx],bx
    jmp parklat
parksteerdone:
    cmp word [camx],-86
    jge parklowok
    mov word [camx],-86
parklowok:
    cmp word [camx],214
    jle parkhighok
    mov word [camx],214
parkhighok:
    mov ax,bx
    mov cl,6
    shl ax,cl
    mov dx,[turnval]
    cmp dx,ax
    je parkwheeldone
    jl parkwheelup
    sub dx,8
    cmp dx,ax
    jge parkwheelstore
    mov dx,ax
    jmp parkwheelstore
parkwheelup:
    add dx,8
    cmp dx,ax
    jle parkwheelstore
    mov dx,ax
parkwheelstore:
    mov [turnval],dx
parkwheeldone:
    call parkcollide
    mov bl,[touching]
    mov [touching],al
    cmp al,1
    jne parknotouch
    cmp word [speed],0
    jle parknopush
    mov word [speed],0
parknopush:
    cmp bl,1
    je parknotouch
    call docrash
parknotouch:
    mov ax,[speed]
    cmp ax,0
    jge parkabs1
    neg ax
parkabs1:
    add ax,60
    add ax,[fuelacc]
    cmp ax,34000
    jb parkfuelstore
    sub ax,34000
    cmp word [fuel],0
    je parkfuelstore
    dec word [fuel]
parkfuelstore:
    mov [fuelacc],ax
    cmp word [timeleft],0
    je parktimedone
    dec word [timeleft]
parktimedone:
    cmp word [crashtimer],0
    je parknocrashtimer
    dec word [crashtimer]
parknocrashtimer:
    cmp word [indtick],0
    je parknoindtick
    dec word [indtick]
parknoindtick:
    call sensorcalc
    mov ax,[sensordist]
    cmp ax,48
    jae parknobeep
    mov bx,14
    cmp ax,32
    jae parkinterval
    mov bx,8
    cmp ax,16
    jae parkinterval
    mov bx,4
parkinterval:
    dec word [beepcnt]
    jns parknobeep
    mov [beepcnt],bx
    push word 1193
    push word 1
    call playtone
parknobeep:
    cmp byte [state],0
    jne parkexit
    cmp byte [touching],0
    jne parknotparked
    cmp word [speed],0
    jne parknotparked
    cmp word [ppos],688
    jb parknotparked
    cmp word [ppos],752
    ja parknotparked
    mov ax,[camx]
    sub ax,64
    cmp ax,0
    jge parkcabs
    neg ax
parkcabs:
    cmp ax,23
    ja parknotparked
    mov byte [state],1
    mov ax,[timeleft]
    mov dx,0
    mov bx,35
    div bx
    mov bx,10
    mul bx
    add ax,500
    add [score],ax
    push word 1356
    push word 15
    call playtone
    jmp parkexit
parknotparked:
    cmp byte [classic],1
    jne parknolimit
    cmp word [timeleft],0
    jne parknolimit
    mov byte [state],2
    push word 5965
    push word 20
    call playtone
    jmp parkexit
parknolimit:
    cmp word [fuel],0
    jne parkexit
    cmp byte [classic],1
    je parknofuel
    cmp word [speed],0
    jne parkexit
parknofuel:
    mov byte [state],3
    push word 5965
    push word 20
    call playtone
parkexit:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; drawhedge
; green hedge behind the parking lot
drawhedge:
    push ax
    push bx
    push cx
    push dx
    push di
    mov di,0
    mov ax,0
hedgeloop:
    mov bx,di
    mov bl,[skyline+bx]
    mov bh,0
    shr bx,1
    shr bx,1
    add bx,9
    mov dx,89
    sub dx,bx
    push ax
    push dx
    push word 20
    push bx
    push word chedge
    call drawrect
    add ax,20
    inc di
    cmp di,16
    jb hedgeloop
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; drawbay
; the green bay with white lines and the letter P
drawbay:
    push ax
    push bx
    push cx
    push dx
    mov ax,bayz1
    sub ax,[ppos]
    cmp ax,-100
    jge bayfarok
    jmp baydone
bayfarok:
    add ax,[viewoff16]
    mov bx,ax
    mov ax,48000
    mov dx,0
    div bx
    mov [bd1],ax
    mov ax,bayz0
    sub ax,[ppos]
    cmp ax,-100
    jge baynearok
    mov ax,-100
baynearok:
    add ax,[viewoff16]
    mov bx,ax
    mov ax,48000
    mov dx,0
    div bx
    cmp ax,77
    jbe baynearrow
    mov ax,77
baynearrow:
    mov [bd2],ax
    mov ax,[bd1]
    cmp ax,[bd2]
    jbe bayrows
    jmp baydone
bayrows:
    mov ax,[bd1]
    mov [bd],ax
bayrowloop:
    mov ax,[camx]
    sub ax,64
    imul word [bd]
    mov cl,6
    sar ax,cl
    mov bx,160
    sub bx,ax
    mov [bcur],bx
    mov ax,45
    mul word [bd]
    mov cl,6
    shr ax,cl
    mov [bprev],ax
    mov bx,[bd]
    add bx,88
    mov ax,[bcur]
    sub ax,[bprev]
    push ax
    push bx
    mov ax,[bprev]
    shl ax,1
    push ax
    push word 1
    push word cbay
    call drawrect
    mov ax,[bd]
    mov cl,5
    shr ax,cl
    inc ax
    mov cx,ax
    mov ax,[bcur]
    sub ax,[bprev]
    push ax
    push bx
    push cx
    push word 1
    push word cwhite
    call drawrect
    mov ax,[bcur]
    add ax,[bprev]
    sub ax,cx
    push ax
    push bx
    push cx
    push word 1
    push word cwhite
    call drawrect
    mov ax,[bd]
    cmp ax,[bd1]
    je bayline
    cmp ax,[bd2]
    jne baynoline
bayline:
    mov ax,[bcur]
    sub ax,[bprev]
    push ax
    push bx
    mov ax,[bprev]
    shl ax,1
    push ax
    push word 1
    push word cwhite
    call drawrect
baynoline:
    inc word [bd]
    mov ax,[bd]
    cmp ax,[bd2]
    ja bayletter
    jmp bayrowloop
bayletter:
    mov ax,[bd1]
    add ax,[bd2]
    shr ax,1
    mov [bd],ax
    cmp ax,12
    jb baydone
    mov cl,5
    shr ax,cl
    inc ax
    mov [textscale],ax
    mov cl,2
    shl ax,cl
    mov [gx],ax
    mov ax,[camx]
    sub ax,64
    imul word [bd]
    mov cl,6
    sar ax,cl
    mov dx,160
    sub dx,ax
    sub dx,[gx]
    cmp dx,0
    jl baydone
    cmp dx,300
    jg baydone
    mov ax,[bd]
    add ax,88
    sub ax,[gx]
    mov word [textcolor],cwhite
    push word 'P'
    push dx
    push ax
    call drawchar
    mov word [textscale],1
baydone:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; drawcone (rows below the horizon, center x)
; a cone made of three steps, orange, white, orange
drawcone:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    mov ax,[bp+6]
    mov bx,3
    mul bx
    mov cl,4
    shr ax,cl
    cmp ax,3
    jae conewidthok
    mov ax,3
conewidthok:
    mov [gw],ax
    shr ax,1
    cmp ax,1
    jae coneheightok
    mov ax,1
coneheightok:
    mov [gh],ax
    mov ax,[bp+6]
    add ax,88
    mov [gy],ax
    mov ax,[bp+4]
    mov bx,[gw]
    shr bx,1
    sub ax,bx
    push ax
    mov bx,[gy]
    sub bx,[gh]
    push bx
    push word [gw]
    push word [gh]
    push word corange
    call drawrect
    mov ax,[bp+4]
    mov bx,[gw]
    shr bx,1
    shr bx,1
    sub ax,bx
    push ax
    mov bx,[gy]
    sub bx,[gh]
    sub bx,[gh]
    push bx
    mov cx,[gw]
    shr cx,1
    push cx
    push word [gh]
    push word cwhite
    call drawrect
    mov ax,[bp+4]
    mov bx,[gw]
    mov cl,3
    shr bx,cl
    sub ax,bx
    push ax
    mov bx,[gy]
    sub bx,[gh]
    sub bx,[gh]
    sub bx,[gh]
    push bx
    mov cx,[gw]
    shr cx,1
    shr cx,1
    cmp cx,1
    jae conetopok
    mov cx,1
conetopok:
    push cx
    push word [gh]
    push word corange
    call drawrect
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 4

; drawplayerpark
; in the outside view the player car is drawn between the objects that
; are farther than its back and the objects next to it or behind it
drawplayerpark:
    push ax
    push bx
    push cx
    push dx
    cmp byte [viewmode],1
    jne playerparkdone
    cmp byte [playerdrawn],1
    je playerparkdone
    mov byte [playerdrawn],1
    mov bx,[viewoff16]
    sub bx,64
    mov ax,48000
    mov dx,0
    div bx
    push ax
    push word [camx]
    push word corange
    call placecar
playerparkdone:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; drawparkobjects
; draws the parked cars and the cones the far ones first
drawparkobjects:
    push ax
    push bx
    push cx
    push dx
    push si
    mov byte [playerdrawn],0
    mov si,0
parkobjloop:
    mov ax,[objz+si]
    sub ax,[ppos]
    cmp ax,-100
    jl parkobjnext
    cmp ax,-64
    jge parkobjfar
    call drawplayerpark
parkobjfar:
    add ax,[viewoff16]
    mov bx,ax
    mov ax,48000
    mov dx,0
    div bx
    cmp word [objkind+si],0
    jne parkobjcone
    push ax
    push word [objx+si]
    push word [objcol+si]
    call placecar
    jmp parkobjnext
parkobjcone:
    mov [cd],ax
    mov ax,[objx+si]
    sub ax,[camx]
    imul word [cd]
    mov cl,6
    sar ax,cl
    add ax,160
    push word [cd]
    push ax
    call drawcone
parkobjnext:
    add si,2
    cmp si,10
    jb parkobjloop
    call drawplayerpark
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; drawsensor (y)
; the parking sensor distance in meters and a bar of 8 pieces
drawsensor:
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push word 106
    push word [bp+4]
    push word 108
    push word 20
    push word cdash
    call drawrect
    mov word [textscale],1
    mov word [textcolor],cwhite
    mov ax,[bp+4]
    add ax,2
    mov si,ax
    push word strsensor
    push word 110
    push si
    call drawstring
    mov bx,ax
    mov ax,[sensordist]
    cmp ax,255
    jb sensordistok
    mov ax,255
sensordistok:
    mov cl,4
    shr ax,cl
    push ax
    push word 1
    push bx
    push si
    call drawnumber
    push word '.'
    push ax
    push si
    call drawchar
    mov bx,ax
    mov ax,[sensordist]
    and ax,15
    mov cx,10
    mul cx
    mov cl,4
    shr ax,cl
    add ax,'0'
    push ax
    push bx
    push si
    call drawchar
    push word strm
    push ax
    push si
    call drawstring
    mov ax,[sensordist]
    mov cl,4
    shr ax,cl
    mov bx,8
    sub bx,ax
    jge sensorlitok
    mov bx,0
sensorlitok:
    mov si,cgreen
    cmp word [sensordist],48
    jae sensorcolor
    mov si,cyellow
    cmp word [sensordist],24
    jae sensorcolor
    mov si,cred
sensorcolor:
    mov di,0
sensorpiece:
    mov ax,di
    mov cx,12
    mul cx
    add ax,110
    push ax
    mov ax,[bp+4]
    add ax,11
    push ax
    push word 10
    push word 6
    cmp di,bx
    jb sensorlit
    push word cdgray
    jmp sensordraw
sensorlit:
    push si
sensordraw:
    call drawrect
    inc di
    cmp di,8
    jb sensorpiece
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2

parkrender:
    push ax
    mov ax,[bufseg]
    mov [drawseg],ax
    call copybg
    call drawhedge
    push word 0
    push word 89
    push word 320
    push word 77
    push word croad
    call drawrect
    call drawbay
    call drawparkobjects
    cmp byte [viewmode],0
    jne parkoutside
    call drawbonnet
    call drawwheeltop
parkoutside:
    call copydash
    cmp byte [viewmode],0
    jne parknosteer
    call drawsteer
parknosteer:
    call drawhuddynamic
    mov ax,145
    cmp byte [viewmode],0
    je parksensory
    mov ax,26
parksensory:
    push ax
    call drawsensor
    call drawmessages
    call flip
    pop ax
    ret
