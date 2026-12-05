
reference.elf:     file format elf32-i386


Disassembly of section .text:

00033bde <_binary_image_bin_start+0x23bde>:
   33bde:	00 05 00 7c 23 66    	add    BYTE PTR ds:0x66237c00,al
   33be4:	50                   	push   eax
   33be5:	66 53                	push   bx
   33be7:	66 51                	push   cx
   33be9:	52                   	push   edx
   33bea:	b0 27                	mov    al,0x27
   33bec:	66 bb ac 01          	mov    bx,0x1ac
   33bf0:	66 b9 00 00          	mov    cx,0x0
   33bf4:	8b 15 9d 26 06 00    	mov    edx,DWORD PTR ds:0x6269d
   33bfa:	e8 82 55 03 00       	call   69181 <wrf_entry+0x58b45>
   33bff:	5a                   	pop    edx
   33c00:	66 59                	pop    cx
   33c02:	66 5b                	pop    bx
   33c04:	66 58                	pop    ax

reference.elf:     file format elf32-i386


Disassembly of section .text:

00032584 <_binary_image_bin_start+0x22584>:
   32584:	83 3d ac 24 03 00 01 	cmp    DWORD PTR ds:0x324ac,0x1
   3258b:	74 07                	je     32594 <wrf_entry+0x21f58>
   3258d:	66 ff 05 0e 48 02 00 	inc    WORD PTR ds:0x2480e
   32594:	e8 9a da fd ff       	call   10033 <_binary_image_bin_start+0x33>
   32599:	80 3d 83 26 06 00 00 	cmp    BYTE PTR ds:0x62683,0x0
   325a0:	74 0e                	je     325b0 <wrf_entry+0x21f74>
   325a2:	80 3d 83 26 06 00 10 	cmp    BYTE PTR ds:0x62683,0x10
   325a9:	75 05                	jne    325b0 <wrf_entry+0x21f74>
   325ab:	e8 75 68 03 00       	call   68e25 <wrf_entry+0x587e9>

reference.elf:     file format elf32-i386


Disassembly of section .text:

00068e64 <_binary_image_bin_start+0x58e64>:
   68e64:	80 3d 83 26 06 00 00 	cmp    BYTE PTR ds:0x62683,0x0
   68e6b:	74 50                	je     68ebd <wrf_entry+0x58881>
   68e6d:	80 3d 83 26 06 00 20 	cmp    BYTE PTR ds:0x62683,0x20
   68e74:	73 07                	jae    68e7d <wrf_entry+0x58841>
   68e76:	e8 4a 0c 00 00       	call   69ac5 <wrf_entry+0x59489>
   68e7b:	eb 40                	jmp    68ebd <wrf_entry+0x58881>

reference.elf:     file format elf32-i386


Disassembly of section .text:

0006919b <_binary_image_bin_start+0x5919b>:
   6919b:	c6 45 00 01          	mov    BYTE PTR [ebp+0x0],0x1
   6919f:	66 89 1f             	mov    WORD PTR [edi],bx
   691a2:	66 83 3f 00          	cmp    WORD PTR [edi],0x0
   691a6:	74 19                	je     691c1 <wrf_entry+0x58b85>
   691a8:	66 8b 55 2c          	mov    dx,WORD PTR [ebp+0x2c]
   691ac:	66 89 55 2a          	mov    WORD PTR [ebp+0x2a],dx
   691b0:	0f b7 17             	movzx  edx,WORD PTR [edi]
   691b3:	66 89 55 2c          	mov    WORD PTR [ebp+0x2c],dx
   691b7:	8b 14 95 1c 79 06 00 	mov    edx,DWORD PTR [edx*4+0x6791c]
   691be:	89 55 10             	mov    DWORD PTR [ebp+0x10],edx
   691c1:	88 47 02             	mov    BYTE PTR [edi+0x2],al
   691c4:	80 7f 02 00          	cmp    BYTE PTR [edi+0x2],0x0
   691c8:	74 06                	je     691d0 <wrf_entry+0x58b94>
   691ca:	8a 47 02             	mov    al,BYTE PTR [edi+0x2]
   691cd:	88 45 02             	mov    BYTE PTR [ebp+0x2],al
   691d0:	c6 45 0e 00          	mov    BYTE PTR [ebp+0xe],0x0
   691d4:	66 83 3f 00          	cmp    WORD PTR [edi],0x0
   691d8:	74 2e                	je     69208 <wrf_entry+0x58bcc>
   691da:	80 fd 03             	cmp    ch,0x3
   691dd:	74 29                	je     69208 <wrf_entry+0x58bcc>
   691df:	c6 45 0e 01          	mov    BYTE PTR [ebp+0xe],0x1
   691e3:	c7 45 04 00 00 00 00 	mov    DWORD PTR [ebp+0x4],0x0
   691ea:	0f b6 45 02          	movzx  eax,BYTE PTR [ebp+0x2]
   691ee:	8b 14 85 4c 2c 06 00 	mov    edx,DWORD PTR [eax*4+0x62c4c]
   691f5:	3b 14 85 4c 2b 06 00 	cmp    edx,DWORD PTR [eax*4+0x62b4c]
   691fc:	75 07                	jne    69205 <wrf_entry+0x58bc9>
   691fe:	8b 14 85 4c 2a 06 00 	mov    edx,DWORD PTR [eax*4+0x62a4c]

reference.elf:     file format elf32-i386


Disassembly of section .text:

00069b77 <_binary_image_bin_start+0x59b77>:
   69b77:	80 7e 0e 01          	cmp    BYTE PTR [esi+0xe],0x1
   69b7b:	75 48                	jne    69bc5 <wrf_entry+0x59589>
   69b7d:	c6 46 0e 00          	mov    BYTE PTR [esi+0xe],0x0
   69b81:	e8 a7 ef 00 00       	call   78b2d <wrf_entry+0x684f1>
   69b86:	3e 8b 1c ad 4c 29 06 	mov    ebx,DWORD PTR ds:[ebp*4+0x6294c]
   69b8d:	00
   69b8e:	3e 8b 0c ad 4c 2b 06 	mov    ecx,DWORD PTR ds:[ebp*4+0x62b4c]
   69b95:	00
   69b96:	03 cb                	add    ecx,ebx
   69b98:	3e 8b 14 ad 4c 2c 06 	mov    edx,DWORD PTR ds:[ebp*4+0x62c4c]
   69b9f:	00
   69ba0:	03 d3                	add    edx,ebx
   69ba2:	b4 08                	mov    ah,0x8
   69ba4:	3b ca                	cmp    ecx,edx
   69ba6:	75 0c                	jne    69bb4 <wrf_entry+0x59578>
   69ba8:	3e 8b 14 ad 4c 2a 06 	mov    edx,DWORD PTR ds:[ebp*4+0x62a4c]
   69baf:	00
   69bb0:	03 d3                	add    edx,ebx
   69bb2:	b4 00                	mov    ah,0x0
   69bb4:	8b 5e 04             	mov    ebx,DWORD PTR [esi+0x4]
   69bb7:	3e 03 1c ad 4c 29 06 	add    ebx,DWORD PTR ds:[ebp*4+0x6294c]
   69bbe:	00
   69bbf:	4a                   	dec    edx
   69bc0:	e8 ec ee 00 00       	call   78ab1 <wrf_entry+0x68475>

reference.elf:     file format elf32-i386


Disassembly of section .text:

00078ab1 <_binary_image_bin_start+0x68ab1>:
   78ab1:	50                   	push   eax
   78ab2:	53                   	push   ebx
   78ab3:	51                   	push   ecx
   78ab4:	52                   	push   edx
   78ab5:	66 50                	push   ax
   78ab7:	52                   	push   edx
   78ab8:	66 8b 15 85 26 06 00 	mov    dx,WORD PTR ds:0x62685
   78abf:	66 81 c2 02 01       	add    dx,0x102
   78ac4:	ee                   	out    dx,al
   78ac5:	66 42                	inc    dx
   78ac7:	b0 0a                	mov    al,0xa
   78ac9:	ee                   	out    dx,al
   78aca:	66 42                	inc    dx
   78acc:	8b c3                	mov    eax,ebx
   78ace:	c1 e8 07             	shr    eax,0x7
   78ad1:	66 ef                	out    dx,ax
   78ad3:	66 4a                	dec    dx
   78ad5:	b0 0b                	mov    al,0xb
   78ad7:	ee                   	out    dx,al
   78ad8:	66 42                	inc    dx
   78ada:	8b c3                	mov    eax,ebx
   78adc:	c1 e0 09             	shl    eax,0x9
   78adf:	66 ef                	out    dx,ax
   78ae1:	66 4a                	dec    dx
   78ae3:	b0 02                	mov    al,0x2
   78ae5:	ee                   	out    dx,al
   78ae6:	66 42                	inc    dx
   78ae8:	8b c1                	mov    eax,ecx
   78aea:	c1 e8 07             	shr    eax,0x7
   78aed:	66 ef                	out    dx,ax
   78aef:	66 4a                	dec    dx
   78af1:	b0 03                	mov    al,0x3
   78af3:	ee                   	out    dx,al
   78af4:	66 42                	inc    dx
   78af6:	8b c1                	mov    eax,ecx
   78af8:	c1 e0 09             	shl    eax,0x9
   78afb:	66 ef                	out    dx,ax
   78afd:	66 4a                	dec    dx
   78aff:	b0 04                	mov    al,0x4
   78b01:	ee                   	out    dx,al
   78b02:	66 42                	inc    dx
   78b04:	5b                   	pop    ebx
   78b05:	8b c3                	mov    eax,ebx
   78b07:	c1 e8 07             	shr    eax,0x7
   78b0a:	66 ef                	out    dx,ax
   78b0c:	66 4a                	dec    dx
   78b0e:	b0 05                	mov    al,0x5
   78b10:	ee                   	out    dx,al
   78b11:	66 42                	inc    dx
   78b13:	8b c3                	mov    eax,ebx
   78b15:	c1 e0 09             	shl    eax,0x9
   78b18:	66 ef                	out    dx,ax
   78b1a:	66 4a                	dec    dx
   78b1c:	b0 00                	mov    al,0x0
   78b1e:	ee                   	out    dx,al
   78b1f:	66 58                	pop    ax
   78b21:	86 e0                	xchg   al,ah
   78b23:	66 83 c2 02          	add    dx,0x2
   78b27:	ee                   	out    dx,al
   78b28:	5a                   	pop    edx
   78b29:	59                   	pop    ecx
   78b2a:	5b                   	pop    ebx
   78b2b:	58                   	pop    eax
   78b2c:	c3                   	ret
