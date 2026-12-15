/* Capture VGA at the first distance and x shared by each pair. Height checked offline. */
.text
.Lfocus_present:
    cmp dword ptr [ebx + grid_line], -1
    je .Lfocus_end
    mov eax, [ebx + CARS + 0x24]
    mov ecx, [ebx + CARS + 0x44]
    cmp dword ptr [ebx + approach], 10500
    jb .Lfocus_30
    sub eax, 10792
    cmp eax, 28
    ja .Lfocus_end
    cmp ecx, 46
    jg .Lfocus_end
    cmp ecx, 6
    jl .Lfocus_end
    cmp eax, 16
    jb .Lfocus_first
    cmp ecx, 18
    jl .Lfocus_first
    cmp byte ptr [ebx + saved_late], 0
    jne .Lfocus_first
    inc byte ptr [ebx + saved_late]
    lea edx, [ebx + late_name]
    call .Lpicture
    jmp .Lfocus_first
.Lfocus_30:
    sub eax, 10248
    cmp eax, 28
    ja .Lfocus_end
    add ecx, 162
    cmp ecx, 17
    ja .Lfocus_end
.Lfocus_first:
    cmp byte ptr [ebx + saved_near], 0
    jne .Lfocus_end
    inc byte ptr [ebx + saved_near]
    lea edx, [ebx + near_name]
    call .Lpicture
.Lfocus_end:
    ret
saved_near: .byte 0
saved_late: .byte 0
near_name: .asciz "C:\\NEAR.VGA"
late_name: .asciz "C:\\LATE.VGA"
