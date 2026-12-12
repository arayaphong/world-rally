# Input selection and dispatch

build/setup-closure/analysis/setup.elf:     file format elf32-i386


Disassembly of section .text:

00042d4f <calibration_row+0x322df>:
   42d4f:	60                   	pusha
   42d50:	80 3d 6c 41 03 00 48 	cmp    BYTE PTR ds:0x3416c,0x48
   42d57:	74 2b                	je     42d84 <wrf_entry+0x22e14>
   42d59:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   42d60:	75 15                	jne    42d77 <wrf_entry+0x22e07>
   42d62:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   42d69:	75 0c                	jne    42d77 <wrf_entry+0x22e07>
   42d6b:	0f ba 25 d8 24 04 00 	bt     DWORD PTR ds:0x424d8,0xa
   42d72:	0a
   42d73:	72 0f                	jb     42d84 <wrf_entry+0x22e14>
   42d75:	eb 61                	jmp    42dd8 <wrf_entry+0x22e68>
   42d77:	66 0f ba 25 cd 0f 04 	bt     WORD PTR ds:0x40fcd,0x2
   42d7e:	00 02
   42d80:	72 02                	jb     42d84 <wrf_entry+0x22e14>
   42d82:	eb 54                	jmp    42dd8 <wrf_entry+0x22e68>
   42d84:	83 3d ea 42 01 00 01 	cmp    DWORD PTR ds:0x142ea,0x1
   42d8b:	74 55                	je     42de2 <wrf_entry+0x22e72>
   42d8d:	c7 05 ea 42 01 00 01 	mov    DWORD PTR ds:0x142ea,0x1
   42d94:	00 00 00
   42d97:	c7 05 1e 43 01 00 01 	mov    DWORD PTR ds:0x1431e,0x1
   42d9e:	00 00 00
   42da1:	ff 0d f6 42 01 00    	dec    DWORD PTR ds:0x142f6
   42da7:	83 3d f6 42 01 00 00 	cmp    DWORD PTR ds:0x142f6,0x0
   42dae:	7d 13                	jge    42dc3 <wrf_entry+0x22e53>
   42db0:	8b de                	mov    ebx,esi
   42db2:	ff 05 f6 42 01 00    	inc    DWORD PTR ds:0x142f6
   42db8:	83 c3 20             	add    ebx,0x20
   42dbb:	81 3b 64 6e 45 4d    	cmp    DWORD PTR [ebx],0x4d456e64
   42dc1:	75 ef                	jne    42db2 <wrf_entry+0x22e42>
   42dc3:	a1 f6 42 01 00       	mov    eax,ds:0x142f6
   42dc8:	6b c0 20             	imul   eax,eax,0x20
   42dcb:	03 c6                	add    eax,esi
   42dcd:	0f ba 20 00          	bt     DWORD PTR [eax],0x0
   42dd1:	73 ce                	jae    42da1 <wrf_entry+0x22e31>
   42dd3:	e9 74 01 00 00       	jmp    42f4c <wrf_entry+0x22fdc>
   42dd8:	c7 05 ea 42 01 00 00 	mov    DWORD PTR ds:0x142ea,0x0
   42ddf:	00 00 00
   42de2:	80 3d 6c 41 03 00 50 	cmp    BYTE PTR ds:0x3416c,0x50
   42de9:	74 2b                	je     42e16 <wrf_entry+0x22ea6>
   42deb:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   42df2:	75 15                	jne    42e09 <wrf_entry+0x22e99>
   42df4:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   42dfb:	75 0c                	jne    42e09 <wrf_entry+0x22e99>
   42dfd:	0f ba 25 d8 24 04 00 	bt     DWORD PTR ds:0x424d8,0xb
   42e04:	0b
   42e05:	72 0f                	jb     42e16 <wrf_entry+0x22ea6>
   42e07:	eb 61                	jmp    42e6a <wrf_entry+0x22efa>
   42e09:	66 0f ba 25 cd 0f 04 	bt     WORD PTR ds:0x40fcd,0x3
   42e10:	00 03
   42e12:	72 02                	jb     42e16 <wrf_entry+0x22ea6>
   42e14:	eb 54                	jmp    42e6a <wrf_entry+0x22efa>
   42e16:	83 3d ee 42 01 00 01 	cmp    DWORD PTR ds:0x142ee,0x1
   42e1d:	74 55                	je     42e74 <wrf_entry+0x22f04>
   42e1f:	c7 05 ee 42 01 00 01 	mov    DWORD PTR ds:0x142ee,0x1
   42e26:	00 00 00
   42e29:	c7 05 1e 43 01 00 01 	mov    DWORD PTR ds:0x1431e,0x1
   42e30:	00 00 00
   42e33:	ff 05 f6 42 01 00    	inc    DWORD PTR ds:0x142f6
   42e39:	a1 f6 42 01 00       	mov    eax,ds:0x142f6
   42e3e:	6b c0 20             	imul   eax,eax,0x20
   42e41:	03 c6                	add    eax,esi
   42e43:	81 38 64 6e 45 4d    	cmp    DWORD PTR [eax],0x4d456e64
   42e49:	75 0a                	jne    42e55 <wrf_entry+0x22ee5>
   42e4b:	c7 05 f6 42 01 00 00 	mov    DWORD PTR ds:0x142f6,0x0
   42e52:	00 00 00
   42e55:	a1 f6 42 01 00       	mov    eax,ds:0x142f6
   42e5a:	6b c0 20             	imul   eax,eax,0x20
   42e5d:	03 c6                	add    eax,esi
   42e5f:	0f ba 20 00          	bt     DWORD PTR [eax],0x0
   42e63:	73 ce                	jae    42e33 <wrf_entry+0x22ec3>
   42e65:	e9 e2 00 00 00       	jmp    42f4c <wrf_entry+0x22fdc>
   42e6a:	c7 05 ee 42 01 00 00 	mov    DWORD PTR ds:0x142ee,0x0
   42e71:	00 00 00
   42e74:	80 3d 6c 41 03 00 1c 	cmp    BYTE PTR ds:0x3416c,0x1c
   42e7b:	74 2d                	je     42eaa <wrf_entry+0x22f3a>
   42e7d:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   42e84:	75 17                	jne    42e9d <wrf_entry+0x22f2d>
   42e86:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   42e8d:	75 0e                	jne    42e9d <wrf_entry+0x22f2d>
   42e8f:	f7 05 d8 24 04 00 ff 	test   DWORD PTR ds:0x424d8,0xff
   42e96:	00 00 00
   42e99:	75 0f                	jne    42eaa <wrf_entry+0x22f3a>
   42e9b:	eb 67                	jmp    42f04 <wrf_entry+0x22f94>
   42e9d:	66 f7 05 cd 0f 04 00 	test   WORD PTR ds:0x40fcd,0xf0
   42ea4:	f0 00
   42ea6:	75 02                	jne    42eaa <wrf_entry+0x22f3a>
   42ea8:	eb 5a                	jmp    42f04 <wrf_entry+0x22f94>
   42eaa:	83 3d f2 42 01 00 01 	cmp    DWORD PTR ds:0x142f2,0x1
   42eb1:	74 5b                	je     42f0e <wrf_entry+0x22f9e>
   42eb3:	c7 05 f2 42 01 00 01 	mov    DWORD PTR ds:0x142f2,0x1
   42eba:	00 00 00
   42ebd:	a1 f6 42 01 00       	mov    eax,ds:0x142f6
   42ec2:	6b c0 20             	imul   eax,eax,0x20
   42ec5:	03 f0                	add    esi,eax
   42ec7:	0f ba 26 00          	bt     DWORD PTR [esi],0x0
   42ecb:	73 7f                	jae    42f4c <wrf_entry+0x22fdc>
   42ecd:	90                   	nop
   42ece:	90                   	nop
   42ecf:	90                   	nop
   42ed0:	90                   	nop
   42ed1:	ff 35 f6 42 01 00    	push   DWORD PTR ds:0x142f6
   42ed7:	ff 56 0c             	call   DWORD PTR [esi+0xc]
   42eda:	83 7e 10 00          	cmp    DWORD PTR [esi+0x10],0x0
   42ede:	74 1c                	je     42efc <wrf_entry+0x22f8c>
   42ee0:	c7 05 1e 43 01 00 02 	mov    DWORD PTR ds:0x1431e,0x2
   42ee7:	00 00 00
   42eea:	8b 76 10             	mov    esi,DWORD PTR [esi+0x10]
   42eed:	e8 5c 00 00 00       	call   42f4e <wrf_entry+0x22fde>
   42ef2:	c7 05 1e 43 01 00 01 	mov    DWORD PTR ds:0x1431e,0x1
   42ef9:	00 00 00
   42efc:	8f 05 f6 42 01 00    	pop    DWORD PTR ds:0x142f6
   42f02:	eb 48                	jmp    42f4c <wrf_entry+0x22fdc>
   42f04:	c7 05 f2 42 01 00 00 	mov    DWORD PTR ds:0x142f2,0x0
   42f0b:	00 00 00
   42f0e:	80 3d 6c 41 03 00 01 	cmp    BYTE PTR ds:0x3416c,0x1
   42f15:	75 35                	jne    42f4c <wrf_entry+0x22fdc>
   42f17:	8b c6                	mov    eax,esi
   42f19:	81 38 64 6e 45 4d    	cmp    DWORD PTR [eax],0x4d456e64
   42f1f:	74 05                	je     42f26 <wrf_entry+0x22fb6>
   42f21:	83 c0 20             	add    eax,0x20
   42f24:	eb f3                	jmp    42f19 <wrf_entry+0x22fa9>
   42f26:	83 e8 20             	sub    eax,0x20
   42f29:	0f ba 20 03          	bt     DWORD PTR [eax],0x3
   42f2d:	73 11                	jae    42f40 <wrf_entry+0x22fd0>
   42f2f:	ff 35 f6 42 01 00    	push   DWORD PTR ds:0x142f6
   42f35:	ff 50 0c             	call   DWORD PTR [eax+0xc]
   42f38:	8f 05 f6 42 01 00    	pop    DWORD PTR ds:0x142f6
   42f3e:	eb 0c                	jmp    42f4c <wrf_entry+0x22fdc>
   42f40:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   42f47:	00 00 00
   42f4a:	eb 00                	jmp    42f4c <wrf_entry+0x22fdc>
   42f4c:	61                   	popa
   42f4d:	c3                   	ret

# Controls open and joystick toggle

build/setup-closure/analysis/setup.elf:     file format elf32-i386


Disassembly of section .text:

00043fb2 <controls_open+0x8a>:
   43fb2:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   43fb9:	75 4c                	jne    44007 <controls_open+0xdf>
   43fbb:	c6 05 cb 0f 04 00 ff 	mov    BYTE PTR ds:0x40fcb,0xff
   43fc2:	bb f0 09 01 00       	mov    ebx,0x109f0
   43fc7:	83 c3 40             	add    ebx,0x40
   43fca:	c7 03 03 00 00 00    	mov    DWORD PTR [ebx],0x3
   43fd0:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   43fd7:	74 06                	je     43fdf <controls_open+0xb7>
   43fd9:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   43fdf:	83 c3 20             	add    ebx,0x20
   43fe2:	c7 43 04 f9 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130f9
   43fe9:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   43ff0:	74 07                	je     43ff9 <controls_open+0xd1>
   43ff2:	c7 43 04 d0 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130d0
   43ff9:	83 c3 20             	add    ebx,0x20
   43ffc:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   44002:	e9 ab 00 00 00       	jmp    440b2 <controls_open+0x18a>
   44007:	a1 c7 0f 04 00       	mov    eax,ds:0x40fc7
   4400c:	e8 c6 d1 ff ff       	call   411d7 <wrf_entry+0x21267>
   44011:	83 f8 00             	cmp    eax,0x0
   44014:	75 07                	jne    4401d <controls_open+0xf5>
   44016:	c6 05 14 00 01 00 00 	mov    BYTE PTR ds:0x10014,0x0
   4401d:	bb f0 09 01 00       	mov    ebx,0x109f0
   44022:	80 3d 14 00 01 00 00 	cmp    BYTE PTR ds:0x10014,0x0
   44029:	74 6b                	je     44096 <controls_open+0x16e>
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
   44094:	eb 1c                	jmp    440b2 <controls_open+0x18a>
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

0004411a <joystick_toggle>:
   4411a:	60                   	pusha
   4411b:	83 3d d0 24 04 00 01 	cmp    DWORD PTR ds:0x424d0,0x1
   44122:	0f 85 a7 00 00 00    	jne    441cf <joystick_toggle+0xb5>
   44128:	80 3d 13 00 01 00 01 	cmp    BYTE PTR ds:0x10013,0x1
   4412f:	74 6a                	je     4419b <joystick_toggle+0x81>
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
   44196:	e9 69 01 00 00       	jmp    44304 <joystick_toggle+0x1ea>
   4419b:	c6 05 13 00 01 00 00 	mov    BYTE PTR ds:0x10013,0x0
   441a2:	c6 05 14 00 01 00 00 	mov    BYTE PTR ds:0x10014,0x0
   441a9:	bb f0 09 01 00       	mov    ebx,0x109f0
   441ae:	83 c3 40             	add    ebx,0x40
   441b1:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   441b7:	83 c3 20             	add    ebx,0x20
   441ba:	c7 43 04 d0 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130d0
   441c1:	83 c3 20             	add    ebx,0x20
   441c4:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   441ca:	e9 35 01 00 00       	jmp    44304 <joystick_toggle+0x1ea>
   441cf:	e8 0a c3 fd ff       	call   204de <wrf_entry+0x56e>
   441d4:	a1 c7 0f 04 00       	mov    eax,ds:0x40fc7
   441d9:	e8 f9 cf ff ff       	call   411d7 <wrf_entry+0x21267>
   441de:	83 f8 00             	cmp    eax,0x0
   441e1:	0f 84 ee 00 00 00    	je     442d5 <joystick_toggle+0x1bb>
   441e7:	80 3d 14 00 01 00 01 	cmp    BYTE PTR ds:0x10014,0x1
   441ee:	0f 84 e1 00 00 00    	je     442d5 <joystick_toggle+0x1bb>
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
   442d3:	eb 2f                	jmp    44304 <joystick_toggle+0x1ea>
   442d5:	c6 05 cb 0f 04 00 ff 	mov    BYTE PTR ds:0x40fcb,0xff
   442dc:	c6 05 14 00 01 00 00 	mov    BYTE PTR ds:0x10014,0x0
   442e3:	bb f0 09 01 00       	mov    ebx,0x109f0
   442e8:	83 c3 40             	add    ebx,0x40
   442eb:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   442f1:	83 c3 20             	add    ebx,0x20
   442f4:	c7 43 04 d0 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130d0
   442fb:	83 c3 20             	add    ebx,0x20
   442fe:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0

# Guided calibration: port failure path hiding the row

build/setup-closure/analysis/setup.elf:     file format elf32-i386


Disassembly of section .text:

0004501e <guided_calibrate+0xcef>:
   4501e:	c6 05 14 00 01 00 00 	mov    BYTE PTR ds:0x10014,0x0
   45025:	bb f0 09 01 00       	mov    ebx,0x109f0
   4502a:	83 c3 40             	add    ebx,0x40
   4502d:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   45033:	83 c3 20             	add    ebx,0x20
   45036:	c7 43 04 d0 30 01 00 	mov    DWORD PTR [ebx+0x4],0x130d0
   4503d:	83 c3 20             	add    ebx,0x20
   45040:	c7 03 00 00 00 00    	mov    DWORD PTR [ebx],0x0
   45046:	c7 05 f6 42 01 00 03 	mov    DWORD PTR ds:0x142f6,0x3
   4504d:	00 00 00
