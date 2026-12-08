
build/road/phase-1-3-9/opponent-update-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019e678 <road_opponents_update_abi>:
  19e678:	60                   	pusha
  19e679:	e8 00 00 00 00       	call   19e67e <road_opponents_update_abi+0x6>
  19e67e:	58                   	pop    eax
  19e67f:	2d 7e e6 19 00       	sub    eax,0x19e67e
  19e684:	50                   	push   eax
  19e685:	e8 05 00 00 00       	call   19e68f <road_opponents_update>
  19e68a:	83 c4 04             	add    esp,0x4
  19e68d:	61                   	popa
  19e68e:	c3                   	ret

0019e68f <road_opponents_update>:
  19e68f:	55                   	push   ebp
  19e690:	89 e5                	mov    ebp,esp
  19e692:	57                   	push   edi
  19e693:	56                   	push   esi
  19e694:	53                   	push   ebx
  19e695:	83 ec 28             	sub    esp,0x28
  19e698:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19e69b:	66 8b 81 50 95 05 00 	mov    ax,WORD PTR [ecx+0x59550]
  19e6a2:	66 89 45 ee          	mov    WORD PTR [ebp-0x12],ax
  19e6a6:	8b 81 5d c4 05 00    	mov    eax,DWORD PTR [ecx+0x5c45d]
  19e6ac:	85 c0                	test   eax,eax
  19e6ae:	78 2a                	js     19e6da <road_opponents_update+0x4b>
  19e6b0:	2b 81 00 42 01 00    	sub    eax,DWORD PTR [ecx+0x14200]
  19e6b6:	89 81 5d c4 05 00    	mov    DWORD PTR [ecx+0x5c45d],eax
  19e6bc:	79 1c                	jns    19e6da <road_opponents_update+0x4b>
  19e6be:	8b 81 61 c4 05 00    	mov    eax,DWORD PTR [ecx+0x5c461]
  19e6c4:	8b 91 65 c4 05 00    	mov    edx,DWORD PTR [ecx+0x5c465]
  19e6ca:	89 90 14 01 00 00    	mov    DWORD PTR [eax+0x114],edx
  19e6d0:	81 88 cc 00 00 00 00 	or     DWORD PTR [eax+0xcc],0x10000
  19e6d7:	00 01 00
  19e6da:	83 b9 6c ca 05 00 00 	cmp    DWORD PTR [ecx+0x5ca6c],0x0
  19e6e1:	7f 0c                	jg     19e6ef <road_opponents_update+0x60>
  19e6e3:	c7 81 6c c5 05 00 01 	mov    DWORD PTR [ecx+0x5c56c],0x1
  19e6ea:	00 00 00
  19e6ed:	eb 09                	jmp    19e6f8 <road_opponents_update+0x69>
  19e6ef:	83 b9 6c c5 05 00 01 	cmp    DWORD PTR [ecx+0x5c56c],0x1
  19e6f6:	75 7e                	jne    19e776 <road_opponents_update+0xe7>
  19e6f8:	8b 81 64 c3 05 00    	mov    eax,DWORD PTR [ecx+0x5c364]
  19e6fe:	8b 80 cc 00 00 00    	mov    eax,DWORD PTR [eax+0xcc]
  19e704:	83 e0 01             	and    eax,0x1
  19e707:	ba 01 00 00 00       	mov    edx,0x1
  19e70c:	75 68                	jne    19e776 <road_opponents_update+0xe7>
  19e70e:	8b 9c d1 64 c3 05 00 	mov    ebx,DWORD PTR [ecx+edx*8+0x5c364]
  19e715:	f6 83 cc 00 00 00 01 	test   BYTE PTR [ebx+0xcc],0x1
  19e71c:	75 08                	jne    19e726 <road_opponents_update+0x97>
  19e71e:	42                   	inc    edx
  19e71f:	83 fa 08             	cmp    edx,0x8
  19e722:	75 ea                	jne    19e70e <road_opponents_update+0x7f>
  19e724:	eb 50                	jmp    19e776 <road_opponents_update+0xe7>
  19e726:	8d 14 d5 f8 ff ff ff 	lea    edx,[edx*8-0x8]
  19e72d:	8d bc 11 64 c3 05 00 	lea    edi,[ecx+edx*1+0x5c364]
  19e734:	8d b4 11 6c c3 05 00 	lea    esi,[ecx+edx*1+0x5c36c]
  19e73b:	8b 5f 04             	mov    ebx,DWORD PTR [edi+0x4]
  19e73e:	2b 5e 04             	sub    ebx,DWORD PTR [esi+0x4]
  19e741:	8d 53 80             	lea    edx,[ebx-0x80]
  19e744:	81 fa 00 02 00 00    	cmp    edx,0x200
  19e74a:	77 2a                	ja     19e776 <road_opponents_update+0xe7>
  19e74c:	8b 91 70 c5 05 00    	mov    edx,DWORD PTR [ecx+0x5c570]
  19e752:	83 fa ff             	cmp    edx,0xffffffff
  19e755:	0f 85 2b 01 00 00    	jne    19e886 <road_opponents_update+0x1f7>
  19e75b:	8b 81 5c 80 06 00    	mov    eax,DWORD PTR [ecx+0x6805c]
  19e761:	83 e0 0f             	and    eax,0xf
  19e764:	40                   	inc    eax
  19e765:	89 81 70 c5 05 00    	mov    DWORD PTR [ecx+0x5c570],eax
  19e76b:	66 83 7d ee 00       	cmp    WORD PTR [ebp-0x12],0x0
  19e770:	0f 84 21 01 00 00    	je     19e897 <road_opponents_update+0x208>
  19e776:	31 c0                	xor    eax,eax
  19e778:	89 81 40 c8 05 00    	mov    DWORD PTR [ecx+0x5c840],eax
  19e77e:	8b 81 fa 84 06 00    	mov    eax,DWORD PTR [ecx+0x684fa]
  19e784:	c1 e0 06             	shl    eax,0x6
  19e787:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19e78a:	8b 81 5c 80 06 00    	mov    eax,DWORD PTR [ecx+0x6805c]
  19e790:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19e793:	8b 81 c1 ca 05 00    	mov    eax,DWORD PTR [ecx+0x5cac1]
  19e799:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19e79c:	8b 81 96 c6 05 00    	mov    eax,DWORD PTR [ecx+0x5c696]
  19e7a2:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19e7a5:	8d b1 a4 c3 05 00    	lea    esi,[ecx+0x5c3a4]
  19e7ab:	8d 81 24 c4 05 00    	lea    eax,[ecx+0x5c424]
  19e7b1:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19e7b4:	8d 81 98 f6 04 00    	lea    eax,[ecx+0x4f698]
  19e7ba:	89 45 cc             	mov    DWORD PTR [ebp-0x34],eax
  19e7bd:	8b 1e                	mov    ebx,DWORD PTR [esi]
  19e7bf:	31 c0                	xor    eax,eax
  19e7c1:	3b 9c 01 64 c3 05 00 	cmp    ebx,DWORD PTR [ecx+eax*1+0x5c364]
  19e7c8:	74 08                	je     19e7d2 <road_opponents_update+0x143>
  19e7ca:	83 c0 08             	add    eax,0x8
  19e7cd:	83 f8 38             	cmp    eax,0x38
  19e7d0:	75 ef                	jne    19e7c1 <road_opponents_update+0x132>
  19e7d2:	8b 84 01 68 c3 05 00 	mov    eax,DWORD PTR [ecx+eax*1+0x5c368]
  19e7d9:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19e7dc:	89 46 08             	mov    DWORD PTR [esi+0x8],eax
  19e7df:	f6 83 cc 00 00 00 01 	test   BYTE PTR [ebx+0xcc],0x1
  19e7e6:	0f 85 86 00 00 00    	jne    19e872 <road_opponents_update+0x1e3>
  19e7ec:	8b 46 0c             	mov    eax,DWORD PTR [esi+0xc]
  19e7ef:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19e7f2:	89 d8                	mov    eax,ebx
  19e7f4:	2b 45 cc             	sub    eax,DWORD PTR [ebp-0x34]
  19e7f7:	bf 48 01 00 00       	mov    edi,0x148
  19e7fc:	99                   	cdq
  19e7fd:	f7 ff                	idiv   edi
  19e7ff:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
  19e802:	8b 45 e0             	mov    eax,DWORD PTR [ebp-0x20]
  19e805:	0f af 45 f0          	imul   eax,DWORD PTR [ebp-0x10]
  19e809:	c1 e8 10             	shr    eax,0x10
  19e80c:	8b 7d d4             	mov    edi,DWORD PTR [ebp-0x2c]
  19e80f:	8d bc 07 18 fc ff ff 	lea    edi,[edi+eax*1-0x3e8]
  19e816:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19e819:	f7 6d f0             	imul   DWORD PTR [ebp-0x10]
  19e81c:	0f ac d0 10          	shrd   eax,edx,0x10
  19e820:	c1 ea 10             	shr    edx,0x10
  19e823:	01 f8                	add    eax,edi
  19e825:	8b 7d d0             	mov    edi,DWORD PTR [ebp-0x30]
  19e828:	03 84 b9 b8 27 05 00 	add    eax,DWORD PTR [ecx+edi*4+0x527b8]
  19e82f:	2b 45 e8             	sub    eax,DWORD PTR [ebp-0x18]
  19e832:	c1 e0 0a             	shl    eax,0xa
  19e835:	3d 00 00 fe ff       	cmp    eax,0xfffe0000
  19e83a:	7d 07                	jge    19e843 <road_opponents_update+0x1b4>
  19e83c:	b8 00 00 fe ff       	mov    eax,0xfffe0000
  19e841:	eb 0c                	jmp    19e84f <road_opponents_update+0x1c0>
  19e843:	3d 00 00 02 00       	cmp    eax,0x20000
  19e848:	7e 05                	jle    19e84f <road_opponents_update+0x1c0>
  19e84a:	b8 00 00 02 00       	mov    eax,0x20000
  19e84f:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19e852:	03 55 dc             	add    edx,DWORD PTR [ebp-0x24]
  19e855:	01 d0                	add    eax,edx
  19e857:	3d ff ff 02 00       	cmp    eax,0x2ffff
  19e85c:	7f 05                	jg     19e863 <road_opponents_update+0x1d4>
  19e85e:	b8 00 00 03 00       	mov    eax,0x30000
  19e863:	66 83 7d ee 01       	cmp    WORD PTR [ebp-0x12],0x1
  19e868:	75 05                	jne    19e86f <road_opponents_update+0x1e0>
  19e86a:	05 00 00 05 00       	add    eax,0x50000
  19e86f:	89 43 34             	mov    DWORD PTR [ebx+0x34],eax
  19e872:	83 c6 10             	add    esi,0x10
  19e875:	39 75 d8             	cmp    DWORD PTR [ebp-0x28],esi
  19e878:	0f 85 3f ff ff ff    	jne    19e7bd <road_opponents_update+0x12e>
  19e87e:	83 c4 28             	add    esp,0x28
  19e881:	5b                   	pop    ebx
  19e882:	5e                   	pop    esi
  19e883:	5f                   	pop    edi
  19e884:	5d                   	pop    ebp
  19e885:	c3                   	ret
  19e886:	42                   	inc    edx
  19e887:	83 fa 12             	cmp    edx,0x12
  19e88a:	0f 87 d5 fe ff ff    	ja     19e765 <road_opponents_update+0xd6>
  19e890:	89 d0                	mov    eax,edx
  19e892:	e9 ce fe ff ff       	jmp    19e765 <road_opponents_update+0xd6>
  19e897:	ba 74 c5 05 00       	mov    edx,0x5c574
  19e89c:	81 fb ff 00 00 00    	cmp    ebx,0xff
  19e8a2:	7f 05                	jg     19e8a9 <road_opponents_update+0x21a>
  19e8a4:	ba 87 c5 05 00       	mov    edx,0x5c587
  19e8a9:	01 c8                	add    eax,ecx
  19e8ab:	0f b6 04 10          	movzx  eax,BYTE PTR [eax+edx*1]
  19e8af:	89 81 65 c4 05 00    	mov    DWORD PTR [ecx+0x5c465],eax
  19e8b5:	8b 07                	mov    eax,DWORD PTR [edi]
  19e8b7:	89 81 61 c4 05 00    	mov    DWORD PTR [ecx+0x5c461],eax
  19e8bd:	c7 81 5d c4 05 00 23 	mov    DWORD PTR [ecx+0x5c45d],0x23
  19e8c4:	00 00 00
  19e8c7:	8b 06                	mov    eax,DWORD PTR [esi]
  19e8c9:	c7 80 34 01 00 00 2b 	mov    DWORD PTR [eax+0x134],0x1ac002b
  19e8d0:	00 ac 01
  19e8d3:	c7 80 38 01 00 00 00 	mov    DWORD PTR [eax+0x138],0x200000
  19e8da:	00 20 00
  19e8dd:	31 d2                	xor    edx,edx
  19e8df:	89 91 6c c5 05 00    	mov    DWORD PTR [ecx+0x5c56c],edx
  19e8e5:	8b 81 da 93 05 00    	mov    eax,DWORD PTR [ecx+0x593da]
  19e8eb:	f7 d0                	not    eax
  19e8ed:	0f b6 d4             	movzx  edx,ah
  19e8f0:	0f b6 c0             	movzx  eax,al
  19e8f3:	8d 14 92             	lea    edx,[edx+edx*4]
  19e8f6:	8d 84 10 9c 72 01 00 	lea    eax,[eax+edx*1+0x1729c]
  19e8fd:	8b 04 81             	mov    eax,DWORD PTR [ecx+eax*4]
  19e900:	89 81 6c ca 05 00    	mov    DWORD PTR [ecx+0x5ca6c],eax
  19e906:	e9 6b fe ff ff       	jmp    19e776 <road_opponents_update+0xe7>
