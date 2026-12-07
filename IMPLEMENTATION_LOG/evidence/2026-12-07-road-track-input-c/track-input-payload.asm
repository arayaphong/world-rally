
build/road/phase-1-3-9/track-input-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019d89c <road_track_config_read_abi>:
  19d89c:	e8 00 00 00 00       	call   19d8a1 <road_track_config_read_abi+0x5>
  19d8a1:	58                   	pop    eax
  19d8a2:	2d a1 d8 19 00       	sub    eax,0x19d8a1
  19d8a7:	52                   	push   edx
  19d8a8:	50                   	push   eax
  19d8a9:	e8 f7 00 00 00       	call   19d9a5 <road_track_read_config>
  19d8ae:	83 c4 08             	add    esp,0x8
  19d8b1:	e9 32 5b e8 ff       	jmp    233e8 <road_track_config_read_resume>

0019d8b6 <road_track_config_apply_abi>:
  19d8b6:	0f 82 ce 5d e8 ff    	jb     2368a <road_track_config_error>
  19d8bc:	e8 00 00 00 00       	call   19d8c1 <road_track_config_apply_abi+0xb>
  19d8c1:	58                   	pop    eax
  19d8c2:	2d c1 d8 19 00       	sub    eax,0x19d8c1
  19d8c7:	50                   	push   eax
  19d8c8:	e8 1b 01 00 00       	call   19d9e8 <road_track_apply_config>
  19d8cd:	83 c4 04             	add    esp,0x4
  19d8d0:	e9 b2 5d e8 ff       	jmp    23687 <road_track_config_apply_resume>

0019d8d5 <road_track_course_abi>:
  19d8d5:	60                   	pusha
  19d8d6:	e8 00 00 00 00       	call   19d8db <road_track_course_abi+0x6>
  19d8db:	58                   	pop    eax
  19d8dc:	2d db d8 19 00       	sub    eax,0x19d8db
  19d8e1:	50                   	push   eax
  19d8e2:	e8 b1 02 00 00       	call   19db98 <road_track_receive_course>
  19d8e7:	83 c4 04             	add    esp,0x4
  19d8ea:	89 44 24 1c          	mov    DWORD PTR [esp+0x1c],eax
  19d8ee:	61                   	popa
  19d8ef:	c3                   	ret

0019d8f0 <road_track_files_abi>:
  19d8f0:	60                   	pusha
  19d8f1:	e8 00 00 00 00       	call   19d8f6 <road_track_files_abi+0x6>
  19d8f6:	58                   	pop    eax
  19d8f7:	2d f6 d8 19 00       	sub    eax,0x19d8f6
  19d8fc:	50                   	push   eax
  19d8fd:	e8 d1 02 00 00       	call   19dbd3 <road_track_load_files>
  19d902:	83 c4 04             	add    esp,0x4
  19d905:	89 44 24 1c          	mov    DWORD PTR [esp+0x1c],eax
  19d909:	61                   	popa
  19d90a:	ff e0                	jmp    eax

0019d90c <road_track_check_access>:
  19d90c:	55                   	push   ebp
  19d90d:	57                   	push   edi
  19d90e:	56                   	push   esi
  19d90f:	53                   	push   ebx
  19d910:	8b 54 24 14          	mov    edx,DWORD PTR [esp+0x14]
  19d914:	e8 b2 2c e6 ff       	call   5cb <road_track_le_check_access>
  19d919:	0f 93 c0             	setae  al
  19d91c:	0f b6 c0             	movzx  eax,al
  19d91f:	5b                   	pop    ebx
  19d920:	5e                   	pop    esi
  19d921:	5f                   	pop    edi
  19d922:	5d                   	pop    ebp
  19d923:	c3                   	ret

0019d924 <road_track_open>:
  19d924:	55                   	push   ebp
  19d925:	57                   	push   edi
  19d926:	56                   	push   esi
  19d927:	53                   	push   ebx
  19d928:	8b 54 24 14          	mov    edx,DWORD PTR [esp+0x14]
  19d92c:	e8 89 28 e6 ff       	call   1ba <road_track_le_open>
  19d931:	0f 93 c0             	setae  al
  19d934:	0f b6 c0             	movzx  eax,al
  19d937:	5b                   	pop    ebx
  19d938:	5e                   	pop    esi
  19d939:	5f                   	pop    edi
  19d93a:	5d                   	pop    ebp
  19d93b:	c3                   	ret

0019d93c <road_track_read>:
  19d93c:	8b 54 24 04          	mov    edx,DWORD PTR [esp+0x4]
  19d940:	8b 4c 24 08          	mov    ecx,DWORD PTR [esp+0x8]
  19d944:	e8 4c 29 e6 ff       	call   295 <road_track_le_read>
  19d949:	0f 93 c0             	setae  al
  19d94c:	0f b6 c0             	movzx  eax,al
  19d94f:	c3                   	ret

0019d950 <road_track_close>:
  19d950:	e9 ed 28 e6 ff       	jmp    242 <road_track_le_close>

0019d955 <road_track_file_size>:
  19d955:	e9 fa 28 e6 ff       	jmp    254 <road_track_le_size>

0019d95a <read_asset>:
  19d95a:	55                   	push   ebp
  19d95b:	89 e5                	mov    ebp,esp
  19d95d:	57                   	push   edi
  19d95e:	56                   	push   esi
  19d95f:	53                   	push   ebx
  19d960:	89 c3                	mov    ebx,eax
  19d962:	89 cf                	mov    edi,ecx
  19d964:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
  19d967:	01 c2                	add    edx,eax
  19d969:	52                   	push   edx
  19d96a:	e8 b5 ff ff ff       	call   19d924 <road_track_open>
  19d96f:	5a                   	pop    edx
  19d970:	85 c0                	test   eax,eax
  19d972:	75 07                	jne    19d97b <read_asset+0x21>
  19d974:	be a5 81 06 00       	mov    esi,0x681a5
  19d979:	eb 20                	jmp    19d99b <read_asset+0x41>
  19d97b:	e8 d5 ff ff ff       	call   19d955 <road_track_file_size>
  19d980:	39 45 08             	cmp    DWORD PTR [ebp+0x8],eax
  19d983:	7c 16                	jl     19d99b <read_asset+0x41>
  19d985:	50                   	push   eax
  19d986:	01 fb                	add    ebx,edi
  19d988:	53                   	push   ebx
  19d989:	e8 ae ff ff ff       	call   19d93c <road_track_read>
  19d98e:	5a                   	pop    edx
  19d98f:	59                   	pop    ecx
  19d990:	85 c0                	test   eax,eax
  19d992:	74 e0                	je     19d974 <read_asset+0x1a>
  19d994:	e8 b7 ff ff ff       	call   19d950 <road_track_close>
  19d999:	31 f6                	xor    esi,esi
  19d99b:	89 f0                	mov    eax,esi
  19d99d:	8d 65 f4             	lea    esp,[ebp-0xc]
  19d9a0:	5b                   	pop    ebx
  19d9a1:	5e                   	pop    esi
  19d9a2:	5f                   	pop    edi
  19d9a3:	5d                   	pop    ebp
  19d9a4:	c3                   	ret

0019d9a5 <road_track_read_config>:
  19d9a5:	55                   	push   ebp
  19d9a6:	89 e5                	mov    ebp,esp
  19d9a8:	56                   	push   esi
  19d9a9:	53                   	push   ebx
  19d9aa:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19d9ad:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
  19d9b0:	56                   	push   esi
  19d9b1:	e8 56 ff ff ff       	call   19d90c <road_track_check_access>
  19d9b6:	5a                   	pop    edx
  19d9b7:	85 c0                	test   eax,eax
  19d9b9:	74 26                	je     19d9e1 <road_track_read_config+0x3c>
  19d9bb:	56                   	push   esi
  19d9bc:	e8 63 ff ff ff       	call   19d924 <road_track_open>
  19d9c1:	59                   	pop    ecx
  19d9c2:	85 c0                	test   eax,eax
  19d9c4:	74 1b                	je     19d9e1 <road_track_read_config+0x3c>
  19d9c6:	6a 44                	push   0x44
  19d9c8:	81 c3 f9 2e 02 00    	add    ebx,0x22ef9
  19d9ce:	53                   	push   ebx
  19d9cf:	e8 68 ff ff ff       	call   19d93c <road_track_read>
  19d9d4:	58                   	pop    eax
  19d9d5:	5a                   	pop    edx
  19d9d6:	8d 65 f8             	lea    esp,[ebp-0x8]
  19d9d9:	5b                   	pop    ebx
  19d9da:	5e                   	pop    esi
  19d9db:	5d                   	pop    ebp
  19d9dc:	e9 6f ff ff ff       	jmp    19d950 <road_track_close>
  19d9e1:	8d 65 f8             	lea    esp,[ebp-0x8]
  19d9e4:	5b                   	pop    ebx
  19d9e5:	5e                   	pop    esi
  19d9e6:	5d                   	pop    ebp
  19d9e7:	c3                   	ret

0019d9e8 <road_track_apply_config>:
  19d9e8:	55                   	push   ebp
  19d9e9:	89 e5                	mov    ebp,esp
  19d9eb:	56                   	push   esi
  19d9ec:	53                   	push   ebx
  19d9ed:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19d9f0:	8a 90 03 2f 02 00    	mov    dl,BYTE PTR [eax+0x22f03]
  19d9f6:	88 90 da 20 02 00    	mov    BYTE PTR [eax+0x220da],dl
  19d9fc:	8a 98 fa 2e 02 00    	mov    bl,BYTE PTR [eax+0x22efa]
  19da02:	66 8b 90 fb 2e 02 00 	mov    dx,WORD PTR [eax+0x22efb]
  19da09:	66 89 90 85 26 08 00 	mov    WORD PTR [eax+0x82685],dx
  19da10:	8a 90 fd 2e 02 00    	mov    dl,BYTE PTR [eax+0x22efd]
  19da16:	88 90 89 26 08 00    	mov    BYTE PTR [eax+0x82689],dl
  19da1c:	8a 90 fe 2e 02 00    	mov    dl,BYTE PTR [eax+0x22efe]
  19da22:	88 90 8b 26 08 00    	mov    BYTE PTR [eax+0x8268b],dl
  19da28:	66 8b 90 ff 2e 02 00 	mov    dx,WORD PTR [eax+0x22eff]
  19da2f:	66 89 90 87 26 08 00 	mov    WORD PTR [eax+0x82687],dx
  19da36:	31 d2                	xor    edx,edx
  19da38:	80 b8 01 2f 02 00 00 	cmp    BYTE PTR [eax+0x22f01],0x0
  19da3f:	0f 95 c2             	setne  dl
  19da42:	c1 e2 02             	shl    edx,0x2
  19da45:	89 90 9d 26 08 00    	mov    DWORD PTR [eax+0x8269d],edx
  19da4b:	0f b6 88 04 2f 02 00 	movzx  ecx,BYTE PTR [eax+0x22f04]
  19da52:	89 88 a1 26 08 00    	mov    DWORD PTR [eax+0x826a1],ecx
  19da58:	01 d1                	add    ecx,edx
  19da5a:	75 09                	jne    19da65 <road_track_apply_config+0x7d>
  19da5c:	c6 80 83 26 08 00 00 	mov    BYTE PTR [eax+0x82683],0x0
  19da63:	eb 3b                	jmp    19daa0 <road_track_apply_config+0xb8>
  19da65:	88 98 83 26 08 00    	mov    BYTE PTR [eax+0x82683],bl
  19da6b:	84 db                	test   bl,bl
  19da6d:	74 31                	je     19daa0 <road_track_apply_config+0xb8>
  19da6f:	80 b8 02 2f 02 00 40 	cmp    BYTE PTR [eax+0x22f02],0x40
  19da76:	76 0f                	jbe    19da87 <road_track_apply_config+0x9f>
  19da78:	0f b6 90 05 2f 02 00 	movzx  edx,BYTE PTR [eax+0x22f05]
  19da7f:	89 90 99 26 08 00    	mov    DWORD PTR [eax+0x82699],edx
  19da85:	eb 19                	jmp    19daa0 <road_track_apply_config+0xb8>
  19da87:	31 c9                	xor    ecx,ecx
  19da89:	39 d1                	cmp    ecx,edx
  19da8b:	74 eb                	je     19da78 <road_track_apply_config+0x90>
  19da8d:	8a 98 02 2f 02 00    	mov    bl,BYTE PTR [eax+0x22f02]
  19da93:	6b f1 4a             	imul   esi,ecx,0x4a
  19da96:	88 9c 30 2e 2e 08 00 	mov    BYTE PTR [eax+esi*1+0x82e2e],bl
  19da9d:	41                   	inc    ecx
  19da9e:	eb e9                	jmp    19da89 <road_track_apply_config+0xa1>
  19daa0:	31 d2                	xor    edx,edx
  19daa2:	8a 8c 10 06 2f 02 00 	mov    cl,BYTE PTR [eax+edx*1+0x22f06]
  19daa9:	88 8c 10 14 29 05 00 	mov    BYTE PTR [eax+edx*1+0x52914],cl
  19dab0:	42                   	inc    edx
  19dab1:	83 fa 06             	cmp    edx,0x6
  19dab4:	75 ec                	jne    19daa2 <road_track_apply_config+0xba>
  19dab6:	31 d2                	xor    edx,edx
  19dab8:	83 b8 f0 19 02 00 01 	cmp    DWORD PTR [eax+0x219f0],0x1
  19dabf:	75 1d                	jne    19dade <road_track_apply_config+0xf6>
  19dac1:	c6 80 45 10 02 00 00 	mov    BYTE PTR [eax+0x21045],0x0
  19dac8:	8a 8c 10 0e 2f 02 00 	mov    cl,BYTE PTR [eax+edx*1+0x22f0e]
  19dacf:	88 8c 10 20 1a 02 00 	mov    BYTE PTR [eax+edx*1+0x21a20],cl
  19dad6:	42                   	inc    edx
  19dad7:	83 fa 0c             	cmp    edx,0xc
  19dada:	75 ec                	jne    19dac8 <road_track_apply_config+0xe0>
  19dadc:	eb 68                	jmp    19db46 <road_track_apply_config+0x15e>
  19dade:	8a 8c 10 0d 2f 02 00 	mov    cl,BYTE PTR [eax+edx*1+0x22f0d]
  19dae5:	88 8c 50 45 10 02 00 	mov    BYTE PTR [eax+edx*2+0x21045],cl
  19daec:	42                   	inc    edx
  19daed:	83 fa 09             	cmp    edx,0x9
  19daf0:	75 ec                	jne    19dade <road_track_apply_config+0xf6>
  19daf2:	66 8b 90 1a 2f 02 00 	mov    dx,WORD PTR [eax+0x22f1a]
  19daf9:	66 89 90 7b 10 02 00 	mov    WORD PTR [eax+0x2107b],dx
  19db00:	66 8b 90 1c 2f 02 00 	mov    dx,WORD PTR [eax+0x22f1c]
  19db07:	66 89 90 81 10 02 00 	mov    WORD PTR [eax+0x21081],dx
  19db0e:	66 8b 90 1e 2f 02 00 	mov    dx,WORD PTR [eax+0x22f1e]
  19db15:	66 89 90 7d 10 02 00 	mov    WORD PTR [eax+0x2107d],dx
  19db1c:	66 8b 90 20 2f 02 00 	mov    dx,WORD PTR [eax+0x22f20]
  19db23:	66 89 90 83 10 02 00 	mov    WORD PTR [eax+0x21083],dx
  19db2a:	66 8b 90 22 2f 02 00 	mov    dx,WORD PTR [eax+0x22f22]
  19db31:	66 89 90 7f 10 02 00 	mov    WORD PTR [eax+0x2107f],dx
  19db38:	66 8b 90 24 2f 02 00 	mov    dx,WORD PTR [eax+0x22f24]
  19db3f:	66 89 90 85 10 02 00 	mov    WORD PTR [eax+0x21085],dx
  19db46:	66 8b 90 34 2f 02 00 	mov    dx,WORD PTR [eax+0x22f34]
  19db4d:	66 89 90 ce 81 04 00 	mov    WORD PTR [eax+0x481ce],dx
  19db54:	0f b6 90 36 2f 02 00 	movzx  edx,BYTE PTR [eax+0x22f36]
  19db5b:	89 90 d0 81 04 00    	mov    DWORD PTR [eax+0x481d0],edx
  19db61:	8a 90 37 2f 02 00    	mov    dl,BYTE PTR [eax+0x22f37]
  19db67:	88 90 f8 8b 02 00    	mov    BYTE PTR [eax+0x28bf8],dl
  19db6d:	0f b6 90 38 2f 02 00 	movzx  edx,BYTE PTR [eax+0x22f38]
  19db74:	89 90 b5 31 05 00    	mov    DWORD PTR [eax+0x531b5],edx
  19db7a:	0f b6 90 39 2f 02 00 	movzx  edx,BYTE PTR [eax+0x22f39]
  19db81:	89 90 04 40 02 00    	mov    DWORD PTR [eax+0x24004],edx
  19db87:	0f b6 90 3a 2f 02 00 	movzx  edx,BYTE PTR [eax+0x22f3a]
  19db8e:	89 90 04 42 01 00    	mov    DWORD PTR [eax+0x14204],edx
  19db94:	5b                   	pop    ebx
  19db95:	5e                   	pop    esi
  19db96:	5d                   	pop    ebp
  19db97:	c3                   	ret

0019db98 <road_track_receive_course>:
  19db98:	55                   	push   ebp
  19db99:	89 e5                	mov    ebp,esp
  19db9b:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19db9e:	c6 81 77 9e 05 00 00 	mov    BYTE PTR [ecx+0x59e77],0x0
  19dba5:	b8 00 fa 0a 00       	mov    eax,0xafa00
  19dbaa:	2b 81 55 01 00 00    	sub    eax,DWORD PTR [ecx+0x155]
  19dbb0:	81 b8 d3 00 00 00 78 	cmp    DWORD PTR [eax+0xd3],0x12345678
  19dbb7:	56 34 12
  19dbba:	75 08                	jne    19dbc4 <road_track_receive_course+0x2c>
  19dbbc:	8b 90 c7 00 00 00    	mov    edx,DWORD PTR [eax+0xc7]
  19dbc2:	eb 05                	jmp    19dbc9 <road_track_receive_course+0x31>
  19dbc4:	ba ff fe ff ff       	mov    edx,0xfffffeff
  19dbc9:	89 91 da 93 05 00    	mov    DWORD PTR [ecx+0x593da],edx
  19dbcf:	89 d0                	mov    eax,edx
  19dbd1:	5d                   	pop    ebp
  19dbd2:	c3                   	ret

0019dbd3 <road_track_load_files>:
  19dbd3:	55                   	push   ebp
  19dbd4:	89 e5                	mov    ebp,esp
  19dbd6:	53                   	push   ebx
  19dbd7:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19dbda:	68 ac 81 06 00       	push   0x681ac
  19dbdf:	68 cf 20 00 00       	push   0x20cf
  19dbe4:	b9 fe 84 06 00       	mov    ecx,0x684fe
  19dbe9:	ba 52 84 06 00       	mov    edx,0x68452
  19dbee:	89 d8                	mov    eax,ebx
  19dbf0:	e8 65 fd ff ff       	call   19d95a <read_asset>
  19dbf5:	5a                   	pop    edx
  19dbf6:	59                   	pop    ecx
  19dbf7:	85 c0                	test   eax,eax
  19dbf9:	75 68                	jne    19dc63 <road_track_load_files+0x90>
  19dbfb:	68 b3 81 06 00       	push   0x681b3
  19dc00:	68 ff 11 00 00       	push   0x11ff
  19dc05:	b9 1e a3 04 00       	mov    ecx,0x4a31e
  19dc0a:	ba 72 84 06 00       	mov    edx,0x68472
  19dc0f:	89 d8                	mov    eax,ebx
  19dc11:	e8 44 fd ff ff       	call   19d95a <read_asset>
  19dc16:	5a                   	pop    edx
  19dc17:	59                   	pop    ecx
  19dc18:	85 c0                	test   eax,eax
  19dc1a:	75 47                	jne    19dc63 <road_track_load_files+0x90>
  19dc1c:	68 ba 81 06 00       	push   0x681ba
  19dc21:	68 cf 07 00 00       	push   0x7cf
  19dc26:	b9 1e b5 04 00       	mov    ecx,0x4b51e
  19dc2b:	ba 62 84 06 00       	mov    edx,0x68462
  19dc30:	89 d8                	mov    eax,ebx
  19dc32:	e8 23 fd ff ff       	call   19d95a <read_asset>
  19dc37:	5a                   	pop    edx
  19dc38:	59                   	pop    ecx
  19dc39:	85 c0                	test   eax,eax
  19dc3b:	75 26                	jne    19dc63 <road_track_load_files+0x90>
  19dc3d:	68 c1 81 06 00       	push   0x681c1
  19dc42:	68 00 38 00 00       	push   0x3800
  19dc47:	b9 ce a5 06 00       	mov    ecx,0x6a5ce
  19dc4c:	ba 82 84 06 00       	mov    edx,0x68482
  19dc51:	89 d8                	mov    eax,ebx
  19dc53:	e8 02 fd ff ff       	call   19d95a <read_asset>
  19dc58:	5a                   	pop    edx
  19dc59:	59                   	pop    ecx
  19dc5a:	85 c0                	test   eax,eax
  19dc5c:	75 05                	jne    19dc63 <road_track_load_files+0x90>
  19dc5e:	b8 c0 7f 06 00       	mov    eax,0x67fc0
  19dc63:	01 d8                	add    eax,ebx
  19dc65:	8b 5d fc             	mov    ebx,DWORD PTR [ebp-0x4]
  19dc68:	c9                   	leave
  19dc69:	c3                   	ret
