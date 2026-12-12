
build/intro2-137/analysis/intro2.elf:     file format elf32-i386


Disassembly of section .text:

00010ab1 <_binary_image_bin_start+0xab1>:
   10ab1:	60                   	pusha
   10ab2:	e4 60                	in     al,0x60
   10ab4:	80 3d 25 0b 01 00 00 	cmp    BYTE PTR ds:0x10b25,0x0
   10abb:	74 1d                	je     10ada <wrf_entry+0x491>
   10abd:	80 3d 25 0b 01 00 01 	cmp    BYTE PTR ds:0x10b25,0x1
   10ac4:	74 21                	je     10ae7 <wrf_entry+0x49e>
   10ac6:	80 3d 25 0b 01 00 02 	cmp    BYTE PTR ds:0x10b25,0x2
   10acd:	74 25                	je     10af4 <wrf_entry+0x4ab>
   10acf:	80 3d 25 0b 01 00 03 	cmp    BYTE PTR ds:0x10b25,0x3
   10ad6:	74 29                	je     10b01 <wrf_entry+0x4b8>
   10ad8:	eb 27                	jmp    10b01 <wrf_entry+0x4b8>
   10ada:	3c e0                	cmp    al,0xe0
   10adc:	75 23                	jne    10b01 <wrf_entry+0x4b8>
   10ade:	c6 05 25 0b 01 00 01 	mov    BYTE PTR ds:0x10b25,0x1
   10ae5:	eb 38                	jmp    10b1f <wrf_entry+0x4d6>
   10ae7:	3c 2a                	cmp    al,0x2a
   10ae9:	75 16                	jne    10b01 <wrf_entry+0x4b8>
   10aeb:	c6 05 25 0b 01 00 02 	mov    BYTE PTR ds:0x10b25,0x2
   10af2:	eb 2b                	jmp    10b1f <wrf_entry+0x4d6>
   10af4:	3c e0                	cmp    al,0xe0
   10af6:	75 09                	jne    10b01 <wrf_entry+0x4b8>
   10af8:	c6 05 25 0b 01 00 03 	mov    BYTE PTR ds:0x10b25,0x3
   10aff:	eb 1e                	jmp    10b1f <wrf_entry+0x4d6>
   10b01:	c6 05 25 0b 01 00 00 	mov    BYTE PTR ds:0x10b25,0x0
   10b08:	a2 1c 48 02 00       	mov    ds:0x2481c,al
   10b0d:	0f b6 d8             	movzx  ebx,al
   10b10:	80 e3 7f             	and    bl,0x7f
   10b13:	24 80                	and    al,0x80
   10b15:	b4 80                	mov    ah,0x80
   10b17:	2a e0                	sub    ah,al
   10b19:	88 a3 03 0c 01 00    	mov    BYTE PTR [ebx+0x10c03],ah
   10b1f:	b0 20                	mov    al,0x20
   10b21:	e6 20                	out    0x20,al
   10b23:	61                   	popa
   10b24:	cf                   	iret
	...
