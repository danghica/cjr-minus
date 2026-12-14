;redcode-94
;name Half-Moon
;assert CORESIZE == 8000
        org choose
choose  ldp.ab #1, state
        jmz.b prior, state
        jmp scan
prior   ldp.ab #0, state
        jmn.b small_scan, state
        stp.ab #1, #1
        jmp scan
state   dat 0, 0
small_scan    add.ab #-3, small_probe
small_probe   jmz.a small_scan, -48
        slt.ab #30, small_probe
        jmp small_scan
        mov.b small_probe, small_pointer
        add.ab #(small_probe-small_pointer-9), small_pointer
small_attack  mov.i small_bomb, >small_pointer
        mov.i small_bomb, >small_pointer
        djn.b small_attack, small_count
        mov.ab #14, small_count
        jmp small_scan
small_pointer dat 0, 0
small_bomb    dat 0, 0
small_count   dat 0, 14
scan    add.ab #-11, probe
probe   jmz.a scan, -353
        slt.ab #85, probe
        jmp scan
        mov.b probe, pointer
        add.ab #(probe-pointer), pointer
        seq.i imp, @pointer
        jmp check
        jmp front
check   seq.ab #1, @pointer
        jmp common
        mov.b pointer, marker
        add.ab #(1+pointer-marker), marker
        seq.ab #1, @marker
        jmp common
        mov.a @pointer, delta
        sub.a @marker, delta
        seq.a #1, delta
        jmp common
        add.ab @pointer, pointer
        mov.b pointer, marker
        add.ab #(1655+pointer-marker), marker
kill    mov.i bomb, >marker
        mov.i bomb, >marker
        djn.b kill, #18
        mov.ab #18, kill+2
        add.ab #1897, pointer

front   add.ab #7, pointer
        sne.i imp, @pointer
        jmp front
        mov.b pointer, east
        mov.b pointer, west
        add.ab #(2667+pointer-east), east
        add.ab #(5334+pointer-west), west
        sub.ab #12, pointer
        sub.ab #12, east
        sub.ab #12, west
fan     mov.i bomb, >pointer
        mov.i bomb, >east
        mov.i bomb, >west
        djn.b fan, fanct
        mov.ab #80, fanct
        jmp scan
common  sub.ab #8, pointer
attack  mov.i bomb, >pointer
        mov.i bomb, >pointer
        djn.b attack, count
        mov.ab #6, count
        jmp scan
marker dat 0,0
delta dat 0,0
pointer dat 0, 0
east    dat 0, 0
west    dat 0, 0
bomb    dat 0, 0
count   dat 0, 6
fanct   dat 0, 80
imp     mov.i 0, 2667
        end
