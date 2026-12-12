
build/intro2-137/analysis/intro2.elf:     file format elf32-i386


Disassembly of section .text:

0003f033 <_binary_image_bin_start+0x2f033>:
   3f033:	80 3d 04 0c 01 00 00 	cmp    BYTE PTR ds:0x10c04,0x0
   3f03a:	74 3f                	je     3f07b <wrf_entry+0x2ea32>
   3f03c:	be 60 ec 03 00       	mov    esi,0x3ec60
   3f041:	81 c6 c0 00 00 00    	add    esi,0xc0
   3f047:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1

build/intro2-137/analysis/intro2.elf:     file format elf32-i386


Disassembly of section .text:

0003d6c6 <_binary_image_bin_start+0x2d6c6>:
   3d6c6:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3d6cb:	40                   	inc    eax
   3d6cc:	83 f8 03             	cmp    eax,0x3
   3d6cf:	7e 05                	jle    3d6d6 <wrf_entry+0x2d08d>
   3d6d1:	b8 00 00 00 00       	mov    eax,0x0
   3d6d6:	a3 18 dd 03 00       	mov    ds:0x3dd18,eax
   3d6db:	a1 14 dd 03 00       	mov    eax,ds:0x3dd14
   3d6e0:	a3 4d db 03 00       	mov    ds:0x3db4d,eax

build/intro2-137/analysis/intro2.elf:     file format elf32-i386


Disassembly of section .text:

0003ca30 <_binary_image_bin_start+0x2ca30>:
   3ca30:	a1 db cc 03 00       	mov    eax,ds:0x3ccdb
   3ca35:	40                   	inc    eax
   3ca36:	3d 08 cd 03 00       	cmp    eax,0x3cd08
   3ca3b:	7c 05                	jl     3ca42 <wrf_entry+0x2c3f9>
   3ca3d:	b8 df cc 03 00       	mov    eax,0x3ccdf
   3ca42:	a3 db cc 03 00       	mov    ds:0x3ccdb,eax
   3ca47:	8a 00                	mov    al,BYTE PTR [eax]
   3ca49:	8b 0d 67 cc 03 00    	mov    ecx,DWORD PTR ds:0x3cc67
   3ca4f:	88 81 63 cc 03 00    	mov    BYTE PTR [ecx+0x3cc63],al
   3ca55:	e9 34 01 00 00       	jmp    3cb8e <wrf_entry+0x2c545>

build/intro2-137/analysis/intro2.elf:     file format elf32-i386


Disassembly of section .text:

0003cc2e <_binary_image_bin_start+0x2cc2e>:
   3cc2e:	be 60 ec 03 00       	mov    esi,0x3ec60
   3cc33:	81 c6 c0 00 00 00    	add    esi,0xc0
   3cc39:	a0 63 cc 03 00       	mov    al,ds:0x3cc63
   3cc3e:	88 06                	mov    BYTE PTR [esi],al
   3cc40:	a0 64 cc 03 00       	mov    al,ds:0x3cc64
   3cc45:	88 46 01             	mov    BYTE PTR [esi+0x1],al
   3cc48:	a0 65 cc 03 00       	mov    al,ds:0x3cc65
   3cc4d:	88 46 02             	mov    BYTE PTR [esi+0x2],al
   3cc50:	61                   	popa
   3cc51:	f9                   	stc
   3cc52:	c3                   	ret
