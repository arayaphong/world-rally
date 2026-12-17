; HISCORE/HISORT.EXE SHA256 cdabc16d200fcd9650fc507ae98296151c43de67c7b7e4d5eb08130e75137e53
; LE object 1
   145bb:	60                   	pusha
   145bc:	be 00 00 0a 00       	mov    esi,0xa0000
   145c1:	2b 35 56 04 01 00    	sub    esi,DWORD PTR ds:0x10456
   145c7:	81 c6 00 fa 00 00    	add    esi,0xfa00
   145cd:	bf e0 44 02 00       	mov    edi,0x244e0
   145d2:	b9 18 00 00 00       	mov    ecx,0x18
   145d7:	c1 e1 03             	shl    ecx,0x3
   145da:	83 c1 1b             	add    ecx,0x1b
   145dd:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   145df:	61                   	popa
   145e0:	c3                   	ret
   145e1:	60                   	pusha
   145e2:	be e0 44 02 00       	mov    esi,0x244e0
   145e7:	bf 00 00 0a 00       	mov    edi,0xa0000
   145ec:	2b 3d 56 04 01 00    	sub    edi,DWORD PTR ds:0x10456
   145f2:	81 c7 00 fa 00 00    	add    edi,0xfa00
   145f8:	b9 18 00 00 00       	mov    ecx,0x18
   145fd:	c1 e1 03             	shl    ecx,0x3
   14600:	83 c1 1b             	add    ecx,0x1b
   14603:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   14605:	61                   	popa
   14606:	c3                   	ret
   14831:	e8 85 fd ff ff       	call   0x145bb
   14836:	a1 4a 04 01 00       	mov    eax,ds:0x1044a
   1483b:	a3 23 00 01 00       	mov    ds:0x10023,eax
   14840:	ba a1 4a 02 00       	mov    edx,0x24aa1
   14845:	e8 59 c0 fe ff       	call   0x8a3
   1484a:	73 05                	jae    0x14851
   1484c:	e8 b6 ff ff ff       	call   0x14807
   14851:	e8 65 bc fe ff       	call   0x4bb
   14856:	e8 d1 bc fe ff       	call   0x52c
   1485b:	8b c8                	mov    ecx,eax
   1485d:	a3 b5 4a 02 00       	mov    ds:0x24ab5,eax
   14862:	8b 15 23 00 01 00    	mov    edx,DWORD PTR ds:0x10023
   14868:	89 15 b9 4a 02 00    	mov    DWORD PTR ds:0x24ab9,edx
   1486e:	89 15 bd 4a 02 00    	mov    DWORD PTR ds:0x24abd,edx
   14874:	e8 f4 bc fe ff       	call   0x56d
   14879:	01 05 23 00 01 00    	add    DWORD PTR ds:0x10023,eax
   1487f:	e8 96 bc fe ff       	call   0x51a
   14884:	be e0 44 02 00       	mov    esi,0x244e0
   14889:	81 c6 c0 00 00 00    	add    esi,0xc0
   1488f:	8b 46 07             	mov    eax,DWORD PTR [esi+0x7]
   14892:	f7 d0                	not    eax
   14894:	0f b6 dc             	movzx  ebx,ah
   14897:	0f b6 c0             	movzx  eax,al
   1489a:	69 db 80 00 00 00    	imul   ebx,ebx,0x80
   148a0:	6b c0 20             	imul   eax,eax,0x20
   148a3:	03 d8                	add    ebx,eax
   148a5:	01 1d bd 4a 02 00    	add    DWORD PTR ds:0x24abd,ebx
   148ab:	be e0 44 02 00       	mov    esi,0x244e0
   148b0:	0f ba 66 04 00       	bt     DWORD PTR [esi+0x4],0x0
   148b5:	72 05                	jb     0x148bc
   148b7:	83 c6 18             	add    esi,0x18
   148ba:	eb f4                	jmp    0x148b0
   148bc:	8b 06                	mov    eax,DWORD PTR [esi]
   148be:	a3 c1 4a 02 00       	mov    ds:0x24ac1,eax
   148c3:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
   148c6:	a3 c5 4a 02 00       	mov    ds:0x24ac5,eax
   148cb:	8b 46 14             	mov    eax,DWORD PTR [esi+0x14]
   148ce:	a3 c9 4a 02 00       	mov    ds:0x24ac9,eax
   148d3:	be e0 44 02 00       	mov    esi,0x244e0
   148d8:	81 c6 c0 00 00 00    	add    esi,0xc0
   148de:	8a 06                	mov    al,BYTE PTR [esi]
   148e0:	a2 cd 4a 02 00       	mov    ds:0x24acd,al
   148e5:	8a 46 01             	mov    al,BYTE PTR [esi+0x1]
   148e8:	a2 ce 4a 02 00       	mov    ds:0x24ace,al
   148ed:	8a 46 02             	mov    al,BYTE PTR [esi+0x2]
   148f0:	a2 cf 4a 02 00       	mov    ds:0x24acf,al
   148f5:	8b 3d bd 4a 02 00    	mov    edi,DWORD PTR ds:0x24abd
   148fb:	a1 c5 4a 02 00       	mov    eax,ds:0x24ac5
   14900:	c7 05 d0 4a 02 00 00 	mov    DWORD PTR ds:0x24ad0,0x0
   14907:	00 00 00
   1490a:	83 f8 00             	cmp    eax,0x0
   1490d:	74 75                	je     0x14984
   1490f:	3b 47 04             	cmp    eax,DWORD PTR [edi+0x4]
   14912:	7f 70                	jg     0x14984
   14914:	8b 57 0c             	mov    edx,DWORD PTR [edi+0xc]
   14917:	89 57 14             	mov    DWORD PTR [edi+0x14],edx
   1491a:	8a 57 08             	mov    dl,BYTE PTR [edi+0x8]
   1491d:	88 57 10             	mov    BYTE PTR [edi+0x10],dl
   14920:	8a 57 09             	mov    dl,BYTE PTR [edi+0x9]
   14923:	88 57 11             	mov    BYTE PTR [edi+0x11],dl
   14926:	8a 57 0a             	mov    dl,BYTE PTR [edi+0xa]
   14929:	88 57 12             	mov    BYTE PTR [edi+0x12],dl
   1492c:	8a 57 0b             	mov    dl,BYTE PTR [edi+0xb]
   1492f:	88 57 13             	mov    BYTE PTR [edi+0x13],dl
   14932:	8b 57 04             	mov    edx,DWORD PTR [edi+0x4]
   14935:	89 57 0c             	mov    DWORD PTR [edi+0xc],edx
   14938:	8a 17                	mov    dl,BYTE PTR [edi]
   1493a:	88 57 08             	mov    BYTE PTR [edi+0x8],dl
   1493d:	8a 57 01             	mov    dl,BYTE PTR [edi+0x1]
   14940:	88 57 09             	mov    BYTE PTR [edi+0x9],dl
   14943:	8a 57 02             	mov    dl,BYTE PTR [edi+0x2]
   14946:	88 57 0a             	mov    BYTE PTR [edi+0xa],dl
   14949:	8a 57 03             	mov    dl,BYTE PTR [edi+0x3]
   1494c:	88 57 0b             	mov    BYTE PTR [edi+0xb],dl
   1494f:	89 47 04             	mov    DWORD PTR [edi+0x4],eax
   14952:	8b 15 c1 4a 02 00    	mov    edx,DWORD PTR ds:0x24ac1
   14958:	88 17                	mov    BYTE PTR [edi],dl
   1495a:	8a 15 cd 4a 02 00    	mov    dl,BYTE PTR ds:0x24acd
   14960:	88 57 01             	mov    BYTE PTR [edi+0x1],dl
   14963:	8a 15 ce 4a 02 00    	mov    dl,BYTE PTR ds:0x24ace
   14969:	88 57 02             	mov    BYTE PTR [edi+0x2],dl
   1496c:	8a 15 cf 4a 02 00    	mov    dl,BYTE PTR ds:0x24acf
   14972:	88 57 03             	mov    BYTE PTR [edi+0x3],dl
   14975:	c7 05 d0 4a 02 00 01 	mov    DWORD PTR ds:0x24ad0,0x1
   1497c:	00 00 00
   1497f:	e9 98 00 00 00       	jmp    0x14a1c
   14984:	83 f8 00             	cmp    eax,0x0
   14987:	74 56                	je     0x149df
   14989:	3b 47 0c             	cmp    eax,DWORD PTR [edi+0xc]
   1498c:	7f 51                	jg     0x149df
   1498e:	8b 57 0c             	mov    edx,DWORD PTR [edi+0xc]
   14991:	89 57 14             	mov    DWORD PTR [edi+0x14],edx
   14994:	8a 57 08             	mov    dl,BYTE PTR [edi+0x8]
   14997:	88 57 10             	mov    BYTE PTR [edi+0x10],dl
   1499a:	8a 57 09             	mov    dl,BYTE PTR [edi+0x9]
   1499d:	88 57 11             	mov    BYTE PTR [edi+0x11],dl
   149a0:	8a 57 0a             	mov    dl,BYTE PTR [edi+0xa]
   149a3:	88 57 12             	mov    BYTE PTR [edi+0x12],dl
   149a6:	8a 57 0b             	mov    dl,BYTE PTR [edi+0xb]
   149a9:	88 57 13             	mov    BYTE PTR [edi+0x13],dl
   149ac:	89 47 0c             	mov    DWORD PTR [edi+0xc],eax
   149af:	8b 15 c1 4a 02 00    	mov    edx,DWORD PTR ds:0x24ac1
   149b5:	88 57 08             	mov    BYTE PTR [edi+0x8],dl
   149b8:	8a 15 cd 4a 02 00    	mov    dl,BYTE PTR ds:0x24acd
   149be:	88 57 09             	mov    BYTE PTR [edi+0x9],dl
   149c1:	8a 15 ce 4a 02 00    	mov    dl,BYTE PTR ds:0x24ace
   149c7:	88 57 0a             	mov    BYTE PTR [edi+0xa],dl
   149ca:	8a 15 cf 4a 02 00    	mov    dl,BYTE PTR ds:0x24acf
   149d0:	88 57 0b             	mov    BYTE PTR [edi+0xb],dl
   149d3:	c7 05 d0 4a 02 00 01 	mov    DWORD PTR ds:0x24ad0,0x1
   149da:	00 00 00
   149dd:	eb 3d                	jmp    0x14a1c
   149df:	83 f8 00             	cmp    eax,0x0
   149e2:	74 38                	je     0x14a1c
   149e4:	3b 47 14             	cmp    eax,DWORD PTR [edi+0x14]
   149e7:	7f 33                	jg     0x14a1c
   149e9:	89 47 14             	mov    DWORD PTR [edi+0x14],eax
   149ec:	8b 15 c1 4a 02 00    	mov    edx,DWORD PTR ds:0x24ac1
   149f2:	88 57 10             	mov    BYTE PTR [edi+0x10],dl
   149f5:	8a 15 cd 4a 02 00    	mov    dl,BYTE PTR ds:0x24acd
   149fb:	88 57 11             	mov    BYTE PTR [edi+0x11],dl
   149fe:	8a 15 ce 4a 02 00    	mov    dl,BYTE PTR ds:0x24ace
   14a04:	88 57 12             	mov    BYTE PTR [edi+0x12],dl
   14a07:	8a 15 cf 4a 02 00    	mov    dl,BYTE PTR ds:0x24acf
   14a0d:	88 57 13             	mov    BYTE PTR [edi+0x13],dl
   14a10:	c7 05 d0 4a 02 00 01 	mov    DWORD PTR ds:0x24ad0,0x1
   14a17:	00 00 00
   14a1a:	eb 00                	jmp    0x14a1c
   14a1c:	a1 c9 4a 02 00       	mov    eax,ds:0x24ac9
   14a21:	83 f8 00             	cmp    eax,0x0
   14a24:	74 34                	je     0x14a5a
   14a26:	3b 47 1c             	cmp    eax,DWORD PTR [edi+0x1c]
   14a29:	7f 2f                	jg     0x14a5a
   14a2b:	89 47 1c             	mov    DWORD PTR [edi+0x1c],eax
   14a2e:	8b 15 c1 4a 02 00    	mov    edx,DWORD PTR ds:0x24ac1
   14a34:	88 57 18             	mov    BYTE PTR [edi+0x18],dl
   14a37:	8a 15 cd 4a 02 00    	mov    dl,BYTE PTR ds:0x24acd
   14a3d:	88 57 19             	mov    BYTE PTR [edi+0x19],dl
   14a40:	8a 15 ce 4a 02 00    	mov    dl,BYTE PTR ds:0x24ace
   14a46:	88 57 1a             	mov    BYTE PTR [edi+0x1a],dl
   14a49:	8a 15 cf 4a 02 00    	mov    dl,BYTE PTR ds:0x24acf
   14a4f:	88 57 1b             	mov    BYTE PTR [edi+0x1b],dl
   14a52:	0f ba 2d d0 4a 02 00 	bts    DWORD PTR ds:0x24ad0,0x1
   14a59:	01
   14a5a:	ba a1 4a 02 00       	mov    edx,0x24aa1
   14a5f:	e8 41 ba fe ff       	call   0x4a5
   14a64:	8b 0d b5 4a 02 00    	mov    ecx,DWORD PTR ds:0x24ab5
   14a6a:	8b 15 b9 4a 02 00    	mov    edx,DWORD PTR ds:0x24ab9
   14a70:	e8 0a bb fe ff       	call   0x57f
   14a75:	e8 a0 ba fe ff       	call   0x51a
   14a7a:	be e0 44 02 00       	mov    esi,0x244e0
   14a7f:	81 c6 c0 00 00 00    	add    esi,0xc0
   14a85:	a1 d0 4a 02 00       	mov    eax,ds:0x24ad0
   14a8a:	89 46 0b             	mov    DWORD PTR [esi+0xb],eax
   14a8d:	e8 4f fb ff ff       	call   0x145e1
