
/home/arme/Projects/world-rally/build/road/phase-1-3-9/keyboard/verify/road-c-observed/payload.elf:     file format elf32-i386


Disassembly of section .text:

00199d20 <road_keyboard_abi>:
  199d20:	73 50                	jae    199d72 <road_keyboard_abi+0x52>
  199d22:	83 ec 10             	sub    esp,0x10
  199d25:	89 e2                	mov    edx,esp
  199d27:	e8 00 00 00 00       	call   199d2c <road_keyboard_abi+0xc>
  199d2c:	5b                   	pop    ebx
  199d2d:	81 eb 2c 9d 19 00    	sub    ebx,0x199d2c
  199d33:	52                   	push   edx
  199d34:	8d 8b 50 95 05 00    	lea    ecx,[ebx+0x59550]
  199d3a:	51                   	push   ecx
  199d3b:	8d 8e 1a 01 00 00    	lea    ecx,[esi+0x11a]
  199d41:	51                   	push   ecx
  199d42:	8d 8b e3 05 00 00    	lea    ecx,[ebx+0x5e3]
  199d48:	51                   	push   ecx
  199d49:	8d 8b 14 29 05 00    	lea    ecx,[ebx+0x52914]
  199d4f:	51                   	push   ecx
  199d50:	50                   	push   eax
  199d51:	e8 21 00 00 00       	call   199d77 <road_keyboard_read>
  199d56:	83 c4 18             	add    esp,0x18
  199d59:	8b 04 24             	mov    eax,DWORD PTR [esp]
  199d5c:	8b 4c 24 04          	mov    ecx,DWORD PTR [esp+0x4]
  199d60:	8b 54 24 08          	mov    edx,DWORD PTR [esp+0x8]
  199d64:	89 83 e4 9e 19 00    	mov    DWORD PTR [ebx+0x199ee4],eax
  199d6a:	8b 5c 24 0c          	mov    ebx,DWORD PTR [esp+0xc]
  199d6e:	8d 64 24 10          	lea    esp,[esp+0x10]
  199d72:	e9 3a 64 eb ff       	jmp    501b1 <road_resume_controls>

00199d77 <road_keyboard_read>:
  199d77:	55                   	push   ebp
  199d78:	89 e5                	mov    ebp,esp
  199d7a:	57                   	push   edi
  199d7b:	56                   	push   esi
  199d7c:	53                   	push   ebx
  199d7d:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  199d80:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  199d83:	8b 55 10             	mov    edx,DWORD PTR [ebp+0x10]
  199d86:	0f b6 19             	movzx  ebx,BYTE PTR [ecx]
  199d89:	80 3c 1a 00          	cmp    BYTE PTR [edx+ebx*1],0x0
  199d8d:	74 05                	je     199d94 <road_keyboard_read+0x1d>
  199d8f:	0d 00 00 00 20       	or     eax,0x20000000
  199d94:	0f b6 59 01          	movzx  ebx,BYTE PTR [ecx+0x1]
  199d98:	80 3c 1a 00          	cmp    BYTE PTR [edx+ebx*1],0x0
  199d9c:	74 05                	je     199da3 <road_keyboard_read+0x2c>
  199d9e:	0d 00 00 00 10       	or     eax,0x10000000
  199da3:	8b 5d 14             	mov    ebx,DWORD PTR [ebp+0x14]
  199da6:	66 83 3b 00          	cmp    WORD PTR [ebx],0x0
  199daa:	7f 0c                	jg     199db8 <road_keyboard_read+0x41>
  199dac:	bb 00 00 00 40       	mov    ebx,0x40000000
  199db1:	be 00 00 00 80       	mov    esi,0x80000000
  199db6:	eb 0a                	jmp    199dc2 <road_keyboard_read+0x4b>
  199db8:	bb 00 00 00 80       	mov    ebx,0x80000000
  199dbd:	be 00 00 00 40       	mov    esi,0x40000000
  199dc2:	0f b6 79 02          	movzx  edi,BYTE PTR [ecx+0x2]
  199dc6:	80 3c 3a 00          	cmp    BYTE PTR [edx+edi*1],0x0
  199dca:	74 02                	je     199dce <road_keyboard_read+0x57>
  199dcc:	09 f0                	or     eax,esi
  199dce:	0f b6 79 03          	movzx  edi,BYTE PTR [ecx+0x3]
  199dd2:	80 3c 3a 00          	cmp    BYTE PTR [edx+edi*1],0x0
  199dd6:	74 02                	je     199dda <road_keyboard_read+0x63>
  199dd8:	09 d8                	or     eax,ebx
  199dda:	0f b6 79 04          	movzx  edi,BYTE PTR [ecx+0x4]
  199dde:	80 3c 3a 00          	cmp    BYTE PTR [edx+edi*1],0x0
  199de2:	74 0e                	je     199df2 <road_keyboard_read+0x7b>
  199de4:	8b 7d 18             	mov    edi,DWORD PTR [ebp+0x18]
  199de7:	66 83 3f 00          	cmp    WORD PTR [edi],0x0
  199deb:	75 05                	jne    199df2 <road_keyboard_read+0x7b>
  199ded:	0d 00 00 00 08       	or     eax,0x8000000
  199df2:	0f b6 49 05          	movzx  ecx,BYTE PTR [ecx+0x5]
  199df6:	80 3c 0a 00          	cmp    BYTE PTR [edx+ecx*1],0x0
  199dfa:	74 05                	je     199e01 <road_keyboard_read+0x8a>
  199dfc:	0d 00 00 01 00       	or     eax,0x10000
  199e01:	8b 55 1c             	mov    edx,DWORD PTR [ebp+0x1c]
  199e04:	89 02                	mov    DWORD PTR [edx],eax
  199e06:	89 72 04             	mov    DWORD PTR [edx+0x4],esi
  199e09:	89 5a 08             	mov    DWORD PTR [edx+0x8],ebx
  199e0c:	89 4a 0c             	mov    DWORD PTR [edx+0xc],ecx
  199e0f:	5b                   	pop    ebx
  199e10:	5e                   	pop    esi
  199e11:	5f                   	pop    edi
  199e12:	5d                   	pop    ebp
  199e13:	c3                   	ret

00199e14 <road_observe_motion>:
  199e14:	9c                   	pushf
  199e15:	60                   	pusha
  199e16:	f6 86 cc 00 00 00 02 	test   BYTE PTR [esi+0xcc],0x2
  199e1d:	0f 84 b8 00 00 00    	je     199edb <road_observe_motion+0xc7>
  199e23:	e8 00 00 00 00       	call   199e28 <road_observe_motion+0x14>
  199e28:	5f                   	pop    edi
  199e29:	81 ef 28 9e 19 00    	sub    edi,0x199e28
  199e2f:	8b 87 e4 9e 19 00    	mov    eax,DWORD PTR [edi+0x199ee4]
  199e35:	25 00 00 01 f8       	and    eax,0xf8010000
  199e3a:	3b 87 e8 9e 19 00    	cmp    eax,DWORD PTR [edi+0x199ee8]
  199e40:	75 0d                	jne    199e4f <road_observe_motion+0x3b>
  199e42:	f6 87 3c 47 06 00 07 	test   BYTE PTR [edi+0x6473c],0x7
  199e49:	0f 85 8c 00 00 00    	jne    199edb <road_observe_motion+0xc7>
  199e4f:	89 87 e8 9e 19 00    	mov    DWORD PTR [edi+0x199ee8],eax
  199e55:	89 87 04 9f 19 00    	mov    DWORD PTR [edi+0x199f04],eax
  199e5b:	8b 87 3c 47 06 00    	mov    eax,DWORD PTR [edi+0x6473c]
  199e61:	89 87 00 9f 19 00    	mov    DWORD PTR [edi+0x199f00],eax
  199e67:	8b 46 2c             	mov    eax,DWORD PTR [esi+0x2c]
  199e6a:	89 87 08 9f 19 00    	mov    DWORD PTR [edi+0x199f08],eax
  199e70:	8b 46 44             	mov    eax,DWORD PTR [esi+0x44]
  199e73:	89 87 0c 9f 19 00    	mov    DWORD PTR [edi+0x199f0c],eax
  199e79:	8b 46 48             	mov    eax,DWORD PTR [esi+0x48]
  199e7c:	89 87 10 9f 19 00    	mov    DWORD PTR [edi+0x199f10],eax
  199e82:	8b 46 24             	mov    eax,DWORD PTR [esi+0x24]
  199e85:	89 87 14 9f 19 00    	mov    DWORD PTR [edi+0x199f14],eax
  199e8b:	66 8b 86 a2 00 00 00 	mov    ax,WORD PTR [esi+0xa2]
  199e92:	66 89 87 18 9f 19 00 	mov    WORD PTR [edi+0x199f18],ax
  199e99:	66 8b 86 1a 01 00 00 	mov    ax,WORD PTR [esi+0x11a]
  199ea0:	66 89 87 1a 9f 19 00 	mov    WORD PTR [edi+0x199f1a],ax
  199ea7:	8b 9f ec 9e 19 00    	mov    ebx,DWORD PTR [edi+0x199eec]
  199ead:	85 db                	test   ebx,ebx
  199eaf:	79 19                	jns    199eca <road_observe_motion+0xb6>
  199eb1:	8d 97 f0 9e 19 00    	lea    edx,[edi+0x199ef0]
  199eb7:	31 c9                	xor    ecx,ecx
  199eb9:	66 b8 00 3c          	mov    ax,0x3c00
  199ebd:	cd 21                	int    0x21
  199ebf:	72 1a                	jb     199edb <road_observe_motion+0xc7>
  199ec1:	0f b7 d8             	movzx  ebx,ax
  199ec4:	89 9f ec 9e 19 00    	mov    DWORD PTR [edi+0x199eec],ebx
  199eca:	8d 97 00 9f 19 00    	lea    edx,[edi+0x199f00]
  199ed0:	b9 1c 00 00 00       	mov    ecx,0x1c
  199ed5:	66 b8 00 40          	mov    ax,0x4000
  199ed9:	cd 21                	int    0x21
  199edb:	61                   	popa
  199edc:	9d                   	popf
  199edd:	81 c6 48 01 00 00    	add    esi,0x148
  199ee3:	c3                   	ret

00199ee4 <road_trace_mask>:
  199ee4:	00 00                	add    BYTE PTR [eax],al
	...

00199ee8 <last_mask>:
  199ee8:	ff                   	(bad)
  199ee9:	ff                   	(bad)
  199eea:	ff                   	(bad)
  199eeb:	ff                   	.byte 0xff

00199eec <trace_handle>:
  199eec:	ff                   	(bad)
  199eed:	ff                   	(bad)
  199eee:	ff                   	(bad)
  199eef:	ff                   	.byte 0xff

00199ef0 <trace_name>:
  199ef0:	43                   	inc    ebx
  199ef1:	3a 5c 52 4f          	cmp    bl,BYTE PTR [edx+edx*2+0x4f]
  199ef5:	41                   	inc    ecx
  199ef6:	44                   	inc    esp
  199ef7:	4b                   	dec    ebx
  199ef8:	45                   	inc    ebp
  199ef9:	59                   	pop    ecx
  199efa:	2e 42                	cs inc edx
  199efc:	49                   	dec    ecx
  199efd:	4e                   	dec    esi
  199efe:	00                   	.byte 0
  199eff:	90                   	nop

00199f00 <sample_tick>:
  199f00:	00 00                	add    BYTE PTR [eax],al
	...

00199f04 <sample_mask>:
  199f04:	00 00                	add    BYTE PTR [eax],al
	...

00199f08 <sample_speed>:
  199f08:	00 00                	add    BYTE PTR [eax],al
	...

00199f0c <sample_lateral>:
  199f0c:	00 00                	add    BYTE PTR [eax],al
	...

00199f10 <sample_lateral_frac>:
  199f10:	00 00                	add    BYTE PTR [eax],al
	...

00199f14 <sample_distance>:
  199f14:	00 00                	add    BYTE PTR [eax],al
	...

00199f18 <sample_lap>:
	...

00199f1a <sample_steering>:
	...
