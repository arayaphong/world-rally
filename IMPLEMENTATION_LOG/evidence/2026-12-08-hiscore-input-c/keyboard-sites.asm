
build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

000107b0 <_binary_image_bin_start+0x7b0>:
   107b0:	60                   	pusha
   107b1:	e4 60                	in     al,0x60
   107b3:	80 3d 24 08 01 00 00 	cmp    BYTE PTR ds:0x10824,0x0
   107ba:	74 1d                	je     107d9 <wrf_entry+0x491>
   107bc:	80 3d 24 08 01 00 01 	cmp    BYTE PTR ds:0x10824,0x1
   107c3:	74 21                	je     107e6 <wrf_entry+0x49e>
   107c5:	80 3d 24 08 01 00 02 	cmp    BYTE PTR ds:0x10824,0x2
   107cc:	74 25                	je     107f3 <wrf_entry+0x4ab>
   107ce:	80 3d 24 08 01 00 03 	cmp    BYTE PTR ds:0x10824,0x3
   107d5:	74 29                	je     10800 <wrf_entry+0x4b8>
   107d7:	eb 27                	jmp    10800 <wrf_entry+0x4b8>
   107d9:	3c e0                	cmp    al,0xe0
   107db:	75 23                	jne    10800 <wrf_entry+0x4b8>
   107dd:	c6 05 24 08 01 00 01 	mov    BYTE PTR ds:0x10824,0x1
   107e4:	eb 38                	jmp    1081e <wrf_entry+0x4d6>
   107e6:	3c 2a                	cmp    al,0x2a
   107e8:	75 16                	jne    10800 <wrf_entry+0x4b8>
   107ea:	c6 05 24 08 01 00 02 	mov    BYTE PTR ds:0x10824,0x2
   107f1:	eb 2b                	jmp    1081e <wrf_entry+0x4d6>
   107f3:	3c e0                	cmp    al,0xe0
   107f5:	75 09                	jne    10800 <wrf_entry+0x4b8>
   107f7:	c6 05 24 08 01 00 03 	mov    BYTE PTR ds:0x10824,0x3
   107fe:	eb 1e                	jmp    1081e <wrf_entry+0x4d6>
   10800:	c6 05 24 08 01 00 00 	mov    BYTE PTR ds:0x10824,0x0
   10807:	a2 18 45 02 00       	mov    ds:0x24518,al
   1080c:	0f b6 d8             	movzx  ebx,al
   1080f:	80 e3 7f             	and    bl,0x7f
   10812:	24 80                	and    al,0x80
   10814:	b4 80                	mov    ah,0x80
   10816:	2a e0                	sub    ah,al
   10818:	88 a3 02 09 01 00    	mov    BYTE PTR [ebx+0x10902],ah
   1081e:	b0 20                	mov    al,0x20
   10820:	e6 20                	out    0x20,al
   10822:	61                   	popa
   10823:	cf                   	iret
   10824:	00 00                	add    BYTE PTR [eax],al
   10826:	60                   	pusha
   10827:	66 b8 00 09          	mov    ax,0x900
   1082b:	cd 31                	int    0x31
   1082d:	66 50                	push   ax
   1082f:	c6 05 24 08 01 00 00 	mov    BYTE PTR ds:0x10824,0x0
   10836:	b3 01                	mov    bl,0x1
   10838:	e8 9b fd ff ff       	call   105d8 <wrf_entry+0x290>
   1083d:	66 89 0d 16 45 02 00 	mov    WORD PTR ds:0x24516,cx
   10844:	89 15 12 45 02 00    	mov    DWORD PTR ds:0x24512,edx
   1084a:	b3 01                	mov    bl,0x1
   1084c:	33 c9                	xor    ecx,ecx
   1084e:	66 8c c9             	mov    cx,cs
   10851:	ba b0 07 01 00       	mov    edx,0x107b0
   10856:	e8 8f fd ff ff       	call   105ea <wrf_entry+0x2a2>
   1085b:	e4 21                	in     al,0x21
   1085d:	66 0f ba f0 01       	btr    ax,0x1
   10862:	e6 21                	out    0x21,al
   10864:	66 58                	pop    ax
   10866:	cd 31                	int    0x31
   10868:	61                   	popa
   10869:	c3                   	ret
   1086a:	60                   	pusha
   1086b:	66 b8 00 09          	mov    ax,0x900
   1086f:	cd 31                	int    0x31
   10871:	66 50                	push   ax
   10873:	b3 01                	mov    bl,0x1
   10875:	66 8b 0d 16 45 02 00 	mov    cx,WORD PTR ds:0x24516
   1087c:	8b 15 12 45 02 00    	mov    edx,DWORD PTR ds:0x24512
   10882:	e8 63 fd ff ff       	call   105ea <wrf_entry+0x2a2>
   10887:	66 58                	pop    ax
   10889:	cd 31                	int    0x31
   1088b:	61                   	popa
   1088c:	c3                   	ret
   1088d:	50                   	push   eax

build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

00055b1a <_binary_image_bin_start+0x45b1a>:
   55b1a:	80 3d 03 09 01 00 00 	cmp    BYTE PTR ds:0x10903,0x0
   55b21:	74 0f                	je     55b32 <wrf_entry+0x457ea>
   55b23:	c7 05 5e 45 03 00 01 00 00 00 	mov    DWORD PTR ds:0x3455e,0x1
   55b2d:	eb 62                	jmp    55b91 <wrf_entry+0x45849>
   55b2f:	90                   	nop
   55b30:	90                   	nop
   55b31:	90                   	nop
   55b32:	0f b6 05 18 45 02 00 	movzx  eax,BYTE PTR ds:0x24518
   55b39:	0f ba e0 07          	bt     eax,0x7
   55b3d:	73 19                	jae    55b58 <wrf_entry+0x45810>
   55b3f:	f7 05 d4 1c 03 00 ff 00 00 00 	test   DWORD PTR ds:0x31cd4,0xff
   55b49:	75 0d                	jne    55b58 <wrf_entry+0x45810>
   55b4b:	66 f7 05 7d 13 03 00 f0 00 	test   WORD PTR ds:0x3137d,0xf0
   55b54:	75 02                	jne    55b58 <wrf_entry+0x45810>
   55b56:	eb 39                	jmp    55b91 <wrf_entry+0x45849>
   55b58:	83 3d e6 48 05 00 00 	cmp    DWORD PTR ds:0x548e6,0x0
   55b5f:	74 26                	je     55b87 <wrf_entry+0x4583f>
   55b61:	81 3d e6 48 05 00 c8 00 00 00 	cmp    DWORD PTR ds:0x548e6,0xc8
   55b6b:	74 1a                	je     55b87 <wrf_entry+0x4583f>
   55b6d:	81 3d e6 48 05 00 90 01 00 00 	cmp    DWORD PTR ds:0x548e6,0x190
   55b77:	74 0e                	je     55b87 <wrf_entry+0x4583f>
   55b79:	81 3d e6 48 05 00 58 02 00 00 	cmp    DWORD PTR ds:0x548e6,0x258
   55b83:	74 02                	je     55b87 <wrf_entry+0x4583f>
   55b85:	eb 0a                	jmp    55b91 <wrf_entry+0x45849>
   55b87:	c7 05 d3 59 05 00 00 00 00 00 	mov    DWORD PTR ds:0x559d3,0x0
   55b91:	83 3d 5e 45 03 00 00 	cmp    DWORD PTR ds:0x3455e,0x0
   55b98:	74 2a                	je     55bc4 <wrf_entry+0x4587c>
   55b9a:	83 3d 62 45 03 00 00 	cmp    DWORD PTR ds:0x34562,0x0
   55ba1:	74 0b                	je     55bae <wrf_entry+0x45866>
   55ba3:	83 3d 1d 38 03 00 00 	cmp    DWORD PTR ds:0x3381d,0x0
   55baa:	74 1b                	je     55bc7 <wrf_entry+0x4587f>
   55bac:	eb 16                	jmp    55bc4 <wrf_entry+0x4587c>
   55bae:	c7 05 62 45 03 00 01 00 00 00 	mov    DWORD PTR ds:0x34562,0x1
   55bb8:	c7 05 1d 38 03 00 02 00 00 00 	mov    DWORD PTR ds:0x3381d,0x2
   55bc2:	eb 00                	jmp    55bc4 <wrf_entry+0x4587c>
   55bc4:	61                   	popa
   55bc5:	f8                   	clc
   55bc6:	c3                   	ret
   55bc7:	61                   	popa
   55bc8:	f9                   	stc
   55bc9:	c3                   	ret

build/hiscore/input-analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

000107b0 <_binary_image_bin_start+0x7b0>:
   107b0:	e9 f5 f1 14 00       	jmp    15f9aa <_binary_image_bin_size+0xf3da>

build/hiscore/input-bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0014f9aa <hiscore_keyboard_irq>:
  14f9aa:	60                   	pusha
  14f9ab:	e4 60                	in     al,0x60
  14f9ad:	0f b6 c0             	movzx  eax,al
  14f9b0:	50                   	push   eax
  14f9b1:	e8 00 00 00 00       	call   14f9b6 <hiscore_keyboard_irq+0xc>
  14f9b6:	58                   	pop    eax
  14f9b7:	2d b6 f9 14 00       	sub    eax,0x14f9b6
  14f9bc:	50                   	push   eax
  14f9bd:	fc                   	cld
  14f9be:	e8 c0 09 00 00       	call   150383 <hiscore_key_event>
  14f9c3:	83 c4 08             	add    esp,0x8
  14f9c6:	e9                   	.byte 0xe9
  14f9c7:	53                   	push   ebx

build/hiscore/input-bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

00150383 <hiscore_key_event>:
  150383:	55                   	push   ebp
  150384:	89 e5                	mov    ebp,esp
  150386:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
  150389:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  15038c:	8a 8a 24 08 00 00    	mov    cl,BYTE PTR [edx+0x824]
  150392:	f6 c1 fd             	test   cl,0xfd
  150395:	75 07                	jne    15039e <hiscore_key_event+0x1b>
  150397:	3d e0 00 00 00       	cmp    eax,0xe0
  15039c:	eb 08                	jmp    1503a6 <hiscore_key_event+0x23>
  15039e:	83 f8 2a             	cmp    eax,0x2a
  1503a1:	75 0e                	jne    1503b1 <hiscore_key_event+0x2e>
  1503a3:	80 f9 01             	cmp    cl,0x1
  1503a6:	75 09                	jne    1503b1 <hiscore_key_event+0x2e>
  1503a8:	41                   	inc    ecx
  1503a9:	88 8a 24 08 00 00    	mov    BYTE PTR [edx+0x824],cl
  1503af:	eb 1f                	jmp    1503d0 <hiscore_key_event+0x4d>
  1503b1:	c6 82 24 08 00 00 00 	mov    BYTE PTR [edx+0x824],0x0
  1503b8:	88 82 18 45 01 00    	mov    BYTE PTR [edx+0x14518],al
  1503be:	88 c1                	mov    cl,al
  1503c0:	83 e1 80             	and    ecx,0xffffff80
  1503c3:	83 c1 80             	add    ecx,0xffffff80
  1503c6:	83 e0 7f             	and    eax,0x7f
  1503c9:	88 8c 02 02 09 00 00 	mov    BYTE PTR [edx+eax*1+0x902],cl
  1503d0:	5d                   	pop    ebp
  1503d1:	c3                   	ret
