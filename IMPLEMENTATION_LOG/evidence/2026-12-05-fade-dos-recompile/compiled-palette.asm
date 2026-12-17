
/tmp/wrf-fade-dos-recompile.obrOFp/FADE.trial3.EXE:     file format binary


Disassembly of section .data:

00000240 <.data+0x240>:
     240:	55                   	push   bp
     241:	89 e5                	mov    bp,sp
     243:	1e                   	push   ds
     244:	66 60                	pushad
     246:	66 0f b7 e4          	movzx  esp,sp
     24a:	66 0f b7 46 06       	movzx  eax,WORD PTR [bp+0x6]
     24f:	8e 5e 08             	mov    ds,WORD PTR [bp+0x8]
     252:	66 0f b7 56 0a       	movzx  edx,WORD PTR [bp+0xa]
     257:	66 0f b7 4e 0c       	movzx  ecx,WORD PTR [bp+0xc]
     25c:	9c                   	pushf
     25d:	5e                   	pop    si
     25e:	f7 c6 00 04          	test   si,0x400
     262:	74 06                	je     0x26a
     264:	66 0d 00 00 01 00    	or     eax,0x10000
     26a:	fc                   	cld
     26b:	66 e8 2d 00 00 00    	calld  0x29e
     271:	f7 c6 00 04          	test   si,0x400
     275:	74 01                	je     0x278
     277:	fd                   	std
     278:	88 46 fa             	mov    BYTE PTR [bp-0x6],al
     27b:	c7 46 f2 c8 03       	mov    WORD PTR [bp-0xe],0x3c8
     280:	8b 46 0a             	mov    ax,WORD PTR [bp+0xa]
     283:	03 46 0c             	add    ax,WORD PTR [bp+0xc]
     286:	89 46 ee             	mov    WORD PTR [bp-0x12],ax
     289:	c7 46 f6 01 00       	mov    WORD PTR [bp-0xa],0x1
     28e:	66 8b 66 ea          	mov    esp,DWORD PTR [bp-0x16]
     292:	83 ec 20             	sub    sp,0x20
     295:	66 61                	popad
     297:	1f                   	pop    ds
     298:	c0 e8 02             	shr    al,0x2
     29b:	49                   	dec    cx
     29c:	c9                   	leave
     29d:	cb                   	retf
     29e:	66 55                	push   ebp
     2a0:	66 89 e5             	mov    ebp,esp
     2a3:	66 57                	push   edi
     2a5:	66 56                	push   esi
     2a7:	66 53                	push   ebx
     2a9:	66 83 ec 08          	sub    esp,0x8
     2ad:	66 89 c3             	mov    ebx,eax
     2b0:	67 89 55 f0          	mov    WORD PTR [ebp-0x10],dx
     2b4:	67 89 4d ee          	mov    WORD PTR [ebp-0x12],cx
     2b8:	66 c1 e8 10          	shr    eax,0x10
     2bc:	66 be 01 00 00 00    	mov    esi,0x1
     2c2:	74 06                	je     0x2ca
     2c4:	66 be ff ff ff ff    	mov    esi,0xffffffff
     2ca:	b0 ff                	mov    al,0xff
     2cc:	66 ba c6 03 00 00    	mov    edx,0x3c6
     2d2:	ee                   	out    dx,al
     2d3:	67 66 8d 0c 1e       	lea    ecx,[esi+ebx*1]
     2d8:	67 66 8b 7d f0       	mov    edi,DWORD PTR [ebp-0x10]
     2dd:	66 89 cb             	mov    ebx,ecx
     2e0:	66 29 f3             	sub    ebx,esi
     2e3:	66 89 f8             	mov    eax,edi
     2e6:	66 ba c8 03 00 00    	mov    edx,0x3c8
     2ec:	ee                   	out    dx,al
     2ed:	66 0f b7 c3          	movzx  eax,bx
     2f1:	67 8a 00             	mov    al,BYTE PTR [eax]
     2f4:	c0 e8 02             	shr    al,0x2
     2f7:	66 ba c9 03 00 00    	mov    edx,0x3c9
     2fd:	ee                   	out    dx,al
     2fe:	66 0f b7 c9          	movzx  ecx,cx
     302:	67 8a 01             	mov    al,BYTE PTR [ecx]
     305:	c0 e8 02             	shr    al,0x2
     308:	ee                   	out    dx,al
     309:	67 66 8d 0c 36       	lea    ecx,[esi+esi*1]
     30e:	67 66 8d 04 0b       	lea    eax,[ebx+ecx*1]
     313:	67 89 45 f2          	mov    WORD PTR [ebp-0xe],ax
     317:	66 0f b7 d8          	movzx  ebx,ax
     31b:	67 8a 1b             	mov    bl,BYTE PTR [ebx]
     31e:	88 d8                	mov    al,bl
     320:	c0 e8 02             	shr    al,0x2
     323:	ee                   	out    dx,al
     324:	66 47                	inc    edi
     326:	67 03 4d f2          	add    cx,WORD PTR [ebp-0xe]
     32a:	67 66 8b 45 f0       	mov    eax,DWORD PTR [ebp-0x10]
     32f:	67 03 45 ee          	add    ax,WORD PTR [ebp-0x12]
     333:	39 c7                	cmp    di,ax
     335:	75 a6                	jne    0x2dd
     337:	88 d8                	mov    al,bl
     339:	66 5a                	pop    edx
     33b:	66 59                	pop    ecx
     33d:	66 5b                	pop    ebx
     33f:	66 5e                	pop    esi
     341:	66 5f                	pop    edi
     343:	66 5d                	pop    ebp
     345:	66 c3                	retd
