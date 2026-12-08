
build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

0005e5bc <_binary_image_bin_start+0x4e5bc>:
   5e5bc:	51                   	push   ecx
   5e5bd:	56                   	push   esi
   5e5be:	57                   	push   edi
   5e5bf:	8b 35 84 09 01 00    	mov    esi,DWORD PTR ds:0x10984
   5e5c5:	bf 00 00 0a 00       	mov    edi,0xa0000
   5e5ca:	2b 3d 9d 04 01 00    	sub    edi,DWORD PTR ds:0x1049d
   5e5d0:	b9 80 3e 00 00       	mov    ecx,0x3e80
   5e5d5:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   5e5d7:	5f                   	pop    edi
   5e5d8:	5e                   	pop    esi
   5e5d9:	59                   	pop    ecx
   5e5da:	c3                   	ret
   5e5db:	50                   	push   eax
   5e5dc:	51                   	push   ecx
   5e5dd:	57                   	push   edi
   5e5de:	8b 3d 84 09 01 00    	mov    edi,DWORD PTR ds:0x10984
   5e5e4:	b9 80 3e 00 00       	mov    ecx,0x3e80
   5e5e9:	2b c0                	sub    eax,eax
   5e5eb:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   5e5ed:	5f                   	pop    edi
   5e5ee:	59                   	pop    ecx
   5e5ef:	58                   	pop    eax
   5e5f0:	c3                   	ret

build/hiscore/analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

0005e701 <_binary_image_bin_start+0x4e701>:
   5e701:	e8 b7 54 fd ff       	call   33bbd <wrf_entry+0x23875>
   5e706:	e8 b1 fe ff ff       	call   5e5bc <wrf_entry+0x4e274>
   5e70b:	e8 cb fe ff ff       	call   5e5db <wrf_entry+0x4e293>
   5e710:	e8 1d 75 ff ff       	call   55c32 <wrf_entry+0x458ea>
   5e715:	e8 f5 73 ff ff       	call   55b0f <wrf_entry+0x457c7>
   5e71a:	72 03                	jb     5e71f <wrf_entry+0x4e3d7>
   5e71c:	eb 00                	jmp    5e71e <wrf_entry+0x4e3d6>
   5e71e:	c3                   	ret
   5e71f:	e8 eb 5b fd ff       	call   3430f <wrf_entry+0x23fc7>
   5e724:	c6 05 f1 2c 03 00 01 	mov    BYTE PTR ds:0x32cf1,0x1
   5e72b:	c6 05 ef 2c 03 00 00 	mov    BYTE PTR ds:0x32cef,0x0
   5e732:	c3                   	ret

build/hiscore/vga-analysis/HISCORE.elf:     file format elf32-i386


Disassembly of section .text:

0005e5bc <_binary_image_bin_start+0x4e5bc>:
   5e5bc:	e9 d9 12 10 00       	jmp    15f89a <_binary_image_bin_size+0xf565>

build/hiscore/vga-bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0014f89a <hiscore_present_abi>:
  14f89a:	60                   	pusha
  14f89b:	fc                   	cld
  14f89c:	e8 00 00 00 00       	call   14f8a1 <hiscore_present_abi+0x7>
  14f8a1:	58                   	pop    eax
  14f8a2:	2d a1 f8 14 00       	sub    eax,0x14f8a1
  14f8a7:	50                   	push   eax
  14f8a8:	e8 5d 08 00 00       	call   15010a <hiscore_present>
  14f8ad:	83 c4 04             	add    esp,0x4
  14f8b0:	61                   	popa
  14f8b1:	c3                   	ret

build/hiscore/vga-bin/payload.elf:     file format elf32-i386


Disassembly of section .text:

0015010a <hiscore_present>:
  15010a:	55                   	push   ebp
  15010b:	89 e5                	mov    ebp,esp
  15010d:	53                   	push   ebx
  15010e:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  150111:	8b 98 84 09 00 00    	mov    ebx,DWORD PTR [eax+0x984]
  150117:	ba 00 00 0a 00       	mov    edx,0xa0000
  15011c:	2b 90 9d 04 00 00    	sub    edx,DWORD PTR [eax+0x49d]
  150122:	31 c0                	xor    eax,eax
  150124:	8b 0c 03             	mov    ecx,DWORD PTR [ebx+eax*1]
  150127:	89 0c 02             	mov    DWORD PTR [edx+eax*1],ecx
  15012a:	83 c0 04             	add    eax,0x4
  15012d:	3d 00 fa 00 00       	cmp    eax,0xfa00
  150132:	75 f0                	jne    150124 <hiscore_present+0x1a>
  150134:	5b                   	pop    ebx
  150135:	5d                   	pop    ebp
  150136:	c3                   	ret
