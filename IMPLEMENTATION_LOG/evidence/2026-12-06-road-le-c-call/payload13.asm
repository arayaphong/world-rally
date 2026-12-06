
/home/arme/Projects/world-rally/build/road/phase-1-3-9/le-inspect/c-call-vga/payload13/payload.elf:     file format elf32-i386


Disassembly of section .text:

00000000 <road_vga_check_abi>:
   0:	50                   	push   eax
   1:	b4 0f                	mov    ah,0xf
   3:	cd 10                	int    0x10
   5:	0f b6 c0             	movzx  eax,al
   8:	50                   	push   eax
   9:	e8 12 00 00 00       	call   20 <vga_mode_is_expected>
   e:	83 c4 04             	add    esp,0x4
  11:	83 f8 01             	cmp    eax,0x1
  14:	58                   	pop    eax
  15:	c3                   	ret

00000016 <observe_vga_carry>:
  16:	0f 92 c0             	setb   al
  19:	04 60                	add    al,0x60
  1b:	b4 4c                	mov    ah,0x4c
  1d:	cd 21                	int    0x21
  1f:	f4                   	hlt

00000020 <vga_mode_is_expected>:
  20:	55                   	push   ebp
  21:	89 e5                	mov    ebp,esp
  23:	31 c0                	xor    eax,eax
  25:	83 7d 08 13          	cmp    DWORD PTR [ebp+0x8],0x13
  29:	0f 94 c0             	sete   al
  2c:	5d                   	pop    ebp
  2d:	c3                   	ret
