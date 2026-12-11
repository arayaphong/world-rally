
build/phase-1-4-4/rally-link/rally.bin:     file format binary


Disassembly of section .data:

00000a01 <.data+0xa01>:
     a01:	66 55                	push   ebp
     a03:	66 89 e5             	mov    ebp,esp
     a06:	66 53                	push   ebx
     a08:	66 56                	push   esi
     a0a:	66 57                	push   edi
     a0c:	1e                   	push   ds
     a0d:	06                   	push   es
     a0e:	8b 56 08             	mov    dx,WORD PTR [bp+0x8]
     a11:	8e 06 a0 15          	mov    es,WORD PTR ds:0x15a0
     a15:	bb 82 02             	mov    bx,0x282
     a18:	b8 00 4a             	mov    ax,0x4a00
     a1b:	52                   	push   dx
     a1c:	cd 21                	int    0x21
     a1e:	5a                   	pop    dx
     a1f:	72 6d                	jb     0xa8e
     a21:	0e                   	push   cs
     a22:	1f                   	pop    ds
     a23:	0e                   	push   cs
     a24:	07                   	pop    es
     a25:	bb a8 15             	mov    bx,0x15a8
     a28:	2e 8c 16 a2 15       	mov    WORD PTR cs:0x15a2,ss
     a2d:	2e 66 89 26 a4 15    	mov    DWORD PTR cs:0x15a4,esp
     a33:	b8 00 4b             	mov    ax,0x4b00
     a36:	cd 21                	int    0x21
     a38:	2e 8e 16 a2 15       	mov    ss,WORD PTR cs:0x15a2
     a3d:	2e 66 8b 26 a4 15    	mov    esp,DWORD PTR cs:0x15a4
     a43:	eb 38                	jmp    0xa7d
     a45:	66 55                	push   ebp
     a47:	66 89 e5             	mov    ebp,esp
     a4a:	66 53                	push   ebx
     a4c:	66 56                	push   esi
     a4e:	66 57                	push   edi
     a50:	1e                   	push   ds
     a51:	06                   	push   es
     a52:	b8 00 4d             	mov    ax,0x4d00
     a55:	cd 21                	int    0x21
     a57:	66 0f b7 c0          	movzx  eax,ax
     a5b:	07                   	pop    es
     a5c:	1f                   	pop    ds
     a5d:	66 5f                	pop    edi
     a5f:	66 5e                	pop    esi
     a61:	66 5b                	pop    ebx
     a63:	66 5d                	pop    ebp
     a65:	66 c3                	retd
