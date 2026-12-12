
build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

0004411a <_binary_image_bin_start+0x3411a>:
   4411a:	60                   	pusha
   4411b:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   44122:	0f 85 a7 00 00 00    	jne    441cf <wrf_entry+0x2425f>
   44128:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   4412f:	74 6a                	je     4419b <wrf_entry+0x2422b>
   44131:	c6 05 13 00 01 00 01 	mov    BYTE PTR ds:0x10013,0x1
   44138:	c6 05 14 00 01 00 00 	mov    BYTE PTR ds:0x10014,0x0
   4413f:	66 c7 05 2d 00 01 00 	mov    WORD PTR ds:0x1002d,0x20
   44146:	20 00
   44148:	66 c7 05 2f 00 01 00 	mov    WORD PTR ds:0x1002f,0x4
   4414f:	04 00
   44151:	66 c7 05 31 00 01 00 	mov    WORD PTR ds:0x10031,0x100
   44158:	00 01
   4415a:	66 c7 05 33 00 01 00 	mov    WORD PTR ds:0x10033,0x200
   44161:	00 02
   44163:	66 c7 05 35 00 01 00 	mov    WORD PTR ds:0x10035,0x40
   4416a:	40 00
   4416c:	66 c7 05 37 00 01 00 	mov    WORD PTR ds:0x10037,0x8
   44173:	08 00
   44175:	bb f0 09 01 00       	mov    ebx,0x109f0
   4417a:	83 c3 40             	add    ebx,0x40
   4417d:	c7 03 03 00 00 00    	mov    DWORD PTR [ebx],0x3
   44183:	83 c3 20             	add    ebx,0x20
   44186:	c7 43 04 f9 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130f9
   4418d:	83 c3 20             	add    ebx,0x20
   44190:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   44196:	e9 69 01 00 00       	jmp    44304 <wrf_entry+0x24394>
   4419b:	c6 05 13 00 01 00 00 	mov    BYTE PTR ds:0x10013,0x0
   441a2:	c6 05 14 00 01 00 00 	mov    BYTE PTR ds:0x10014,0x0
   441a9:	bb f0 09 01 00       	mov    ebx,0x109f0
   441ae:	83 c3 40             	add    ebx,0x40
   441b1:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   441b7:	83 c3 20             	add    ebx,0x20
   441ba:	c7 43 04 d0 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130d0
   441c1:	83 c3 20             	add    ebx,0x20
   441c4:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   441ca:	e9 35 01 00 00       	jmp    44304 <wrf_entry+0x24394>
   441cf:	e8 0a c3 fd ff       	call   204de <wrf_entry+0x56e>
   441d4:	a1 c7 0f 04 00       	mov    eax,ds:0x40fc7
   441d9:	e8 f9 cf ff ff       	call   411d7 <wrf_entry+0x21267>
   441de:	83 f8 00             	cmp    eax,0x0
   441e1:	0f 84 ee 00 00 00    	je     442d5 <wrf_entry+0x24365>
   441e7:	80 3d 14 00 01 00 01 	cmp    BYTE PTR ds:0x10014,0x1
   441ee:	0f 84 e1 00 00 00    	je     442d5 <wrf_entry+0x24365>
   441f4:	66 c7 05 e7 0f 04 00 	mov    WORD PTR ds:0x40fe7,0x0
   441fb:	00 00
   441fd:	66 c7 05 ed 0f 04 00 	mov    WORD PTR ds:0x40fed,0x0
   44204:	00 00
   44206:	66 89 0d e9 0f 04 00 	mov    WORD PTR ds:0x40fe9,cx
   4420d:	66 89 15 ef 0f 04 00 	mov    WORD PTR ds:0x40fef,dx
   44214:	66 d1 e1             	shl    cx,1
   44217:	66 d1 e2             	shl    dx,1
   4421a:	66 89 0d eb 0f 04 00 	mov    WORD PTR ds:0x40feb,cx
   44221:	66 89 15 f1 0f 04 00 	mov    WORD PTR ds:0x40ff1,dx
   44228:	66 a1 e7 0f 04 00    	mov    ax,ds:0x40fe7
   4422e:	66 a3 21 00 01 00    	mov    ds:0x10021,ax
   44234:	66 a1 ed 0f 04 00    	mov    ax,ds:0x40fed
   4423a:	66 a3 23 00 01 00    	mov    ds:0x10023,ax
   44240:	66 a1 e9 0f 04 00    	mov    ax,ds:0x40fe9
   44246:	66 a3 25 00 01 00    	mov    ds:0x10025,ax
   4424c:	66 a1 ef 0f 04 00    	mov    ax,ds:0x40fef
   44252:	66 a3 27 00 01 00    	mov    ds:0x10027,ax
   44258:	66 a1 eb 0f 04 00    	mov    ax,ds:0x40feb
   4425e:	66 a3 29 00 01 00    	mov    ds:0x10029,ax
   44264:	66 a1 f1 0f 04 00    	mov    ax,ds:0x40ff1
   4426a:	66 a3 2b 00 01 00    	mov    ds:0x1002b,ax
   44270:	e8 f0 cf ff ff       	call   41265 <wrf_entry+0x212f5>
   44275:	c6 05 14 00 01 00 01 	mov    BYTE PTR ds:0x10014,0x1
   4427c:	66 c7 05 2d 00 01 00 	mov    WORD PTR ds:0x1002d,0x4
   44283:	04 00
   44285:	66 c7 05 2f 00 01 00 	mov    WORD PTR ds:0x1002f,0x8
   4428c:	08 00
   4428e:	66 c7 05 31 00 01 00 	mov    WORD PTR ds:0x10031,0x1
   44295:	01 00
   44297:	66 c7 05 33 00 01 00 	mov    WORD PTR ds:0x10033,0x2
   4429e:	02 00
   442a0:	66 c7 05 35 00 01 00 	mov    WORD PTR ds:0x10035,0x10
   442a7:	10 00
   442a9:	66 c7 05 37 00 01 00 	mov    WORD PTR ds:0x10037,0x20
   442b0:	20 00
   442b2:	bb f0 09 01 00       	mov    ebx,0x109f0
   442b7:	83 c3 40             	add    ebx,0x40
   442ba:	c7 03 03 00 00 00    	mov    DWORD PTR [ebx],0x3
   442c0:	83 c3 20             	add    ebx,0x20
   442c3:	c7 43 04 f9 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130f9
   442ca:	83 c3 20             	add    ebx,0x20
   442cd:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   442d3:	eb 2f                	jmp    44304 <wrf_entry+0x24394>
   442d5:	c6 05 cb 0f 04 00 ff 	mov    BYTE PTR ds:0x40fcb,0xff
   442dc:	c6 05 14 00 01 00 00 	mov    BYTE PTR ds:0x10014,0x0
   442e3:	bb f0 09 01 00       	mov    ebx,0x109f0
   442e8:	83 c3 40             	add    ebx,0x40
   442eb:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   442f1:	83 c3 20             	add    ebx,0x20
   442f4:	c7 43 04 d0 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130d0
   442fb:	83 c3 20             	add    ebx,0x20
   442fe:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   44304:	be f0 09 01 00       	mov    esi,0x109f0
   44309:	e8 46 43 00 00       	call   48654 <wrf_entry+0x286e4>
   4430e:	e8 cb c1 fd ff       	call   204de <wrf_entry+0x56e>
   44313:	e8 cd ee ff ff       	call   431e5 <wrf_entry+0x23275>
   44318:	e8 7f ed ff ff       	call   4309c <wrf_entry+0x2312c>
   4431d:	e8 37 e9 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   44322:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   44327:	0f ba e0 07          	bt     eax,0x7
   4432b:	73 dc                	jae    44309 <wrf_entry+0x24399>
   4432d:	61                   	popa
   4432e:	c3                   	ret

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

000411d7 <_binary_image_bin_start+0x311d7>:
   411d7:	55                   	push   ebp
   411d8:	56                   	push   esi
   411d9:	57                   	push   edi
   411da:	8b c8                	mov    ecx,eax
   411dc:	66 ba 01 02          	mov    dx,0x201
   411e0:	33 db                	xor    ebx,ebx
   411e2:	33 ed                	xor    ebp,ebp
   411e4:	e4 40                	in     al,0x40
   411e6:	8a e0                	mov    ah,al
   411e8:	eb 00                	jmp    411ea <wrf_entry+0x2127a>
   411ea:	e4 40                	in     al,0x40
   411ec:	86 c4                	xchg   ah,al
   411ee:	66 8b f0             	mov    si,ax
   411f1:	66 8b f8             	mov    di,ax
   411f4:	c1 c6 10             	rol    esi,0x10
   411f7:	c1 c7 10             	rol    edi,0x10
   411fa:	b0 00                	mov    al,0x0
   411fc:	ee                   	out    dx,al
   411fd:	ec                   	in     al,dx
   411fe:	ec                   	in     al,dx
   411ff:	a8 03                	test   al,0x3
   41201:	74 42                	je     41245 <wrf_entry+0x212d5>
   41203:	66 0f ba e0 00       	bt     ax,0x0
   41208:	73 12                	jae    4121c <wrf_entry+0x212ac>
   4120a:	43                   	inc    ebx
   4120b:	66 50                	push   ax
   4120d:	e4 40                	in     al,0x40
   4120f:	8a e0                	mov    ah,al
   41211:	eb 00                	jmp    41213 <wrf_entry+0x212a3>
   41213:	e4 40                	in     al,0x40
   41215:	86 c4                	xchg   ah,al
   41217:	66 8b f0             	mov    si,ax
   4121a:	66 58                	pop    ax
   4121c:	66 0f ba e0 01       	bt     ax,0x1
   41221:	73 12                	jae    41235 <wrf_entry+0x212c5>
   41223:	45                   	inc    ebp
   41224:	66 50                	push   ax
   41226:	e4 40                	in     al,0x40
   41228:	8a e0                	mov    ah,al
   4122a:	eb 00                	jmp    4122c <wrf_entry+0x212bc>
   4122c:	e4 40                	in     al,0x40
   4122e:	86 c4                	xchg   ah,al
   41230:	66 8b f8             	mov    di,ax
   41233:	66 58                	pop    ax
   41235:	e2 c7                	loop   411fe <wrf_entry+0x2128e>
   41237:	b8 00 00 00 00       	mov    eax,0x0
   4123c:	bb 00 00 00 00       	mov    ebx,0x0
   41241:	5f                   	pop    edi
   41242:	5e                   	pop    esi
   41243:	5d                   	pop    ebp
   41244:	c3                   	ret
   41245:	8b c3                	mov    eax,ebx
   41247:	8b dd                	mov    ebx,ebp
   41249:	c1 c6 10             	rol    esi,0x10
   4124c:	66 8b ce             	mov    cx,si
   4124f:	c1 c6 10             	rol    esi,0x10
   41252:	66 2b ce             	sub    cx,si
   41255:	c1 c7 10             	rol    edi,0x10
   41258:	66 8b d7             	mov    dx,di
   4125b:	c1 c7 10             	rol    edi,0x10
   4125e:	66 2b d7             	sub    dx,di
   41261:	5f                   	pop    edi
   41262:	5e                   	pop    esi
   41263:	5d                   	pop    ebp
   41264:	c3                   	ret

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

00045b8b <_binary_image_bin_start+0x35b8b>:
   45b8b:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   45b92:	74 60                	je     45bf4 <wrf_entry+0x25c84>
   45b94:	66 83 3d cd 0f 04 00 	cmp    WORD PTR ds:0x40fcd,0x0
   45b9b:	00
   45b9c:	0f 84 72 ff ff ff    	je     45b14 <wrf_entry+0x25ba4>
   45ba2:	0f b7 05 cd 0f 04 00 	movzx  eax,WORD PTR ds:0x40fcd
   45ba9:	66 a3 2d 00 01 00    	mov    ds:0x1002d,ax
   45baf:	be d3 41 01 00       	mov    esi,0x141d3
   45bb4:	e8 52 d6 ff ff       	call   4320b <wrf_entry+0x2329b>
   45bb9:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   45bbc:	e8 1d a9 fd ff       	call   204de <wrf_entry+0x56e>
   45bc1:	e8 1f d6 ff ff       	call   431e5 <wrf_entry+0x23275>
   45bc6:	e8 d1 d4 ff ff       	call   4309c <wrf_entry+0x2312c>
   45bcb:	be b8 0c 01 00       	mov    esi,0x10cb8
   45bd0:	e8 84 d0 ff ff       	call   42c59 <wrf_entry+0x22ce9>
   45bd5:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   45bdc:	75 0b                	jne    45be9 <wrf_entry+0x25c79>
   45bde:	83 3d d8 24 04 00 00 	cmp    DWORD PTR ds:0x424d8,0x0
   45be5:	75 d5                	jne    45bbc <wrf_entry+0x25c4c>
   45be7:	eb 0b                	jmp    45bf4 <wrf_entry+0x25c84>
   45be9:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xff
   45bf0:	ff 00
   45bf2:	75 c8                	jne    45bbc <wrf_entry+0x25c4c>

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

00042bdd <_binary_image_bin_start+0x32bdd>:
   42bdd:	51                   	push   ecx
   42bde:	66 39 05 2d 00 01 00 	cmp    WORD PTR ds:0x1002d,ax
   42be5:	75 0d                	jne    42bf4 <wrf_entry+0x22c84>
   42be7:	8a 0d 0d 00 01 00    	mov    cl,BYTE PTR ds:0x1000d
   42bed:	88 0b                	mov    BYTE PTR [ebx],cl
   42bef:	eb 66                	jmp    42c57 <wrf_entry+0x22ce7>
   42bf1:	90                   	nop
   42bf2:	90                   	nop
   42bf3:	90                   	nop
   42bf4:	66 39 05 2f 00 01 00 	cmp    WORD PTR ds:0x1002f,ax
   42bfb:	75 0a                	jne    42c07 <wrf_entry+0x22c97>
   42bfd:	8a 0d 0e 00 01 00    	mov    cl,BYTE PTR ds:0x1000e
   42c03:	88 0b                	mov    BYTE PTR [ebx],cl
   42c05:	eb 50                	jmp    42c57 <wrf_entry+0x22ce7>
   42c07:	66 39 05 31 00 01 00 	cmp    WORD PTR ds:0x10031,ax
   42c0e:	75 0a                	jne    42c1a <wrf_entry+0x22caa>
   42c10:	8a 0d 0f 00 01 00    	mov    cl,BYTE PTR ds:0x1000f
   42c16:	88 0b                	mov    BYTE PTR [ebx],cl
   42c18:	eb 3d                	jmp    42c57 <wrf_entry+0x22ce7>
   42c1a:	66 39 05 33 00 01 00 	cmp    WORD PTR ds:0x10033,ax
   42c21:	75 0a                	jne    42c2d <wrf_entry+0x22cbd>
   42c23:	8a 0d 10 00 01 00    	mov    cl,BYTE PTR ds:0x10010
   42c29:	88 0b                	mov    BYTE PTR [ebx],cl
   42c2b:	eb 2a                	jmp    42c57 <wrf_entry+0x22ce7>
   42c2d:	66 39 05 35 00 01 00 	cmp    WORD PTR ds:0x10035,ax
   42c34:	75 0a                	jne    42c40 <wrf_entry+0x22cd0>
   42c36:	8a 0d 11 00 01 00    	mov    cl,BYTE PTR ds:0x10011
   42c3c:	88 0b                	mov    BYTE PTR [ebx],cl
   42c3e:	eb 17                	jmp    42c57 <wrf_entry+0x22ce7>
   42c40:	66 39 05 37 00 01 00 	cmp    WORD PTR ds:0x10037,ax
   42c47:	75 0a                	jne    42c53 <wrf_entry+0x22ce3>
   42c49:	8a 0d 12 00 01 00    	mov    cl,BYTE PTR ds:0x10012
   42c4f:	88 0b                	mov    BYTE PTR [ebx],cl
   42c51:	eb 04                	jmp    42c57 <wrf_entry+0x22ce7>
   42c53:	b1 00                	mov    cl,0x0
   42c55:	88 0b                	mov    BYTE PTR [ebx],cl
   42c57:	59                   	pop    ecx
   42c58:	c3                   	ret

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

00043f28 <_binary_image_bin_start+0x33f28>:
   43f28:	60                   	pusha
   43f29:	a0 0d 00 01 00       	mov    al,ds:0x1000d
   43f2e:	a2 51 00 01 00       	mov    ds:0x10051,al
   43f33:	a0 0e 00 01 00       	mov    al,ds:0x1000e
   43f38:	a2 52 00 01 00       	mov    ds:0x10052,al
   43f3d:	a0 0f 00 01 00       	mov    al,ds:0x1000f
   43f42:	a2 53 00 01 00       	mov    ds:0x10053,al
   43f47:	a0 10 00 01 00       	mov    al,ds:0x10010
   43f4c:	a2 54 00 01 00       	mov    ds:0x10054,al
   43f51:	a0 11 00 01 00       	mov    al,ds:0x10011
   43f56:	a2 55 00 01 00       	mov    ds:0x10055,al
   43f5b:	a0 12 00 01 00       	mov    al,ds:0x10012
   43f60:	a2 56 00 01 00       	mov    ds:0x10056,al
   43f65:	66 a1 2d 00 01 00    	mov    ax,ds:0x1002d
   43f6b:	66 a3 71 00 01 00    	mov    ds:0x10071,ax
   43f71:	66 a1 2f 00 01 00    	mov    ax,ds:0x1002f
   43f77:	66 a3 73 00 01 00    	mov    ds:0x10073,ax
   43f7d:	66 a1 31 00 01 00    	mov    ax,ds:0x10031
   43f83:	66 a3 75 00 01 00    	mov    ds:0x10075,ax
   43f89:	66 a1 33 00 01 00    	mov    ax,ds:0x10033
   43f8f:	66 a3 77 00 01 00    	mov    ds:0x10077,ax
   43f95:	66 a1 35 00 01 00    	mov    ax,ds:0x10035
   43f9b:	66 a3 79 00 01 00    	mov    ds:0x10079,ax
   43fa1:	66 a1 37 00 01 00    	mov    ax,ds:0x10037
   43fa7:	66 a3 7b 00 01 00    	mov    ds:0x1007b,ax
   43fad:	e8 2c c5 fd ff       	call   204de <wrf_entry+0x56e>
   43fb2:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   43fb9:	75 4c                	jne    44007 <wrf_entry+0x24097>
   43fbb:	c6 05 cb 0f 04 00 ff 	mov    BYTE PTR ds:0x40fcb,0xff
   43fc2:	bb f0 09 01 00       	mov    ebx,0x109f0
   43fc7:	83 c3 40             	add    ebx,0x40
   43fca:	c7 03 03 00 00 00    	mov    DWORD PTR [ebx],0x3
   43fd0:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   43fd7:	74 06                	je     43fdf <wrf_entry+0x2406f>
   43fd9:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   43fdf:	83 c3 20             	add    ebx,0x20
   43fe2:	c7 43 04 f9 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130f9
   43fe9:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   43ff0:	74 07                	je     43ff9 <wrf_entry+0x24089>
   43ff2:	c7 43 04 d0 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130d0
   43ff9:	83 c3 20             	add    ebx,0x20
   43ffc:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   44002:	e9 ab 00 00 00       	jmp    440b2 <wrf_entry+0x24142>
   44007:	a1 c7 0f 04 00       	mov    eax,ds:0x40fc7
   4400c:	e8 c6 d1 ff ff       	call   411d7 <wrf_entry+0x21267>
   44011:	83 f8 00             	cmp    eax,0x0
   44014:	75 07                	jne    4401d <wrf_entry+0x240ad>
   44016:	c6 05 14 00 01 00 00 	mov    BYTE PTR ds:0x10014,0x0
   4401d:	bb f0 09 01 00       	mov    ebx,0x109f0
   44022:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   44029:	74 6b                	je     44096 <wrf_entry+0x24126>
   4402b:	83 c3 40             	add    ebx,0x40
   4402e:	c7 03 03 00 00 00    	mov    DWORD PTR [ebx],0x3
   44034:	83 c3 20             	add    ebx,0x20
   44037:	c7 43 04 f9 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130f9
   4403e:	83 c3 20             	add    ebx,0x20
   44041:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   44047:	66 a1 21 00 01 00    	mov    ax,ds:0x10021
   4404d:	66 a3 e7 0f 04 00    	mov    ds:0x40fe7,ax
   44053:	66 a1 23 00 01 00    	mov    ax,ds:0x10023
   44059:	66 a3 ed 0f 04 00    	mov    ds:0x40fed,ax
   4405f:	66 a1 25 00 01 00    	mov    ax,ds:0x10025
   44065:	66 a3 e9 0f 04 00    	mov    ds:0x40fe9,ax
   4406b:	66 a1 27 00 01 00    	mov    ax,ds:0x10027
   44071:	66 a3 ef 0f 04 00    	mov    ds:0x40fef,ax
   44077:	66 a1 29 00 01 00    	mov    ax,ds:0x10029
   4407d:	66 a3 eb 0f 04 00    	mov    ds:0x40feb,ax
   44083:	66 a1 2b 00 01 00    	mov    ax,ds:0x1002b
   44089:	66 a3 f1 0f 04 00    	mov    ds:0x40ff1,ax
   4408f:	e8 d1 d1 ff ff       	call   41265 <wrf_entry+0x212f5>
   44094:	eb 1c                	jmp    440b2 <wrf_entry+0x24142>
   44096:	83 c3 40             	add    ebx,0x40
   44099:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   4409f:	83 c3 20             	add    ebx,0x20
   440a2:	c7 43 04 d0 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130d0
   440a9:	83 c3 20             	add    ebx,0x20
   440ac:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   440b2:	a0 14 00 01 00       	mov    al,ds:0x10014
   440b7:	a2 58 00 01 00       	mov    ds:0x10058,al
   440bc:	a0 13 00 01 00       	mov    al,ds:0x10013
   440c1:	a2 57 00 01 00       	mov    ds:0x10057,al
   440c6:	66 a1 21 00 01 00    	mov    ax,ds:0x10021
   440cc:	66 a3 65 00 01 00    	mov    ds:0x10065,ax
   440d2:	66 a1 23 00 01 00    	mov    ax,ds:0x10023
   440d8:	66 a3 67 00 01 00    	mov    ds:0x10067,ax
   440de:	66 a1 25 00 01 00    	mov    ax,ds:0x10025
   440e4:	66 a3 69 00 01 00    	mov    ds:0x10069,ax
   440ea:	66 a1 27 00 01 00    	mov    ax,ds:0x10027
   440f0:	66 a3 6b 00 01 00    	mov    ds:0x1006b,ax
   440f6:	66 a1 29 00 01 00    	mov    ax,ds:0x10029
   440fc:	66 a3 6d 00 01 00    	mov    ds:0x1006d,ax
   44102:	66 a1 2b 00 01 00    	mov    ax,ds:0x1002b
   44108:	66 a3 6f 00 01 00    	mov    ds:0x1006f,ax
   4410e:	61                   	popa
   4410f:	c7 05 f6 42 01 00 01 	mov    DWORD PTR ds:0x142f6,0x1
   44116:	00 00 00
   44119:	c3                   	ret
