
build/road/phase-1-3-9/height-c/release-v2/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019a490 <road_height_contact_abi>:
  19a490:	e8 00 00 00 00       	call   19a495 <road_height_contact_abi+0x5>
  19a495:	58                   	pop    eax
  19a496:	2d 95 a4 19 00       	sub    eax,0x19a495
  19a49b:	50                   	push   eax
  19a49c:	57                   	push   edi
  19a49d:	56                   	push   esi
  19a49e:	e8 cd 00 00 00       	call   19a570 <road_height_contact>
  19a4a3:	83 c4 0c             	add    esp,0xc
  19a4a6:	e9 ce 60 eb ff       	jmp    50579 <road_height_contact_resume>

0019a4ab <road_height_recover_abi>:
  19a4ab:	60                   	pusha
  19a4ac:	e8 00 00 00 00       	call   19a4b1 <road_height_recover_abi+0x6>
  19a4b1:	58                   	pop    eax
  19a4b2:	2d b1 a4 19 00       	sub    eax,0x19a4b1
  19a4b7:	50                   	push   eax
  19a4b8:	57                   	push   edi
  19a4b9:	55                   	push   ebp
  19a4ba:	56                   	push   esi
  19a4bb:	e8 58 03 00 00       	call   19a818 <road_height_recover>
  19a4c0:	83 c4 10             	add    esp,0x10
  19a4c3:	89 44 24 08          	mov    DWORD PTR [esp+0x8],eax
  19a4c7:	61                   	popa
  19a4c8:	e9 65 67 eb ff       	jmp    50c32 <road_height_recover_resume>

0019a4cd <road_height_prepare_abi>:
  19a4cd:	60                   	pusha
  19a4ce:	55                   	push   ebp
  19a4cf:	56                   	push   esi
  19a4d0:	e8 a3 06 00 00       	call   19ab78 <road_height_prepare>
  19a4d5:	83 c4 08             	add    esp,0x8
  19a4d8:	61                   	popa
  19a4d9:	e9 95 68 eb ff       	jmp    50d73 <road_height_prepare_resume>

0019a4de <road_height_air_abi>:
  19a4de:	60                   	pusha
  19a4df:	8d 4c 24 08          	lea    ecx,[esp+0x8]
  19a4e3:	e8 00 00 00 00       	call   19a4e8 <road_height_air_abi+0xa>
  19a4e8:	58                   	pop    eax
  19a4e9:	2d e8 a4 19 00       	sub    eax,0x19a4e8
  19a4ee:	50                   	push   eax
  19a4ef:	57                   	push   edi
  19a4f0:	51                   	push   ecx
  19a4f1:	56                   	push   esi
  19a4f2:	e8 a5 06 00 00       	call   19ab9c <road_height_air>
  19a4f7:	83 c4 10             	add    esp,0x10
  19a4fa:	83 f8 01             	cmp    eax,0x1
  19a4fd:	74 0b                	je     19a50a <road_height_air_abi+0x2c>
  19a4ff:	83 f8 02             	cmp    eax,0x2
  19a502:	74 0c                	je     19a510 <road_height_air_abi+0x32>
  19a504:	61                   	popa
  19a505:	e9 cc 6b eb ff       	jmp    510d6 <road_height_speed_resume>
  19a50a:	61                   	popa
  19a50b:	e9 3f 6d eb ff       	jmp    5124f <road_height_steering_resume>
  19a510:	61                   	popa
  19a511:	e9 cf 6f eb ff       	jmp    514e5 <road_height_after_steering_resume>

0019a516 <road_height_surface_ticks_abi>:
  19a516:	60                   	pusha
  19a517:	56                   	push   esi
  19a518:	e8 5f 0a 00 00       	call   19af7c <road_height_surface_ticks>
  19a51d:	83 c4 04             	add    esp,0x4
  19a520:	66 89 44 24 1c       	mov    WORD PTR [esp+0x1c],ax
  19a525:	61                   	popa
  19a526:	e9 43 70 eb ff       	jmp    5156e <road_height_surface_ticks_resume>

0019a52b <road_height_integrate_abi>:
  19a52b:	60                   	pusha
  19a52c:	e8 00 00 00 00       	call   19a531 <road_height_integrate_abi+0x6>
  19a531:	58                   	pop    eax
  19a532:	2d 31 a5 19 00       	sub    eax,0x19a531
  19a537:	ff b0 00 42 01 00    	push   DWORD PTR [eax+0x14200]
  19a53d:	56                   	push   esi
  19a53e:	e8 68 0a 00 00       	call   19afab <road_height_integrate>
  19a543:	83 c4 08             	add    esp,0x8
  19a546:	61                   	popa
  19a547:	e9 8c 78 eb ff       	jmp    51dd8 <road_height_integrate_resume>

0019a54c <road_height_recovery_effect>:
  19a54c:	56                   	push   esi
  19a54d:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
  19a551:	e8 fe 95 e8 ff       	call   23b54 <road_le_recovery_effect>
  19a556:	5e                   	pop    esi
  19a557:	c3                   	ret

0019a558 <road_height_landing_effect>:
  19a558:	56                   	push   esi
  19a559:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
  19a55d:	e8 9c 95 e8 ff       	call   23afe <road_le_landing_effect>
  19a562:	5e                   	pop    esi
  19a563:	c3                   	ret

0019a564 <road_height_takeoff_effect>:
  19a564:	56                   	push   esi
  19a565:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
  19a569:	e8 16 96 e8 ff       	call   23b84 <road_le_takeoff_effect>
  19a56e:	5e                   	pop    esi
  19a56f:	c3                   	ret

0019a570 <road_height_contact>:
  19a570:	55                   	push   ebp
  19a571:	89 e5                	mov    ebp,esp
  19a573:	57                   	push   edi
  19a574:	56                   	push   esi
  19a575:	53                   	push   ebx
  19a576:	83 ec 10             	sub    esp,0x10
  19a579:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19a57c:	8b 5d 0c             	mov    ebx,DWORD PTR [ebp+0xc]
  19a57f:	89 5d ec             	mov    DWORD PTR [ebp-0x14],ebx
  19a582:	8b 7d 10             	mov    edi,DWORD PTR [ebp+0x10]
  19a585:	89 7d f0             	mov    DWORD PTR [ebp-0x10],edi
  19a588:	f6 80 d2 00 00 00 10 	test   BYTE PTR [eax+0xd2],0x10
  19a58f:	74 08                	je     19a599 <road_height_contact+0x29>
  19a591:	89 58 60             	mov    DWORD PTR [eax+0x60],ebx
  19a594:	e9 77 02 00 00       	jmp    19a810 <road_height_contact+0x2a0>
  19a599:	8b 70 60             	mov    esi,DWORD PTR [eax+0x60]
  19a59c:	8b 78 78             	mov    edi,DWORD PTR [eax+0x78]
  19a59f:	89 7d e8             	mov    DWORD PTR [ebp-0x18],edi
  19a5a2:	8b 48 7c             	mov    ecx,DWORD PTR [eax+0x7c]
  19a5a5:	89 4d e4             	mov    DWORD PTR [ebp-0x1c],ecx
  19a5a8:	8d 14 3e             	lea    edx,[esi+edi*1]
  19a5ab:	29 ca                	sub    edx,ecx
  19a5ad:	8b 88 ec 00 00 00    	mov    ecx,DWORD PTR [eax+0xec]
  19a5b3:	8b b8 cc 00 00 00    	mov    edi,DWORD PTR [eax+0xcc]
  19a5b9:	0f ba e7 19          	bt     edi,0x19
  19a5bd:	0f 83 a9 00 00 00    	jae    19a66c <road_height_contact+0xfc>
  19a5c3:	81 f9 ff ff ff 7f    	cmp    ecx,0x7fffffff
  19a5c9:	74 26                	je     19a5f1 <road_height_contact+0x81>
  19a5cb:	39 d1                	cmp    ecx,edx
  19a5cd:	0f 8c 3d 02 00 00    	jl     19a810 <road_height_contact+0x2a0>
  19a5d3:	8d 9a 00 00 2e 00    	lea    ebx,[edx+0x2e0000]
  19a5d9:	39 cb                	cmp    ebx,ecx
  19a5db:	7c 14                	jl     19a5f1 <road_height_contact+0x81>
  19a5dd:	81 cf 00 00 00 01    	or     edi,0x1000000
  19a5e3:	89 b8 cc 00 00 00    	mov    DWORD PTR [eax+0xcc],edi
  19a5e9:	89 48 60             	mov    DWORD PTR [eax+0x60],ecx
  19a5ec:	e9 17 02 00 00       	jmp    19a808 <road_height_contact+0x298>
  19a5f1:	83 7d e8 00          	cmp    DWORD PTR [ebp-0x18],0x0
  19a5f5:	74 0d                	je     19a604 <road_height_contact+0x94>
  19a5f7:	8b 48 70             	mov    ecx,DWORD PTR [eax+0x70]
  19a5fa:	29 f1                	sub    ecx,esi
  19a5fc:	c1 f9 03             	sar    ecx,0x3
  19a5ff:	01 f1                	add    ecx,esi
  19a601:	89 48 60             	mov    DWORD PTR [eax+0x60],ecx
  19a604:	39 55 ec             	cmp    DWORD PTR [ebp-0x14],edx
  19a607:	0f 8c 03 02 00 00    	jl     19a810 <road_height_contact+0x2a0>
  19a60d:	8b 88 c4 00 00 00    	mov    ecx,DWORD PTR [eax+0xc4]
  19a613:	85 c9                	test   ecx,ecx
  19a615:	74 23                	je     19a63a <road_height_contact+0xca>
  19a617:	39 d1                	cmp    ecx,edx
  19a619:	0f 8c f1 01 00 00    	jl     19a810 <road_height_contact+0x2a0>
  19a61f:	81 cf 00 00 90 00    	or     edi,0x900000
  19a625:	89 b8 cc 00 00 00    	mov    DWORD PTR [eax+0xcc],edi
  19a62b:	89 45 08             	mov    DWORD PTR [ebp+0x8],eax
  19a62e:	83 c4 10             	add    esp,0x10
  19a631:	5b                   	pop    ebx
  19a632:	5e                   	pop    esi
  19a633:	5f                   	pop    edi
  19a634:	5d                   	pop    ebp
  19a635:	e9 12 ff ff ff       	jmp    19a54c <road_height_recovery_effect>
  19a63a:	83 e7 02             	and    edi,0x2
  19a63d:	74 18                	je     19a657 <road_height_contact+0xe7>
  19a63f:	81 7d e4 ff ff 1e 00 	cmp    DWORD PTR [ebp-0x1c],0x1effff
  19a646:	7e 0f                	jle    19a657 <road_height_contact+0xe7>
  19a648:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19a64b:	8d 97 ee 84 06 00    	lea    edx,[edi+0x684ee]
  19a651:	89 97 d8 84 06 00    	mov    DWORD PTR [edi+0x684d8],edx
  19a657:	81 88 cc 00 00 00 00 	or     DWORD PTR [eax+0xcc],0x1000000
  19a65e:	00 00 01 
  19a661:	8b 5d ec             	mov    ebx,DWORD PTR [ebp-0x14]
  19a664:	89 58 60             	mov    DWORD PTR [eax+0x60],ebx
  19a667:	e9 9c 01 00 00       	jmp    19a808 <road_height_contact+0x298>
  19a66c:	f7 c7 00 00 00 0c    	test   edi,0xc000000
  19a672:	74 43                	je     19a6b7 <road_height_contact+0x147>
  19a674:	81 f9 ff ff ff 7f    	cmp    ecx,0x7fffffff
  19a67a:	74 0a                	je     19a686 <road_height_contact+0x116>
  19a67c:	8d 9a 00 00 3e 00    	lea    ebx,[edx+0x3e0000]
  19a682:	39 cb                	cmp    ebx,ecx
  19a684:	7d 12                	jge    19a698 <road_height_contact+0x128>
  19a686:	8b 50 70             	mov    edx,DWORD PTR [eax+0x70]
  19a689:	29 f2                	sub    edx,esi
  19a68b:	c1 fa 02             	sar    edx,0x2
  19a68e:	01 f2                	add    edx,esi
  19a690:	89 50 60             	mov    DWORD PTR [eax+0x60],edx
  19a693:	e9 78 01 00 00       	jmp    19a810 <road_height_contact+0x2a0>
  19a698:	81 c2 00 00 10 00    	add    edx,0x100000
  19a69e:	39 ca                	cmp    edx,ecx
  19a6a0:	0f 8f 6a 01 00 00    	jg     19a810 <road_height_contact+0x2a0>
  19a6a6:	81 cf 00 00 00 01    	or     edi,0x1000000
  19a6ac:	89 b8 cc 00 00 00    	mov    DWORD PTR [eax+0xcc],edi
  19a6b2:	e9 59 01 00 00       	jmp    19a810 <road_height_contact+0x2a0>
  19a6b7:	81 f9 ff ff ff 7f    	cmp    ecx,0x7fffffff
  19a6bd:	74 56                	je     19a715 <road_height_contact+0x1a5>
  19a6bf:	8d b2 00 00 30 00    	lea    esi,[edx+0x300000]
  19a6c5:	39 f1                	cmp    ecx,esi
  19a6c7:	7f 4c                	jg     19a715 <road_height_contact+0x1a5>
  19a6c9:	81 ea 00 00 30 00    	sub    edx,0x300000
  19a6cf:	39 ca                	cmp    edx,ecx
  19a6d1:	7e 19                	jle    19a6ec <road_height_contact+0x17c>
  19a6d3:	66 c7 80 9c 00 00 00 	mov    WORD PTR [eax+0x9c],0x4
  19a6da:	04 00 
  19a6dc:	31 f6                	xor    esi,esi
  19a6de:	89 b0 80 00 00 00    	mov    DWORD PTR [eax+0x80],esi
  19a6e4:	89 70 68             	mov    DWORD PTR [eax+0x68],esi
  19a6e7:	e9 00 01 00 00       	jmp    19a7ec <road_height_contact+0x27c>
  19a6ec:	8b 50 68             	mov    edx,DWORD PTR [eax+0x68]
  19a6ef:	c1 fa 1f             	sar    edx,0x1f
  19a6f2:	8b 58 68             	mov    ebx,DWORD PTR [eax+0x68]
  19a6f5:	31 d3                	xor    ebx,edx
  19a6f7:	29 d3                	sub    ebx,edx
  19a6f9:	81 fb ff 7f 00 00    	cmp    ebx,0x7fff
  19a6ff:	7e 0c                	jle    19a70d <road_height_contact+0x19d>
  19a701:	81 e7 ff ff ff f7    	and    edi,0xf7ffffff
  19a707:	89 b8 cc 00 00 00    	mov    DWORD PTR [eax+0xcc],edi
  19a70d:	89 48 60             	mov    DWORD PTR [eax+0x60],ecx
  19a710:	e9 fb 00 00 00       	jmp    19a810 <road_height_contact+0x2a0>
  19a715:	31 db                	xor    ebx,ebx
  19a717:	89 58 68             	mov    DWORD PTR [eax+0x68],ebx
  19a71a:	83 b8 c4 00 00 00 00 	cmp    DWORD PTR [eax+0xc4],0x0
  19a721:	78 11                	js     19a734 <road_height_contact+0x1c4>
  19a723:	8b 75 ec             	mov    esi,DWORD PTR [ebp-0x14]
  19a726:	39 f2                	cmp    edx,esi
  19a728:	7e 18                	jle    19a742 <road_height_contact+0x1d2>
  19a72a:	81 ea 00 00 4e 00    	sub    edx,0x4e0000
  19a730:	39 d6                	cmp    esi,edx
  19a732:	7d 0e                	jge    19a742 <road_height_contact+0x1d2>
  19a734:	66 c7 80 9c 00 00 00 	mov    WORD PTR [eax+0x9c],0x4
  19a73b:	04 00 
  19a73d:	e9 a2 00 00 00       	jmp    19a7e4 <road_height_contact+0x274>
  19a742:	8b 70 24             	mov    esi,DWORD PTR [eax+0x24]
  19a745:	c1 ee 06             	shr    esi,0x6
  19a748:	6b f6 0e             	imul   esi,esi,0xe
  19a74b:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19a74e:	8d 94 31 fe 84 06 00 	lea    edx,[ecx+esi*1+0x684fe]
  19a755:	8d 4a f2             	lea    ecx,[edx-0xe]
  19a758:	85 f6                	test   esi,esi
  19a75a:	75 0c                	jne    19a768 <road_height_contact+0x1f8>
  19a75c:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  19a75f:	8b b6 f6 84 06 00    	mov    esi,DWORD PTR [esi+0x684f6]
  19a765:	8d 4e f2             	lea    ecx,[esi-0xe]
  19a768:	66 8b 71 02          	mov    si,WORD PTR [ecx+0x2]
  19a76c:	8b 5d f0             	mov    ebx,DWORD PTR [ebp-0x10]
  19a76f:	81 c3 fe 84 06 00    	add    ebx,0x684fe
  19a775:	89 5d e8             	mov    DWORD PTR [ebp-0x18],ebx
  19a778:	8d 59 f2             	lea    ebx,[ecx-0xe]
  19a77b:	89 5d e4             	mov    DWORD PTR [ebp-0x1c],ebx
  19a77e:	39 4d e8             	cmp    DWORD PTR [ebp-0x18],ecx
  19a781:	75 0f                	jne    19a792 <road_height_contact+0x222>
  19a783:	8b 5d f0             	mov    ebx,DWORD PTR [ebp-0x10]
  19a786:	8b 9b f6 84 06 00    	mov    ebx,DWORD PTR [ebx+0x684f6]
  19a78c:	83 eb 0e             	sub    ebx,0xe
  19a78f:	89 5d e4             	mov    DWORD PTR [ebp-0x1c],ebx
  19a792:	8b 4d e4             	mov    ecx,DWORD PTR [ebp-0x1c]
  19a795:	66 3b 71 02          	cmp    si,WORD PTR [ecx+0x2]
  19a799:	7e 67                	jle    19a802 <road_height_contact+0x292>
  19a79b:	66 8b 4a 02          	mov    cx,WORD PTR [edx+0x2]
  19a79f:	66 39 ce             	cmp    si,cx
  19a7a2:	7e 5e                	jle    19a802 <road_height_contact+0x292>
  19a7a4:	8b 5d f0             	mov    ebx,DWORD PTR [ebp-0x10]
  19a7a7:	8b b3 f6 84 06 00    	mov    esi,DWORD PTR [ebx+0x684f6]
  19a7ad:	89 75 f0             	mov    DWORD PTR [ebp-0x10],esi
  19a7b0:	bb 05 00 00 00       	mov    ebx,0x5
  19a7b5:	83 c2 0e             	add    edx,0xe
  19a7b8:	3b 55 f0             	cmp    edx,DWORD PTR [ebp-0x10]
  19a7bb:	72 03                	jb     19a7c0 <road_height_contact+0x250>
  19a7bd:	8b 55 e8             	mov    edx,DWORD PTR [ebp-0x18]
  19a7c0:	66 8b 72 02          	mov    si,WORD PTR [edx+0x2]
  19a7c4:	66 39 ce             	cmp    si,cx
  19a7c7:	7c 14                	jl     19a7dd <road_height_contact+0x26d>
  19a7c9:	81 78 2c ff ff 06 00 	cmp    DWORD PTR [eax+0x2c],0x6ffff
  19a7d0:	7e 30                	jle    19a802 <road_height_contact+0x292>
  19a7d2:	66 c7 80 9c 00 00 00 	mov    WORD PTR [eax+0x9c],0x2
  19a7d9:	02 00 
  19a7db:	eb 07                	jmp    19a7e4 <road_height_contact+0x274>
  19a7dd:	4b                   	dec    ebx
  19a7de:	74 22                	je     19a802 <road_height_contact+0x292>
  19a7e0:	89 f1                	mov    ecx,esi
  19a7e2:	eb d1                	jmp    19a7b5 <road_height_contact+0x245>
  19a7e4:	31 c9                	xor    ecx,ecx
  19a7e6:	89 88 80 00 00 00    	mov    DWORD PTR [eax+0x80],ecx
  19a7ec:	81 e7 ff ff ff fc    	and    edi,0xfcffffff
  19a7f2:	89 fa                	mov    edx,edi
  19a7f4:	81 ca 00 00 00 02    	or     edx,0x2000000
  19a7fa:	89 90 cc 00 00 00    	mov    DWORD PTR [eax+0xcc],edx
  19a800:	eb 0e                	jmp    19a810 <road_height_contact+0x2a0>
  19a802:	8b 75 ec             	mov    esi,DWORD PTR [ebp-0x14]
  19a805:	89 70 60             	mov    DWORD PTR [eax+0x60],esi
  19a808:	31 d2                	xor    edx,edx
  19a80a:	89 50 78             	mov    DWORD PTR [eax+0x78],edx
  19a80d:	89 50 7c             	mov    DWORD PTR [eax+0x7c],edx
  19a810:	83 c4 10             	add    esp,0x10
  19a813:	5b                   	pop    ebx
  19a814:	5e                   	pop    esi
  19a815:	5f                   	pop    edi
  19a816:	5d                   	pop    ebp
  19a817:	c3                   	ret

0019a818 <road_height_recover>:
  19a818:	55                   	push   ebp
  19a819:	89 e5                	mov    ebp,esp
  19a81b:	57                   	push   edi
  19a81c:	56                   	push   esi
  19a81d:	53                   	push   ebx
  19a81e:	83 ec 14             	sub    esp,0x14
  19a821:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19a824:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
  19a827:	8b 45 14             	mov    eax,DWORD PTR [ebp+0x14]
  19a82a:	8b 80 00 42 01 00    	mov    eax,DWORD PTR [eax+0x14200]
  19a830:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19a833:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19a836:	0f b7 58 12          	movzx  ebx,WORD PTR [eax+0x12]
  19a83a:	8b 91 b8 00 00 00    	mov    edx,DWORD PTR [ecx+0xb8]
  19a840:	c1 e3 10             	shl    ebx,0x10
  19a843:	74 48                	je     19a88d <road_height_recover+0x75>
  19a845:	39 d3                	cmp    ebx,edx
  19a847:	74 48                	je     19a891 <road_height_recover+0x79>
  19a849:	89 f0                	mov    eax,esi
  19a84b:	25 ff ff ff f7       	and    eax,0xf7ffffff
  19a850:	81 e6 00 00 00 06    	and    esi,0x6000000
  19a856:	75 6e                	jne    19a8c6 <road_height_recover+0xae>
  19a858:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19a85b:	0f af 79 2c          	imul   edi,DWORD PTR [ecx+0x2c]
  19a85f:	c1 ef 04             	shr    edi,0x4
  19a862:	66 c7 81 a0 00 00 00 	mov    WORD PTR [ecx+0xa0],0x0
  19a869:	00 00 
  19a86b:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  19a86e:	c1 e6 0e             	shl    esi,0xe
  19a871:	39 fe                	cmp    esi,edi
  19a873:	7d 02                	jge    19a877 <road_height_recover+0x5f>
  19a875:	89 fe                	mov    esi,edi
  19a877:	01 d6                	add    esi,edx
  19a879:	39 de                	cmp    esi,ebx
  19a87b:	7f 08                	jg     19a885 <road_height_recover+0x6d>
  19a87d:	89 b1 b8 00 00 00    	mov    DWORD PTR [ecx+0xb8],esi
  19a883:	eb 41                	jmp    19a8c6 <road_height_recover+0xae>
  19a885:	89 99 b8 00 00 00    	mov    DWORD PTR [ecx+0xb8],ebx
  19a88b:	eb 39                	jmp    19a8c6 <road_height_recover+0xae>
  19a88d:	85 d2                	test   edx,edx
  19a88f:	75 04                	jne    19a895 <road_height_recover+0x7d>
  19a891:	89 f0                	mov    eax,esi
  19a893:	eb 31                	jmp    19a8c6 <road_height_recover+0xae>
  19a895:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19a898:	0f ba e6 17          	bt     esi,0x17
  19a89c:	73 05                	jae    19a8a3 <road_height_recover+0x8b>
  19a89e:	c1 e0 10             	shl    eax,0x10
  19a8a1:	eb 07                	jmp    19a8aa <road_height_recover+0x92>
  19a8a3:	0f af 41 2c          	imul   eax,DWORD PTR [ecx+0x2c]
  19a8a7:	c1 e8 02             	shr    eax,0x2
  19a8aa:	66 c7 81 a0 00 00 00 	mov    WORD PTR [ecx+0xa0],0x12
  19a8b1:	12 00 
  19a8b3:	29 c2                	sub    edx,eax
  19a8b5:	89 d0                	mov    eax,edx
  19a8b7:	f7 d0                	not    eax
  19a8b9:	c1 f8 1f             	sar    eax,0x1f
  19a8bc:	21 c2                	and    edx,eax
  19a8be:	89 91 b8 00 00 00    	mov    DWORD PTR [ecx+0xb8],edx
  19a8c4:	eb cb                	jmp    19a891 <road_height_recover+0x79>
  19a8c6:	0f ba e0 17          	bt     eax,0x17
  19a8ca:	0f 83 a0 02 00 00    	jae    19ab70 <road_height_recover+0x358>
  19a8d0:	f6 81 d2 00 00 00 80 	test   BYTE PTR [ecx+0xd2],0x80
  19a8d7:	0f 85 8f 00 00 00    	jne    19a96c <road_height_recover+0x154>
  19a8dd:	31 ff                	xor    edi,edi
  19a8df:	89 b9 18 01 00 00    	mov    DWORD PTR [ecx+0x118],edi
  19a8e5:	66 c7 81 1c 01 00 00 	mov    WORD PTR [ecx+0x11c],0x0
  19a8ec:	00 00 
  19a8ee:	8b 51 24             	mov    edx,DWORD PTR [ecx+0x24]
  19a8f1:	c1 ea 06             	shr    edx,0x6
  19a8f4:	6b d2 0e             	imul   edx,edx,0xe
  19a8f7:	8b 7d 14             	mov    edi,DWORD PTR [ebp+0x14]
  19a8fa:	8d 9c 17 0c 85 06 00 	lea    ebx,[edi+edx*1+0x6850c]
  19a901:	8b b7 f6 84 06 00    	mov    esi,DWORD PTR [edi+0x684f6]
  19a907:	89 75 ec             	mov    DWORD PTR [ebp-0x14],esi
  19a90a:	be 00 00 40 00       	mov    esi,0x400000
  19a90f:	66 8b 53 06          	mov    dx,WORD PTR [ebx+0x6]
  19a913:	66 d1 ea             	shr    dx,1
  19a916:	0f b7 d2             	movzx  edx,dx
  19a919:	c1 e2 05             	shl    edx,0x5
  19a91c:	8b 7d 14             	mov    edi,DWORD PTR [ebp+0x14]
  19a91f:	66 83 bc 17 a6 d2 04 	cmp    WORD PTR [edi+edx*1+0x4d2a6],0x0
  19a926:	00 00 
  19a928:	74 19                	je     19a943 <road_height_recover+0x12b>
  19a92a:	81 c6 00 00 40 00    	add    esi,0x400000
  19a930:	83 c3 0e             	add    ebx,0xe
  19a933:	39 5d ec             	cmp    DWORD PTR [ebp-0x14],ebx
  19a936:	75 d7                	jne    19a90f <road_height_recover+0xf7>
  19a938:	8b 5d 14             	mov    ebx,DWORD PTR [ebp+0x14]
  19a93b:	81 c3 fe 84 06 00    	add    ebx,0x684fe
  19a941:	eb cc                	jmp    19a90f <road_height_recover+0xf7>
  19a943:	89 b1 fc 00 00 00    	mov    DWORD PTR [ecx+0xfc],esi
  19a949:	c7 81 ae 00 00 00 50 	mov    DWORD PTR [ecx+0xae],0x50
  19a950:	00 00 00 
  19a953:	8b 91 cc 00 00 00    	mov    edx,DWORD PTR [ecx+0xcc]
  19a959:	21 c2                	and    edx,eax
  19a95b:	80 e2 02             	and    dl,0x2
  19a95e:	74 0c                	je     19a96c <road_height_recover+0x154>
  19a960:	8d 97 de 84 06 00    	lea    edx,[edi+0x684de]
  19a966:	89 97 d8 84 06 00    	mov    DWORD PTR [edi+0x684d8],edx
  19a96c:	0f ba e0 14          	bt     eax,0x14
  19a970:	73 57                	jae    19a9c9 <road_height_recover+0x1b1>
  19a972:	f6 81 d2 00 00 00 10 	test   BYTE PTR [ecx+0xd2],0x10
  19a979:	75 10                	jne    19a98b <road_height_recover+0x173>
  19a97b:	31 f6                	xor    esi,esi
  19a97d:	89 71 78             	mov    DWORD PTR [ecx+0x78],esi
  19a980:	8b 91 c4 00 00 00    	mov    edx,DWORD PTR [ecx+0xc4]
  19a986:	f7 da                	neg    edx
  19a988:	89 51 7c             	mov    DWORD PTR [ecx+0x7c],edx
  19a98b:	8b 5d f0             	mov    ebx,DWORD PTR [ebp-0x10]
  19a98e:	c1 e3 11             	shl    ebx,0x11
  19a991:	8b 51 7c             	mov    edx,DWORD PTR [ecx+0x7c]
  19a994:	29 da                	sub    edx,ebx
  19a996:	85 d2                	test   edx,edx
  19a998:	7f 02                	jg     19a99c <road_height_recover+0x184>
  19a99a:	31 d2                	xor    edx,edx
  19a99c:	89 51 7c             	mov    DWORD PTR [ecx+0x7c],edx
  19a99f:	25 ff ff f7 f0       	and    eax,0xf0f7ffff
  19a9a4:	0d 00 00 00 01       	or     eax,0x1000000
  19a9a9:	8b 91 cc 00 00 00    	mov    edx,DWORD PTR [ecx+0xcc]
  19a9af:	81 e2 ff ff f7 f0    	and    edx,0xf0f7ffff
  19a9b5:	81 ca 00 00 00 01    	or     edx,0x1000000
  19a9bb:	89 91 cc 00 00 00    	mov    DWORD PTR [ecx+0xcc],edx
  19a9c1:	31 db                	xor    ebx,ebx
  19a9c3:	89 99 80 00 00 00    	mov    DWORD PTR [ecx+0x80],ebx
  19a9c9:	c7 81 04 01 00 00 ff 	mov    DWORD PTR [ecx+0x104],0xffffffff
  19a9d0:	ff ff ff 
  19a9d3:	c7 81 00 01 00 00 ff 	mov    DWORD PTR [ecx+0x100],0xffffffff
  19a9da:	ff ff ff 
  19a9dd:	66 c7 81 98 00 00 00 	mov    WORD PTR [ecx+0x98],0x0
  19a9e4:	00 00 
  19a9e6:	31 d2                	xor    edx,edx
  19a9e8:	89 91 08 01 00 00    	mov    DWORD PTR [ecx+0x108],edx
  19a9ee:	89 51 74             	mov    DWORD PTR [ecx+0x74],edx
  19a9f1:	89 91 8c 00 00 00    	mov    DWORD PTR [ecx+0x8c],edx
  19a9f7:	89 91 90 00 00 00    	mov    DWORD PTR [ecx+0x90],edx
  19a9fd:	89 91 94 00 00 00    	mov    DWORD PTR [ecx+0x94],edx
  19aa03:	89 51 4c             	mov    DWORD PTR [ecx+0x4c],edx
  19aa06:	89 51 2c             	mov    DWORD PTR [ecx+0x2c],edx
  19aa09:	89 51 40             	mov    DWORD PTR [ecx+0x40],edx
  19aa0c:	89 c7                	mov    edi,eax
  19aa0e:	81 e7 ff ff ff 07    	and    edi,0x7ffffff
  19aa14:	89 7d e4             	mov    DWORD PTR [ebp-0x1c],edi
  19aa17:	66 8b 91 ae 00 00 00 	mov    dx,WORD PTR [ecx+0xae]
  19aa1e:	2b 55 f0             	sub    edx,DWORD PTR [ebp-0x10]
  19aa21:	66 89 91 ae 00 00 00 	mov    WORD PTR [ecx+0xae],dx
  19aa28:	25 00 00 00 06       	and    eax,0x6000000
  19aa2d:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19aa30:	0f 85 37 01 00 00    	jne    19ab6d <road_height_recover+0x355>
  19aa36:	66 81 fa 82 00       	cmp    dx,0x82
  19aa3b:	7e 0e                	jle    19aa4b <road_height_recover+0x233>
  19aa3d:	66 c7 81 a0 00 00 00 	mov    WORD PTR [ecx+0xa0],0x0
  19aa44:	00 00 
  19aa46:	e9 22 01 00 00       	jmp    19ab6d <road_height_recover+0x355>
  19aa4b:	66 85 d2             	test   dx,dx
  19aa4e:	0f 89 19 01 00 00    	jns    19ab6d <road_height_recover+0x355>
  19aa54:	0f b7 81 f8 00 00 00 	movzx  eax,WORD PTR [ecx+0xf8]
  19aa5b:	03 45 f0             	add    eax,DWORD PTR [ebp-0x10]
  19aa5e:	83 f8 07             	cmp    eax,0x7
  19aa61:	7e 09                	jle    19aa6c <road_height_recover+0x254>
  19aa63:	66 f7 91 fa 00 00 00 	not    WORD PTR [ecx+0xfa]
  19aa6a:	31 c0                	xor    eax,eax
  19aa6c:	66 89 81 f8 00 00 00 	mov    WORD PTR [ecx+0xf8],ax
  19aa73:	31 c0                	xor    eax,eax
  19aa75:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19aa78:	8b b9 fc 00 00 00    	mov    edi,DWORD PTR [ecx+0xfc]
  19aa7e:	8b 5d ec             	mov    ebx,DWORD PTR [ebp-0x14]
  19aa81:	89 f8                	mov    eax,edi
  19aa83:	39 5d f0             	cmp    DWORD PTR [ebp-0x10],ebx
  19aa86:	74 49                	je     19aad1 <road_height_recover+0x2b9>
  19aa88:	c1 f8 05             	sar    eax,0x5
  19aa8b:	89 c3                	mov    ebx,eax
  19aa8d:	3d ff ff 04 00       	cmp    eax,0x4ffff
  19aa92:	76 0a                	jbe    19aa9e <road_height_recover+0x286>
  19aa94:	b8 00 00 04 00       	mov    eax,0x40000
  19aa99:	bb 00 00 04 00       	mov    ebx,0x40000
  19aa9e:	89 da                	mov    edx,ebx
  19aaa0:	c1 e2 10             	shl    edx,0x10
  19aaa3:	03 51 28             	add    edx,DWORD PTR [ecx+0x28]
  19aaa6:	89 55 e0             	mov    DWORD PTR [ebp-0x20],edx
  19aaa9:	0f 92 c2             	setb   dl
  19aaac:	0f b6 d2             	movzx  edx,dl
  19aaaf:	89 d6                	mov    esi,edx
  19aab1:	8b 55 e0             	mov    edx,DWORD PTR [ebp-0x20]
  19aab4:	89 51 28             	mov    DWORD PTR [ecx+0x28],edx
  19aab7:	c1 f8 10             	sar    eax,0x10
  19aaba:	89 f2                	mov    edx,esi
  19aabc:	80 c2 ff             	add    dl,0xff
  19aabf:	11 41 24             	adc    DWORD PTR [ecx+0x24],eax
  19aac2:	89 f8                	mov    eax,edi
  19aac4:	29 d8                	sub    eax,ebx
  19aac6:	89 81 fc 00 00 00    	mov    DWORD PTR [ecx+0xfc],eax
  19aacc:	ff 45 ec             	inc    DWORD PTR [ebp-0x14]
  19aacf:	eb a7                	jmp    19aa78 <road_height_recover+0x260>
  19aad1:	c1 e8 10             	shr    eax,0x10
  19aad4:	8b 51 24             	mov    edx,DWORD PTR [ecx+0x24]
  19aad7:	01 c2                	add    edx,eax
  19aad9:	c1 ea 06             	shr    edx,0x6
  19aadc:	6b d2 0e             	imul   edx,edx,0xe
  19aadf:	8b 7d 14             	mov    edi,DWORD PTR [ebp+0x14]
  19aae2:	0f b7 9c 17 0a 85 06 	movzx  ebx,WORD PTR [edi+edx*1+0x6850a]
  19aae9:	00 
  19aaea:	c1 e3 14             	shl    ebx,0x14
  19aaed:	c1 fb 14             	sar    ebx,0x14
  19aaf0:	8b 51 44             	mov    edx,DWORD PTR [ecx+0x44]
  19aaf3:	8d 73 fe             	lea    esi,[ebx-0x2]
  19aaf6:	39 f2                	cmp    edx,esi
  19aaf8:	7d 07                	jge    19ab01 <road_height_recover+0x2e9>
  19aafa:	bf 1e 00 00 00       	mov    edi,0x1e
  19aaff:	eb 21                	jmp    19ab22 <road_height_recover+0x30a>
  19ab01:	8d 73 02             	lea    esi,[ebx+0x2]
  19ab04:	39 f2                	cmp    edx,esi
  19ab06:	7f f2                	jg     19aafa <road_height_recover+0x2e2>
  19ab08:	66 85 c0             	test   ax,ax
  19ab0b:	7f ed                	jg     19aafa <road_height_recover+0x2e2>
  19ab0d:	81 a1 cc 00 00 00 ff 	and    DWORD PTR [ecx+0xcc],0xff6fffff
  19ab14:	ff 6f ff 
  19ab17:	66 c7 81 fa 00 00 00 	mov    WORD PTR [ecx+0xfa],0x0
  19ab1e:	00 00 
  19ab20:	eb 4b                	jmp    19ab6d <road_height_recover+0x355>
  19ab22:	8b 75 e8             	mov    esi,DWORD PTR [ebp-0x18]
  19ab25:	39 75 ec             	cmp    DWORD PTR [ebp-0x14],esi
  19ab28:	74 43                	je     19ab6d <road_height_recover+0x355>
  19ab2a:	8b 71 48             	mov    esi,DWORD PTR [ecx+0x48]
  19ab2d:	83 fe 01             	cmp    esi,0x1
  19ab30:	8b 41 44             	mov    eax,DWORD PTR [ecx+0x44]
  19ab33:	83 d8 ff             	sbb    eax,0xffffffff
  19ab36:	89 da                	mov    edx,ebx
  19ab38:	29 c2                	sub    edx,eax
  19ab3a:	89 f0                	mov    eax,esi
  19ab3c:	f7 d8                	neg    eax
  19ab3e:	0f ac d0 10          	shrd   eax,edx,0x10
  19ab42:	99                   	cdq
  19ab43:	f7 ff                	idiv   edi
  19ab45:	89 c2                	mov    edx,eax
  19ab47:	c1 e2 10             	shl    edx,0x10
  19ab4a:	01 f2                	add    edx,esi
  19ab4c:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19ab4f:	0f 92 c2             	setb   dl
  19ab52:	0f b6 d2             	movzx  edx,dl
  19ab55:	89 d6                	mov    esi,edx
  19ab57:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19ab5a:	89 51 48             	mov    DWORD PTR [ecx+0x48],edx
  19ab5d:	c1 f8 10             	sar    eax,0x10
  19ab60:	89 f2                	mov    edx,esi
  19ab62:	80 c2 ff             	add    dl,0xff
  19ab65:	11 41 44             	adc    DWORD PTR [ecx+0x44],eax
  19ab68:	ff 45 e8             	inc    DWORD PTR [ebp-0x18]
  19ab6b:	eb b5                	jmp    19ab22 <road_height_recover+0x30a>
  19ab6d:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19ab70:	83 c4 14             	add    esp,0x14
  19ab73:	5b                   	pop    ebx
  19ab74:	5e                   	pop    esi
  19ab75:	5f                   	pop    edi
  19ab76:	5d                   	pop    ebp
  19ab77:	c3                   	ret

0019ab78 <road_height_prepare>:
  19ab78:	55                   	push   ebp
  19ab79:	89 e5                	mov    ebp,esp
  19ab7b:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19ab7e:	f7 45 0c 00 00 90 0f 	test   DWORD PTR [ebp+0xc],0xf900000
  19ab85:	75 13                	jne    19ab9a <road_height_prepare+0x22>
  19ab87:	66 c7 80 9c 00 00 00 	mov    WORD PTR [eax+0x9c],0x3
  19ab8e:	03 00 
  19ab90:	81 88 cc 00 00 00 00 	or     DWORD PTR [eax+0xcc],0x2000000
  19ab97:	00 00 02 
  19ab9a:	5d                   	pop    ebp
  19ab9b:	c3                   	ret

0019ab9c <road_height_air>:
  19ab9c:	55                   	push   ebp
  19ab9d:	89 e5                	mov    ebp,esp
  19ab9f:	57                   	push   edi
  19aba0:	56                   	push   esi
  19aba1:	53                   	push   ebx
  19aba2:	83 ec 24             	sub    esp,0x24
  19aba5:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19aba8:	8b 75 14             	mov    esi,DWORD PTR [ebp+0x14]
  19abab:	8b 86 00 42 01 00    	mov    eax,DWORD PTR [esi+0x14200]
  19abb1:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
  19abb4:	89 c7                	mov    edi,eax
  19abb6:	c1 e7 10             	shl    edi,0x10
  19abb9:	d1 ff                	sar    edi,1
  19abbb:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19abbe:	8b 00                	mov    eax,DWORD PTR [eax]
  19abc0:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19abc3:	25 00 00 00 04       	and    eax,0x4000000
  19abc8:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19abcb:	0f 84 02 01 00 00    	je     19acd3 <road_height_air+0x137>
  19abd1:	31 c0                	xor    eax,eax
  19abd3:	89 83 94 00 00 00    	mov    DWORD PTR [ebx+0x94],eax
  19abd9:	66 c7 83 ac 00 00 00 	mov    WORD PTR [ebx+0xac],0x0
  19abe0:	00 00 
  19abe2:	8b b3 88 00 00 00    	mov    esi,DWORD PTR [ebx+0x88]
  19abe8:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19abeb:	8b 00                	mov    eax,DWORD PTR [eax]
  19abed:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19abf0:	0f ba e0 18          	bt     eax,0x18
  19abf4:	72 47                	jb     19ac3d <road_height_air+0xa1>
  19abf6:	89 f0                	mov    eax,esi
  19abf8:	f7 ee                	imul   esi
  19abfa:	0f ac d0 10          	shrd   eax,edx,0x10
  19abfe:	c1 ea 10             	shr    edx,0x10
  19ac01:	89 c1                	mov    ecx,eax
  19ac03:	c1 f9 02             	sar    ecx,0x2
  19ac06:	8b 83 80 00 00 00    	mov    eax,DWORD PTR [ebx+0x80]
  19ac0c:	f7 e8                	imul   eax
  19ac0e:	0f ac d0 10          	shrd   eax,edx,0x10
  19ac12:	c1 ea 10             	shr    edx,0x10
  19ac15:	c1 f8 02             	sar    eax,0x2
  19ac18:	29 c1                	sub    ecx,eax
  19ac1a:	89 4b 78             	mov    DWORD PTR [ebx+0x78],ecx
  19ac1d:	8b 83 80 00 00 00    	mov    eax,DWORD PTR [ebx+0x80]
  19ac23:	29 f8                	sub    eax,edi
  19ac25:	89 83 80 00 00 00    	mov    DWORD PTR [ebx+0x80],eax
  19ac2b:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  19ac2e:	8b 3f                	mov    edi,DWORD PTR [edi]
  19ac30:	89 7d ec             	mov    DWORD PTR [ebp-0x14],edi
  19ac33:	0f ba e7 18          	bt     edi,0x18
  19ac37:	72 04                	jb     19ac3d <road_height_air+0xa1>
  19ac39:	85 c0                	test   eax,eax
  19ac3b:	79 1e                	jns    19ac5b <road_height_air+0xbf>
  19ac3d:	31 c0                	xor    eax,eax
  19ac3f:	89 83 80 00 00 00    	mov    DWORD PTR [ebx+0x80],eax
  19ac45:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19ac4b:	25 ff ff ff f8       	and    eax,0xf8ffffff
  19ac50:	0d 00 00 00 02       	or     eax,0x2000000
  19ac55:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
  19ac5b:	85 f6                	test   esi,esi
  19ac5d:	74 66                	je     19acc5 <road_height_air+0x129>
  19ac5f:	8b 83 80 00 00 00    	mov    eax,DWORD PTR [ebx+0x80]
  19ac65:	89 c2                	mov    edx,eax
  19ac67:	c1 e2 10             	shl    edx,0x10
  19ac6a:	39 f2                	cmp    edx,esi
  19ac6c:	0f 84 de 02 00 00    	je     19af50 <road_height_air+0x3b4>
  19ac72:	99                   	cdq
  19ac73:	0f a4 c2 10          	shld   edx,eax,0x10
  19ac77:	c1 e0 10             	shl    eax,0x10
  19ac7a:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19ac7d:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19ac80:	89 f7                	mov    edi,esi
  19ac82:	c1 ff 1f             	sar    edi,0x1f
  19ac85:	83 7d f0 00          	cmp    DWORD PTR [ebp-0x10],0x0
  19ac89:	79 11                	jns    19ac9c <road_height_air+0x100>
  19ac8b:	f7 5d ec             	neg    DWORD PTR [ebp-0x14]
  19ac8e:	83 55 f0 00          	adc    DWORD PTR [ebp-0x10],0x0
  19ac92:	f7 5d f0             	neg    DWORD PTR [ebp-0x10]
  19ac95:	f7 de                	neg    esi
  19ac97:	83 d7 00             	adc    edi,0x0
  19ac9a:	f7 df                	neg    edi
  19ac9c:	31 c0                	xor    eax,eax
  19ac9e:	39 f0                	cmp    eax,esi
  19aca0:	19 f8                	sbb    eax,edi
  19aca2:	0f 8d a8 02 00 00    	jge    19af50 <road_height_air+0x3b4>
  19aca8:	89 f0                	mov    eax,esi
  19acaa:	89 fa                	mov    edx,edi
  19acac:	0f a4 c2 0f          	shld   edx,eax,0xf
  19acb0:	c1 e0 0f             	shl    eax,0xf
  19acb3:	01 f0                	add    eax,esi
  19acb5:	11 fa                	adc    edx,edi
  19acb7:	39 45 ec             	cmp    DWORD PTR [ebp-0x14],eax
  19acba:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  19acbd:	19 d7                	sbb    edi,edx
  19acbf:	0f 8c 8b 02 00 00    	jl     19af50 <road_height_air+0x3b4>
  19acc5:	66 c7 83 a0 00 00 00 	mov    WORD PTR [ebx+0xa0],0x12
  19accc:	12 00 
  19acce:	e9 7d 02 00 00       	jmp    19af50 <road_height_air+0x3b4>
  19acd3:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19acd6:	25 00 00 10 02       	and    eax,0x2100000
  19acdb:	3d 00 00 00 02       	cmp    eax,0x2000000
  19ace0:	0f 85 17 01 00 00    	jne    19adfd <road_height_air+0x261>
  19ace6:	66 c7 83 ac 00 00 00 	mov    WORD PTR [ebx+0xac],0x0
  19aced:	00 00 
  19acef:	31 c0                	xor    eax,eax
  19acf1:	89 83 94 00 00 00    	mov    DWORD PTR [ebx+0x94],eax
  19acf7:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19acfa:	8b 00                	mov    eax,DWORD PTR [eax]
  19acfc:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19acff:	0f ba e0 18          	bt     eax,0x18
  19ad03:	72 24                	jb     19ad29 <road_height_air+0x18d>
  19ad05:	8b 8b 80 00 00 00    	mov    ecx,DWORD PTR [ebx+0x80]
  19ad0b:	89 c8                	mov    eax,ecx
  19ad0d:	f7 e9                	imul   ecx
  19ad0f:	0f ac d0 10          	shrd   eax,edx,0x10
  19ad13:	c1 ea 10             	shr    edx,0x10
  19ad16:	c1 f8 02             	sar    eax,0x2
  19ad19:	89 43 7c             	mov    DWORD PTR [ebx+0x7c],eax
  19ad1c:	01 f9                	add    ecx,edi
  19ad1e:	89 8b 80 00 00 00    	mov    DWORD PTR [ebx+0x80],ecx
  19ad24:	e9 b0 00 00 00       	jmp    19add9 <road_height_air+0x23d>
  19ad29:	53                   	push   ebx
  19ad2a:	e8 29 f8 ff ff       	call   19a558 <road_height_landing_effect>
  19ad2f:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19ad32:	81 20 ff ff ff fd    	and    DWORD PTR [eax],0xfdffffff
  19ad38:	81 a3 cc 00 00 00 ff 	and    DWORD PTR [ebx+0xcc],0xfdffffff
  19ad3f:	ff ff fd 
  19ad42:	8b 43 78             	mov    eax,DWORD PTR [ebx+0x78]
  19ad45:	03 43 60             	add    eax,DWORD PTR [ebx+0x60]
  19ad48:	2b 43 7c             	sub    eax,DWORD PTR [ebx+0x7c]
  19ad4b:	89 43 60             	mov    DWORD PTR [ebx+0x60],eax
  19ad4e:	31 ff                	xor    edi,edi
  19ad50:	89 7b 78             	mov    DWORD PTR [ebx+0x78],edi
  19ad53:	89 7b 7c             	mov    DWORD PTR [ebx+0x7c],edi
  19ad56:	58                   	pop    eax
  19ad57:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19ad5a:	66 83 78 12 00       	cmp    WORD PTR [eax+0x12],0x0
  19ad5f:	74 15                	je     19ad76 <road_height_air+0x1da>
  19ad61:	66 c7 83 9c 00 00 00 	mov    WORD PTR [ebx+0x9c],0x1
  19ad68:	01 00 
  19ad6a:	8d 86 f0 84 06 00    	lea    eax,[esi+0x684f0]
  19ad70:	89 86 d8 84 06 00    	mov    DWORD PTR [esi+0x684d8],eax
  19ad76:	8b 93 80 00 00 00    	mov    edx,DWORD PTR [ebx+0x80]
  19ad7c:	81 fa 00 00 18 00    	cmp    edx,0x180000
  19ad82:	7f 07                	jg     19ad8b <road_height_air+0x1ef>
  19ad84:	66 ff 8b 9c 00 00 00 	dec    WORD PTR [ebx+0x9c]
  19ad8b:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19ad91:	66 83 bb 9c 00 00 00 	cmp    WORD PTR [ebx+0x9c],0x0
  19ad98:	00 
  19ad99:	75 10                	jne    19adab <road_height_air+0x20f>
  19ad9b:	0d 00 00 00 01       	or     eax,0x1000000
  19ada0:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
  19ada6:	e9 a5 01 00 00       	jmp    19af50 <road_height_air+0x3b4>
  19adab:	66 c7 83 22 01 00 00 	mov    WORD PTR [ebx+0x122],0x0
  19adb2:	00 00 
  19adb4:	89 d1                	mov    ecx,edx
  19adb6:	d1 f9                	sar    ecx,1
  19adb8:	c1 fa 03             	sar    edx,0x3
  19adbb:	29 d1                	sub    ecx,edx
  19adbd:	89 8b 88 00 00 00    	mov    DWORD PTR [ebx+0x88],ecx
  19adc3:	89 8b 80 00 00 00    	mov    DWORD PTR [ebx+0x80],ecx
  19adc9:	25 ff ff ff fa       	and    eax,0xfaffffff
  19adce:	0d 00 00 00 04       	or     eax,0x4000000
  19add3:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
  19add9:	66 c7 83 a0 00 00 00 	mov    WORD PTR [ebx+0xa0],0x0
  19ade0:	00 00 
  19ade2:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19ade5:	8b 00                	mov    eax,DWORD PTR [eax]
  19ade7:	a9 00 00 80 00       	test   eax,0x800000
  19adec:	0f 94 c0             	sete   al
  19adef:	0f b6 c0             	movzx  eax,al
  19adf2:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19adf5:	ff 45 ec             	inc    DWORD PTR [ebp-0x14]
  19adf8:	e9 74 01 00 00       	jmp    19af71 <road_height_air+0x3d5>
  19adfd:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19ae00:	25 00 80 08 00       	and    eax,0x88000
  19ae05:	89 45 d4             	mov    DWORD PTR [ebp-0x2c],eax
  19ae08:	75 12                	jne    19ae1c <road_height_air+0x280>
  19ae0a:	0f ba 65 e8 1b       	bt     DWORD PTR [ebp-0x18],0x1b
  19ae0f:	0f 83 12 01 00 00    	jae    19af27 <road_height_air+0x38b>
  19ae15:	53                   	push   ebx
  19ae16:	e8 49 f7 ff ff       	call   19a564 <road_height_takeoff_effect>
  19ae1b:	59                   	pop    ecx
  19ae1c:	8b 7b 2c             	mov    edi,DWORD PTR [ebx+0x2c]
  19ae1f:	85 ff                	test   edi,edi
  19ae21:	0f 84 00 01 00 00    	je     19af27 <road_height_air+0x38b>
  19ae27:	66 c7 83 a4 00 00 00 	mov    WORD PTR [ebx+0xa4],0x0
  19ae2e:	00 00 
  19ae30:	66 c7 83 9c 00 00 00 	mov    WORD PTR [ebx+0x9c],0x3
  19ae37:	03 00 
  19ae39:	8b 43 34             	mov    eax,DWORD PTR [ebx+0x34]
  19ae3c:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19ae3f:	8d 04 3f             	lea    eax,[edi+edi*1]
  19ae42:	8b 4d e0             	mov    ecx,DWORD PTR [ebp-0x20]
  19ae45:	39 c8                	cmp    eax,ecx
  19ae47:	7e 02                	jle    19ae4b <road_height_air+0x2af>
  19ae49:	89 c8                	mov    eax,ecx
  19ae4b:	8b 4d e0             	mov    ecx,DWORD PTR [ebp-0x20]
  19ae4e:	c1 f9 10             	sar    ecx,0x10
  19ae51:	99                   	cdq
  19ae52:	f7 f9                	idiv   ecx
  19ae54:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19ae57:	8b 83 84 00 00 00    	mov    eax,DWORD PTR [ebx+0x84]
  19ae5d:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19ae60:	80 be c0 ca 05 00 00 	cmp    BYTE PTR [esi+0x5cac0],0x0
  19ae67:	75 18                	jne    19ae81 <road_height_air+0x2e5>
  19ae69:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19ae6c:	8b 00                	mov    eax,DWORD PTR [eax]
  19ae6e:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
  19ae71:	89 c1                	mov    ecx,eax
  19ae73:	83 e1 01             	and    ecx,0x1
  19ae76:	83 c1 02             	add    ecx,0x2
  19ae79:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19ae7c:	d3 f8                	sar    eax,cl
  19ae7e:	01 45 e4             	add    DWORD PTR [ebp-0x1c],eax
  19ae81:	83 7d d4 00          	cmp    DWORD PTR [ebp-0x2c],0x0
  19ae85:	74 35                	je     19aebc <road_height_air+0x320>
  19ae87:	0f ba 65 e8 0f       	bt     DWORD PTR [ebp-0x18],0xf
  19ae8c:	73 0c                	jae    19ae9a <road_height_air+0x2fe>
  19ae8e:	0f ba 65 e8 13       	bt     DWORD PTR [ebp-0x18],0x13
  19ae93:	72 22                	jb     19aeb7 <road_height_air+0x31b>
  19ae95:	d1 7d e4             	sar    DWORD PTR [ebp-0x1c],1
  19ae98:	eb 1d                	jmp    19aeb7 <road_height_air+0x31b>
  19ae9a:	d1 ff                	sar    edi,1
  19ae9c:	89 7b 2c             	mov    DWORD PTR [ebx+0x2c],edi
  19ae9f:	d1 7b 40             	sar    DWORD PTR [ebx+0x40],1
  19aea2:	f6 83 cc 00 00 00 02 	test   BYTE PTR [ebx+0xcc],0x2
  19aea9:	74 0c                	je     19aeb7 <road_height_air+0x31b>
  19aeab:	8d 86 ec 84 06 00    	lea    eax,[esi+0x684ec]
  19aeb1:	89 86 d8 84 06 00    	mov    DWORD PTR [esi+0x684d8],eax
  19aeb7:	d1 7d e4             	sar    DWORD PTR [ebp-0x1c],1
  19aeba:	eb 2b                	jmp    19aee7 <road_height_air+0x34b>
  19aebc:	66 83 be 4e 29 05 00 	cmp    WORD PTR [esi+0x5294e],0x0
  19aec3:	00 
  19aec4:	7e 21                	jle    19aee7 <road_height_air+0x34b>
  19aec6:	8d 83 68 09 fb ff    	lea    eax,[ebx-0x4f698]
  19aecc:	29 f0                	sub    eax,esi
  19aece:	b9 48 01 00 00       	mov    ecx,0x148
  19aed3:	99                   	cdq
  19aed4:	f7 f9                	idiv   ecx
  19aed6:	66 39 86 4c 29 05 00 	cmp    WORD PTR [esi+0x5294c],ax
  19aedd:	74 08                	je     19aee7 <road_height_air+0x34b>
  19aedf:	8b 45 e0             	mov    eax,DWORD PTR [ebp-0x20]
  19aee2:	d1 f8                	sar    eax,1
  19aee4:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
  19aee7:	31 d2                	xor    edx,edx
  19aee9:	89 53 78             	mov    DWORD PTR [ebx+0x78],edx
  19aeec:	89 53 7c             	mov    DWORD PTR [ebx+0x7c],edx
  19aeef:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19aef2:	f7 6d d8             	imul   DWORD PTR [ebp-0x28]
  19aef5:	0f ac d0 10          	shrd   eax,edx,0x10
  19aef9:	c1 ea 10             	shr    edx,0x10
  19aefc:	89 83 80 00 00 00    	mov    DWORD PTR [ebx+0x80],eax
  19af02:	89 83 88 00 00 00    	mov    DWORD PTR [ebx+0x88],eax
  19af08:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19af0b:	81 08 00 00 00 04    	or     DWORD PTR [eax],0x4000000
  19af11:	8b 83 cc 00 00 00    	mov    eax,DWORD PTR [ebx+0xcc]
  19af17:	25 ff ff ff fa       	and    eax,0xfaffffff
  19af1c:	0d 00 00 00 04       	or     eax,0x4000000
  19af21:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
  19af27:	8b 45 dc             	mov    eax,DWORD PTR [ebp-0x24]
  19af2a:	c1 e0 06             	shl    eax,0x6
  19af2d:	03 83 a4 00 00 00    	add    eax,DWORD PTR [ebx+0xa4]
  19af33:	66 89 83 a4 00 00 00 	mov    WORD PTR [ebx+0xa4],ax
  19af3a:	66 3d 00 0c          	cmp    ax,0xc00
  19af3e:	7e 31                	jle    19af71 <road_height_air+0x3d5>
  19af40:	66 c7 83 a4 00 00 00 	mov    WORD PTR [ebx+0xa4],0xc00
  19af47:	00 0c 
  19af49:	31 c0                	xor    eax,eax
  19af4b:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19af4e:	eb 21                	jmp    19af71 <road_height_air+0x3d5>
  19af50:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19af53:	8b 00                	mov    eax,DWORD PTR [eax]
  19af55:	c7 45 ec 01 00 00 00 	mov    DWORD PTR [ebp-0x14],0x1
  19af5c:	0f ba e0 17          	bt     eax,0x17
  19af60:	72 0f                	jb     19af71 <road_height_air+0x3d5>
  19af62:	83 e0 01             	and    eax,0x1
  19af65:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19af68:	74 bd                	je     19af27 <road_height_air+0x38b>
  19af6a:	c7 45 ec 02 00 00 00 	mov    DWORD PTR [ebp-0x14],0x2
  19af71:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19af74:	8d 65 f4             	lea    esp,[ebp-0xc]
  19af77:	5b                   	pop    ebx
  19af78:	5e                   	pop    esi
  19af79:	5f                   	pop    edi
  19af7a:	5d                   	pop    ebp
  19af7b:	c3                   	ret

0019af7c <road_height_surface_ticks>:
  19af7c:	55                   	push   ebp
  19af7d:	89 e5                	mov    ebp,esp
  19af7f:	53                   	push   ebx
  19af80:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
  19af83:	66 8b 82 a6 00 00 00 	mov    ax,WORD PTR [edx+0xa6]
  19af8a:	8b 8a cc 00 00 00    	mov    ecx,DWORD PTR [edx+0xcc]
  19af90:	23 8a d0 00 00 00    	and    ecx,DWORD PTR [edx+0xd0]
  19af96:	31 db                	xor    ebx,ebx
  19af98:	0f ba e1 11          	bt     ecx,0x11
  19af9c:	73 03                	jae    19afa1 <road_height_surface_ticks+0x25>
  19af9e:	40                   	inc    eax
  19af9f:	89 c3                	mov    ebx,eax
  19afa1:	66 89 9a a6 00 00 00 	mov    WORD PTR [edx+0xa6],bx
  19afa8:	5b                   	pop    ebx
  19afa9:	5d                   	pop    ebp
  19afaa:	c3                   	ret

0019afab <road_height_integrate>:
  19afab:	55                   	push   ebp
  19afac:	89 e5                	mov    ebp,esp
  19afae:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
  19afb1:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19afb4:	0f af 42 64          	imul   eax,DWORD PTR [edx+0x64]
  19afb8:	03 42 60             	add    eax,DWORD PTR [edx+0x60]
  19afbb:	89 c1                	mov    ecx,eax
  19afbd:	f7 d1                	not    ecx
  19afbf:	c1 f9 1f             	sar    ecx,0x1f
  19afc2:	21 c8                	and    eax,ecx
  19afc4:	89 42 60             	mov    DWORD PTR [edx+0x60],eax
  19afc7:	5d                   	pop    ebp
  19afc8:	c3                   	ret
