
build/hiscore/closure-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00022db1 <.data+0x22db1>:
   22db1:	50                                              	push   eax
   22db2:	80 3d 61 13 03 00 00                            	cmp    BYTE PTR ds:0x31361,0x0
   22db9:	74 1d                                           	je     0x22dd8
   22dbb:	80 3d 7b 13 03 00 ff                            	cmp    BYTE PTR ds:0x3137b,0xff
   22dc2:	74 14                                           	je     0x22dd8
   22dc4:	0f b6 05 7b 13 03 00                            	movzx  eax,BYTE PTR ds:0x3137b
   22dcb:	ff 24 85 ad 13 03 00                            	jmp    DWORD PTR [eax*4+0x313ad]
   22dd2:	87 db                                           	xchg   ebx,ebx
   22dd4:	00 00                                           	add    BYTE PTR [eax],al
	...

build/hiscore/closure-verified/coverage/reference-image.bin:     file format binary

Contents of section .data:
 213ad d82d03 003a1803 008e1803 00e21803 00 .-..:...........
 213bd 751903 00                            u...

build/hiscore/closure-verified/coverage/reference-image.bin:     file format binary

Contents of section .data:
 21caf 00 00000000 00000000 00677269 702e67 ..........grip.g
 21cbf 6c 6c00                              ll.

build/hiscore/closure-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00021c0d <.data+0x21c0d>:
   21c0d:	66 b8 90 84                                     	mov    ax,0x8490
   21c11:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21c17:	66 85 c0                                        	test   ax,ax
   21c1a:	0f 84 60 ff ff ff                               	je     0x21b80
   21c20:	c7 05 a3                          	mov    DWORD PTR ds:0x31ca3,0x1

build/hiscore/closure-verified/coverage/reference-image.bin:     file format binary


Disassembly of section .data:

00021c47 <.data+0x21c47>:
   21c47:	66 b8 91 84                                     	mov    ax,0x8491
   21c4b:	ff 1d af 1c 03 00                               	call   FWORD PTR ds:0x31caf
   21c51:	66 8b 1d                                	mov    bx,WORD PTR ds:0x31cb5

build/hiscore/closure-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0014f89f <hiscore_grip_call>:
  14f89f:	60                                              	pusha
  14f8a0:	8b 74 24 24                                     	mov    esi,DWORD PTR [esp+0x24]
  14f8a4:	8b 44 24 28                                     	mov    eax,DWORD PTR [esp+0x28]
  14f8a8:	8b 5c 24 2c                                     	mov    ebx,DWORD PTR [esp+0x2c]
  14f8ac:	8b 4c 24 30                                     	mov    ecx,DWORD PTR [esp+0x30]
  14f8b0:	31 d2                                           	xor    edx,edx
  14f8b2:	1e                                              	push   ds
  14f8b3:	06                                              	push   es
  14f8b4:	ff 1e                                           	call   FWORD PTR [esi]
  14f8b6:	07                                              	pop    es
  14f8b7:	1f                                              	pop    ds
  14f8b8:	fc                                              	cld
  14f8b9:	89 44 24 1c                                     	mov    DWORD PTR [esp+0x1c],eax
  14f8bd:	61                                              	popa
  14f8be:	c3                                              	ret

build/hiscore/closure-verified/bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

00150f86 <hiscore_run_scene+0xdc>:
  150f86:	80 be 61 13 02 00 00                            	cmp    BYTE PTR [esi+0x21361],0x0
  150f8d:	74 0c                                           	je     150f9b <hiscore_run_scene+0xf1>
  150f8f:	56                                              	push   esi
  150f90:	e8 b1 f9 ff ff                                  	call   150946 <hiscore_timer_wait>
  150f95:	e8 7b 06 ed ff                                  	call   21615 <hiscore_le_calibrate_joystick>
