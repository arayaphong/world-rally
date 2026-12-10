
0014f88b <hiscore_check_video_mode>:
  14f88b:	53                   	push   ebx
  14f88c:	e8 c8 0d eb ff       	call   659 <hiscore_le_check_video_mode>
  14f891:	0f 93 c0             	setae  al
  14f894:	0f b6 c0             	movzx  eax,al
  14f897:	5b                   	pop    ebx
  14f898:	c3                   	ret

0014f899 <hiscore_start_legacy_timer>:
00150c56 <hiscore_run_scene>:
  150c56:	55                   	push   ebp
  150c57:	89 e5                	mov    ebp,esp
  150c59:	56                   	push   esi
  150c5a:	53                   	push   ebx
  150c5b:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  150c5e:	53                   	push   ebx
  150c5f:	e8 54 f0 ff ff       	call   14fcb8 <hiscore_load_fonts>
  150c64:	e8 22 ec ff ff       	call   14f88b <hiscore_check_video_mode>
  150c69:	c7 83 75 2b 02 00 07 	mov    DWORD PTR [ebx+0x22b75],0x7
  150c70:	00 00 00
  150c73:	5a                   	pop    edx
  150c74:	85 c0                	test   eax,eax
  150c76:	0f 84 6c 01 00 00    	je     150de8 <hiscore_run_scene+0x192>
  150c7c:	fb                   	sti
00150c48 <hiscore_run_scene>:
  150c48:	55                   	push   ebp
  150c49:	89 e5                	mov    ebp,esp
  150c4b:	56                   	push   esi
  150c4c:	53                   	push   ebx
  150c4d:	8b 75 08             	mov    esi,DWORD PTR [ebp+0x8]
  150c50:	56                   	push   esi
  150c51:	e8 54 f0 ff ff       	call   14fcaa <hiscore_load_fonts>
  150c56:	b8 00 0f 00 00       	mov    eax,0xf00
  150c5b:	06                   	push   es
  150c5c:	cd 10                	int    0x10
  150c5e:	07                   	pop    es
  150c5f:	c7 86 75 2b 02 00 07 	mov    DWORD PTR [esi+0x22b75],0x7
  150c66:	00 00 00
  150c69:	5a                   	pop    edx
  150c6a:	3c 13                	cmp    al,0x13
  150c6c:	0f 85 6c 01 00 00    	jne    150dde <hiscore_run_scene+0x196>
  150c72:	fb                   	sti
  150c73:	e4 21                	in     al,0x21
  150c75:	88 c3                	mov    bl,al
  150c77:	31 c0                	xor    eax,eax
  150c79:	89 86 03 21 02 00    	mov    DWORD PTR [esi+0x22103],eax
  150c7f:	56                   	push   esi
  150c80:	e8 7d ff ff ff       	call   150c02 <hiscore_prepare_scene>
  150c85:	58                   	pop    eax
