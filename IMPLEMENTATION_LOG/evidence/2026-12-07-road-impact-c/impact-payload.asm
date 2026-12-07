
build/road/phase-1-3-9/impact-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019bdfc <road_impact_abi>:
  19bdfc:	60                   	pusha
  19bdfd:	e8 00 00 00 00       	call   19be02 <road_impact_abi+0x6>
  19be02:	58                   	pop    eax
  19be03:	2d 02 be 19 00       	sub    eax,0x19be02
  19be08:	50                   	push   eax
  19be09:	55                   	push   ebp
  19be0a:	56                   	push   esi
  19be0b:	e8 1c 01 00 00       	call   19bf2c <road_impact_update>
  19be10:	83 c4 0c             	add    esp,0xc
  19be13:	89 44 24 1c          	mov    DWORD PTR [esp+0x1c],eax
  19be17:	61                   	popa
  19be18:	e9 0d 5a eb ff       	jmp    5182a <road_impact_resume>

0019be1d <start_impact>:
  19be1d:	55                   	push   ebp
  19be1e:	89 e5                	mov    ebp,esp
  19be20:	57                   	push   edi
  19be21:	56                   	push   esi
  19be22:	53                   	push   ebx
  19be23:	83 ec 08             	sub    esp,0x8
  19be26:	89 c3                	mov    ebx,eax
  19be28:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19be2b:	89 4d ec             	mov    DWORD PTR [ebp-0x14],ecx
  19be2e:	8b 40 4c             	mov    eax,DWORD PTR [eax+0x4c]
  19be31:	0f ba e2 11          	bt     edx,0x11
  19be35:	73 27                	jae    19be5e <start_impact+0x41>
  19be37:	81 7d 08 00 00 40 00 	cmp    DWORD PTR [ebp+0x8],0x400000
  19be3e:	75 0d                	jne    19be4d <start_impact+0x30>
  19be40:	85 c0                	test   eax,eax
  19be42:	79 0d                	jns    19be51 <start_impact+0x34>
  19be44:	c7 43 4c 00 00 01 00 	mov    DWORD PTR [ebx+0x4c],0x10000
  19be4b:	eb 04                	jmp    19be51 <start_impact+0x34>
  19be4d:	85 c0                	test   eax,eax
  19be4f:	7f 04                	jg     19be55 <start_impact+0x38>
  19be51:	31 c0                	xor    eax,eax
  19be53:	eb 3b                	jmp    19be90 <start_impact+0x73>
  19be55:	c7 43 4c 00 00 ff ff 	mov    DWORD PTR [ebx+0x4c],0xffff0000
  19be5c:	eb f3                	jmp    19be51 <start_impact+0x34>
  19be5e:	8b 73 54             	mov    esi,DWORD PTR [ebx+0x54]
  19be61:	89 f2                	mov    edx,esi
  19be63:	c1 fa 1f             	sar    edx,0x1f
  19be66:	89 d1                	mov    ecx,edx
  19be68:	31 f1                	xor    ecx,esi
  19be6a:	29 d1                	sub    ecx,edx
  19be6c:	99                   	cdq
  19be6d:	31 d0                	xor    eax,edx
  19be6f:	29 d0                	sub    eax,edx
  19be71:	31 d2                	xor    edx,edx
  19be73:	f7 f1                	div    ecx
  19be75:	bf 10 00 00 00       	mov    edi,0x10
  19be7a:	01 c0                	add    eax,eax
  19be7c:	01 d2                	add    edx,edx
  19be7e:	39 ca                	cmp    edx,ecx
  19be80:	72 05                	jb     19be87 <start_impact+0x6a>
  19be82:	29 ca                	sub    edx,ecx
  19be84:	83 c8 01             	or     eax,0x1
  19be87:	4f                   	dec    edi
  19be88:	75 f0                	jne    19be7a <start_impact+0x5d>
  19be8a:	85 f6                	test   esi,esi
  19be8c:	79 02                	jns    19be90 <start_impact+0x73>
  19be8e:	f7 d8                	neg    eax
  19be90:	8d 90 33 c3 00 00    	lea    edx,[eax+0xc333]
  19be96:	83 bb 00 01 00 00 ff 	cmp    DWORD PTR [ebx+0x100],0xffffffff
  19be9d:	75 06                	jne    19bea5 <start_impact+0x88>
  19be9f:	8d 90 00 40 00 00    	lea    edx,[eax+0x4000]
  19bea5:	81 fa 00 80 01 00    	cmp    edx,0x18000
  19beab:	7e 05                	jle    19beb2 <start_impact+0x95>
  19bead:	ba 00 80 01 00       	mov    edx,0x18000
  19beb2:	b8 10 ff ff ff       	mov    eax,0xffffff10
  19beb7:	81 7d 08 00 00 40 00 	cmp    DWORD PTR [ebp+0x8],0x400000
  19bebe:	75 05                	jne    19bec5 <start_impact+0xa8>
  19bec0:	b8 f0 00 00 00       	mov    eax,0xf0
  19bec5:	0f af d0             	imul   edx,eax
  19bec8:	89 93 bc 00 00 00    	mov    DWORD PTR [ebx+0xbc],edx
  19bece:	31 c9                	xor    ecx,ecx
  19bed0:	89 8b c0 00 00 00    	mov    DWORD PTR [ebx+0xc0],ecx
  19bed6:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19bed9:	f7 d0                	not    eax
  19bedb:	23 83 cc 00 00 00    	and    eax,DWORD PTR [ebx+0xcc]
  19bee1:	89 83 cc 00 00 00    	mov    DWORD PTR [ebx+0xcc],eax
  19bee7:	66 83 bb 1c 01 00 00 	cmp    WORD PTR [ebx+0x11c],0x0
  19beee:	00
  19beef:	7e 07                	jle    19bef8 <start_impact+0xdb>
  19bef1:	0f ba 65 f0 0e       	bt     DWORD PTR [ebp-0x10],0xe
  19bef6:	72 18                	jb     19bf10 <start_impact+0xf3>
  19bef8:	8b 53 2c             	mov    edx,DWORD PTR [ebx+0x2c]
  19befb:	89 d1                	mov    ecx,edx
  19befd:	d1 f9                	sar    ecx,1
  19beff:	29 ca                	sub    edx,ecx
  19bf01:	89 53 2c             	mov    DWORD PTR [ebx+0x2c],edx
  19bf04:	8b 53 40             	mov    edx,DWORD PTR [ebx+0x40]
  19bf07:	89 d1                	mov    ecx,edx
  19bf09:	d1 f9                	sar    ecx,1
  19bf0b:	29 ca                	sub    edx,ecx
  19bf0d:	89 53 40             	mov    DWORD PTR [ebx+0x40],edx
  19bf10:	a8 02                	test   al,0x2
  19bf12:	74 11                	je     19bf25 <start_impact+0x108>
  19bf14:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19bf17:	05 ea 84 06 00       	add    eax,0x684ea
  19bf1c:	8b 7d ec             	mov    edi,DWORD PTR [ebp-0x14]
  19bf1f:	89 87 d8 84 06 00    	mov    DWORD PTR [edi+0x684d8],eax
  19bf25:	58                   	pop    eax
  19bf26:	5a                   	pop    edx
  19bf27:	5b                   	pop    ebx
  19bf28:	5e                   	pop    esi
  19bf29:	5f                   	pop    edi
  19bf2a:	5d                   	pop    ebp
  19bf2b:	c3                   	ret

0019bf2c <road_impact_update>:
  19bf2c:	55                   	push   ebp
  19bf2d:	89 e5                	mov    ebp,esp
  19bf2f:	57                   	push   edi
  19bf30:	56                   	push   esi
  19bf31:	53                   	push   ebx
  19bf32:	83 ec 14             	sub    esp,0x14
  19bf35:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19bf38:	8b 45 10             	mov    eax,DWORD PTR [ebp+0x10]
  19bf3b:	8b 80 00 42 01 00    	mov    eax,DWORD PTR [eax+0x14200]
  19bf41:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
  19bf44:	0f ba 65 0c 16       	bt     DWORD PTR [ebp+0xc],0x16
  19bf49:	73 13                	jae    19bf5e <road_impact_update+0x32>
  19bf4b:	68 00 00 40 00       	push   0x400000
  19bf50:	8b 4d 10             	mov    ecx,DWORD PTR [ebp+0x10]
  19bf53:	8b 55 0c             	mov    edx,DWORD PTR [ebp+0xc]
  19bf56:	89 d8                	mov    eax,ebx
  19bf58:	e8 c0 fe ff ff       	call   19be1d <start_impact>
  19bf5d:	5e                   	pop    esi
  19bf5e:	8b 83 bc 00 00 00    	mov    eax,DWORD PTR [ebx+0xbc]
  19bf64:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19bf67:	85 c0                	test   eax,eax
  19bf69:	0f 8e 90 00 00 00    	jle    19bfff <road_impact_update+0xd3>
  19bf6f:	31 d2                	xor    edx,edx
  19bf71:	89 93 08 01 00 00    	mov    DWORD PTR [ebx+0x108],edx
  19bf77:	66 c7 83 98 00 00 00 	mov    WORD PTR [ebx+0x98],0x0
  19bf7e:	00 00
  19bf80:	31 c9                	xor    ecx,ecx
  19bf82:	89 4b 74             	mov    DWORD PTR [ebx+0x74],ecx
  19bf85:	89 8b 8c 00 00 00    	mov    DWORD PTR [ebx+0x8c],ecx
  19bf8b:	2d 00 00 02 00       	sub    eax,0x20000
  19bf90:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19bf93:	8b bb c0 00 00 00    	mov    edi,DWORD PTR [ebx+0xc0]
  19bf99:	8b 73 48             	mov    esi,DWORD PTR [ebx+0x48]
  19bf9c:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
  19bf9f:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19bfa2:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19bfa5:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
  19bfa8:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19bfab:	29 f8                	sub    eax,edi
  19bfad:	b9 0a 00 00 00       	mov    ecx,0xa
  19bfb2:	99                   	cdq
  19bfb3:	f7 f9                	idiv   ecx
  19bfb5:	01 c7                	add    edi,eax
  19bfb7:	89 c2                	mov    edx,eax
  19bfb9:	c1 e2 10             	shl    edx,0x10
  19bfbc:	01 d6                	add    esi,edx
  19bfbe:	0f 92 c2             	setb   dl
  19bfc1:	0f b6 d2             	movzx  edx,dl
  19bfc4:	c1 f8 10             	sar    eax,0x10
  19bfc7:	80 c2 ff             	add    dl,0xff
  19bfca:	11 45 ec             	adc    DWORD PTR [ebp-0x14],eax
  19bfcd:	39 7d e4             	cmp    DWORD PTR [ebp-0x1c],edi
  19bfd0:	7f 19                	jg     19bfeb <road_impact_update+0xbf>
  19bfd2:	89 bb c0 00 00 00    	mov    DWORD PTR [ebx+0xc0],edi
  19bfd8:	89 73 48             	mov    DWORD PTR [ebx+0x48],esi
  19bfdb:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19bfde:	89 43 44             	mov    DWORD PTR [ebx+0x44],eax
  19bfe1:	31 c0                	xor    eax,eax
  19bfe3:	89 83 bc 00 00 00    	mov    DWORD PTR [ebx+0xbc],eax
  19bfe9:	eb 14                	jmp    19bfff <road_impact_update+0xd3>
  19bfeb:	ff 4d e0             	dec    DWORD PTR [ebp-0x20]
  19bfee:	75 b8                	jne    19bfa8 <road_impact_update+0x7c>
  19bff0:	89 bb c0 00 00 00    	mov    DWORD PTR [ebx+0xc0],edi
  19bff6:	89 73 48             	mov    DWORD PTR [ebx+0x48],esi
  19bff9:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19bffc:	89 43 44             	mov    DWORD PTR [ebx+0x44],eax
  19bfff:	0f ba 65 0c 15       	bt     DWORD PTR [ebp+0xc],0x15
  19c004:	73 13                	jae    19c019 <road_impact_update+0xed>
  19c006:	68 00 00 20 00       	push   0x200000
  19c00b:	8b 4d 10             	mov    ecx,DWORD PTR [ebp+0x10]
  19c00e:	8b 55 0c             	mov    edx,DWORD PTR [ebp+0xc]
  19c011:	89 d8                	mov    eax,ebx
  19c013:	e8 05 fe ff ff       	call   19be1d <start_impact>
  19c018:	58                   	pop    eax
  19c019:	8b 83 bc 00 00 00    	mov    eax,DWORD PTR [ebx+0xbc]
  19c01f:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19c022:	85 c0                	test   eax,eax
  19c024:	0f 89 8a 00 00 00    	jns    19c0b4 <road_impact_update+0x188>
  19c02a:	31 f6                	xor    esi,esi
  19c02c:	89 b3 08 01 00 00    	mov    DWORD PTR [ebx+0x108],esi
  19c032:	66 c7 83 98 00 00 00 	mov    WORD PTR [ebx+0x98],0x0
  19c039:	00 00
  19c03b:	31 ff                	xor    edi,edi
  19c03d:	89 7b 74             	mov    DWORD PTR [ebx+0x74],edi
  19c040:	89 bb 8c 00 00 00    	mov    DWORD PTR [ebx+0x8c],edi
  19c046:	05 00 00 02 00       	add    eax,0x20000
  19c04b:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
  19c04e:	8b bb c0 00 00 00    	mov    edi,DWORD PTR [ebx+0xc0]
  19c054:	8b 4b 48             	mov    ecx,DWORD PTR [ebx+0x48]
  19c057:	8b 43 44             	mov    eax,DWORD PTR [ebx+0x44]
  19c05a:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19c05d:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19c060:	29 f8                	sub    eax,edi
  19c062:	be 0a 00 00 00       	mov    esi,0xa
  19c067:	99                   	cdq
  19c068:	f7 fe                	idiv   esi
  19c06a:	01 c7                	add    edi,eax
  19c06c:	89 c2                	mov    edx,eax
  19c06e:	c1 e2 10             	shl    edx,0x10
  19c071:	01 d1                	add    ecx,edx
  19c073:	0f 92 c2             	setb   dl
  19c076:	0f b6 d2             	movzx  edx,dl
  19c079:	c1 f8 10             	sar    eax,0x10
  19c07c:	80 c2 ff             	add    dl,0xff
  19c07f:	11 45 f0             	adc    DWORD PTR [ebp-0x10],eax
  19c082:	39 7d e4             	cmp    DWORD PTR [ebp-0x1c],edi
  19c085:	7c 19                	jl     19c0a0 <road_impact_update+0x174>
  19c087:	89 bb c0 00 00 00    	mov    DWORD PTR [ebx+0xc0],edi
  19c08d:	89 4b 48             	mov    DWORD PTR [ebx+0x48],ecx
  19c090:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19c093:	89 43 44             	mov    DWORD PTR [ebx+0x44],eax
  19c096:	31 c9                	xor    ecx,ecx
  19c098:	89 8b bc 00 00 00    	mov    DWORD PTR [ebx+0xbc],ecx
  19c09e:	eb 14                	jmp    19c0b4 <road_impact_update+0x188>
  19c0a0:	ff 4d e8             	dec    DWORD PTR [ebp-0x18]
  19c0a3:	75 b8                	jne    19c05d <road_impact_update+0x131>
  19c0a5:	89 bb c0 00 00 00    	mov    DWORD PTR [ebx+0xc0],edi
  19c0ab:	89 4b 48             	mov    DWORD PTR [ebx+0x48],ecx
  19c0ae:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19c0b1:	89 43 44             	mov    DWORD PTR [ebx+0x44],eax
  19c0b4:	81 a3 cc 00 00 00 ff 	and    DWORD PTR [ebx+0xcc],0xff9dbfff
  19c0bb:	bf 9d ff
  19c0be:	c7 83 00 01 00 00 ff 	mov    DWORD PTR [ebx+0x100],0xffffffff
  19c0c5:	ff ff ff
  19c0c8:	8b 83 04 01 00 00    	mov    eax,DWORD PTR [ebx+0x104]
  19c0ce:	85 c0                	test   eax,eax
  19c0d0:	78 1e                	js     19c0f0 <road_impact_update+0x1c4>
  19c0d2:	3d 00 00 0a 00       	cmp    eax,0xa0000
  19c0d7:	76 05                	jbe    19c0de <road_impact_update+0x1b2>
  19c0d9:	b8 00 00 0a 00       	mov    eax,0xa0000
  19c0de:	89 43 2c             	mov    DWORD PTR [ebx+0x2c],eax
  19c0e1:	31 d2                	xor    edx,edx
  19c0e3:	89 53 40             	mov    DWORD PTR [ebx+0x40],edx
  19c0e6:	c7 83 04 01 00 00 ff 	mov    DWORD PTR [ebx+0x104],0xffffffff
  19c0ed:	ff ff ff
  19c0f0:	8d 65 f4             	lea    esp,[ebp-0xc]
  19c0f3:	5b                   	pop    ebx
  19c0f4:	5e                   	pop    esi
  19c0f5:	5f                   	pop    edi
  19c0f6:	5d                   	pop    ebp
  19c0f7:	c3                   	ret
