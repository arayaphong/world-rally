
build/intro2-137/analysis/intro2.elf:     file format elf32-i386


Disassembly of section .text:

000332bb <_binary_image_bin_start+0x232bb>:
   332bb:	e4 60                	in     al,0x60
   332bd:	80 3d 25 0b 01 00 00 	cmp    BYTE PTR ds:0x10b25,0x0
   332c4:	74 1d                	je     332e3 <wrf_entry+0x22c9a>
   332c6:	80 3d 25 0b 01 00 01 	cmp    BYTE PTR ds:0x10b25,0x1
   332cd:	74 21                	je     332f0 <wrf_entry+0x22ca7>
   332cf:	80 3d 25 0b 01 00 02 	cmp    BYTE PTR ds:0x10b25,0x2
   332d6:	74 25                	je     332fd <wrf_entry+0x22cb4>
   332d8:	80 3d 25 0b 01 00 03 	cmp    BYTE PTR ds:0x10b25,0x3
   332df:	74 29                	je     3330a <wrf_entry+0x22cc1>
   332e1:	eb 27                	jmp    3330a <wrf_entry+0x22cc1>
   332e3:	3c e0                	cmp    al,0xe0
   332e5:	75 23                	jne    3330a <wrf_entry+0x22cc1>
   332e7:	c6 05 25 0b 01 00 01 	mov    BYTE PTR ds:0x10b25,0x1
   332ee:	eb 38                	jmp    33328 <wrf_entry+0x22cdf>
   332f0:	3c 2a                	cmp    al,0x2a
   332f2:	75 16                	jne    3330a <wrf_entry+0x22cc1>
   332f4:	c6 05 25 0b 01 00 02 	mov    BYTE PTR ds:0x10b25,0x2
   332fb:	eb 2b                	jmp    33328 <wrf_entry+0x22cdf>
   332fd:	3c e0                	cmp    al,0xe0
   332ff:	75 09                	jne    3330a <wrf_entry+0x22cc1>
   33301:	c6 05 25 0b 01 00 03 	mov    BYTE PTR ds:0x10b25,0x3
   33308:	eb 1e                	jmp    33328 <wrf_entry+0x22cdf>
   3330a:	c6 05 25 0b 01 00 00 	mov    BYTE PTR ds:0x10b25,0x0
   33311:	a2 1c 48 02 00       	mov    ds:0x2481c,al
   33316:	0f b6 d8             	movzx  ebx,al
   33319:	80 e3 7f             	and    bl,0x7f
   3331c:	24 80                	and    al,0x80
   3331e:	b4 80                	mov    ah,0x80
   33320:	2a e0                	sub    ah,al
   33322:	88 a3 03 0c 01 00    	mov    BYTE PTR [ebx+0x10c03],ah
   33328:	e8 6f ee ff ff       	call   3219c <wrf_entry+0x21b53>
