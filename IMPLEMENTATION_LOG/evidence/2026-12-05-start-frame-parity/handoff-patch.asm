
candidate.elf:     file format elf32-i386


Disassembly of section .text:

00034fc3 <_binary_image_bin_start+0x24fc3>:
   34fc3:	bb 0d 48 03 00       	mov    ebx,0x3480d
   34fc8:	81 c3 c0 00 00 00    	add    ebx,0xc0
   34fce:	a1 a3 06 01 00       	mov    eax,ds:0x106a3
   34fd3:	c7 43 0f fe ff ff ff 	mov    DWORD PTR [ebx+0xf],0xfffffffe
   34fda:	89 43 0b             	mov    DWORD PTR [ebx+0xb],eax
   34fdd:	eb 01                	jmp    34fe0 <wrf_entry+0x248d8>
   34fdf:	c3                   	ret
   34fe0:	e8 29 f9 ff ff       	call   3490e <wrf_entry+0x24206>
