
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000724c8 <.data+0x724c8>:
   724c8:	e8 53 01 00 00       	call   0x72620
   724cd:	e8 2d eb fe ff       	call   0x60fff
   724d2:	e8 4d 32 00 00       	call   0x75724
   724d7:	e8 58 eb fd ff       	call   0x51034
   724dc:	e8 f3 49 ff ff       	call   0x66ed4
   724e1:	e8 b7 f6 ff ff       	call   0x71b9d
   724e6:	e8 99 58 ff ff       	call   0x67d84
   724eb:	e8 ee 54 ff ff       	call   0x679de
   724f0:	e8 98 74 ff ff       	call   0x6998d
   724f5:	e8 ca b7 fc ff       	call   0x3dcc4
   724fa:	c6 05 5f 4c 06 00 7c 	mov    BYTE PTR ds:0x64c5f,0x7c
   72501:	e8 10 05 00 00       	call   0x72a16
   72506:	e8 39 ee fe ff       	call   0x61344
   7250b:	e8 80 13 fe ff       	call   0x53890
   72510:	c6 05 5f 4c 06 00 7f 	mov    BYTE PTR ds:0x64c5f,0x7f
   72517:	e8 fa 04 00 00       	call   0x72a16
   7251c:	e8 27 00 00 00       	call   0x72548

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00075724 <.data+0x75724>:
   75724:	c7 05 98 4c 06 00 a4 	mov    DWORD PTR ds:0x64c98,0x64ca4
   7572b:	4c 06 00
   7572e:	a1 ce 0f 03 00       	mov    eax,ds:0x30fce
   75733:	50                   	push   eax
   75734:	a1 f2 84 06 00       	mov    eax,ds:0x684f2
   75739:	50                   	push   eax
   7573a:	83 2d ce 0f 03 00 0a 	sub    DWORD PTR ds:0x30fce,0xa
   75741:	83 3d ce 0f 03 00 00 	cmp    DWORD PTR ds:0x30fce,0x0
   75748:	7d 2a                	jge    0x75774
   7574a:	83 05 ce 0f 03 00 40 	add    DWORD PTR ds:0x30fce,0x40
   75751:	83 2d f2 84 06 00 0e 	sub    DWORD PTR ds:0x684f2,0xe
   75758:	81 3d f2 84 06 00 fe 	cmp    DWORD PTR ds:0x684f2,0x684fe
   7575f:	84 06 00
   75762:	7d 10                	jge    0x75774
   75764:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   75769:	2d fe 84 06 00       	sub    eax,0x684fe
   7576e:	01 05 f2 84 06 00    	add    DWORD PTR ds:0x684f2,eax
   75774:	8b 1d f2 84 06 00    	mov    ebx,DWORD PTR ds:0x684f2
   7577a:	bf a4 4c 06 00       	mov    edi,0x64ca4
   7577f:	bd 36 00 00 00       	mov    ebp,0x36
   75784:	2b 2d ce 0f 03 00    	sub    ebp,DWORD PTR ds:0x30fce
   7578a:	33 c9                	xor    ecx,ecx
   7578c:	0f b7 03             	movzx  eax,WORD PTR [ebx]
   7578f:	c1 e0 02             	shl    eax,0x2
   75792:	05 a4 7a 06 00       	add    eax,0x67aa4
   75797:	8b 30                	mov    esi,DWORD PTR [eax]
   75799:	66 83 3e ff          	cmp    WORD PTR [esi],0xffff
   7579d:	74 56                	je     0x757f5
   7579f:	81 ff 24 77 06 00    	cmp    edi,0x67724
   757a5:	7d 7a                	jge    0x75821
   757a7:	90                   	nop
   757a8:	90                   	nop
   757a9:	90                   	nop
   757aa:	90                   	nop
   757ab:	66 ad                	lods   ax,WORD PTR ds:[esi]
   757ad:	66 ab                	stos   WORD PTR es:[edi],ax
   757af:	66 ad                	lods   ax,WORD PTR ds:[esi]
   757b1:	98                   	cwde
   757b2:	03 05 f4 0f 03 00    	add    eax,DWORD PTR ds:0x30ff4
   757b8:	2d 90 01 00 00       	sub    eax,0x190
   757bd:	03 c1                	add    eax,ecx
   757bf:	66 ab                	stos   WORD PTR es:[edi],ax
   757c1:	2b c0                	sub    eax,eax
   757c3:	66 03 06             	add    ax,WORD PTR [esi]
   757c6:	46                   	inc    esi
   757c7:	46                   	inc    esi
   757c8:	98                   	cwde
   757c9:	03 05 f8 0f 03 00    	add    eax,DWORD PTR ds:0x30ff8
   757cf:	66 ab                	stos   WORD PTR es:[edi],ax
   757d1:	66 ad                	lods   ax,WORD PTR ds:[esi]
   757d3:	98                   	cwde
   757d4:	8b d0                	mov    edx,eax
   757d6:	03 d2                	add    edx,edx
   757d8:	03 c5                	add    eax,ebp
   757da:	66 ab                	stos   WORD PTR es:[edi],ax
   757dc:	83 f8 36             	cmp    eax,0x36
   757df:	7c 07                	jl     0x757e8
   757e1:	3d 40 0a 00 00       	cmp    eax,0xa40
   757e6:	7c 05                	jl     0x757ed
   757e8:	83 ef 08             	sub    edi,0x8
   757eb:	eb 00                	jmp    0x757ed
   757ed:	89 3d 98 4c 06 00    	mov    DWORD PTR ds:0x64c98,edi
   757f3:	eb a4                	jmp    0x75799
   757f5:	83 c3 0e             	add    ebx,0xe
   757f8:	3b 1d f6 84 06 00    	cmp    ebx,DWORD PTR ds:0x684f6
   757fe:	75 05                	jne    0x75805
   75800:	bb fe 84 06 00       	mov    ebx,0x684fe
   75805:	83 c5 40             	add    ebp,0x40
   75808:	3b 2d d4 81 04 00    	cmp    ebp,DWORD PTR ds:0x481d4
   7580e:	0f 8c 78 ff ff ff    	jl     0x7578c
   75814:	58                   	pop    eax
   75815:	a3 f2 84 06 00       	mov    ds:0x684f2,eax
   7581a:	58                   	pop    eax
   7581b:	a3 ce 0f 03 00       	mov    ds:0x30fce,eax
   75820:	c3                   	ret
   75821:	eb f1                	jmp    0x75814

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00051034 <.data+0x51034>:
   51034:	a1 00 42 01 00       	mov    eax,ds:0x14200
   51039:	83 f8 04             	cmp    eax,0x4
   5103c:	7c 05                	jl     0x51043
   5103e:	b8 04 00 00 00       	mov    eax,0x4
   51043:	66 01 05 24 39 04 00 	add    WORD PTR ds:0x43924,ax
   5104a:	66 83 3d 24 39 04 00 	cmp    WORD PTR ds:0x43924,0x4
   51051:	04
   51052:	7c 0f                	jl     0x51063
   51054:	66 f7 15 22 39 04 00 	not    WORD PTR ds:0x43922
   5105b:	66 83 2d 24 39 04 00 	sub    WORD PTR ds:0x43924,0x4
   51062:	04
   51063:	8b 15 d4 32 04 00    	mov    edx,DWORD PTR ds:0x432d4
   51069:	83 ea 08             	sub    edx,0x8
   5106c:	81 fa e0 32 04 00    	cmp    edx,0x432e0
   51072:	7c 5e                	jl     0x510d2
   51074:	8b 35 98 4c 06 00    	mov    esi,DWORD PTR ds:0x64c98
   5107a:	83 ee 08             	sub    esi,0x8
   5107d:	8b 0d d4 32 04 00    	mov    ecx,DWORD PTR ds:0x432d4
   51083:	81 e9 e0 32 04 00    	sub    ecx,0x432e0
   51089:	8b fe                	mov    edi,esi
   5108b:	03 f9                	add    edi,ecx
   5108d:	c1 e9 03             	shr    ecx,0x3
   51090:	66 8b 5a 06          	mov    bx,WORD PTR [edx+0x6]
   51094:	66 3b 5e 06          	cmp    bx,WORD PTR [esi+0x6]
   51098:	7f 12                	jg     0x510ac
   5109a:	a5                   	movs   DWORD PTR es:[edi],DWORD PTR ds:[esi]
   5109b:	a5                   	movs   DWORD PTR es:[edi],DWORD PTR ds:[esi]
   5109c:	83 ee 10             	sub    esi,0x10
   5109f:	83 ef 10             	sub    edi,0x10
   510a2:	81 fe e0 32 04 00    	cmp    esi,0x432e0
   510a8:	7d e6                	jge    0x51090
   510aa:	eb 26                	jmp    0x510d2
   510ac:	66 8b 02             	mov    ax,WORD PTR [edx]
   510af:	66 ab                	stos   WORD PTR es:[edi],ax
   510b1:	66 8b 42 02          	mov    ax,WORD PTR [edx+0x2]
   510b5:	66 ab                	stos   WORD PTR es:[edi],ax
   510b7:	66 8b 42 04          	mov    ax,WORD PTR [edx+0x4]
   510bb:	66 ab                	stos   WORD PTR es:[edi],ax
   510bd:	66 8b 42 06          	mov    ax,WORD PTR [edx+0x6]
   510c1:	66 ab                	stos   WORD PTR es:[edi],ax
   510c3:	83 05 98 4c 06 00 08 	add    DWORD PTR ds:0x64c98,0x8
   510ca:	83 ef 10             	sub    edi,0x10
   510cd:	83 ea 08             	sub    edx,0x8
   510d0:	e2 be                	loop   0x51090
   510d2:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00066ed4 <.data+0x66ed4>:
   66ed4:	b8 b4 70 05 00       	mov    eax,0x570b4
   66ed9:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
   66edd:	0f 84 b1 01 00 00    	je     0x67094
   66ee3:	a1 f2 84 06 00       	mov    eax,ds:0x684f2
   66ee8:	2d fe 84 06 00       	sub    eax,0x684fe
   66eed:	99                   	cdq
   66eee:	b9 0e 00 00 00       	mov    ecx,0xe
   66ef3:	f7 f9                	idiv   ecx
   66ef5:	6b c0 40             	imul   eax,eax,0x40
   66ef8:	03 05 ce 0f 03 00    	add    eax,DWORD PTR ds:0x30fce
   66efe:	83 e8 0a             	sub    eax,0xa
   66f01:	8b e8                	mov    ebp,eax
   66f03:	a1 80 6c 05 00       	mov    eax,ds:0x56c80
   66f08:	8b 50 06             	mov    edx,DWORD PTR [eax+0x6]
   66f0b:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
   66f0f:	74 49                	je     0x66f5a
   66f11:	3b d5                	cmp    edx,ebp
   66f13:	7d 45                	jge    0x66f5a
   66f15:	a3 80 6c 05 00       	mov    ds:0x56c80,eax
   66f1a:	39 68 06             	cmp    DWORD PTR [eax+0x6],ebp
   66f1d:	7f 54                	jg     0x66f73
   66f1f:	66 83 38 ff          	cmp    WORD PTR [eax],0xffff
   66f23:	74 35                	je     0x66f5a
   66f25:	83 c0 20             	add    eax,0x20
   66f28:	3d b4 90 05 00       	cmp    eax,0x590b4
   66f2d:	75 e6                	jne    0x66f15
   66f2f:	e9 60 01 00 00       	jmp    0x67094
   66f34:	50                   	push   eax
   66f35:	55                   	push   ebp
   66f36:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   66f3b:	2d fe 84 06 00       	sub    eax,0x684fe
   66f40:	99                   	cdq
   66f41:	bb 0e 00 00 00       	mov    ebx,0xe
   66f46:	f7 fb                	idiv   ebx
   66f48:	6b c0 40             	imul   eax,eax,0x40
   66f4b:	03 2d d4 81 04 00    	add    ebp,DWORD PTR ds:0x481d4
   66f51:	83 ed 40             	sub    ebp,0x40
   66f54:	3b e8                	cmp    ebp,eax
   66f56:	5d                   	pop    ebp
   66f57:	58                   	pop    eax
   66f58:	eb 19                	jmp    0x66f73
   66f5a:	a3 80 6c 05 00       	mov    ds:0x56c80,eax
   66f5f:	39 68 e6             	cmp    DWORD PTR [eax-0x1a],ebp
   66f62:	7c 0f                	jl     0x66f73
   66f64:	83 e8 20             	sub    eax,0x20
   66f67:	3d 94 70 05 00       	cmp    eax,0x57094
   66f6c:	75 ec                	jne    0x66f5a
   66f6e:	e9 21 01 00 00       	jmp    0x67094
   66f73:	8b 35 80 6c 05 00    	mov    esi,DWORD PTR ds:0x56c80
   66f79:	bf 84 6c 05 00       	mov    edi,0x56c84
   66f7e:	33 c9                	xor    ecx,ecx
   66f80:	33 db                	xor    ebx,ebx
   66f82:	eb 51                	jmp    0x66fd5
   66f84:	8b 56 06             	mov    edx,DWORD PTR [esi+0x6]
   66f87:	03 d3                	add    edx,ebx
   66f89:	2b d5                	sub    edx,ebp
   66f8b:	a1 d4 81 04 00       	mov    eax,ds:0x481d4
   66f90:	83 e8 40             	sub    eax,0x40
   66f93:	3b d0                	cmp    edx,eax
   66f95:	7d 6b                	jge    0x67002
   66f97:	83 fa 00             	cmp    edx,0x0
   66f9a:	7c 66                	jl     0x67002
   66f9c:	81 ff 84 70 05 00    	cmp    edi,0x57084
   66fa2:	7d 5e                	jge    0x67002
   66fa4:	66 a5                	movs   WORD PTR es:[edi],WORD PTR ds:[esi]
   66fa6:	66 ad                	lods   ax,WORD PTR ds:[esi]
   66fa8:	98                   	cwde
   66fa9:	03 05 f4 0f 03 00    	add    eax,DWORD PTR ds:0x30ff4
   66faf:	2d 90 01 00 00       	sub    eax,0x190
   66fb4:	66 ab                	stos   WORD PTR es:[edi],ax
   66fb6:	51                   	push   ecx
   66fb7:	52                   	push   edx
   66fb8:	57                   	push   edi
   66fb9:	66 ad                	lods   ax,WORD PTR ds:[esi]
   66fbb:	98                   	cwde
   66fbc:	5f                   	pop    edi
   66fbd:	5a                   	pop    edx
   66fbe:	59                   	pop    ecx
   66fbf:	03 05 f8 0f 03 00    	add    eax,DWORD PTR ds:0x30ff8
   66fc5:	66 ab                	stos   WORD PTR es:[edi],ax
   66fc7:	66 83 c2 36          	add    dx,0x36
   66fcb:	66 89 17             	mov    WORD PTR [edi],dx
   66fce:	83 c7 02             	add    edi,0x2
   66fd1:	41                   	inc    ecx
   66fd2:	83 c6 1a             	add    esi,0x1a
   66fd5:	66 83 3e ff          	cmp    WORD PTR [esi],0xffff
   66fd9:	75 a9                	jne    0x66f84
   66fdb:	83 fb 00             	cmp    ebx,0x0
   66fde:	75 22                	jne    0x67002
   66fe0:	be b4 70 05 00       	mov    esi,0x570b4
   66fe5:	a1 f6 84 06 00       	mov    eax,ds:0x684f6
   66fea:	2d fe 84 06 00       	sub    eax,0x684fe
   66fef:	99                   	cdq
   66ff0:	bb 0e 00 00 00       	mov    ebx,0xe
   66ff5:	f7 fb                	idiv   ebx
   66ff7:	6b c0 40             	imul   eax,eax,0x40
   66ffa:	8b d8                	mov    ebx,eax
   66ffc:	eb 86                	jmp    0x66f84
   66ffe:	00 00                	add    BYTE PTR [eax],al
   67000:	00 00                	add    BYTE PTR [eax],al
   67002:	81 ff 84 70 05 00    	cmp    edi,0x57084
   67008:	7c 26                	jl     0x67030
   6700a:	eb 24                	jmp    0x67030
   6700c:	74 6f                	je     0x6707d
   6700e:	6f                   	outs   dx,DWORD PTR ds:[esi]
   6700f:	20 6d 61             	and    BYTE PTR [ebp+0x61],ch
   67012:	6e                   	outs   dx,BYTE PTR ds:[esi]
   67013:	79 20                	jns    0x67035
   67015:	62 61 72             	bound  esp,QWORD PTR [ecx+0x72]
   67018:	72 65                	jb     0x6707f
   6701a:	6c                   	ins    BYTE PTR es:[edi],dx
   6701b:	2d 74 79 70 65       	sub    eax,0x65707974
   67020:	20 6f 62             	and    BYTE PTR [edi+0x62],ch
   67023:	6a 73                	push   0x73
   67025:	20 6f 6e             	and    BYTE PTR [edi+0x6e],ch
   67028:	20 73 63             	and    BYTE PTR [ebx+0x63],dh
   6702b:	72 65                	jb     0x67092
   6702d:	65 6e                	outs   dx,BYTE PTR gs:[esi]
   6702f:	ff         	dec    DWORD PTR [ebx+0x6c842dc7]

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00067030 <.data+0x67030>:
   67030:	8b c7                	mov    eax,edi
   67032:	2d 84 6c 05 00       	sub    eax,0x56c84
   67037:	c1 e8 03             	shr    eax,0x3
   6703a:	83 f9 00             	cmp    ecx,0x0
   6703d:	74 55                	je     0x67094
   6703f:	8b f7                	mov    esi,edi
   67041:	83 ee 08             	sub    esi,0x8
   67044:	8b 3d 98 4c 06 00    	mov    edi,DWORD PTR ds:0x64c98
   6704a:	83 ef 08             	sub    edi,0x8
   6704d:	c1 e1 03             	shl    ecx,0x3
   67050:	01 0d 98 4c 06 00    	add    DWORD PTR ds:0x64c98,ecx
   67056:	c1 e9 03             	shr    ecx,0x3
   67059:	c1 e1 03             	shl    ecx,0x3
   6705c:	66 8b 56 06          	mov    dx,WORD PTR [esi+0x6]
   67060:	66 3b 57 06          	cmp    dx,WORD PTR [edi+0x6]
   67064:	7d 0f                	jge    0x67075
   67066:	56                   	push   esi
   67067:	57                   	push   edi
   67068:	8b f7                	mov    esi,edi
   6706a:	03 f9                	add    edi,ecx
   6706c:	a5                   	movs   DWORD PTR es:[edi],DWORD PTR ds:[esi]
   6706d:	a5                   	movs   DWORD PTR es:[edi],DWORD PTR ds:[esi]
   6706e:	5f                   	pop    edi
   6706f:	5e                   	pop    esi
   67070:	83 ef 08             	sub    edi,0x8
   67073:	eb eb                	jmp    0x67060
   67075:	03 f9                	add    edi,ecx
   67077:	a5                   	movs   DWORD PTR es:[edi],DWORD PTR ds:[esi]
   67078:	a5                   	movs   DWORD PTR es:[edi],DWORD PTR ds:[esi]
   67079:	2b f9                	sub    edi,ecx
   6707b:	83 ef 08             	sub    edi,0x8
   6707e:	c7 46 f8 ff ff ff ff 	mov    DWORD PTR [esi-0x8],0xffffffff
   67085:	c7 46 fc ff ff ff ff 	mov    DWORD PTR [esi-0x4],0xffffffff
   6708c:	83 ee 10             	sub    esi,0x10
   6708f:	c1 e9 03             	shr    ecx,0x3
   67092:	e2 c5                	loop   0x67059
   67094:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00072a16 <.data+0x72a16>:
   72a16:	a1 18 43 05 00       	mov    eax,ds:0x54318
   72a1b:	83 e8 04             	sub    eax,0x4
   72a1e:	80 3d 5f 4c 06 00 7f 	cmp    BYTE PTR ds:0x64c5f,0x7f
   72a25:	74 05                	je     0x72a2c
   72a27:	b8 34 43 05 00       	mov    eax,0x54334
   72a2c:	a3 1c 43 05 00       	mov    ds:0x5431c,eax
   72a31:	a3 20 43 05 00       	mov    ds:0x54320,eax
   72a36:	a3 24 43 05 00       	mov    ds:0x54324,eax
   72a3b:	a3 28 43 05 00       	mov    ds:0x54328,eax
   72a40:	8b 35 98 4c 06 00    	mov    esi,DWORD PTR ds:0x64c98
   72a46:	83 ee 08             	sub    esi,0x8
   72a49:	81 fe a4 4c 06 00    	cmp    esi,0x64ca4
   72a4f:	7c 46                	jl     0x72a97
   72a51:	56                   	push   esi
   72a52:	0f bf 46 04          	movsx  eax,WORD PTR [esi+0x4]
   72a56:	2b 05 f8 0f 03 00    	sub    eax,DWORD PTR ds:0x30ff8
   72a5c:	83 f8 00             	cmp    eax,0x0
   72a5f:	7f 30                	jg     0x72a91
   72a61:	66 83 3e 20          	cmp    WORD PTR [esi],0x20
   72a65:	7d 07                	jge    0x72a6e
   72a67:	e8 70 f8 fc ff       	call   0x422dc
   72a6c:	eb 23                	jmp    0x72a91
   72a6e:	66 81 3e 00 10       	cmp    WORD PTR [esi],0x1000
   72a73:	7c 07                	jl     0x72a7c
   72a75:	e8 7f 3f fc ff       	call   0x369f9
   72a7a:	eb 15                	jmp    0x72a91
   72a7c:	66 81 3e c0 00       	cmp    WORD PTR [esi],0xc0
   72a81:	7d 07                	jge    0x72a8a
   72a83:	e8 58 e9 fd ff       	call   0x513e0
   72a88:	eb 07                	jmp    0x72a91
   72a8a:	e8 91 21 fe ff       	call   0x54c20
   72a8f:	eb 00                	jmp    0x72a91
   72a91:	5e                   	pop    esi
   72a92:	83 ee 08             	sub    esi,0x8
   72a95:	eb b2                	jmp    0x72a49
   72a97:	c3                   	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000422dc <.data+0x422dc>:
   422dc:	8b 3d 65 06 00 00    	mov    edi,DWORD PTR ds:0x665
   422e2:	66 ad                	lods   ax,WORD PTR ds:[esi]
   422e4:	98                   	cwde
   422e5:	69 c0 20 05 00 00    	imul   eax,eax,0x520
   422eb:	8b e8                	mov    ebp,eax
   422ed:	81 c5 16 59 03 00    	add    ebp,0x35916
   422f3:	66 ad                	lods   ax,WORD PTR ds:[esi]
   422f5:	98                   	cwde
   422f6:	0f b7 5e 02          	movzx  ebx,WORD PTR [esi+0x2]
   422fa:	83 c3 00             	add    ebx,0x0
   422fd:	53                   	push   ebx
   422fe:	03 db                	add    ebx,ebx
   42300:	81 c3 a8 11 03 00    	add    ebx,0x311a8
   42306:	0f bf 1b             	movsx  ebx,WORD PTR [ebx]
   42309:	03 c3                	add    eax,ebx
   4230b:	5b                   	pop    ebx
   4230c:	c1 e0 06             	shl    eax,0x6
   4230f:	99                   	cdq
   42310:	f7 fb                	idiv   ebx
   42312:	05 a0 00 00 00       	add    eax,0xa0
   42317:	66 a3 fa 58 03 00    	mov    ds:0x358fa,ax
   4231d:	66 ad                	lods   ax,WORD PTR ds:[esi]
   4231f:	66 03 04 5d a8 28 03 	add    ax,WORD PTR [ebx*2+0x328a8]
   42326:	00
   42327:	98                   	cwde
   42328:	c1 e0 06             	shl    eax,0x6

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000369f9 <.data+0x369f9>:
   369f9:	66 ad                	lods   ax,WORD PTR ds:[esi]
   369fb:	98                   	cwde
   369fc:	2d 00 10 00 00       	sub    eax,0x1000
   36a01:	6b c0 22             	imul   eax,eax,0x22
   36a04:	03 05 d4 a3 02 00    	add    eax,DWORD PTR ds:0x2a3d4
   36a0a:	8b e8                	mov    ebp,eax
   36a0c:	bf 0e 8e 02 00       	mov    edi,0x28e0e
   36a11:	80 3d f8 8b 02 00 00 	cmp    BYTE PTR ds:0x28bf8,0x0
   36a18:	74 06                	je     0x36a20
   36a1a:	83 7d 04 ff          	cmp    DWORD PTR [ebp+0x4],0xffffffff
   36a1e:	75 12                	jne    0x36a32
   36a20:	c7 47 12 00 00 00 00 	mov    DWORD PTR [edi+0x12],0x0
   36a27:	8b 45 00             	mov    eax,DWORD PTR [ebp+0x0]
   36a2a:	8a e0                	mov    ah,al
   36a2c:	66 89 47 10          	mov    WORD PTR [edi+0x10],ax
   36a30:	eb 28                	jmp    0x36a5a

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000513e0 <.data+0x513e0>:
   513e0:	66 c7 05 28 39 04 00 	mov    WORD PTR ds:0x43928,0x0
   513e7:	00 00
   513e9:	66 c7 05 2a 39 04 00 	mov    WORD PTR ds:0x4392a,0x0
   513f0:	00 00
   513f2:	0f b7 06             	movzx  eax,WORD PTR [esi]
   513f5:	83 e8 20             	sub    eax,0x20
   513f8:	83 f8 35             	cmp    eax,0x35
   513fb:	7e 12                	jle    0x5140f
   513fd:	83 e8 36             	sub    eax,0x36
   51400:	66 83 2e 36          	sub    WORD PTR [esi],0x36
   51404:	66 c7 05 2a 39 04 00 	mov    WORD PTR ds:0x4392a,0x1
   5140b:	01 00
   5140d:	eb 15                	jmp    0x51424
   5140f:	83 f8 1a             	cmp    eax,0x1a
   51412:	7e 10                	jle    0x51424
   51414:	66 c7 05 28 39 04 00 	mov    WORD PTR ds:0x43928,0x20
   5141b:	20 00
   5141d:	83 e8 1b             	sub    eax,0x1b
   51420:	66 83 2e 1b          	sub    WORD PTR [esi],0x1b
   51424:	c1 e0 02             	shl    eax,0x2
   51427:	05 58 31 04 00       	add    eax,0x43158
   5142c:	8b 08                	mov    ecx,DWORD PTR [eax]

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00054c20 <.data+0x54c20>:
   54c20:	c7 05 1c 6e 04 00 00 	mov    DWORD PTR ds:0x46e1c,0x0
   54c27:	00 00 00
   54c2a:	0f b7 06             	movzx  eax,WORD PTR [esi]
   54c2d:	3d a6 02 00 00       	cmp    eax,0x2a6
   54c32:	7c 1a                	jl     0x54c4e
   54c34:	f7 15 1c 6e 04 00    	not    DWORD PTR ds:0x46e1c
   54c3a:	2d a6 02 00 00       	sub    eax,0x2a6
   54c3f:	83 f8 36             	cmp    eax,0x36
   54c42:	75 01                	jne    0x54c45
   54c44:	c3                   	ret
   54c45:	8b 0c 85 d2 40 02 00 	mov    ecx,DWORD PTR [eax*4+0x240d2]
   54c4c:	eb 32                	jmp    0x54c80
   54c4e:	2d c0 00 00 00       	sub    eax,0xc0
   54c53:	66 c7 05 2a 39 04 00 	mov    WORD PTR ds:0x4392a,0x0
   54c5a:	00 00
   54c5c:	3d f3 00 00 00       	cmp    eax,0xf3
   54c61:	7c 13                	jl     0x54c76
   54c63:	2d f3 00 00 00       	sub    eax,0xf3
   54c68:	66 81 2e f3 00       	sub    WORD PTR [esi],0xf3
   54c6d:	66 c7 05 2a 39 04 00 	mov    WORD PTR ds:0x4392a,0x1
   54c74:	01 00
   54c76:	c1 e0 02             	shl    eax,0x2
   54c79:	05 e8 69 04 00       	add    eax,0x469e8
   54c7e:	8b 08                	mov    ecx,DWORD PTR [eax]

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0005fe21 <.data+0x5fe21>:
   5fe21:	8b 3d d4 32 04 00    	mov    edi,DWORD PTR ds:0x432d4
   5fe27:	2b c1                	sub    eax,ecx
   5fe29:	8b c8                	mov    ecx,eax
   5fe2b:	03 c9                	add    ecx,ecx
   5fe2d:	81 c1 28 12 03 00    	add    ecx,0x31228
   5fe33:	0f bf 09             	movsx  ecx,WORD PTR [ecx]
   5fe36:	83 c0 30             	add    eax,0x30
   5fe39:	66 89 47 06          	mov    WORD PTR [edi+0x6],ax
   5fe3d:	66 89 47 0e          	mov    WORD PTR [edi+0xe],ax
   5fe41:	66 89 47 16          	mov    WORD PTR [edi+0x16],ax
   5fe45:	0f bf 5e 62          	movsx  ebx,WORD PTR [esi+0x62]
   5fe49:	83 c3 62             	add    ebx,0x62
   5fe4c:	2b 1d f8 0f 03 00    	sub    ebx,DWORD PTR ds:0x30ff8
   5fe52:	b8 62 00 00 00       	mov    eax,0x62
   5fe57:	2b c3                	sub    eax,ebx
   5fe59:	0f ba e5 01          	bt     ebp,0x1
   5fe5d:	72 0c                	jb     0x5fe6b
   5fe5f:	0f bf 46 62          	movsx  eax,WORD PTR [esi+0x62]
   5fe63:	f7 d8                	neg    eax
   5fe65:	03 05 f8 0f 03 00    	add    eax,DWORD PTR ds:0x30ff8

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00060436 <.data+0x60436>:
   60436:	8b 3d d4 32 04 00    	mov    edi,DWORD PTR ds:0x432d4
   6043c:	83 c7 18             	add    edi,0x18
   6043f:	89 3d d4 32 04 00    	mov    DWORD PTR ds:0x432d4,edi
   60445:	81 c6 48 01 00 00    	add    esi,0x148
   6044b:	59                   	pop    ecx
   6044c:	e2 02                	loop   0x60450
   6044e:	eb 05                	jmp    0x60455
   60450:	e9 b5 f8 ff ff       	jmp    0x5fd0a
