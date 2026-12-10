  14f884:	e8 7f 24 ed ff       	call   21d08 <hiscore_le_enable_input_driver>
  14f889:	61                   	popa
  14f88a:	c3                   	ret

0014f88b <hiscore_enter_asset_root>:
  14f88b:	60                   	pusha
  14f88c:	8b 54 24 24          	mov    edx,DWORD PTR [esp+0x24]
  14f890:	e8 67 3c ed ff       	call   234fc <hiscore_le_enter_asset_root>
  14f895:	0f 93 c0             	setae  al
  14f898:	0f b6 c0             	movzx  eax,al
  14f89b:	89 44 24 1c          	mov    DWORD PTR [esp+0x1c],eax
  14f89f:	61                   	popa
  14f8a0:	c3                   	ret

0014f8a1 <hiscore_check_video_mode>:
  14f8a1:	53                   	push   ebx
  14f8a2:	e8 b2 0d eb ff       	call   659 <hiscore_le_check_video_mode>
  14f8e2:	9d                   	popf
  14f8e3:	e9 c9 34 ed ff       	jmp    22db1 <hiscore_le_timer_irq>

0014f8e8 <hiscore_directory>:
  14f8e8:	60                   	pusha
  14f8e9:	8b 54 24 24          	mov    edx,DWORD PTR [esp+0x24]
  14f8ed:	e8 3b 3c ed ff       	call   2352d <hiscore_le_directory>
  14f8f2:	61                   	popa
  14f8f3:	c3                   	ret

0014f8f4 <hiscore_text_abi>:
  14fa7a:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  14fa7d:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  14fa80:	8b 40 44             	mov    eax,DWORD PTR [eax+0x44]
  14fa83:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  14fa86:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  14fa89:	ff b0 37 33 02 00    	push   DWORD PTR [eax+0x23337]
  14fa8f:	e8 54 fe ff ff       	call   14f8e8 <hiscore_directory>
  14fa94:	b8 00 3d 00 00       	mov    eax,0x3d00
  14fb9a:	8b 80 3b 33 02 00    	mov    eax,DWORD PTR [eax+0x2333b]
  14fba0:	89 45 08             	mov    DWORD PTR [ebp+0x8],eax
  14fba3:	8d 65 f4             	lea    esp,[ebp-0xc]
  14fba6:	5b                   	pop    ebx
  14fba7:	5e                   	pop    esi
  14fba8:	5f                   	pop    edi
  14fba9:	5d                   	pop    ebp
  14fbaa:	e9 39 fd ff ff       	jmp    14f8e8 <hiscore_directory>

  150fae:	88 c3                	mov    bl,al
  150fb0:	e8 ce e8 ff ff       	call   14f883 <hiscore_enable_input_driver>
  150fb5:	88 d8                	mov    al,bl
  150fb7:	e6 21                	out    0x21,al
  150fb9:	ff b6 3b 33 02 00    	push   DWORD PTR [esi+0x2333b]
  150fbf:	e8 c7 e8 ff ff       	call   14f88b <hiscore_enter_asset_root>
  150fc4:	5a                   	pop    edx
  14fa58:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  14fa5b:	8b 40 44             	mov    eax,DWORD PTR [eax+0x44]
  14fa5e:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  14fa61:	6a 00                	push   0x0
  14fa63:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  14fa66:	ff b0 37 33 02 00    	push   DWORD PTR [eax+0x23337]
  14fa6c:	e8 7e 13 00 00       	call   150def <hiscore_directory>
  14fa71:	b8 00 3d 00 00       	mov    eax,0x3d00
  14fa76:	31 db                	xor    ebx,ebx
  14fa78:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  14fa7b:	89 d9                	mov    ecx,ebx
  14fa7d:	cd 21                	int    0x21
  14fb63:	75 c3                	jne    14fb28 <hiscore_load_scores+0xe4>
  14fb65:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  14fb68:	8b 7d f0             	mov    edi,DWORD PTR [ebp-0x10]
  14fb6b:	89 b8 bf 49 04 00    	mov    DWORD PTR [eax+0x449bf],edi
  14fb71:	81 40 44 00 02 00 00 	add    DWORD PTR [eax+0x44],0x200
  14fb78:	6a 00                	push   0x0
  14fb7a:	ff b0 3b 33 02 00    	push   DWORD PTR [eax+0x2333b]
  14fb80:	e8 6a 12 00 00       	call   150def <hiscore_directory>
  14fb85:	58                   	pop    eax
  14fb86:	5a                   	pop    edx
  14fb87:	8d 65 f4             	lea    esp,[ebp-0xc]
  150fe0:	88 c3                	mov    bl,al
  150fe2:	e8 9c e8 ff ff       	call   14f883 <hiscore_enable_input_driver>
  150fe7:	88 d8                	mov    al,bl
  150fe9:	e6 21                	out    0x21,al
  150feb:	ff b6 75 2b 02 00    	push   DWORD PTR [esi+0x22b75]
  150ff1:	ff b6 3b 33 02 00    	push   DWORD PTR [esi+0x2333b]
  150ff7:	e8 f3 fd ff ff       	call   150def <hiscore_directory>
  150ffc:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  150fff:	5a                   	pop    edx
  151000:	59                   	pop    ecx
