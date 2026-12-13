
000293d2 <.data+0x293d2>:
   293d2:	bf be 95 03 00       	mov    edi,0x395be
   293d7:	0f b7 0d 1a 92 03 00 	movzx  ecx,WORD PTR ds:0x3921a
   293de:	8b 1d d4 a3 03 00    	mov    ebx,DWORD PTR ds:0x3a3d4
   293e4:	51                   	push   ecx
   293e5:	57                   	push   edi
   293e6:	2b d2                	sub    edx,edx
   293e8:	66 8b 44 13 08       	mov    ax,WORD PTR [ebx+edx*1+0x8]
   293ed:	66 3b 44 13 0e       	cmp    ax,WORD PTR [ebx+edx*1+0xe]
   293f2:	75 10                	jne    0x29404
   293f4:	66 3b 44 13 14       	cmp    ax,WORD PTR [ebx+edx*1+0x14]
   293f9:	75 09                	jne    0x29404
   293fb:	66 3b 44 13 1a       	cmp    ax,WORD PTR [ebx+edx*1+0x1a]
   29400:	75 02                	jne    0x29404
   29402:	eb 08                	jmp    0x2940c
   29404:	83 c2 02             	add    edx,0x2
   29407:	83 fa 06             	cmp    edx,0x6
   2940a:	75 dc                	jne    0x293e8
   2940c:	66 c7 07 20 00       	mov    WORD PTR [edi],0x20
   29411:	83 fa 00             	cmp    edx,0x0
   29414:	75 57                	jne    0x2946d
   29416:	66 8b 43 0c          	mov    ax,WORD PTR [ebx+0xc]
   2941a:	66 2b 43 12          	sub    ax,WORD PTR [ebx+0x12]
   2941e:	66 3d 00 00          	cmp    ax,0x0
   29422:	7d 03                	jge    0x29427
   29424:	66 f7 d8             	neg    ax
   29427:	66 89 47 02          	mov    WORD PTR [edi+0x2],ax
   2942b:	66 8b 43 08          	mov    ax,WORD PTR [ebx+0x8]
   2942f:	66 2d 04 00          	sub    ax,0x4
   29433:	66 89 47 04          	mov    WORD PTR [edi+0x4],ax
   29437:	66 8b 43 0a          	mov    ax,WORD PTR [ebx+0xa]
   2943b:	66 05 10 00          	add    ax,0x10
   2943f:	66 3d 00 00          	cmp    ax,0x0
   29443:	7c 04                	jl     0x29449
   29445:	66 b8 00 00          	mov    ax,0x0
   29449:	66 89 47 06          	mov    WORD PTR [edi+0x6],ax
   2944d:	66 8b 43 14          	mov    ax,WORD PTR [ebx+0x14]
   29451:	66 05 04 00          	add    ax,0x4
   29455:	66 89 47 08          	mov    WORD PTR [edi+0x8],ax
   29459:	66 8b 43 16          	mov    ax,WORD PTR [ebx+0x16]
   2945d:	66 89 47 0a          	mov    WORD PTR [edi+0xa],ax
   29461:	c7 47 0c 00 80 00 80 	mov    DWORD PTR [edi+0xc],0x80008000
   29468:	eb 66                	jmp    0x294d0
   2946a:	90                   	nop
   2946b:	90                   	nop
   2946c:	90                   	nop
   2946d:	83 fa 02             	cmp    edx,0x2
   29470:	75 0f                	jne    0x29481
   29472:	66 c7 47 02 08 00    	mov    WORD PTR [edi+0x2],0x8
   29478:	c7 47 04 00 80 00 80 	mov    DWORD PTR [edi+0x4],0x80008000
   2947f:	eb 4f                	jmp    0x294d0
   29481:	83 fa 04             	cmp    edx,0x4
   29484:	75 3d                	jne    0x294c3
   29486:	66 c7 47 02 08 00    	mov    WORD PTR [edi+0x2],0x8
   2948c:	66 8b 43 08          	mov    ax,WORD PTR [ebx+0x8]
   29490:	66 89 47 04          	mov    WORD PTR [edi+0x4],ax
   29494:	66 8b 43 0a          	mov    ax,WORD PTR [ebx+0xa]
   29498:	66 05 30 00          	add    ax,0x30
   2949c:	66 3d 00 00          	cmp    ax,0x0
   294a0:	7c 04                	jl     0x294a6
   294a2:	66 b8 00 00          	mov    ax,0x0
   294a6:	66 89 47 06          	mov    WORD PTR [edi+0x6],ax
   294aa:	66 8b 43 14          	mov    ax,WORD PTR [ebx+0x14]
   294ae:	66 89 47 08          	mov    WORD PTR [edi+0x8],ax
   294b2:	66 8b 43 16          	mov    ax,WORD PTR [ebx+0x16]
   294b6:	66 89 47 0a          	mov    WORD PTR [edi+0xa],ax
   294ba:	c7 47 0c 00 80 00 80 	mov    DWORD PTR [edi+0xc],0x80008000
   294c1:	eb 0d                	jmp    0x294d0
   294c3:	66 c7 47 02 08 00    	mov    WORD PTR [edi+0x2],0x8
   294c9:	c7 47 04 00 80 00 80 	mov    DWORD PTR [edi+0x4],0x80008000
   294d0:	5f                   	pop    edi
   294d1:	59                   	pop    ecx
   294d2:	83 c7 24             	add    edi,0x24
   294d5:	83 c3 22             	add    ebx,0x22
   294d8:	e2 02                	loop   0x294dc
   294da:	eb 05                	jmp    0x294e1
   294dc:	e9 03 ff ff ff       	jmp    0x293e4
   294e1:	81 ff ce a3 03 00    	cmp    edi,0x3a3ce
   294e7:	7d 0d                	jge    0x294f6
   294e9:	c6 07 ff             	mov    BYTE PTR [edi],0xff
   294ec:	47                   	inc    edi
   294ed:	81 ff ce a3 03 00    	cmp    edi,0x3a3ce
   294f3:	75 f4                	jne    0x294e9
   294f5:	c3                   	ret
