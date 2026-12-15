; ROAD.EXE 3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a
; menu entries LE 0x5a0b9..0x5a0e1  010080005c00636f6e74696e756500010080006c0020206c6f736500010080007c0020207175697400
   6464c:	83 3d 3c 47 07 00 00 	cmp    DWORD PTR ds:0x7473c,0x0
   64653:	75 0f                	jne    0x64664
   64655:	e8 ca f0 fb ff       	call   0x23724
   6465a:	c7 05 5c 80 07 00 00 	mov    DWORD PTR ds:0x7805c,0x0
   64661:	00 00 00
   64664:	e8 eb 4e ff ff       	call   0x59554
   64669:	81 3d c0 0f 04 00 00 	cmp    DWORD PTR ds:0x40fc0,0x140000
   64670:	00 14 00
   64673:	7f 05                	jg     0x6467a
   64675:	e8 71 56 ff ff       	call   0x59ceb
   6467a:	83 3d 3c 47 07 00 02 	cmp    DWORD PTR ds:0x7473c,0x2
   64681:	7c 05                	jl     0x64688
   64683:	e8 a1 50 fe ff       	call   0x49729
   64688:	83 3d 80 9f 06 00 01 	cmp    DWORD PTR ds:0x69f80,0x1
   6468f:	74 64                	je     0x646f5
   64691:	e8 ef 7b ff ff       	call   0x5c285
   64696:	e8 3d ba fe ff       	call   0x500d8
   6469b:	e8 1c ea fe ff       	call   0x530bc
   646a0:	e8 6f c5 fc ff       	call   0x30c14
   646a5:	e8 ff ea fe ff       	call   0x531a9
   646aa:	e8 01 c3 fc ff       	call   0x309b0
   646af:	e8 e6 7e ff ff       	call   0x5c59a
   646b4:	e8 db 1e ff ff       	call   0x56594
   646b9:	e8 e8 d7 fe ff       	call   0x51ea6
   646be:	e8 e3 88 fe ff       	call   0x4cfa6
   646c3:	e8 a6 7b fe ff       	call   0x4c26e
   646c8:	e8 53 01 00 00       	call   0x64820
   646cd:	e8 2d eb fe ff       	call   0x531ff
   646d2:	e8 4d 32 00 00       	call   0x67924
   646d7:	e8 58 eb fd ff       	call   0x43234
   646dc:	e8 f3 49 ff ff       	call   0x590d4
   646e1:	e8 b7 f6 ff ff       	call   0x63d9d
   646e6:	e8 99 58 ff ff       	call   0x59f84
   646eb:	e8 ee 54 ff ff       	call   0x59bde
   646f0:	e8 98 74 ff ff       	call   0x5bb8d
   646f5:	e8 ca b7 fc ff       	call   0x2fec4
   646fa:	c6 05 5f 4c 07 00 7c 	mov    BYTE PTR ds:0x74c5f,0x7c
   64701:	e8 10 05 00 00       	call   0x64c16
   64706:	e8 39 ee fe ff       	call   0x53544
   6470b:	e8 80 13 fe ff       	call   0x45a90
   64710:	c6 05 5f 4c 07 00 7f 	mov    BYTE PTR ds:0x74c5f,0x7f
   64717:	e8 fa 04 00 00       	call   0x64c16
   6471c:	e8 27 00 00 00       	call   0x64748
   64721:	e8 e1 fa fb ff       	call   0x24207
   64726:	e8 c1 e8 fe ff       	call   0x52fec
   6472b:	e8 0b f0 fb ff       	call   0x2373b
   64730:	be 98 f6 05 00       	mov    esi,0x5f698
   64735:	ff 05 3c 47 07 00    	inc    DWORD PTR ds:0x7473c
   6473b:	c3                   	ret
   59ceb:	83 3d 80 9f 06 00 01 	cmp    DWORD PTR ds:0x69f80,0x1
   59cf2:	75 23                	jne    0x59d17
   59cf4:	80 3d 78 9e 06 00 01 	cmp    BYTE PTR ds:0x69e78,0x1
   59cfb:	75 1a                	jne    0x59d17
   59cfd:	80 3d ff 05 01 00 00 	cmp    BYTE PTR ds:0x105ff,0x0
   59d04:	75 11                	jne    0x59d17
   59d06:	c6 05 78 9e 06 00 00 	mov    BYTE PTR ds:0x69e78,0x0
   59d0d:	c7 05 80 9f 06 00 00 	mov    DWORD PTR ds:0x69f80,0x0
   59d14:	00 00 00
   59d17:	83 3d 80 9f 06 00 01 	cmp    DWORD PTR ds:0x69f80,0x1
   59d1e:	74 35                	je     0x59d55
   59d20:	80 3d d0 9c 06 00 00 	cmp    BYTE PTR ds:0x69cd0,0x0
   59d27:	74 5f                	je     0x59d88
   59d29:	c6 05 d0 9c 06 00 00 	mov    BYTE PTR ds:0x69cd0,0x0
   59d30:	c7 05 1c 2c 03 00 01 	mov    DWORD PTR ds:0x32c1c,0x1
   59d37:	00 00 00
   59d3a:	e8 1c 82 fc ff       	call   0x21f5b
   59d3f:	c7 05 1c 2c 03 00 00 	mov    DWORD PTR ds:0x32c1c,0x0
   59d46:	00 00 00
   59d49:	c7 05 00 42 02 00 01 	mov    DWORD PTR ds:0x24200,0x1
   59d50:	00 00 00
   59d53:	eb 33                	jmp    0x59d88
   59d55:	80 3d d0 9c 06 00 01 	cmp    BYTE PTR ds:0x69cd0,0x1
   59d5c:	74 2a                	je     0x59d88
   59d5e:	c6 05 d0 9c 06 00 01 	mov    BYTE PTR ds:0x69cd0,0x1
   59d65:	c7 05 1c 2c 03 00 01 	mov    DWORD PTR ds:0x32c1c,0x1
   59d6c:	00 00 00
   59d6f:	e8 83 81 fc ff       	call   0x21ef7
   59d74:	c7 05 00 42 02 00 01 	mov    DWORD PTR ds:0x24200,0x1
   59d7b:	00 00 00
   59d7e:	c7 05 1c 2c 03 00 00 	mov    DWORD PTR ds:0x32c1c,0x0
   59d85:	00 00 00
   59d88:	80 3d 77 9e 06 00 01 	cmp    BYTE PTR ds:0x69e77,0x1
   59d8f:	75 07                	jne    0x59d98
   59d91:	c6 05 ff 05 01 00 00 	mov    BYTE PTR ds:0x105ff,0x0
   59d98:	83 3d 80 9f 06 00 01 	cmp    DWORD PTR ds:0x69f80,0x1
   59d9f:	74 4b                	je     0x59dec
   59da1:	66 83 3d 52 95 06 00 	cmp    WORD PTR ds:0x69552,0x0
   59da8:	00
   59da9:	75 40                	jne    0x59deb
   59dab:	83 3d 7d a0 06 00 00 	cmp    DWORD PTR ds:0x6a07d,0x0
   59db2:	75 37                	jne    0x59deb
   59db4:	83 3d de 93 06 00 ba 	cmp    DWORD PTR ds:0x693de,0xffffffba
   59dbb:	7f 2e                	jg     0x59deb
   59dbd:	80 3d e4 05 01 00 00 	cmp    BYTE PTR ds:0x105e4,0x0
   59dc4:	74 25                	je     0x59deb
   59dc6:	c7 05 80 9f 06 00 01 	mov    DWORD PTR ds:0x69f80,0x1
   59dcd:	00 00 00
   59dd0:	c7 05 7c 9f 06 00 00 	mov    DWORD PTR ds:0x69f7c,0x0
   59dd7:	00 00 00
   59dda:	c7 05 78 9f 06 00 00 	mov    DWORD PTR ds:0x69f78,0x0
   59de1:	00 00 00
   59de4:	c6 05 ff 05 01 00 00 	mov    BYTE PTR ds:0x105ff,0x0
   59deb:	c3                   	ret
   59dec:	83 3d f0 19 03 00 01 	cmp    DWORD PTR ds:0x319f0,0x1
   59df3:	75 09                	jne    0x59dfe
   59df5:	a1 f8 19 03 00       	mov    eax,ds:0x319f8
   59dfa:	0a c0                	or     al,al
   59dfc:	75 21                	jne    0x59e1f
   59dfe:	66 0f ba 25 61 10 03 	bt     WORD PTR ds:0x31061,0x4
   59e05:	00 04
   59e07:	72 16                	jb     0x59e1f
   59e09:	66 0f ba 25 61 10 03 	bt     WORD PTR ds:0x31061,0x5
   59e10:	00 05
   59e12:	72 0b                	jb     0x59e1f
   59e14:	80 3d ff 05 01 00 00 	cmp    BYTE PTR ds:0x105ff,0x0
   59e1b:	75 02                	jne    0x59e1f
   59e1d:	eb 5a                	jmp    0x59e79
   59e1f:	c6 05 2b 06 01 00 00 	mov    BYTE PTR ds:0x1062b,0x0
   59e26:	c6 05 33 06 01 00 00 	mov    BYTE PTR ds:0x10633,0x0
   59e2d:	83 3d 7c 9f 06 00 00 	cmp    DWORD PTR ds:0x69f7c,0x0
   59e34:	75 09                	jne    0x59e3f
   59e36:	c6 05 78 9e 06 00 01 	mov    BYTE PTR ds:0x69e78,0x1
   59e3d:	eb 37                	jmp    0x59e76
   59e3f:	83 3d 7c 9f 06 00 01 	cmp    DWORD PTR ds:0x69f7c,0x1
   59e46:	75 12                	jne    0x59e5a
   59e48:	66 c7 05 52 95 06 00 	mov    WORD PTR ds:0x69552,0x2
   59e4f:	02 00
   59e51:	c6 05 78 9e 06 00 01 	mov    BYTE PTR ds:0x69e78,0x1
   59e58:	eb 1c                	jmp    0x59e76
   59e5a:	66 c7 05 52 95 06 00 	mov    WORD PTR ds:0x69552,0x2
   59e61:	02 00
   59e63:	c6 05 77 9e 06 00 01 	mov    BYTE PTR ds:0x69e77,0x1
   59e6a:	c7 05 e2 93 06 00 c8 	mov    DWORD PTR ds:0x693e2,0xc8
   59e71:	00 00 00
   59e74:	eb 03                	jmp    0x59e79
   59e76:	c3                   	ret
   59e79:	8b 3d 7c 9f 06 00    	mov    edi,DWORD PTR ds:0x69f7c
   59e7f:	6b ff 10             	imul   edi,edi,0x10
   59e82:	83 c7 5c             	add    edi,0x5c
   59e85:	66 89 3d b5 a0 06 00 	mov    WORD PTR ds:0x6a0b5,di
   59e8c:	a1 89 a1 05 00       	mov    eax,ds:0x5a189
   59e91:	c7 00 b1 a0 06 00    	mov    DWORD PTR [eax],0x6a0b1
   59e97:	83 c0 04             	add    eax,0x4
   59e9a:	c7 00 b9 a0 06 00    	mov    DWORD PTR [eax],0x6a0b9
   59ea0:	83 c0 04             	add    eax,0x4
   59ea3:	c7 00 c8 a0 06 00    	mov    DWORD PTR [eax],0x6a0c8
   59ea9:	83 c0 04             	add    eax,0x4
   59eac:	c7 00 d5 a0 06 00    	mov    DWORD PTR [eax],0x6a0d5
   59eb2:	83 c0 04             	add    eax,0x4
   59eb5:	a3 89 a1 05 00       	mov    ds:0x5a189,eax
   59eba:	83 3d f0 19 03 00 00 	cmp    DWORD PTR ds:0x319f0,0x0
   59ec1:	74 14                	je     0x59ed7
   59ec3:	0f ba 25 f8 19 03 00 	bt     DWORD PTR ds:0x319f8,0xa
   59eca:	0a
   59ecb:	72 29                	jb     0x59ef6
   59ecd:	0f ba 25 f8 19 03 00 	bt     DWORD PTR ds:0x319f8,0xb
   59ed4:	0b
   59ed5:	72 39                	jb     0x59f10
   59ed7:	66 0f ba 25 61 10 03 	bt     WORD PTR ds:0x31061,0x2
   59ede:	00 02
   59ee0:	72 14                	jb     0x59ef6
   59ee2:	66 0f ba 25 61 10 03 	bt     WORD PTR ds:0x31061,0x3
   59ee9:	00 03
   59eeb:	72 23                	jb     0x59f10
   59eed:	80 3d 2b 06 01 00 00 	cmp    BYTE PTR ds:0x1062b,0x0
   59ef4:	74 11                	je     0x59f07
   59ef6:	83 3d 78 9f 06 00 01 	cmp    DWORD PTR ds:0x69f78,0x1
   59efd:	74 77                	je     0x59f76
   59eff:	90                   	nop
   59f00:	90                   	nop
   59f01:	90                   	nop
   59f02:	90                   	nop
   59f03:	b0 01                	mov    al,0x1
   59f05:	eb 22                	jmp    0x59f29
   59f07:	80 3d 33 06 01 00 00 	cmp    BYTE PTR ds:0x10633,0x0
   59f0e:	74 0d                	je     0x59f1d
   59f10:	83 3d 78 9f 06 00 01 	cmp    DWORD PTR ds:0x69f78,0x1
   59f17:	74 5d                	je     0x59f76
   59f19:	b0 02                	mov    al,0x2
   59f1b:	eb 0c                	jmp    0x59f29
   59f1d:	c7 05 78 9f 06 00 00 	mov    DWORD PTR ds:0x69f78,0x0
   59f24:	00 00 00
   59f27:	eb 4d                	jmp    0x59f76
   59f29:	83 3d 78 9f 06 00 00 	cmp    DWORD PTR ds:0x69f78,0x0
   59f30:	75 44                	jne    0x59f76
   59f32:	c7 05 78 9f 06 00 01 	mov    DWORD PTR ds:0x69f78,0x1
   59f39:	00 00 00
   59f3c:	3c 01                	cmp    al,0x1
   59f3e:	75 19                	jne    0x59f59
   59f40:	ff 0d 7c 9f 06 00    	dec    DWORD PTR ds:0x69f7c
   59f46:	83 3d 7c 9f 06 00 00 	cmp    DWORD PTR ds:0x69f7c,0x0
   59f4d:	7d 0a                	jge    0x59f59
   59f4f:	c7 05 7c 9f 06 00 02 	mov    DWORD PTR ds:0x69f7c,0x2
   59f56:	00 00 00
   59f59:	3c 02                	cmp    al,0x2
   59f5b:	75 19                	jne    0x59f76
   59f5d:	ff 05 7c 9f 06 00    	inc    DWORD PTR ds:0x69f7c
   59f63:	83 3d 7c 9f 06 00 03 	cmp    DWORD PTR ds:0x69f7c,0x3
   59f6a:	7c 0a                	jl     0x59f76
   59f6c:	c7 05 7c 9f 06 00 00 	mov    DWORD PTR ds:0x69f7c,0x0
   59f73:	00 00 00
   59f76:	c3                   	ret
   59554:	66 83 3d 52 95 06 00 	cmp    WORD PTR ds:0x69552,0x0
   5955b:	00
   5955c:	75 01                	jne    0x5955f
   5955e:	c3                   	ret
   5955f:	8b 1d 00 42 02 00    	mov    ebx,DWORD PTR ds:0x24200
   59565:	01 1d e2 93 06 00    	add    DWORD PTR ds:0x693e2,ebx
   5956b:	81 3d e2 93 06 00 c8 	cmp    DWORD PTR ds:0x693e2,0xc8
   59572:	00 00 00
   59575:	7c e7                	jl     0x5955e
   59577:	81 3d e2 93 06 00 18 	cmp    DWORD PTR ds:0x693e2,0x118
   5957e:	01 00 00
   59581:	7c 0b                	jl     0x5958e
   59583:	e8 95 b1 fc ff       	call   0x2471d
   59588:	e8 3b 07 00 00       	call   0x59cc8
   5958d:	c3                   	ret
   683db:	83 3d 80 9f 06 00 01 	cmp    DWORD PTR ds:0x69f80,0x1
   683e2:	74 0f                	je     0x683f3
   683e4:	83 3d 1c 2c 03 00 01 	cmp    DWORD PTR ds:0x32c1c,0x1
   683eb:	74 06                	je     0x683f3
   683ed:	ff 05 5c 80 07 00    	inc    DWORD PTR ds:0x7805c
   683f3:	c3                   	ret
   246b1:	bf 00 00 0a 00       	mov    edi,0xa0000
   246b6:	2b 3d 55 01 01 00    	sub    edi,DWORD PTR ds:0x10155
   246bc:	81 c7 00 fa 00 00    	add    edi,0xfa00
   246c2:	b9 08 00 00 00       	mov    ecx,0x8
   246c7:	83 c7 18             	add    edi,0x18
   246ca:	e2 fb                	loop   0x246c7
   246cc:	c7 47 13 78 56 34 12 	mov    DWORD PTR [edi+0x13],0x12345678
   246d3:	c7 47 0b 01 00 00 00 	mov    DWORD PTR [edi+0xb],0x1
   246da:	0f b6 05 c0 ca 06 00 	movzx  eax,BYTE PTR ds:0x6cac0
   246e1:	f7 d0                	not    eax
   246e3:	89 47 0f             	mov    DWORD PTR [edi+0xf],eax
   246e6:	c3                   	ret
   2471d:	80 3d 77 9e 06 00 00 	cmp    BYTE PTR ds:0x69e77,0x0
   24724:	75 8b                	jne    0x246b1
   59bde:	81 3d c0 0f 04 00 00 	cmp    DWORD PTR ds:0x40fc0,0x20000
   59be5:	00 02 00
   59be8:	0f 8f d9 00 00 00    	jg     0x59cc7
   59bee:	83 3d de 93 06 00 ba 	cmp    DWORD PTR ds:0x693de,0xffffffba
   59bf5:	0f 8e cc 00 00 00    	jle    0x59cc7
   59bfb:	a1 00 42 02 00       	mov    eax,ds:0x24200
   59c00:	29 05 de 93 06 00    	sub    DWORD PTR ds:0x693de,eax
   59c06:	83 3d de 93 06 00 00 	cmp    DWORD PTR ds:0x693de,0x0
   59c0d:	7f 28                	jg     0x59c37
   59c0f:	a1 89 a1 05 00       	mov    eax,ds:0x5a189
   2373b:	83 3d a1 26 09 00 00 	cmp    DWORD PTR ds:0x926a1,0x0
   23742:	75 01                	jne    0x23745
   23744:	c3                   	ret
   23745:	83 3d 80 9f 06 00 01 	cmp    DWORD PTR ds:0x69f80,0x1
   2374c:	74 d6                	je     0x23724
