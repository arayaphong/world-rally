
reference.elf:     file format elf32-i386


Disassembly of section .text:

000109d4 <_binary_image_bin_start+0x9d4>:
   109d4:	66 b8 00 09          	mov    ax,0x900
   109d8:	cd 31                	int    0x31
   109da:	66 50                	push   ax
   109dc:	32 db                	xor    bl,bl
   109de:	e8 e9 fe ff ff       	call   108cc <wrf_entry+0x290>
   109e3:	66 89 0d 02 48 02 00 	mov    WORD PTR ds:0x24802,cx
   109ea:	89 15 fe 47 02 00    	mov    DWORD PTR ds:0x247fe,edx
   109f0:	32 db                	xor    bl,bl
   109f2:	33 c9                	xor    ecx,ecx
   109f4:	66 8c c9             	mov    cx,cs
   109f7:	ba ac 24 03 00       	mov    edx,0x324ac
   109fc:	e8 dd fe ff ff       	call   108de <wrf_entry+0x2a2>
   10a01:	b0 30                	mov    al,0x30
   10a03:	e6 43                	out    0x43,al
   10a05:	b0 00                	mov    al,0x0
   10a07:	e6 40                	out    0x40,al
   10a09:	b0 41                	mov    al,0x41
   10a0b:	e6 40                	out    0x40,al
   10a0d:	e8 39 00 00 00       	call   10a4b <wrf_entry+0x40f>
   10a12:	e4 21                	in     al,0x21
   10a14:	66 0f ba f0 00       	btr    ax,0x0
   10a19:	e6 21                	out    0x21,al
   10a1b:	66 58                	pop    ax
   10a1d:	cd 31                	int    0x31
   10a1f:	c3                   	ret
