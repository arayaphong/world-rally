
reference.elf:     file format elf32-i386


Disassembly of section .text:

00068ad1 <_binary_image_bin_start+0x58ad1>:
   68ad1:	8a 47 19             	mov    al,BYTE PTR [edi+0x19]
   68ad4:	88 83 4c 2d 06 00    	mov    BYTE PTR [ebx+0x62d4c],al
   68ada:	8a 47 18             	mov    al,BYTE PTR [edi+0x18]
   68add:	c0 e0 04             	shl    al,0x4
   68ae0:	c0 f8 04             	sar    al,0x4
   68ae3:	88 83 8c 2d 06 00    	mov    BYTE PTR [ebx+0x62d8c],al

reference.elf:     file format elf32-i386


Disassembly of section .text:

00069413 <_binary_image_bin_start+0x59413>:
   69413:	c6 43 0e 00          	mov    BYTE PTR [ebx+0xe],0x0
   69417:	66 83 3f 00          	cmp    WORD PTR [edi],0x0
   6941b:	74 34                	je     69451 <wrf_entry+0x58e15>
   6941d:	8a 56 02             	mov    dl,BYTE PTR [esi+0x2]
   69420:	80 e2 0f             	and    dl,0xf
   69423:	80 fa 03             	cmp    dl,0x3
   69426:	74 29                	je     69451 <wrf_entry+0x58e15>
   69428:	c6 43 0e 01          	mov    BYTE PTR [ebx+0xe],0x1
   6942c:	c7 43 04 00 00 00 00 	mov    DWORD PTR [ebx+0x4],0x0
   69433:	0f b6 43 02          	movzx  eax,BYTE PTR [ebx+0x2]
   69437:	8b 14 85 4c 2c 06 00 	mov    edx,DWORD PTR [eax*4+0x62c4c]
   6943e:	3b 14 85 4c 2b 06 00 	cmp    edx,DWORD PTR [eax*4+0x62b4c]
   69445:	75 07                	jne    6944e <wrf_entry+0x58e12>
   69447:	8b 14 85 4c 2a 06 00 	mov    edx,DWORD PTR [eax*4+0x62a4c]
   6944e:	89 53 08             	mov    DWORD PTR [ebx+0x8],edx
   69451:	80 7f 02 00          	cmp    BYTE PTR [edi+0x2],0x0
   69455:	74 19                	je     69470 <wrf_entry+0x58e34>
   69457:	0f b6 43 02          	movzx  eax,BYTE PTR [ebx+0x2]
   6945b:	8a 90 4c 2d 06 00    	mov    dl,BYTE PTR [eax+0x62d4c]
   69461:	88 53 14             	mov    BYTE PTR [ebx+0x14],dl
   69464:	88 53 18             	mov    BYTE PTR [ebx+0x18],dl
   69467:	8a 90 8c 2d 06 00    	mov    dl,BYTE PTR [eax+0x62d8c]
   6946d:	88 53 16             	mov    BYTE PTR [ebx+0x16],dl

reference.elf:     file format elf32-i386


Disassembly of section .text:

00069515 <_binary_image_bin_start+0x59515>:
   69515:	bb 14 2e 06 00       	mov    ebx,0x62e14
   6951a:	bf cc 2d 06 00       	mov    edi,0x62dcc
   6951f:	8b 0d 9d 26 06 00    	mov    ecx,DWORD PTR ds:0x6269d
   69525:	03 0d a1 26 06 00    	add    ecx,DWORD PTR ds:0x626a1
   6952b:	83 f9 00             	cmp    ecx,0x0
   6952e:	74 24                	je     69554 <wrf_entry+0x58f18>
   69530:	51                   	push   ecx
   69531:	0f b6 47 04          	movzx  eax,BYTE PTR [edi+0x4]
   69535:	8b 04 85 95 95 06 00 	mov    eax,DWORD PTR [eax*4+0x69595]
   6953c:	ff d0                	call   eax
   6953e:	fe 43 3c             	inc    BYTE PTR [ebx+0x3c]
   69541:	80 7b 3c 02          	cmp    BYTE PTR [ebx+0x3c],0x2
   69545:	76 04                	jbe    6954b <wrf_entry+0x58f0f>
   69547:	c6 43 3c 00          	mov    BYTE PTR [ebx+0x3c],0x0
   6954b:	83 c3 4a             	add    ebx,0x4a
   6954e:	83 c7 06             	add    edi,0x6
   69551:	59                   	pop    ecx
   69552:	e2 dc                	loop   69530 <wrf_entry+0x58ef4>
   69554:	c3                   	ret
   69555:	bb 14 2e 06 00       	mov    ebx,0x62e14
   6955a:	bf cc 2d 06 00       	mov    edi,0x62dcc
   6955f:	8b 0d 9d 26 06 00    	mov    ecx,DWORD PTR ds:0x6269d
   69565:	03 0d a1 26 06 00    	add    ecx,DWORD PTR ds:0x626a1
   6956b:	83 f9 00             	cmp    ecx,0x0
   6956e:	74 24                	je     69594 <wrf_entry+0x58f58>
   69570:	51                   	push   ecx
   69571:	0f b6 47 04          	movzx  eax,BYTE PTR [edi+0x4]
   69575:	8b 04 85 15 96 06 00 	mov    eax,DWORD PTR [eax*4+0x69615]
   6957c:	ff d0                	call   eax
   6957e:	fe 43 3c             	inc    BYTE PTR [ebx+0x3c]
   69581:	80 7b 3c 02          	cmp    BYTE PTR [ebx+0x3c],0x2
   69585:	76 04                	jbe    6958b <wrf_entry+0x58f4f>
   69587:	c6 43 3c 00          	mov    BYTE PTR [ebx+0x3c],0x0
   6958b:	83 c3 4a             	add    ebx,0x4a
   6958e:	83 c7 06             	add    edi,0x6
   69591:	59                   	pop    ecx
   69592:	e2 dc                	loop   69570 <wrf_entry+0x58f34>
   69594:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

0006996f <_binary_image_bin_start+0x5996f>:
   6996f:	c3                   	ret
   69970:	c3                   	ret
   69971:	c3                   	ret
   69972:	8a 43 2e             	mov    al,BYTE PTR [ebx+0x2e]
   69975:	c0 e0 04             	shl    al,0x4
   69978:	c0 f8 04             	sar    al,0x4
   6997b:	88 43 16             	mov    BYTE PTR [ebx+0x16],al
   6997e:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

00069a3f <_binary_image_bin_start+0x59a3f>:
   69a3f:	c3                   	ret
   69a40:	8a 43 2e             	mov    al,BYTE PTR [ebx+0x2e]
   69a43:	24 0f                	and    al,0xf
   69a45:	88 43 44             	mov    BYTE PTR [ebx+0x44],al
   69a48:	c6 43 46 01          	mov    BYTE PTR [ebx+0x46],0x1
   69a4c:	c7 43 10 00 00 00 00 	mov    DWORD PTR [ebx+0x10],0x0
   69a53:	c3                   	ret
   69a54:	c3                   	ret
   69a55:	80 7b 46 00          	cmp    BYTE PTR [ebx+0x46],0x0
   69a59:	74 1b                	je     69a76 <wrf_entry+0x5943a>
   69a5b:	fe 4b 44             	dec    BYTE PTR [ebx+0x44]
   69a5e:	80 7b 44 00          	cmp    BYTE PTR [ebx+0x44],0x0
   69a62:	7f 12                	jg     69a76 <wrf_entry+0x5943a>
   69a64:	c6 43 46 00          	mov    BYTE PTR [ebx+0x46],0x0
   69a68:	0f b7 43 2c          	movzx  eax,WORD PTR [ebx+0x2c]
   69a6c:	8b 04 85 1c 79 06 00 	mov    eax,DWORD PTR [eax*4+0x6791c]
   69a73:	89 43 10             	mov    DWORD PTR [ebx+0x10],eax
   69a76:	c3                   	ret
   69a77:	c3                   	ret
   69a78:	8a 43 2e             	mov    al,BYTE PTR [ebx+0x2e]
   69a7b:	24 0f                	and    al,0xf
   69a7d:	a2 4a 29 06 00       	mov    ds:0x6294a,al
   69a82:	c3                   	ret
   69a83:	c3                   	ret
   69a84:	8a 47 05             	mov    al,BYTE PTR [edi+0x5]
   69a87:	3c 00                	cmp    al,0x0
   69a89:	74 39                	je     69ac4 <wrf_entry+0x59488>
   69a8b:	3c 1f                	cmp    al,0x1f
   69a8d:	76 28                	jbe    69ab7 <wrf_entry+0x5947b>
   69a8f:	0f b6 c8             	movzx  ecx,al
   69a92:	89 0d ba 26 06 00    	mov    DWORD PTR ds:0x626ba,ecx
   69a98:	0f b7 05 87 26 06 00 	movzx  eax,WORD PTR ds:0x62687
   69a9f:	ba 7d 00 00 00       	mov    edx,0x7d
   69aa4:	f7 e2                	mul    edx
   69aa6:	f7 f1                	div    ecx
   69aa8:	99                   	cdq
   69aa9:	b9 32 00 00 00       	mov    ecx,0x32
   69aae:	f7 f1                	div    ecx
   69ab0:	a3 aa 26 06 00       	mov    ds:0x626aa,eax
   69ab5:	eb 0d                	jmp    69ac4 <wrf_entry+0x59488>
   69ab7:	0f b6 c0             	movzx  eax,al
   69aba:	a3 b2 26 06 00       	mov    ds:0x626b2,eax
   69abf:	a3 b6 26 06 00       	mov    ds:0x626b6,eax
   69ac4:	c3                   	ret
