
build/intro2-lifecycle-closure/intro2-lifecycle.elf:     file format elf32-i386


Disassembly of section .text:

0003eec6 <intro2_scene_prepare>:
   3eec6:	b8 00 00 00 00       	mov    eax,0x0
   3eecb:	b9 80 3e 00 00       	mov    ecx,0x3e80
   3eed0:	bf 00 00 0a 00       	mov    edi,0xa0000
   3eed5:	2b 3d 9e 07 01 00    	sub    edi,DWORD PTR ds:0x1079e
   3eedb:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   3eedd:	b8 00 00 00 00       	mov    eax,0x0
   3eee2:	b9 00 01 00 00       	mov    ecx,0x100
   3eee7:	be 49 03 01 00       	mov    esi,0x10349
   3eeec:	e8 c9 1a fd ff       	call   109ba <wrf_entry+0x371>
   3eef1:	e8 45 fe ff ff       	call   3ed3b <wrf_entry+0x2e6f2>
   3eef6:	c6 05 27 00 01 00 00 	mov    BYTE PTR ds:0x10027,0x0
   3eefd:	c7 05 47 24 03 00 0c 	mov    DWORD PTR ds:0x32447,0xc
   3ef04:	00 00 00
   3ef07:	b8 0c 19 01 00       	mov    eax,0x1190c
   3ef0c:	a3 85 0c 01 00       	mov    ds:0x10c85,eax
   3ef11:	c7 05 9d 39 05 00 00 	mov    DWORD PTR ds:0x5399d,0x0
   3ef18:	00 00 00
   3ef1b:	be 15 00 01 00       	mov    esi,0x10015
   3ef20:	bf 72 38 05 00       	mov    edi,0x53872
   3ef25:	8b 0d 23 00 01 00    	mov    ecx,DWORD PTR ds:0x10023
   3ef2b:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3ef2d:	e8 ae 53 ff ff       	call   342e0 <wrf_entry+0x23c97>
   3ef32:	e8 cd cc ff ff       	call   3bc04 <wrf_entry+0x2b5bb>
   3ef37:	b8 00 00 00 00       	mov    eax,0x0
   3ef3c:	b9 80 3e 00 00       	mov    ecx,0x3e80
   3ef41:	bf 00 00 0a 00       	mov    edi,0xa0000
   3ef46:	2b 3d 9e 07 01 00    	sub    edi,DWORD PTR ds:0x1079e
   3ef4c:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   3ef4e:	b8 00 00 00 00       	mov    eax,0x0
   3ef53:	b9 00 01 00 00       	mov    ecx,0x100
   3ef58:	be 49 03 01 00       	mov    esi,0x10349
   3ef5d:	e8 58 1a fd ff       	call   109ba <wrf_entry+0x371>
   3ef62:	e8 1e ce ff ff       	call   3bd85 <wrf_entry+0x2b73c>
   3ef67:	e8 08 e2 ff ff       	call   3d174 <wrf_entry+0x2cb2b>
   3ef6c:	b8 00 00 00 00       	mov    eax,0x0
   3ef71:	b9 80 3e 00 00       	mov    ecx,0x3e80
   3ef76:	bf 00 00 0a 00       	mov    edi,0xa0000
   3ef7b:	2b 3d 9e 07 01 00    	sub    edi,DWORD PTR ds:0x1079e
   3ef81:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   3ef83:	b8 00 00 00 00       	mov    eax,0x0
   3ef88:	b9 00 01 00 00       	mov    ecx,0x100
   3ef8d:	be 49 03 01 00       	mov    esi,0x10349
   3ef92:	e8 23 1a fd ff       	call   109ba <wrf_entry+0x371>
   3ef97:	e8 a8 e4 ff ff       	call   3d444 <wrf_entry+0x2cdfb>
   3ef9c:	c7 05 00 00 01 00 00 	mov    DWORD PTR ds:0x10000,0x0
   3efa3:	00 00 00
   3efa6:	c6 05 40 20 03 00 00 	mov    BYTE PTR ds:0x32040,0x0
   3efad:	c6 05 41 20 03 00 00 	mov    BYTE PTR ds:0x32041,0x0
   3efb4:	c6 05 42 20 03 00 00 	mov    BYTE PTR ds:0x32042,0x0
   3efbb:	c6 05 43 20 03 00 00 	mov    BYTE PTR ds:0x32043,0x0
   3efc2:	c6 05 44 20 03 00 00 	mov    BYTE PTR ds:0x32044,0x0
   3efc9:	c6 05 45 20 03 00 00 	mov    BYTE PTR ds:0x32045,0x0
   3efd0:	c6 05 46 20 03 00 00 	mov    BYTE PTR ds:0x32046,0x0
   3efd7:	c6 05 47 20 03 00 00 	mov    BYTE PTR ds:0x32047,0x0
   3efde:	c6 05 48 20 03 00 00 	mov    BYTE PTR ds:0x32048,0x0
   3efe5:	c6 05 49 20 03 00 00 	mov    BYTE PTR ds:0x32049,0x0
   3efec:	c6 05 4a 20 03 00 00 	mov    BYTE PTR ds:0x3204a,0x0
   3eff3:	c6 05 4b 20 03 00 00 	mov    BYTE PTR ds:0x3204b,0x0
   3effa:	c6 05 67 16 03 00 00 	mov    BYTE PTR ds:0x31667,0x0
   3f001:	c6 05 69 16 03 00 00 	mov    BYTE PTR ds:0x31669,0x0
   3f008:	c6 05 6b 16 03 00 00 	mov    BYTE PTR ds:0x3166b,0x0
   3f00f:	c6 05 6d 16 03 00 00 	mov    BYTE PTR ds:0x3166d,0x0
   3f016:	c6 05 6f 16 03 00 00 	mov    BYTE PTR ds:0x3166f,0x0
   3f01d:	c6 05 71 16 03 00 00 	mov    BYTE PTR ds:0x31671,0x0
   3f024:	c6 05 73 16 03 00 00 	mov    BYTE PTR ds:0x31673,0x0
   3f02b:	c6 05 75 16 03 00 00 	mov    BYTE PTR ds:0x31675,0x0
   3f032:	c3                   	ret

0003f033 <intro2_scene_frame>:
   3f033:	80 3d 04 0c 01 00 00 	cmp    BYTE PTR ds:0x10c04,0x0
   3f03a:	74 3f                	je     3f07b <intro2_scene_frame+0x48>
   3f03c:	be 60 ec 03 00       	mov    esi,0x3ec60
   3f041:	81 c6 c0 00 00 00    	add    esi,0xc0
   3f047:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   3f04e:	b8 00 00 00 00       	mov    eax,0x0
   3f053:	b9 80 3e 00 00       	mov    ecx,0x3e80
   3f058:	bf 00 00 0a 00       	mov    edi,0xa0000
   3f05d:	2b 3d 9e 07 01 00    	sub    edi,DWORD PTR ds:0x1079e
   3f063:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   3f065:	b8 00 00 00 00       	mov    eax,0x0
   3f06a:	b9 00 01 00 00       	mov    ecx,0x100
   3f06f:	be 49 03 01 00       	mov    esi,0x10349
   3f074:	e8 41 19 fd ff       	call   109ba <wrf_entry+0x371>
   3f079:	eb 4f                	jmp    3f0ca <intro2_scene_frame+0x97>
   3f07b:	e8 8f f5 ff ff       	call   3e60f <wrf_entry+0x2dfc6>
   3f080:	e8 02 fd ff ff       	call   3ed87 <wrf_entry+0x2e73e>
   3f085:	e8 67 5c ff ff       	call   34cf1 <wrf_entry+0x246a8>
   3f08a:	e8 cf 53 ff ff       	call   3445e <wrf_entry+0x23e15>
   3f08f:	83 3d 00 00 01 00 00 	cmp    DWORD PTR ds:0x10000,0x0
   3f096:	74 0b                	je     3f0a3 <intro2_scene_frame+0x70>
   3f098:	83 3d 00 00 01 00 01 	cmp    DWORD PTR ds:0x10000,0x1
   3f09f:	74 1a                	je     3f0bb <intro2_scene_frame+0x88>
   3f0a1:	eb 22                	jmp    3f0c5 <intro2_scene_frame+0x92>
   3f0a3:	e8 ab ed ff ff       	call   3de53 <wrf_entry+0x2d80a>
   3f0a8:	73 1a                	jae    3f0c4 <intro2_scene_frame+0x91>
   3f0aa:	c7 05 00 00 01 00 01 	mov    DWORD PTR ds:0x10000,0x1
   3f0b1:	00 00 00
   3f0b4:	e8 cc cc ff ff       	call   3bd85 <wrf_entry+0x2b73c>
   3f0b9:	eb 09                	jmp    3f0c4 <intro2_scene_frame+0x91>
   3f0bb:	e8 51 d6 ff ff       	call   3c711 <wrf_entry+0x2c0c8>
   3f0c0:	73 02                	jae    3f0c4 <intro2_scene_frame+0x91>
   3f0c2:	eb 01                	jmp    3f0c5 <intro2_scene_frame+0x92>
   3f0c4:	c3                   	ret
   3f0c5:	e8 9e fd ff ff       	call   3ee68 <wrf_entry+0x2e81f>
   3f0ca:	e8 92 fc ff ff       	call   3ed61 <wrf_entry+0x2e718>
   3f0cf:	c6 05 4e 31 03 00 01 	mov    BYTE PTR ds:0x3314e,0x1
   3f0d6:	c6 05 4c 31 03 00 00 	mov    BYTE PTR ds:0x3314c,0x0
   3f0dd:	c3                   	ret

build/intro2-lifecycle-closure/intro2-lifecycle.elf:     file format elf32-i386


Disassembly of section .text:

00069f62 <intro2_scene_frame+0x2af2f>:
   69f62:	9c                   	pushf
   69f63:	60                   	pusha
   69f64:	06                   	push   es
   69f65:	1e                   	push   ds
   69f66:	07                   	pop    es
   69f67:	fc                   	cld
   69f68:	e8 6a 06 00 00       	call   6a5d7 <intro2_scene_frame+0x2b5a4>
   69f6d:	07                   	pop    es
   69f6e:	61                   	popa
   69f6f:	9d                   	popf
   69f70:	e9 be 50 fd ff       	jmp    3f033 <intro2_scene_frame>

build/intro2-lifecycle-closure/intro2-lifecycle.elf:     file format elf32-i386


Disassembly of section .text:

0003ed3b <_binary_image_bin_start+0x2ed3b>:
   3ed3b:	60                   	pusha
   3ed3c:	be 00 00 0a 00       	mov    esi,0xa0000
   3ed41:	2b 35 9e 07 01 00    	sub    esi,DWORD PTR ds:0x1079e
   3ed47:	81 c6 00 fa 00 00    	add    esi,0xfa00
   3ed4d:	bf 60 ec 03 00       	mov    edi,0x3ec60
   3ed52:	b9 18 00 00 00       	mov    ecx,0x18
   3ed57:	c1 e1 03             	shl    ecx,0x3
   3ed5a:	83 c1 1b             	add    ecx,0x1b
   3ed5d:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3ed5f:	61                   	popa
   3ed60:	c3                   	ret
   3ed61:	60                   	pusha
   3ed62:	be 60 ec 03 00       	mov    esi,0x3ec60
   3ed67:	bf 00 00 0a 00       	mov    edi,0xa0000
   3ed6c:	2b 3d 9e 07 01 00    	sub    edi,DWORD PTR ds:0x1079e
   3ed72:	81 c7 00 fa 00 00    	add    edi,0xfa00
   3ed78:	b9 18 00 00 00       	mov    ecx,0x18
   3ed7d:	c1 e1 03             	shl    ecx,0x3
   3ed80:	83 c1 1b             	add    ecx,0x1b
   3ed83:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   3ed85:	61                   	popa
   3ed86:	c3                   	ret
