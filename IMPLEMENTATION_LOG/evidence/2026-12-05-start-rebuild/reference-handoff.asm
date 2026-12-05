
/tmp/wrf-start-136/reference.elf:     file format elf32-i386


Disassembly of section .text:

00034fc3 <_binary_image_bin_start+0x24fc3>:
   34fc3:	bb 0d 48 03 00       	mov    ebx,0x3480d
   34fc8:	81 c3 c0 00 00 00    	add    ebx,0xc0
   34fce:	a1 a3 06 01 00       	mov    eax,ds:0x106a3
   34fd3:	89 43 0b             	mov    DWORD PTR [ebx+0xb],eax
   34fd6:	c7 43 0f fe ff ff ff 	mov    DWORD PTR [ebx+0xf],0xfffffffe
   34fdd:	eb 01                	jmp    34fe0 <wrf_entry+0x248d8>
   34fdf:	c3                   	ret
   34fe0:	e8 29 f9 ff ff       	call   3490e <wrf_entry+0x24206>
   34fe5:	c7 05 93 06 01 00 01 	mov    DWORD PTR ds:0x10693,0x1
   34fec:	00 00 00
   34fef:	c6 05 0a 32 03 00 01 	mov    BYTE PTR ds:0x3320a,0x1
   34ff6:	c6 05 08 32 03 00 00 	mov    BYTE PTR ds:0x33208,0x0
   34ffd:	c3                   	ret
