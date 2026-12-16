/* Laboratory copy only. Enter the original sound worker once at a known point.
 * The test variants differ only in the two switches below. */
.intel_syntax noprefix
.code32
.text
.global marker,inject
.extern resume,worker
marker:
    .ascii "R32TEST!"
    .long MODE
    .long FRAME
fired: .long 0
tick: .long 0
channel: .long 0
dest: .long 0
slot1: .long 0
slot2: .long 0
slot3: .long 0
length: .long 0
inject:
    pushfd
    pushad
    call 1f
1:  pop ebp
    sub ebp,offset 1b
    cmp dword ptr [ebp+fired],0
    jne done
    cmp dword ptr [ebp+0x646c0],FRAME
    jb done
 .if CHANNEL
    lea eax,[ebp+0x82e14+CHANNEL*0x4a]
    cmp ebx,eax
    jne done
 .endif
    inc dword ptr [ebp+fired]
    mov eax,[ebp+0x646c0]
    mov [ebp+tick],eax
    mov [ebp+channel],ebx
    mov [ebp+dest],edi
    mov eax,[ebp+0x81d3c]
    mov [ebp+length],eax
    mov eax,[ebp+0x89bd9]
    mov [ebp+slot1],eax
    cmp dword ptr [ebp+marker+8],0
    je after
    call worker
after:
    mov eax,[ebp+0x89bd9]
    mov [ebp+slot2],eax
    cmp dword ptr [ebp+marker+8],2
    jne finish
    mov eax,[ebp+slot1]
    mov [ebp+0x89bd9],eax
finish:
    mov [ebp+slot3],eax
done:
    popad
    popfd
    mov ebp,[ebx+0x10]
    mov edx,ebp
    jmp resume
