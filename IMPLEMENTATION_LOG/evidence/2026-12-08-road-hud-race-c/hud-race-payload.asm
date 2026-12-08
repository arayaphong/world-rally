
build/road/phase-1-3-9/render-race-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019ea38 <road_hud_rank_abi>:
  19ea38:	60                   	pusha
  19ea39:	fc                   	cld
  19ea3a:	89 e1                	mov    ecx,esp
  19ea3c:	e8 00 00 00 00       	call   19ea41 <road_hud_rank_abi+0x9>
  19ea41:	58                   	pop    eax
  19ea42:	2d 41 ea 19 00       	sub    eax,0x19ea41
  19ea47:	51                   	push   ecx
  19ea48:	50                   	push   eax
  19ea49:	e8 fc 00 00 00       	call   19eb4a <road_hud_draw_rank>
  19ea4e:	83 c4 08             	add    esp,0x8
  19ea51:	61                   	popa
  19ea52:	c3                   	ret

0019ea53 <road_hud_speed_abi>:
  19ea53:	60                   	pusha
  19ea54:	fc                   	cld
  19ea55:	89 e1                	mov    ecx,esp
  19ea57:	e8 00 00 00 00       	call   19ea5c <road_hud_speed_abi+0x9>
  19ea5c:	58                   	pop    eax
  19ea5d:	2d 5c ea 19 00       	sub    eax,0x19ea5c
  19ea62:	51                   	push   ecx
  19ea63:	50                   	push   eax
  19ea64:	e8 5b 02 00 00       	call   19ecc4 <road_hud_draw_speed>
  19ea69:	83 c4 08             	add    esp,0x8
  19ea6c:	61                   	popa
  19ea6d:	c3                   	ret

0019ea6e <road_hud_number>:
  19ea6e:	60                   	pusha
  19ea6f:	8b 44 24 24          	mov    eax,DWORD PTR [esp+0x24]
  19ea73:	8b 5c 24 28          	mov    ebx,DWORD PTR [esp+0x28]
  19ea77:	8b 7c 24 2c          	mov    edi,DWORD PTR [esp+0x2c]
  19ea7b:	e8 25 58 e7 ff       	call   142a5 <road_le_hud_number>
  19ea80:	61                   	popa
  19ea81:	c3                   	ret

0019ea82 <road_hud_glyph>:
  19ea82:	60                   	pusha
  19ea83:	8b 44 24 24          	mov    eax,DWORD PTR [esp+0x24]
  19ea87:	8b 68 08             	mov    ebp,DWORD PTR [eax+0x8]
  19ea8a:	8b 48 18             	mov    ecx,DWORD PTR [eax+0x18]
  19ea8d:	8b 40 1c             	mov    eax,DWORD PTR [eax+0x1c]
  19ea90:	8b 74 24 28          	mov    esi,DWORD PTR [esp+0x28]
  19ea94:	8b 5c 24 2c          	mov    ebx,DWORD PTR [esp+0x2c]
  19ea98:	8b 7c 24 30          	mov    edi,DWORD PTR [esp+0x30]
  19ea9c:	8b 54 24 34          	mov    edx,DWORD PTR [esp+0x34]
  19eaa0:	ff d3                	call   ebx
  19eaa2:	8b 44 24 24          	mov    eax,DWORD PTR [esp+0x24]
  19eaa6:	89 38                	mov    DWORD PTR [eax],edi
  19eaa8:	89 70 04             	mov    DWORD PTR [eax+0x4],esi
  19eaab:	89 68 08             	mov    DWORD PTR [eax+0x8],ebp
  19eaae:	89 48 18             	mov    DWORD PTR [eax+0x18],ecx
  19eab1:	61                   	popa
  19eab2:	c3                   	ret

0019eab3 <draw_clock>:
  19eab3:	55                   	push   ebp
  19eab4:	89 e5                	mov    ebp,esp
  19eab6:	57                   	push   edi
  19eab7:	56                   	push   esi
  19eab8:	53                   	push   ebx
  19eab9:	83 ec 08             	sub    esp,0x8
  19eabc:	89 c7                	mov    edi,eax
  19eabe:	89 d6                	mov    esi,edx
  19eac0:	69 d9 40 01 00 00    	imul   ebx,ecx,0x140
  19eac6:	8d 4c 1a 04          	lea    ecx,[edx+ebx*1+0x4]
  19eaca:	51                   	push   ecx
  19eacb:	89 4d ec             	mov    DWORD PTR [ebp-0x14],ecx
  19eace:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19ead1:	01 f8                	add    eax,edi
  19ead3:	50                   	push   eax
  19ead4:	e8 52 fe ff ff       	call   19e92b <road_hud_text>
  19ead9:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19eadc:	8b 04 07             	mov    eax,DWORD PTR [edi+eax*1]
  19eadf:	b9 46 00 00 00       	mov    ecx,0x46
  19eae4:	99                   	cdq
  19eae5:	f7 f9                	idiv   ecx
  19eae7:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19eaea:	8d 44 1e 34          	lea    eax,[esi+ebx*1+0x34]
  19eaee:	50                   	push   eax
  19eaef:	6a 02                	push   0x2
  19eaf1:	69 fa b6 6d 01 00    	imul   edi,edx,0x16db6
  19eaf7:	c1 ef 10             	shr    edi,0x10
  19eafa:	57                   	push   edi
  19eafb:	e8 6e ff ff ff       	call   19ea6e <road_hud_number>
  19eb00:	bf 3c 00 00 00       	mov    edi,0x3c
  19eb05:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19eb08:	99                   	cdq
  19eb09:	f7 ff                	idiv   edi
  19eb0b:	89 c7                	mov    edi,eax
  19eb0d:	8d 44 1e 1c          	lea    eax,[esi+ebx*1+0x1c]
  19eb11:	50                   	push   eax
  19eb12:	6a 02                	push   0x2
  19eb14:	52                   	push   edx
  19eb15:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19eb18:	e8 51 ff ff ff       	call   19ea6e <road_hud_number>
  19eb1d:	83 c4 20             	add    esp,0x20
  19eb20:	8b 4d ec             	mov    ecx,DWORD PTR [ebp-0x14]
  19eb23:	51                   	push   ecx
  19eb24:	6a 02                	push   0x2
  19eb26:	57                   	push   edi
  19eb27:	e8 42 ff ff ff       	call   19ea6e <road_hud_number>
  19eb2c:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19eb2f:	89 78 1c             	mov    DWORD PTR [eax+0x1c],edi
  19eb32:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19eb35:	89 50 14             	mov    DWORD PTR [eax+0x14],edx
  19eb38:	c7 40 10 3c 00 00 00 	mov    DWORD PTR [eax+0x10],0x3c
  19eb3f:	83 c4 0c             	add    esp,0xc
  19eb42:	8d 65 f4             	lea    esp,[ebp-0xc]
  19eb45:	5b                   	pop    ebx
  19eb46:	5e                   	pop    esi
  19eb47:	5f                   	pop    edi
  19eb48:	5d                   	pop    ebp
  19eb49:	c3                   	ret

0019eb4a <road_hud_draw_rank>:
  19eb4a:	55                   	push   ebp
  19eb4b:	89 e5                	mov    ebp,esp
  19eb4d:	57                   	push   edi
  19eb4e:	56                   	push   esi
  19eb4f:	53                   	push   ebx
  19eb50:	83 ec 08             	sub    esp,0x8
  19eb53:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19eb56:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  19eb59:	8b 83 d8 84 06 00    	mov    eax,DWORD PTR [ebx+0x684d8]
  19eb5f:	0f b7 00             	movzx  eax,WORD PTR [eax]
  19eb62:	c1 e0 02             	shl    eax,0x2
  19eb65:	89 83 b8 a0 04 00    	mov    DWORD PTR [ebx+0x4a0b8],eax
  19eb6b:	8b b3 65 06 00 00    	mov    esi,DWORD PTR [ebx+0x665]
  19eb71:	8d 83 38 b9 01 00    	lea    eax,[ebx+0x1b938]
  19eb77:	89 83 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],eax
  19eb7d:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19eb80:	c7 83 8d 43 01 00 20 	mov    DWORD PTR [ebx+0x1438d],0x20
  19eb87:	00 00 00
  19eb8a:	c7 83 91 43 01 00 16 	mov    DWORD PTR [ebx+0x14391],0x16
  19eb91:	00 00 00
  19eb94:	8d 96 8d 08 00 00    	lea    edx,[esi+0x88d]
  19eb9a:	52                   	push   edx
  19eb9b:	6a 01                	push   0x1
  19eb9d:	0f b7 8b 6c 80 06 00 	movzx  ecx,WORD PTR [ebx+0x6806c]
  19eba4:	51                   	push   ecx
  19eba5:	89 4d f0             	mov    DWORD PTR [ebp-0x10],ecx
  19eba8:	e8 c1 fe ff ff       	call   19ea6e <road_hud_number>
  19ebad:	0f b6 93 c0 a0 04 00 	movzx  edx,BYTE PTR [ebx+0x4a0c0]
  19ebb4:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19ebb7:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19ebba:	89 4f 1c             	mov    DWORD PTR [edi+0x1c],ecx
  19ebbd:	68 20 01 00 00       	push   0x120
  19ebc2:	8d 8e 50 04 00 00    	lea    ecx,[esi+0x450]
  19ebc8:	51                   	push   ecx
  19ebc9:	8b 4c d0 04          	mov    ecx,DWORD PTR [eax+edx*8+0x4]
  19ebcd:	8d 8c 08 b0 00 00 00 	lea    ecx,[eax+ecx*1+0xb0]
  19ebd4:	51                   	push   ecx
  19ebd5:	8b 14 d0             	mov    edx,DWORD PTR [eax+edx*8]
  19ebd8:	8d 84 10 b0 00 00 00 	lea    eax,[eax+edx*1+0xb0]
  19ebdf:	50                   	push   eax
  19ebe0:	57                   	push   edi
  19ebe1:	e8 9c fe ff ff       	call   19ea82 <road_hud_glyph>
  19ebe6:	8d 83 28 46 01 00    	lea    eax,[ebx+0x14628]
  19ebec:	89 83 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],eax
  19ebf2:	c7 83 8d 43 01 00 08 	mov    DWORD PTR [ebx+0x1438d],0x8
  19ebf9:	00 00 00
  19ebfc:	c7 83 91 43 01 00 63 	mov    DWORD PTR [ebx+0x14391],0x63
  19ec03:	00 00 00
  19ec06:	83 c4 20             	add    esp,0x20
  19ec09:	8d 86 84 07 00 00    	lea    eax,[esi+0x784]
  19ec0f:	50                   	push   eax
  19ec10:	8d 83 8e 99 04 00    	lea    eax,[ebx+0x4998e]
  19ec16:	50                   	push   eax
  19ec17:	e8 0f fd ff ff       	call   19e92b <road_hud_text>
  19ec1c:	57                   	push   edi
  19ec1d:	68 6e 80 06 00       	push   0x6806e
  19ec22:	68 d7 99 04 00       	push   0x499d7
  19ec27:	b9 10 00 00 00       	mov    ecx,0x10
  19ec2c:	89 f2                	mov    edx,esi
  19ec2e:	89 d8                	mov    eax,ebx
  19ec30:	e8 7e fe ff ff       	call   19eab3 <draw_clock>
  19ec35:	8d 86 44 1f 00 00    	lea    eax,[esi+0x1f44]
  19ec3b:	50                   	push   eax
  19ec3c:	8d 83 fe 9a 04 00    	lea    eax,[ebx+0x49afe]
  19ec42:	50                   	push   eax
  19ec43:	e8 e3 fc ff ff       	call   19e92b <road_hud_text>
  19ec48:	57                   	push   edi
  19ec49:	68 72 80 06 00       	push   0x68072
  19ec4e:	68 49 9b 04 00       	push   0x49b49
  19ec53:	b9 22 00 00 00       	mov    ecx,0x22
  19ec58:	89 f2                	mov    edx,esi
  19ec5a:	89 d8                	mov    eax,ebx
  19ec5c:	e8 52 fe ff ff       	call   19eab3 <draw_clock>
  19ec61:	83 c4 28             	add    esp,0x28
  19ec64:	8d 86 c4 35 00 00    	lea    eax,[esi+0x35c4]
  19ec6a:	50                   	push   eax
  19ec6b:	8d 83 70 9c 04 00    	lea    eax,[ebx+0x49c70]
  19ec71:	50                   	push   eax
  19ec72:	e8 b4 fc ff ff       	call   19e92b <road_hud_text>
  19ec77:	8b 83 c5 9d 04 00    	mov    eax,DWORD PTR [ebx+0x49dc5]
  19ec7d:	5a                   	pop    edx
  19ec7e:	59                   	pop    ecx
  19ec7f:	85 c0                	test   eax,eax
  19ec81:	7f 1e                	jg     19eca1 <road_hud_draw_rank+0x157>
  19ec83:	57                   	push   edi
  19ec84:	68 76 80 06 00       	push   0x68076
  19ec89:	68 dd 9c 04 00       	push   0x49cdd
  19ec8e:	b9 34 00 00 00       	mov    ecx,0x34
  19ec93:	89 f2                	mov    edx,esi
  19ec95:	89 d8                	mov    eax,ebx
  19ec97:	e8 17 fe ff ff       	call   19eab3 <draw_clock>
  19ec9c:	83 c4 0c             	add    esp,0xc
  19ec9f:	eb 1b                	jmp    19ecbc <road_hud_draw_rank+0x172>
  19eca1:	8b 93 00 42 01 00    	mov    edx,DWORD PTR [ebx+0x14200]
  19eca7:	29 d0                	sub    eax,edx
  19eca9:	89 83 c5 9d 04 00    	mov    DWORD PTR [ebx+0x49dc5],eax
  19ecaf:	89 57 1c             	mov    DWORD PTR [edi+0x1c],edx
  19ecb2:	66 83 bb 13 bc 05 00 	cmp    WORD PTR [ebx+0x5bc13],0xfffd
  19ecb9:	fd
  19ecba:	7d c7                	jge    19ec83 <road_hud_draw_rank+0x139>
  19ecbc:	8d 65 f4             	lea    esp,[ebp-0xc]
  19ecbf:	5b                   	pop    ebx
  19ecc0:	5e                   	pop    esi
  19ecc1:	5f                   	pop    edi
  19ecc2:	5d                   	pop    ebp
  19ecc3:	c3                   	ret

0019ecc4 <road_hud_draw_speed>:
  19ecc4:	55                   	push   ebp
  19ecc5:	89 e5                	mov    ebp,esp
  19ecc7:	57                   	push   edi
  19ecc8:	56                   	push   esi
  19ecc9:	53                   	push   ebx
  19ecca:	83 ec 14             	sub    esp,0x14
  19eccd:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19ecd0:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
  19ecd3:	8b 83 65 06 00 00    	mov    eax,DWORD PTR [ebx+0x665]
  19ecd9:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19ecdc:	8d 83 74 aa 01 00    	lea    eax,[ebx+0x1aa74]
  19ece2:	89 83 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],eax
  19ece8:	c7 83 8d 43 01 00 10 	mov    DWORD PTR [ebx+0x1438d],0x10
  19ecef:	00 00 00
  19ecf2:	c7 83 91 43 01 00 0b 	mov    DWORD PTR [ebx+0x14391],0xb
  19ecf9:	00 00 00
  19ecfc:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19ecff:	05 f8 dc 00 00       	add    eax,0xdcf8
  19ed04:	50                   	push   eax
  19ed05:	6a 03                	push   0x3
  19ed07:	ff b3 68 80 06 00    	push   DWORD PTR [ebx+0x68068]
  19ed0d:	e8 5c fd ff ff       	call   19ea6e <road_hud_number>
  19ed12:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19ed15:	8d b8 2a dd 00 00    	lea    edi,[eax+0xdd2a]
  19ed1b:	57                   	push   edi
  19ed1c:	8d 83 be a0 04 00    	lea    eax,[ebx+0x4a0be]
  19ed22:	50                   	push   eax
  19ed23:	e8 03 fc ff ff       	call   19e92b <road_hud_text>
  19ed28:	89 3e                	mov    DWORD PTR [esi],edi
  19ed2a:	8d 83 28 46 01 00    	lea    eax,[ebx+0x14628]
  19ed30:	89 83 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],eax
  19ed36:	c7 83 8d 43 01 00 08 	mov    DWORD PTR [ebx+0x1438d],0x8
  19ed3d:	00 00 00
  19ed40:	c7 83 91 43 01 00 63 	mov    DWORD PTR [ebx+0x14391],0x63
  19ed47:	00 00 00
  19ed4a:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19ed4d:	05 48 e2 00 00       	add    eax,0xe248
  19ed52:	50                   	push   eax
  19ed53:	8d 83 6d 9f 04 00    	lea    eax,[ebx+0x49f6d]
  19ed59:	50                   	push   eax
  19ed5a:	e8 cc fb ff ff       	call   19e92b <road_hud_text>
  19ed5f:	8b 83 9c 49 02 00    	mov    eax,DWORD PTR [ebx+0x2499c]
  19ed65:	f7 d0                	not    eax
  19ed67:	89 46 1c             	mov    DWORD PTR [esi+0x1c],eax
  19ed6a:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19ed6d:	8d 91 2c e1 00 00    	lea    edx,[ecx+0xe12c]
  19ed73:	52                   	push   edx
  19ed74:	6a 01                	push   0x1
  19ed76:	50                   	push   eax
  19ed77:	e8 f2 fc ff ff       	call   19ea6e <road_hud_number>
  19ed7c:	8d 83 98 f6 04 00    	lea    eax,[ebx+0x4f698]
  19ed82:	83 c4 28             	add    esp,0x28
  19ed85:	ba 08 00 00 00       	mov    edx,0x8
  19ed8a:	f6 80 cc 00 00 00 02 	test   BYTE PTR [eax+0xcc],0x2
  19ed91:	74 14                	je     19eda7 <road_hud_draw_speed+0xe3>
  19ed93:	83 b8 e4 00 00 00 ff 	cmp    DWORD PTR [eax+0xe4],0xffffffff
  19ed9a:	74 0b                	je     19eda7 <road_hud_draw_speed+0xe3>
  19ed9c:	89 46 04             	mov    DWORD PTR [esi+0x4],eax
  19ed9f:	89 56 18             	mov    DWORD PTR [esi+0x18],edx
  19eda2:	e9 f8 00 00 00       	jmp    19ee9f <road_hud_draw_speed+0x1db>
  19eda7:	05 48 01 00 00       	add    eax,0x148
  19edac:	4a                   	dec    edx
  19edad:	75 db                	jne    19ed8a <road_hud_draw_speed+0xc6>
  19edaf:	0f b7 83 6c 80 06 00 	movzx  eax,WORD PTR [ebx+0x6806c]
  19edb6:	31 d2                	xor    edx,edx
  19edb8:	89 56 18             	mov    DWORD PTR [esi+0x18],edx
  19edbb:	83 f8 07             	cmp    eax,0x7
  19edbe:	0f 87 db 00 00 00    	ja     19ee9f <road_hud_draw_speed+0x1db>
  19edc4:	8b bc c3 68 c3 05 00 	mov    edi,DWORD PTR [ebx+eax*8+0x5c368]
  19edcb:	89 7d ec             	mov    DWORD PTR [ebp-0x14],edi
  19edce:	89 7e 08             	mov    DWORD PTR [esi+0x8],edi
  19edd1:	8d bc c3 6c c3 05 00 	lea    edi,[ebx+eax*8+0x5c36c]
  19edd8:	8d 83 a4 c3 05 00    	lea    eax,[ebx+0x5c3a4]
  19edde:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19ede1:	89 7e 04             	mov    DWORD PTR [esi+0x4],edi
  19ede4:	3b 7d e8             	cmp    edi,DWORD PTR [ebp-0x18]
  19ede7:	0f 84 b2 00 00 00    	je     19ee9f <road_hud_draw_speed+0x1db>
  19eded:	8b 47 04             	mov    eax,DWORD PTR [edi+0x4]
  19edf0:	8d 90 80 00 00 00    	lea    edx,[eax+0x80]
  19edf6:	39 55 ec             	cmp    DWORD PTR [ebp-0x14],edx
  19edf9:	7e 08                	jle    19ee03 <road_hud_draw_speed+0x13f>
  19edfb:	89 56 10             	mov    DWORD PTR [esi+0x10],edx
  19edfe:	e9 9c 00 00 00       	jmp    19ee9f <road_hud_draw_speed+0x1db>
  19ee03:	83 c0 0a             	add    eax,0xa
  19ee06:	39 45 ec             	cmp    DWORD PTR [ebp-0x14],eax
  19ee09:	7d 08                	jge    19ee13 <road_hud_draw_speed+0x14f>
  19ee0b:	89 46 10             	mov    DWORD PTR [esi+0x10],eax
  19ee0e:	e9 84 00 00 00       	jmp    19ee97 <road_hud_draw_speed+0x1d3>
  19ee13:	66 83 bb 11 bc 05 00 	cmp    WORD PTR [ebx+0x5bc11],0x0
  19ee1a:	00
  19ee1b:	78 ee                	js     19ee0b <road_hud_draw_speed+0x147>
  19ee1d:	8b 17                	mov    edx,DWORD PTR [edi]
  19ee1f:	89 56 10             	mov    DWORD PTR [esi+0x10],edx
  19ee22:	8b 8b f4 0f 03 00    	mov    ecx,DWORD PTR [ebx+0x30ff4]
  19ee28:	8b 42 44             	mov    eax,DWORD PTR [edx+0x44]
  19ee2b:	8d 84 01 8c 00 00 00 	lea    eax,[ecx+eax*1+0x8c]
  19ee32:	3d 18 01 00 00       	cmp    eax,0x118
  19ee37:	7e 07                	jle    19ee40 <road_hud_draw_speed+0x17c>
  19ee39:	b8 18 01 00 00       	mov    eax,0x118
  19ee3e:	eb 09                	jmp    19ee49 <road_hud_draw_speed+0x185>
  19ee40:	89 c1                	mov    ecx,eax
  19ee42:	f7 d1                	not    ecx
  19ee44:	c1 f9 1f             	sar    ecx,0x1f
  19ee47:	21 c8                	and    eax,ecx
  19ee49:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
  19ee4c:	8d 84 01 80 e3 00 00 	lea    eax,[ecx+eax*1+0xe380]
  19ee53:	50                   	push   eax
  19ee54:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19ee57:	0f b7 92 b6 00 00 00 	movzx  edx,WORD PTR [edx+0xb6]
  19ee5e:	6b d2 06             	imul   edx,edx,0x6
  19ee61:	8d 94 13 f1 70 04 00 	lea    edx,[ebx+edx*1+0x470f1]
  19ee68:	52                   	push   edx
  19ee69:	e8 bd fa ff ff       	call   19e92b <road_hud_text>
  19ee6e:	8b 45 e4             	mov    eax,DWORD PTR [ebp-0x1c]
  19ee71:	05 0c 0a 00 00       	add    eax,0xa0c
  19ee76:	8d 93 ee 70 04 00    	lea    edx,[ebx+0x470ee]
  19ee7c:	50                   	push   eax
  19ee7d:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19ee80:	52                   	push   edx
  19ee81:	89 55 e4             	mov    DWORD PTR [ebp-0x1c],edx
  19ee84:	e8 a2 fa ff ff       	call   19e92b <road_hud_text>
  19ee89:	8b 55 e4             	mov    edx,DWORD PTR [ebp-0x1c]
  19ee8c:	89 56 1c             	mov    DWORD PTR [esi+0x1c],edx
  19ee8f:	8b 45 e0             	mov    eax,DWORD PTR [ebp-0x20]
  19ee92:	89 06                	mov    DWORD PTR [esi],eax
  19ee94:	83 c4 10             	add    esp,0x10
  19ee97:	83 c7 08             	add    edi,0x8
  19ee9a:	e9 42 ff ff ff       	jmp    19ede1 <road_hud_draw_speed+0x11d>
  19ee9f:	8d 65 f4             	lea    esp,[ebp-0xc]
  19eea2:	5b                   	pop    ebx
  19eea3:	5e                   	pop    esi
  19eea4:	5f                   	pop    edi
  19eea5:	5d                   	pop    ebp
  19eea6:	c3                   	ret
