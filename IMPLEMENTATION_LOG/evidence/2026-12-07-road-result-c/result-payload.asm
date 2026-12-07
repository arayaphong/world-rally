
build/road/phase-1-3-9/result-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019d65c <road_result_abi>:
  19d65c:	60                   	pusha
  19d65d:	e8 00 00 00 00       	call   19d662 <road_result_abi+0x6>
  19d662:	58                   	pop    eax
  19d663:	2d 62 d6 19 00       	sub    eax,0x19d662
  19d668:	50                   	push   eax
  19d669:	e8 13 00 00 00       	call   19d681 <road_result_write>
  19d66e:	83 c4 04             	add    esp,0x4
  19d671:	61                   	popa
  19d672:	c3                   	ret

0019d673 <road_result_rank>:
  19d673:	55                   	push   ebp
  19d674:	57                   	push   edi
  19d675:	56                   	push   esi
  19d676:	53                   	push   ebx
  19d677:	e8 09 ec eb ff       	call   5c285 <road_result_rank_entry>
  19d67c:	5b                   	pop    ebx
  19d67d:	5e                   	pop    esi
  19d67e:	5f                   	pop    edi
  19d67f:	5d                   	pop    ebp
  19d680:	c3                   	ret

0019d681 <road_result_write>:
  19d681:	55                   	push   ebp
  19d682:	89 e5                	mov    ebp,esp
  19d684:	57                   	push   edi
  19d685:	56                   	push   esi
  19d686:	53                   	push   ebx
  19d687:	83 ec 0c             	sub    esp,0xc
  19d68a:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19d68d:	b8 00 fa 0a 00       	mov    eax,0xafa00
  19d692:	2b 83 55 01 00 00    	sub    eax,DWORD PTR [ebx+0x155]
  19d698:	89 c7                	mov    edi,eax
  19d69a:	0f b6 83 c0 ca 05 00 	movzx  eax,BYTE PTR [ebx+0x5cac0]
  19d6a1:	f7 d0                	not    eax
  19d6a3:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19d6a6:	80 bb 77 9e 05 00 00 	cmp    BYTE PTR [ebx+0x59e77],0x0
  19d6ad:	74 1f                	je     19d6ce <road_result_write+0x4d>
  19d6af:	c7 87 d3 00 00 00 78 	mov    DWORD PTR [edi+0xd3],0x12345678
  19d6b6:	56 34 12
  19d6b9:	c7 87 cb 00 00 00 01 	mov    DWORD PTR [edi+0xcb],0x1
  19d6c0:	00 00 00
  19d6c3:	89 87 cf 00 00 00    	mov    DWORD PTR [edi+0xcf],eax
  19d6c9:	e9 c5 01 00 00       	jmp    19d893 <road_result_write+0x212>
  19d6ce:	31 c0                	xor    eax,eax
  19d6d0:	69 d0 48 01 00 00    	imul   edx,eax,0x148
  19d6d6:	f6 84 13 64 f7 04 00 	test   BYTE PTR [ebx+edx*1+0x4f764],0x1
  19d6dd:	01
  19d6de:	75 08                	jne    19d6e8 <road_result_write+0x67>
  19d6e0:	40                   	inc    eax
  19d6e1:	83 f8 08             	cmp    eax,0x8
  19d6e4:	75 ea                	jne    19d6d0 <road_result_write+0x4f>
  19d6e6:	eb 39                	jmp    19d721 <road_result_write+0xa0>
  19d6e8:	8d 8c 13 98 f6 04 00 	lea    ecx,[ebx+edx*1+0x4f698]
  19d6ef:	8b 81 e4 00 00 00    	mov    eax,DWORD PTR [ecx+0xe4]
  19d6f5:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19d6f8:	40                   	inc    eax
  19d6f9:	74 26                	je     19d721 <road_result_write+0xa0>
  19d6fb:	8d 83 98 f6 04 00    	lea    eax,[ebx+0x4f698]
  19d701:	8d b3 d8 00 05 00    	lea    esi,[ebx+0x500d8]
  19d707:	89 75 e8             	mov    DWORD PTR [ebp-0x18],esi
  19d70a:	f6 80 cc 00 00 00 01 	test   BYTE PTR [eax+0xcc],0x1
  19d711:	0f 84 46 01 00 00    	je     19d85d <road_result_write+0x1dc>
  19d717:	05 48 01 00 00       	add    eax,0x148
  19d71c:	3b 45 e8             	cmp    eax,DWORD PTR [ebp-0x18]
  19d71f:	75 e9                	jne    19d70a <road_result_write+0x89>
  19d721:	8d 83 bc f6 04 00    	lea    eax,[ebx+0x4f6bc]
  19d727:	8d 93 fc 00 05 00    	lea    edx,[ebx+0x500fc]
  19d72d:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
  19d730:	ba 64 00 00 00       	mov    edx,0x64
  19d735:	8b 88 c0 00 00 00    	mov    ecx,DWORD PTR [eax+0xc0]
  19d73b:	83 f9 ff             	cmp    ecx,0xffffffff
  19d73e:	74 15                	je     19d755 <road_result_write+0xd4>
  19d740:	6b c9 0a             	imul   ecx,ecx,0xa
  19d743:	be 64 00 00 00       	mov    esi,0x64
  19d748:	29 ce                	sub    esi,ecx
  19d74a:	89 30                	mov    DWORD PTR [eax],esi
  19d74c:	66 c7 40 7e 00 00    	mov    WORD PTR [eax+0x7e],0x0
  19d752:	83 ea 0a             	sub    edx,0xa
  19d755:	05 48 01 00 00       	add    eax,0x148
  19d75a:	3b 45 ec             	cmp    eax,DWORD PTR [ebp-0x14]
  19d75d:	75 d6                	jne    19d735 <road_result_write+0xb4>
  19d75f:	31 c0                	xor    eax,eax
  19d761:	8b 8c c3 64 c3 05 00 	mov    ecx,DWORD PTR [ebx+eax*8+0x5c364]
  19d768:	83 b9 e4 00 00 00 ff 	cmp    DWORD PTR [ecx+0xe4],0xffffffff
  19d76f:	75 17                	jne    19d788 <road_result_write+0x107>
  19d771:	31 f6                	xor    esi,esi
  19d773:	89 b1 d4 00 00 00    	mov    DWORD PTR [ecx+0xd4],esi
  19d779:	89 51 24             	mov    DWORD PTR [ecx+0x24],edx
  19d77c:	66 c7 81 a2 00 00 00 	mov    WORD PTR [ecx+0xa2],0x0
  19d783:	00 00
  19d785:	83 ea 0a             	sub    edx,0xa
  19d788:	40                   	inc    eax
  19d789:	83 f8 08             	cmp    eax,0x8
  19d78c:	75 d3                	jne    19d761 <road_result_write+0xe0>
  19d78e:	66 c7 83 52 95 05 00 	mov    WORD PTR [ebx+0x59552],0x0
  19d795:	00 00
  19d797:	e8 d7 fe ff ff       	call   19d673 <road_result_rank>
  19d79c:	66 c7 83 52 95 05 00 	mov    WORD PTR [ebx+0x59552],0x1
  19d7a3:	01 00
  19d7a5:	31 c0                	xor    eax,eax
  19d7a7:	8b 94 c3 64 c3 05 00 	mov    edx,DWORD PTR [ebx+eax*8+0x5c364]
  19d7ae:	0f b7 b2 b6 00 00 00 	movzx  esi,WORD PTR [edx+0xb6]
  19d7b5:	6b c8 18             	imul   ecx,eax,0x18
  19d7b8:	01 f9                	add    ecx,edi
  19d7ba:	89 31                	mov    DWORD PTR [ecx],esi
  19d7bc:	8b b2 cc 00 00 00    	mov    esi,DWORD PTR [edx+0xcc]
  19d7c2:	89 71 04             	mov    DWORD PTR [ecx+0x4],esi
  19d7c5:	31 f6                	xor    esi,esi
  19d7c7:	3b 94 33 a4 c3 05 00 	cmp    edx,DWORD PTR [ebx+esi*1+0x5c3a4]
  19d7ce:	74 0b                	je     19d7db <road_result_write+0x15a>
  19d7d0:	83 c6 10             	add    esi,0x10
  19d7d3:	81 fe 80 00 00 00    	cmp    esi,0x80
  19d7d9:	75 ec                	jne    19d7c7 <road_result_write+0x146>
  19d7db:	8b b4 33 a8 c3 05 00 	mov    esi,DWORD PTR [ebx+esi*1+0x5c3a8]
  19d7e2:	89 71 08             	mov    DWORD PTR [ecx+0x8],esi
  19d7e5:	8b b2 d4 00 00 00    	mov    esi,DWORD PTR [edx+0xd4]
  19d7eb:	6b c8 18             	imul   ecx,eax,0x18
  19d7ee:	89 74 0f 10          	mov    DWORD PTR [edi+ecx*1+0x10],esi
  19d7f2:	8b 92 e0 00 00 00    	mov    edx,DWORD PTR [edx+0xe0]
  19d7f8:	89 54 0f 14          	mov    DWORD PTR [edi+ecx*1+0x14],edx
  19d7fc:	40                   	inc    eax
  19d7fd:	83 f8 08             	cmp    eax,0x8
  19d800:	75 a5                	jne    19d7a7 <road_result_write+0x126>
  19d802:	8b 83 9c 49 02 00    	mov    eax,DWORD PTR [ebx+0x2499c]
  19d808:	89 87 c3 00 00 00    	mov    DWORD PTR [edi+0xc3],eax
  19d80e:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19d811:	89 87 cf 00 00 00    	mov    DWORD PTR [edi+0xcf],eax
  19d817:	8b 83 da 93 05 00    	mov    eax,DWORD PTR [ebx+0x593da]
  19d81d:	89 87 c7 00 00 00    	mov    DWORD PTR [edi+0xc7],eax
  19d823:	c7 87 cb 00 00 00 06 	mov    DWORD PTR [edi+0xcb],0x6
  19d82a:	00 00 00
  19d82d:	8a 83 ae 46 02 00    	mov    al,BYTE PTR [ebx+0x246ae]
  19d833:	88 87 c0 00 00 00    	mov    BYTE PTR [edi+0xc0],al
  19d839:	8a 83 af 46 02 00    	mov    al,BYTE PTR [ebx+0x246af]
  19d83f:	88 87 c1 00 00 00    	mov    BYTE PTR [edi+0xc1],al
  19d845:	8a 83 b0 46 02 00    	mov    al,BYTE PTR [ebx+0x246b0]
  19d84b:	88 87 c2 00 00 00    	mov    BYTE PTR [edi+0xc2],al
  19d851:	c7 87 d3 00 00 00 78 	mov    DWORD PTR [edi+0xd3],0x12345678
  19d858:	56 34 12
  19d85b:	eb 36                	jmp    19d893 <road_result_write+0x212>
  19d85d:	8b 90 d4 00 00 00    	mov    edx,DWORD PTR [eax+0xd4]
  19d863:	3b 91 d4 00 00 00    	cmp    edx,DWORD PTR [ecx+0xd4]
  19d869:	0f 85 a8 fe ff ff    	jne    19d717 <road_result_write+0x96>
  19d86f:	8b b0 e4 00 00 00    	mov    esi,DWORD PTR [eax+0xe4]
  19d875:	83 fe ff             	cmp    esi,0xffffffff
  19d878:	0f 84 99 fe ff ff    	je     19d717 <road_result_write+0x96>
  19d87e:	39 75 ec             	cmp    DWORD PTR [ebp-0x14],esi
  19d881:	0f 8c 9a fe ff ff    	jl     19d721 <road_result_write+0xa0>
  19d887:	4a                   	dec    edx
  19d888:	89 90 d4 00 00 00    	mov    DWORD PTR [eax+0xd4],edx
  19d88e:	e9 8e fe ff ff       	jmp    19d721 <road_result_write+0xa0>
  19d893:	83 c4 0c             	add    esp,0xc
  19d896:	5b                   	pop    ebx
  19d897:	5e                   	pop    esi
  19d898:	5f                   	pop    edi
  19d899:	5d                   	pop    ebp
  19d89a:	c3                   	ret
