# Analog sampler and thresholds · object 1 offsets 0x311d7–0x313db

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
   41265:	60                   	pusha
   41266:	0f b7 05 e9 0f 04 00 	movzx  eax,WORD PTR ds:0x40fe9
   4126d:	66 2b 05 e7 0f 04 00 	sub    ax,WORD PTR ds:0x40fe7
   41274:	0f af 05 c3 0f 04 00 	imul   eax,DWORD PTR ds:0x40fc3
   4127b:	c1 e8 08             	shr    eax,0x8
   4127e:	66 f7 d8             	neg    ax
   41281:	66 03 05 e9 0f 04 00 	add    ax,WORD PTR ds:0x40fe9
   41288:	66 a3 f3 0f 04 00    	mov    ds:0x40ff3,ax
   4128e:	0f b7 05 ef 0f 04 00 	movzx  eax,WORD PTR ds:0x40fef
   41295:	66 2b 05 ed 0f 04 00 	sub    ax,WORD PTR ds:0x40fed
   4129c:	0f af 05 c3 0f 04 00 	imul   eax,DWORD PTR ds:0x40fc3
   412a3:	c1 e8 08             	shr    eax,0x8
   412a6:	66 f7 d8             	neg    ax
   412a9:	66 03 05 ef 0f 04 00 	add    ax,WORD PTR ds:0x40fef
   412b0:	66 a3 f5 0f 04 00    	mov    ds:0x40ff5,ax
   412b6:	0f b7 05 eb 0f 04 00 	movzx  eax,WORD PTR ds:0x40feb
   412bd:	66 2b 05 e9 0f 04 00 	sub    ax,WORD PTR ds:0x40fe9
   412c4:	0f af 05 c3 0f 04 00 	imul   eax,DWORD PTR ds:0x40fc3
   412cb:	c1 e8 08             	shr    eax,0x8
   412ce:	66 03 05 e9 0f 04 00 	add    ax,WORD PTR ds:0x40fe9
   412d5:	66 3b 05 eb 0f 04 00 	cmp    ax,WORD PTR ds:0x40feb
   412dc:	76 06                	jbe    412e4 <wrf_entry+0x21374>
   412de:	66 a1 eb 0f 04 00    	mov    ax,ds:0x40feb
   412e4:	66 a3 f7 0f 04 00    	mov    ds:0x40ff7,ax
   412ea:	0f b7 05 f1 0f 04 00 	movzx  eax,WORD PTR ds:0x40ff1
   412f1:	66 2b 05 ef 0f 04 00 	sub    ax,WORD PTR ds:0x40fef
   412f8:	0f af 05 c3 0f 04 00 	imul   eax,DWORD PTR ds:0x40fc3
   412ff:	c1 e8 08             	shr    eax,0x8
   41302:	66 03 05 ef 0f 04 00 	add    ax,WORD PTR ds:0x40fef
   41309:	66 3b 05 f1 0f 04 00 	cmp    ax,WORD PTR ds:0x40ff1
   41310:	76 06                	jbe    41318 <wrf_entry+0x213a8>
   41312:	66 a1 f1 0f 04 00    	mov    ax,ds:0x40ff1
   41318:	66 a3 f9 0f 04 00    	mov    ds:0x40ff9,ax
   4131e:	66 a1 f3 0f 04 00    	mov    ax,ds:0x40ff3
   41324:	66 3b 05 f5 0f 04 00 	cmp    ax,WORD PTR ds:0x40ff5
   4132b:	75 07                	jne    41334 <wrf_entry+0x213c4>
   4132d:	66 ff 05 f5 0f 04 00 	inc    WORD PTR ds:0x40ff5
   41334:	66 a1 f7 0f 04 00    	mov    ax,ds:0x40ff7
   4133a:	66 3b 05 f9 0f 04 00 	cmp    ax,WORD PTR ds:0x40ff9
   41341:	75 07                	jne    4134a <wrf_entry+0x213da>
   41343:	66 ff 05 f9 0f 04 00 	inc    WORD PTR ds:0x40ff9
   4134a:	66 a1 f3 0f 04 00    	mov    ax,ds:0x40ff3
   41350:	66 8b 1d f5 0f 04 00 	mov    bx,WORD PTR ds:0x40ff5
   41357:	66 3b c3             	cmp    ax,bx
   4135a:	76 23                	jbe    4137f <wrf_entry+0x2140f>
   4135c:	66 89 1d f3 0f 04 00 	mov    WORD PTR ds:0x40ff3,bx
   41363:	66 a3 f5 0f 04 00    	mov    ds:0x40ff5,ax
   41369:	a1 01 10 04 00       	mov    eax,ds:0x41001
   4136e:	8b 1d 05 10 04 00    	mov    ebx,DWORD PTR ds:0x41005
   41374:	89 1d 01 10 04 00    	mov    DWORD PTR ds:0x41001,ebx
   4137a:	a3 05 10 04 00       	mov    ds:0x41005,eax
   4137f:	66 a1 f7 0f 04 00    	mov    ax,ds:0x40ff7
   41385:	66 8b 1d f9 0f 04 00 	mov    bx,WORD PTR ds:0x40ff9
   4138c:	66 3b c3             	cmp    ax,bx
   4138f:	76 23                	jbe    413b4 <wrf_entry+0x21444>
   41391:	66 89 1d f7 0f 04 00 	mov    WORD PTR ds:0x40ff7,bx
   41398:	66 a3 f9 0f 04 00    	mov    ds:0x40ff9,ax
   4139e:	a1 09 10 04 00       	mov    eax,ds:0x41009
   413a3:	8b 1d 0d 10 04 00    	mov    ebx,DWORD PTR ds:0x4100d
   413a9:	89 1d 09 10 04 00    	mov    DWORD PTR ds:0x41009,ebx
   413af:	a3 0d 10 04 00       	mov    ds:0x4100d,eax
   413b4:	a1 c7 0f 04 00       	mov    eax,ds:0x40fc7
   413b9:	e8 19 fe ff ff       	call   411d7 <wrf_entry+0x21267>
   413be:	83 f8 00             	cmp    eax,0x0
   413c1:	74 16                	je     413d9 <wrf_entry+0x21469>
   413c3:	66 a1 f9 0f 04 00    	mov    ax,ds:0x40ff9
   413c9:	66 3b 05 64 41 03 00 	cmp    ax,WORD PTR ds:0x34164
   413d0:	7d 07                	jge    413d9 <wrf_entry+0x21469>
   413d2:	c6 05 cb 0f 04 00 00 	mov    BYTE PTR ds:0x40fcb,0x0
   413d9:	61                   	popa
   413da:	c3                   	ret
# Control mask to CFG scan code · object 1 offsets 0x32ab1–0x32c59

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

00042ab1 <_binary_image_bin_start+0x32ab1>:
   42ab1:	50                   	push   eax
   42ab2:	53                   	push   ebx
   42ab3:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   42aba:	0f 85 aa 00 00 00    	jne    42b6a <wrf_entry+0x22bfa>
   42ac0:	66 b8 01 00          	mov    ax,0x1
   42ac4:	bb 19 00 01 00       	mov    ebx,0x10019
   42ac9:	e8 0f 01 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42ace:	66 b8 02 00          	mov    ax,0x2
   42ad2:	bb 1a 00 01 00       	mov    ebx,0x1001a
   42ad7:	e8 01 01 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42adc:	66 b8 04 00          	mov    ax,0x4
   42ae0:	bb 1b 00 01 00       	mov    ebx,0x1001b
   42ae5:	e8 f3 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42aea:	66 b8 08 00          	mov    ax,0x8
   42aee:	bb 1c 00 01 00       	mov    ebx,0x1001c
   42af3:	e8 e5 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42af8:	66 b8 10 00          	mov    ax,0x10
   42afc:	bb 1d 00 01 00       	mov    ebx,0x1001d
   42b01:	e8 d7 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b06:	66 b8 20 00          	mov    ax,0x20
   42b0a:	bb 1e 00 01 00       	mov    ebx,0x1001e
   42b0f:	e8 c9 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b14:	66 b8 40 00          	mov    ax,0x40
   42b18:	bb 1f 00 01 00       	mov    ebx,0x1001f
   42b1d:	e8 bb 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b22:	66 b8 80 00          	mov    ax,0x80
   42b26:	bb 20 00 01 00       	mov    ebx,0x10020
   42b2b:	e8 ad 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b30:	66 b8 00 01          	mov    ax,0x100
   42b34:	bb 17 00 01 00       	mov    ebx,0x10017
   42b39:	e8 9f 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b3e:	66 b8 00 02          	mov    ax,0x200
   42b42:	bb 18 00 01 00       	mov    ebx,0x10018
   42b47:	e8 91 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b4c:	66 b8 00 04          	mov    ax,0x400
   42b50:	bb 15 00 01 00       	mov    ebx,0x10015
   42b55:	e8 83 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b5a:	66 b8 00 08          	mov    ax,0x800
   42b5e:	bb 16 00 01 00       	mov    ebx,0x10016
   42b63:	e8 75 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b68:	eb 70                	jmp    42bda <wrf_entry+0x22c6a>
   42b6a:	66 b8 01 00          	mov    ax,0x1
   42b6e:	bb 17 00 01 00       	mov    ebx,0x10017
   42b73:	e8 65 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b78:	66 b8 02 00          	mov    ax,0x2
   42b7c:	bb 18 00 01 00       	mov    ebx,0x10018
   42b81:	e8 57 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b86:	66 b8 04 00          	mov    ax,0x4
   42b8a:	bb 15 00 01 00       	mov    ebx,0x10015
   42b8f:	e8 49 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42b94:	66 b8 08 00          	mov    ax,0x8
   42b98:	bb 16 00 01 00       	mov    ebx,0x10016
   42b9d:	e8 3b 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42ba2:	66 b8 10 00          	mov    ax,0x10
   42ba6:	bb 19 00 01 00       	mov    ebx,0x10019
   42bab:	e8 2d 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42bb0:	66 b8 20 00          	mov    ax,0x20
   42bb4:	bb 1a 00 01 00       	mov    ebx,0x1001a
   42bb9:	e8 1f 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42bbe:	66 b8 40 00          	mov    ax,0x40
   42bc2:	bb 1b 00 01 00       	mov    ebx,0x1001b
   42bc7:	e8 11 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42bcc:	66 b8 80 00          	mov    ax,0x80
   42bd0:	bb 1c 00 01 00       	mov    ebx,0x1001c
   42bd5:	e8 03 00 00 00       	call   42bdd <wrf_entry+0x22c6d>
   42bda:	5b                   	pop    ebx
   42bdb:	58                   	pop    eax
   42bdc:	c3                   	ret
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
# Selector label lookup · object 1 offsets 0x3320b–0x3321f

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

0004320b <_binary_image_bin_start+0x3320b>:
   4320b:	56                   	push   esi
   4320c:	83 3e ff             	cmp    DWORD PTR [esi],0xffffffff
   4320f:	74 09                	je     4321a <wrf_entry+0x232aa>
   43211:	39 06                	cmp    DWORD PTR [esi],eax
   43213:	74 05                	je     4321a <wrf_entry+0x232aa>
   43215:	83 c6 08             	add    esi,0x8
   43218:	eb f2                	jmp    4320c <wrf_entry+0x2329c>
   4321a:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
   4321d:	5e                   	pop    esi
   4321e:	c3                   	ret
# Controls snapshot and toggle · object 1 offsets 0x33f28–0x3432f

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
# Controls rollback · object 1 offsets 0x3520d–0x35304

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

0004520d <_binary_image_bin_start+0x3520d>:
   4520d:	50                   	push   eax
   4520e:	a0 51 00 01 00       	mov    al,ds:0x10051
   45213:	a2 0d 00 01 00       	mov    ds:0x1000d,al
   45218:	a0 52 00 01 00       	mov    al,ds:0x10052
   4521d:	a2 0e 00 01 00       	mov    ds:0x1000e,al
   45222:	a0 53 00 01 00       	mov    al,ds:0x10053
   45227:	a2 0f 00 01 00       	mov    ds:0x1000f,al
   4522c:	a0 54 00 01 00       	mov    al,ds:0x10054
   45231:	a2 10 00 01 00       	mov    ds:0x10010,al
   45236:	a0 55 00 01 00       	mov    al,ds:0x10055
   4523b:	a2 11 00 01 00       	mov    ds:0x10011,al
   45240:	a0 56 00 01 00       	mov    al,ds:0x10056
   45245:	a2 12 00 01 00       	mov    ds:0x10012,al
   4524a:	66 a1 71 00 01 00    	mov    ax,ds:0x10071
   45250:	66 a3 2d 00 01 00    	mov    ds:0x1002d,ax
   45256:	66 a1 73 00 01 00    	mov    ax,ds:0x10073
   4525c:	66 a3 2f 00 01 00    	mov    ds:0x1002f,ax
   45262:	66 a1 75 00 01 00    	mov    ax,ds:0x10075
   45268:	66 a3 31 00 01 00    	mov    ds:0x10031,ax
   4526e:	66 a1 77 00 01 00    	mov    ax,ds:0x10077
   45274:	66 a3 33 00 01 00    	mov    ds:0x10033,ax
   4527a:	66 a1 79 00 01 00    	mov    ax,ds:0x10079
   45280:	66 a3 35 00 01 00    	mov    ds:0x10035,ax
   45286:	66 a1 7b 00 01 00    	mov    ax,ds:0x1007b
   4528c:	66 a3 37 00 01 00    	mov    ds:0x10037,ax
   45292:	a0 58 00 01 00       	mov    al,ds:0x10058
   45297:	a2 14 00 01 00       	mov    ds:0x10014,al
   4529c:	a0 57 00 01 00       	mov    al,ds:0x10057
   452a1:	a2 13 00 01 00       	mov    ds:0x10013,al
   452a6:	66 a1 65 00 01 00    	mov    ax,ds:0x10065
   452ac:	66 a3 21 00 01 00    	mov    ds:0x10021,ax
   452b2:	66 a1 67 00 01 00    	mov    ax,ds:0x10067
   452b8:	66 a3 23 00 01 00    	mov    ds:0x10023,ax
   452be:	66 a1 69 00 01 00    	mov    ax,ds:0x10069
   452c4:	66 a3 25 00 01 00    	mov    ds:0x10025,ax
   452ca:	66 a1 6b 00 01 00    	mov    ax,ds:0x1006b
   452d0:	66 a3 27 00 01 00    	mov    ds:0x10027,ax
   452d6:	66 a1 6d 00 01 00    	mov    ax,ds:0x1006d
   452dc:	66 a3 29 00 01 00    	mov    ds:0x10029,ax
   452e2:	66 a1 6f 00 01 00    	mov    ax,ds:0x1006f
   452e8:	66 a3 2b 00 01 00    	mov    ds:0x1002b,ax
   452ee:	58                   	pop    eax
   452ef:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   452f6:	00 00 00
   452f9:	c7 05 f6 42 01 00 01 	mov    DWORD PTR ds:0x142f6,0x1
   45300:	00 00 00
   45303:	c3                   	ret
# Define Joystick snapshot · object 1 offsets 0x359c6–0x35a8f

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

000459c6 <_binary_image_bin_start+0x359c6>:
   459c6:	50                   	push   eax
   459c7:	53                   	push   ebx
   459c8:	56                   	push   esi
   459c9:	8b 5e 10             	mov    ebx,DWORD PTR [esi+0x10]
   459cc:	81 c3 e0 00 00 00    	add    ebx,0xe0
   459d2:	be d3 41 01 00       	mov    esi,0x141d3
   459d7:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   459de:	75 05                	jne    459e5 <wrf_entry+0x25a75>
   459e0:	be 1b 42 01 00       	mov    esi,0x1421b
   459e5:	66 a1 2d 00 01 00    	mov    ax,ds:0x1002d
   459eb:	66 a3 71 00 01 00    	mov    ds:0x10071,ax
   459f1:	0f b7 c0             	movzx  eax,ax
   459f4:	e8 12 d8 ff ff       	call   4320b <wrf_entry+0x2329b>
   459f9:	89 43 04             	mov    DWORD PTR [ebx+0x4],eax
   459fc:	83 c3 20             	add    ebx,0x20
   459ff:	66 a1 2f 00 01 00    	mov    ax,ds:0x1002f
   45a05:	66 a3 73 00 01 00    	mov    ds:0x10073,ax
   45a0b:	0f b7 c0             	movzx  eax,ax
   45a0e:	e8 f8 d7 ff ff       	call   4320b <wrf_entry+0x2329b>
   45a13:	89 43 04             	mov    DWORD PTR [ebx+0x4],eax
   45a16:	83 c3 20             	add    ebx,0x20
   45a19:	66 a1 31 00 01 00    	mov    ax,ds:0x10031
   45a1f:	66 a3 75 00 01 00    	mov    ds:0x10075,ax
   45a25:	0f b7 c0             	movzx  eax,ax
   45a28:	e8 de d7 ff ff       	call   4320b <wrf_entry+0x2329b>
   45a2d:	89 43 04             	mov    DWORD PTR [ebx+0x4],eax
   45a30:	83 c3 20             	add    ebx,0x20
   45a33:	66 a1 33 00 01 00    	mov    ax,ds:0x10033
   45a39:	66 a3 77 00 01 00    	mov    ds:0x10077,ax
   45a3f:	0f b7 c0             	movzx  eax,ax
   45a42:	e8 c4 d7 ff ff       	call   4320b <wrf_entry+0x2329b>
   45a47:	89 43 04             	mov    DWORD PTR [ebx+0x4],eax
   45a4a:	83 c3 20             	add    ebx,0x20
   45a4d:	66 a1 35 00 01 00    	mov    ax,ds:0x10035
   45a53:	66 a3 79 00 01 00    	mov    ds:0x10079,ax
   45a59:	0f b7 c0             	movzx  eax,ax
   45a5c:	e8 aa d7 ff ff       	call   4320b <wrf_entry+0x2329b>
   45a61:	89 43 04             	mov    DWORD PTR [ebx+0x4],eax
   45a64:	83 c3 20             	add    ebx,0x20
   45a67:	66 a1 37 00 01 00    	mov    ax,ds:0x10037
   45a6d:	66 a3 7b 00 01 00    	mov    ds:0x1007b,ax
   45a73:	0f b7 c0             	movzx  eax,ax
   45a76:	e8 90 d7 ff ff       	call   4320b <wrf_entry+0x2329b>
   45a7b:	89 43 04             	mov    DWORD PTR [ebx+0x4],eax
   45a7e:	83 c3 20             	add    ebx,0x20
   45a81:	5e                   	pop    esi
   45a82:	5b                   	pop    ebx
   45a83:	58                   	pop    eax
   45a84:	c7 05 f6 42 01 00 07 	mov    DWORD PTR ds:0x142f6,0x7
   45a8b:	00 00 00
   45a8e:	c3                   	ret
# Define Joystick rollback · object 1 offsets 0x362f9–0x36358

build/setup-menu-c/setup.elf:     file format elf32-i386


Disassembly of section .text:

000462f9 <_binary_image_bin_start+0x362f9>:
   462f9:	50                   	push   eax
   462fa:	66 a1 71 00 01 00    	mov    ax,ds:0x10071
   46300:	66 a3 2d 00 01 00    	mov    ds:0x1002d,ax
   46306:	66 a1 73 00 01 00    	mov    ax,ds:0x10073
   4630c:	66 a3 2f 00 01 00    	mov    ds:0x1002f,ax
   46312:	66 a1 75 00 01 00    	mov    ax,ds:0x10075
   46318:	66 a3 31 00 01 00    	mov    ds:0x10031,ax
   4631e:	66 a1 77 00 01 00    	mov    ax,ds:0x10077
   46324:	66 a3 33 00 01 00    	mov    ds:0x10033,ax
   4632a:	66 a1 79 00 01 00    	mov    ax,ds:0x10079
   46330:	66 a3 35 00 01 00    	mov    ds:0x10035,ax
   46336:	66 a1 7b 00 01 00    	mov    ax,ds:0x1007b
   4633c:	66 a3 37 00 01 00    	mov    ds:0x10037,ax
   46342:	58                   	pop    eax
   46343:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   4634a:	00 00 00
   4634d:	c7 05 f6 42 01 00 01 	mov    DWORD PTR ds:0x142f6,0x1
   46354:	00 00 00
   46357:	c3                   	ret
