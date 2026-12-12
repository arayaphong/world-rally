build/intro2-name-closure/name.elf:     file format elf32-i386


Disassembly of section .text:

0003c822 <_binary_image_bin_start+0x2c822>:
   3c822:	83 3d ea c4 03 00 02 	cmp    DWORD PTR ds:0x3c4ea,0x2
   3c829:	75 34                	jne    3c85f <wrf_entry+0x2c216>
   3c82b:	83 3d 7d 5d 03 00 01 	cmp    DWORD PTR ds:0x35d7d,0x1
   3c832:	74 22                	je     3c856 <wrf_entry+0x2c20d>
   3c834:	e8 d2 03 00 00       	call   3cc0b <intro2_name_tick>
   3c839:	73 24                	jae    3c85f <wrf_entry+0x2c216>
   3c83b:	c7 05 7d 5d 03 00 01 	mov    DWORD PTR ds:0x35d7d,0x1
   3c842:	00 00 00
   3c845:	c7 05 6f e2 03 00 02 	mov    DWORD PTR ds:0x3e26f,0x2
   3c84c:	00 00 00
   3c84f:	c6 05 83 e2 03 00 02 	mov    BYTE PTR ds:0x3e283,0x2
   3c856:	83 3d 6f e2 03 00 00 	cmp    DWORD PTR ds:0x3e26f,0x0
   3c85d:	74 02                	je     3c861 <wrf_entry+0x2c218>
   3c85f:	f8                   	clc
   3c860:	c3                   	ret

build/intro2-name-closure/name.elf:     file format elf32-i386


Disassembly of section .text:

0003c96a <intro2_name_legacy_direct>:
   3c96a:	60                   	pusha
   3c96b:	a0 1c 48 02 00       	mov    al,ds:0x2481c
   3c970:	0f ba e0 07          	bt     eax,0x7
   3c974:	73 0c                	jae    3c982 <intro2_name_legacy_direct+0x18>
   3c976:	c7 05 77 cc 03 00 00 	mov    DWORD PTR ds:0x3cc77,0x0
   3c97d:	00 00 00
   3c980:	eb 39                	jmp    3c9bb <intro2_name_legacy_direct+0x51>
   3c982:	83 3d 77 cc 03 00 01 	cmp    DWORD PTR ds:0x3cc77,0x1
   3c989:	74 30                	je     3c9bb <intro2_name_legacy_direct+0x51>
   3c98b:	c7 05 77 cc 03 00 01 	mov    DWORD PTR ds:0x3cc77,0x1
   3c992:	00 00 00
   3c995:	bb 7b cc 03 00       	mov    ebx,0x3cc7b
   3c99a:	d7                   	xlat   BYTE PTR ds:[ebx]
   3c99b:	3c 5f                	cmp    al,0x5f
   3c99d:	74 1c                	je     3c9bb <intro2_name_legacy_direct+0x51>
   3c99f:	8b 0d 67 cc 03 00    	mov    ecx,DWORD PTR ds:0x3cc67
   3c9a5:	88 81 63 cc 03 00    	mov    BYTE PTR [ecx+0x3cc63],al
   3c9ab:	ff 05 67 cc 03 00    	inc    DWORD PTR ds:0x3cc67
   3c9b1:	a1 6b cc 03 00       	mov    eax,ds:0x3cc6b
   3c9b6:	a3 6f cc 03 00       	mov    ds:0x3cc6f,eax
   3c9bb:	61                   	popa
   3c9bc:	c3                   	ret

0003c9bd <intro2_name_poll>:
   3c9bd:	60                   	pusha
   3c9be:	80 3d 50 0c 01 00 00 	cmp    BYTE PTR ds:0x10c50,0x0
   3c9c5:	75 2a                	jne    3c9f1 <intro2_name_poll+0x34>
   3c9c7:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   3c9ce:	75 0a                	jne    3c9da <intro2_name_poll+0x1d>
   3c9d0:	0f ba 25 18 20 03 00 	bt     DWORD PTR ds:0x32018,0x9
   3c9d7:	09
   3c9d8:	72 17                	jb     3c9f1 <intro2_name_poll+0x34>
   3c9da:	66 0f ba 25 81 16 03 	bt     WORD PTR ds:0x31681,0x1
   3c9e1:	00 01
   3c9e3:	72 0c                	jb     3c9f1 <intro2_name_poll+0x34>
   3c9e5:	c7 05 08 cd 03 00 00 	mov    DWORD PTR ds:0x3cd08,0x0
   3c9ec:	00 00 00
   3c9ef:	eb 69                	jmp    3ca5a <intro2_name_poll+0x9d>
   3c9f1:	83 3d 08 cd 03 00 01 	cmp    DWORD PTR ds:0x3cd08,0x1
   3c9f8:	74 60                	je     3ca5a <intro2_name_poll+0x9d>
   3c9fa:	83 3d 0c cd 03 00 01 	cmp    DWORD PTR ds:0x3cd0c,0x1
   3ca01:	74 57                	je     3ca5a <intro2_name_poll+0x9d>
   3ca03:	c7 05 08 cd 03 00 01 	mov    DWORD PTR ds:0x3cd08,0x1
   3ca0a:	00 00 00
   3ca0d:	66 50                	push   ax
   3ca0f:	66 53                	push   bx
   3ca11:	66 51                	push   cx
   3ca13:	52                   	push   edx
   3ca14:	b0 25                	mov    al,0x25
   3ca16:	66 bb 54 01          	mov    bx,0x154
   3ca1a:	66 b9 00 00          	mov    cx,0x0
   3ca1e:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   3ca24:	e8 58 da 01 00       	call   5a481 <intro2_name_tick+0x1d876>
   3ca29:	5a                   	pop    edx
   3ca2a:	66 59                	pop    cx
   3ca2c:	66 5b                	pop    bx
   3ca2e:	66 58                	pop    ax
   3ca30:	a1 db cc 03 00       	mov    eax,ds:0x3ccdb
   3ca35:	40                   	inc    eax
   3ca36:	3d 08 cd 03 00       	cmp    eax,0x3cd08
   3ca3b:	7c 05                	jl     3ca42 <intro2_name_poll+0x85>
   3ca3d:	b8 df cc 03 00       	mov    eax,0x3ccdf
   3ca42:	a3 db cc 03 00       	mov    ds:0x3ccdb,eax
   3ca47:	8a 00                	mov    al,BYTE PTR [eax]
   3ca49:	8b 0d 67 cc 03 00    	mov    ecx,DWORD PTR ds:0x3cc67
   3ca4f:	88 81 63 cc 03 00    	mov    BYTE PTR [ecx+0x3cc63],al
   3ca55:	e9 34 01 00 00       	jmp    3cb8e <intro2_name_poll+0x1d1>
   3ca5a:	80 3d 4e 0c 01 00 00 	cmp    BYTE PTR ds:0x10c4e,0x0
   3ca61:	75 2a                	jne    3ca8d <intro2_name_poll+0xd0>
   3ca63:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   3ca6a:	75 0a                	jne    3ca76 <intro2_name_poll+0xb9>
   3ca6c:	0f ba 25 18 20 03 00 	bt     DWORD PTR ds:0x32018,0x8
   3ca73:	08
   3ca74:	72 17                	jb     3ca8d <intro2_name_poll+0xd0>
   3ca76:	66 0f ba 25 81 16 03 	bt     WORD PTR ds:0x31681,0x0
   3ca7d:	00 00
   3ca7f:	72 0c                	jb     3ca8d <intro2_name_poll+0xd0>
   3ca81:	c7 05 0c cd 03 00 00 	mov    DWORD PTR ds:0x3cd0c,0x0
   3ca88:	00 00 00
   3ca8b:	eb 6a                	jmp    3caf7 <intro2_name_poll+0x13a>
   3ca8d:	83 3d 0c cd 03 00 01 	cmp    DWORD PTR ds:0x3cd0c,0x1
   3ca94:	74 61                	je     3caf7 <intro2_name_poll+0x13a>
   3ca96:	83 3d 08 cd 03 00 01 	cmp    DWORD PTR ds:0x3cd08,0x1
   3ca9d:	74 58                	je     3caf7 <intro2_name_poll+0x13a>
   3ca9f:	c7 05 0c cd 03 00 01 	mov    DWORD PTR ds:0x3cd0c,0x1
   3caa6:	00 00 00
   3caa9:	66 50                	push   ax
   3caab:	66 53                	push   bx
   3caad:	66 51                	push   cx
   3caaf:	52                   	push   edx
   3cab0:	b0 25                	mov    al,0x25
   3cab2:	66 bb 54 01          	mov    bx,0x154
   3cab6:	66 b9 00 00          	mov    cx,0x0
   3caba:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   3cac0:	e8 bc d9 01 00       	call   5a481 <intro2_name_tick+0x1d876>
   3cac5:	5a                   	pop    edx
   3cac6:	66 59                	pop    cx
   3cac8:	66 5b                	pop    bx
   3caca:	66 58                	pop    ax
   3cacc:	a1 db cc 03 00       	mov    eax,ds:0x3ccdb
   3cad1:	48                   	dec    eax
   3cad2:	3d df cc 03 00       	cmp    eax,0x3ccdf
   3cad7:	7f 06                	jg     3cadf <intro2_name_poll+0x122>
   3cad9:	b8 08 cd 03 00       	mov    eax,0x3cd08
   3cade:	48                   	dec    eax
   3cadf:	a3 db cc 03 00       	mov    ds:0x3ccdb,eax
   3cae4:	8a 00                	mov    al,BYTE PTR [eax]
   3cae6:	8b 0d 67 cc 03 00    	mov    ecx,DWORD PTR ds:0x3cc67
   3caec:	88 81 63 cc 03 00    	mov    BYTE PTR [ecx+0x3cc63],al
   3caf2:	e9 97 00 00 00       	jmp    3cb8e <intro2_name_poll+0x1d1>
   3caf7:	80 3d 1f 0c 01 00 00 	cmp    BYTE PTR ds:0x10c1f,0x0
   3cafe:	75 35                	jne    3cb35 <intro2_name_poll+0x178>
   3cb00:	80 3d 3c 0c 01 00 00 	cmp    BYTE PTR ds:0x10c3c,0x0
   3cb07:	75 2c                	jne    3cb35 <intro2_name_poll+0x178>
   3cb09:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   3cb10:	75 0c                	jne    3cb1e <intro2_name_poll+0x161>
   3cb12:	f7 05 18 20 03 00 ff 	test   DWORD PTR ds:0x32018,0xff
   3cb19:	00 00 00
   3cb1c:	75 17                	jne    3cb35 <intro2_name_poll+0x178>
   3cb1e:	66 f7 05 81 16 03 00 	test   WORD PTR ds:0x31681,0xf0
   3cb25:	f0 00
   3cb27:	75 0c                	jne    3cb35 <intro2_name_poll+0x178>
   3cb29:	c7 05 10 cd 03 00 00 	mov    DWORD PTR ds:0x3cd10,0x0
   3cb30:	00 00 00
   3cb33:	eb 59                	jmp    3cb8e <intro2_name_poll+0x1d1>
   3cb35:	83 3d 10 cd 03 00 01 	cmp    DWORD PTR ds:0x3cd10,0x1
   3cb3c:	74 50                	je     3cb8e <intro2_name_poll+0x1d1>
   3cb3e:	c7 05 10 cd 03 00 01 	mov    DWORD PTR ds:0x3cd10,0x1
   3cb45:	00 00 00
   3cb48:	66 50                	push   ax
   3cb4a:	66 53                	push   bx
   3cb4c:	66 51                	push   cx
   3cb4e:	52                   	push   edx
   3cb4f:	b0 26                	mov    al,0x26
   3cb51:	66 bb 54 01          	mov    bx,0x154
   3cb55:	66 b9 00 00          	mov    cx,0x0
   3cb59:	8b 15 9d 39 05 00    	mov    edx,DWORD PTR ds:0x5399d
   3cb5f:	e8 1d d9 01 00       	call   5a481 <intro2_name_tick+0x1d876>
   3cb64:	5a                   	pop    edx
   3cb65:	66 59                	pop    cx
   3cb67:	66 5b                	pop    bx
   3cb69:	66 58                	pop    ax
   3cb6b:	b8 df cc 03 00       	mov    eax,0x3ccdf
   3cb70:	a3 db cc 03 00       	mov    ds:0x3ccdb,eax
   3cb75:	ff 05 67 cc 03 00    	inc    DWORD PTR ds:0x3cc67
   3cb7b:	a1 67 cc 03 00       	mov    eax,ds:0x3cc67
   3cb80:	83 f8 03             	cmp    eax,0x3
   3cb83:	7d 07                	jge    3cb8c <intro2_name_poll+0x1cf>
   3cb85:	c6 80 63 cc 03 00 61 	mov    BYTE PTR [eax+0x3cc63],0x61
   3cb8c:	eb 00                	jmp    3cb8e <intro2_name_poll+0x1d1>
   3cb8e:	61                   	popa
   3cb8f:	c3                   	ret
   3cb90:	60                   	pusha
   3cb91:	c7 05 57 cc 03 00 ff 	mov    DWORD PTR ds:0x3cc57,0xffffffff
   3cb98:	ff ff ff
   3cb9b:	c7 05 5b cc 03 00 24 	mov    DWORD PTR ds:0x3cc5b,0x24
   3cba2:	00 00 00
   3cba5:	c7 05 67 cc 03 00 00 	mov    DWORD PTR ds:0x3cc67,0x0
   3cbac:	00 00 00
   3cbaf:	c7 05 6b cc 03 00 0a 	mov    DWORD PTR ds:0x3cc6b,0xa
   3cbb6:	00 00 00
   3cbb9:	c7 05 6f cc 03 00 0a 	mov    DWORD PTR ds:0x3cc6f,0xa
   3cbc0:	00 00 00
   3cbc3:	c7 05 73 cc 03 00 00 	mov    DWORD PTR ds:0x3cc73,0x0
   3cbca:	00 00 00
   3cbcd:	c7 05 77 cc 03 00 00 	mov    DWORD PTR ds:0x3cc77,0x0
   3cbd4:	00 00 00
   3cbd7:	b8 df cc 03 00       	mov    eax,0x3ccdf
   3cbdc:	a3 db cc 03 00       	mov    ds:0x3ccdb,eax
   3cbe1:	c7 05 08 cd 03 00 00 	mov    DWORD PTR ds:0x3cd08,0x0
   3cbe8:	00 00 00
   3cbeb:	c7 05 0c cd 03 00 00 	mov    DWORD PTR ds:0x3cd0c,0x0
   3cbf2:	00 00 00
   3cbf5:	c7 05 10 cd 03 00 00 	mov    DWORD PTR ds:0x3cd10,0x0
   3cbfc:	00 00 00
   3cbff:	c7 05 53 cc 03 00 00 	mov    DWORD PTR ds:0x3cc53,0x0
   3cc06:	00 00 00
   3cc09:	61                   	popa
   3cc0a:	c3                   	ret

0003cc0b <intro2_name_tick>:
   3cc0b:	60                   	pusha
   3cc0c:	c7 05 53 cc 03 00 01 	mov    DWORD PTR ds:0x3cc53,0x1
   3cc13:	00 00 00
   3cc16:	e8 75 fc ff ff       	call   3c890 <wrf_entry+0x2c247>
   3cc1b:	e8 9d fd ff ff       	call   3c9bd <intro2_name_poll>
   3cc20:	83 3d 67 cc 03 00 03 	cmp    DWORD PTR ds:0x3cc67,0x3
   3cc27:	7d 05                	jge    3cc2e <intro2_name_tick+0x23>
   3cc29:	eb 00                	jmp    3cc2b <intro2_name_tick+0x20>
   3cc2b:	61                   	popa
   3cc2c:	f8                   	clc
   3cc2d:	c3                   	ret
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
