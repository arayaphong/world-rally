
build/road/phase-1-3-9/timers-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019cc40 <road_timers_speed_abi>:
  19cc40:	60                   	pusha
  19cc41:	89 e1                	mov    ecx,esp
  19cc43:	e8 00 00 00 00       	call   19cc48 <road_timers_speed_abi+0x8>
  19cc48:	58                   	pop    eax
  19cc49:	2d 48 cc 19 00       	sub    eax,0x19cc48
  19cc4e:	51                   	push   ecx
  19cc4f:	50                   	push   eax
  19cc50:	56                   	push   esi
  19cc51:	e8 6e 00 00 00       	call   19ccc4 <road_timers_before_speed>
  19cc56:	83 c4 0c             	add    esp,0xc
  19cc59:	61                   	popa
  19cc5a:	e9 18 45 eb ff       	jmp    51177 <road_timers_speed_resume>

0019cc5f <road_timers_flags_abi>:
  19cc5f:	60                   	pusha
  19cc60:	55                   	push   ebp
  19cc61:	56                   	push   esi
  19cc62:	e8 01 01 00 00       	call   19cd68 <road_timers_store_flags>
  19cc67:	83 c4 08             	add    esp,0x8
  19cc6a:	61                   	popa
  19cc6b:	e9 82 51 eb ff       	jmp    51df2 <road_timers_flags_resume>

0019cc70 <road_timers_icon_abi>:
  19cc70:	60                   	pusha
  19cc71:	89 e1                	mov    ecx,esp
  19cc73:	e8 00 00 00 00       	call   19cc78 <road_timers_icon_abi+0x8>
  19cc78:	58                   	pop    eax
  19cc79:	2d 78 cc 19 00       	sub    eax,0x19cc78
  19cc7e:	51                   	push   ecx
  19cc7f:	50                   	push   eax
  19cc80:	56                   	push   esi
  19cc81:	e8 fd 00 00 00       	call   19cd83 <road_timers_icon>
  19cc86:	83 c4 0c             	add    esp,0xc
  19cc89:	61                   	popa
  19cc8a:	c3                   	ret

0019cc8b <road_timers_command_abi>:
  19cc8b:	60                   	pusha
  19cc8c:	89 e1                	mov    ecx,esp
  19cc8e:	e8 00 00 00 00       	call   19cc93 <road_timers_command_abi+0x8>
  19cc93:	58                   	pop    eax
  19cc94:	2d 93 cc 19 00       	sub    eax,0x19cc93
  19cc99:	51                   	push   ecx
  19cc9a:	50                   	push   eax
  19cc9b:	56                   	push   esi
  19cc9c:	e8 48 01 00 00       	call   19cde9 <road_timers_after_command>
  19cca1:	83 c4 0c             	add    esp,0xc
  19cca4:	61                   	popa
  19cca5:	c3                   	ret

0019cca6 <road_timers_target_abi>:
  19cca6:	60                   	pusha
  19cca7:	89 e1                	mov    ecx,esp
  19cca9:	e8 00 00 00 00       	call   19ccae <road_timers_target_abi+0x8>
  19ccae:	58                   	pop    eax
  19ccaf:	2d ae cc 19 00       	sub    eax,0x19ccae
  19ccb4:	51                   	push   ecx
  19ccb5:	50                   	push   eax
  19ccb6:	e8 67 02 00 00       	call   19cf22 <road_timers_expire_target>
  19ccbb:	83 c4 08             	add    esp,0x8
  19ccbe:	61                   	popa
  19ccbf:	e9 21 64 eb ff       	jmp    530e5 <road_timers_target_resume>

0019ccc4 <road_timers_before_speed>:
  19ccc4:	55                   	push   ebp
  19ccc5:	89 e5                	mov    ebp,esp
  19ccc7:	56                   	push   esi
  19ccc8:	53                   	push   ebx
  19ccc9:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19cccc:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19cccf:	8b 55 10             	mov    edx,DWORD PTR [ebp+0x10]
  19ccd2:	83 b8 de 93 05 00 00 	cmp    DWORD PTR [eax+0x593de],0x0
  19ccd9:	7f 67                	jg     19cd42 <road_timers_before_speed+0x7e>
  19ccdb:	8b 4a 08             	mov    ecx,DWORD PTR [edx+0x8]
  19ccde:	f7 d1                	not    ecx
  19cce0:	80 e1 03             	and    cl,0x3
  19cce3:	75 5d                	jne    19cd42 <road_timers_before_speed+0x7e>
  19cce5:	8b b0 00 42 01 00    	mov    esi,DWORD PTR [eax+0x14200]
  19cceb:	89 72 1c             	mov    DWORD PTR [edx+0x1c],esi
  19ccee:	8b 88 de 11 05 00    	mov    ecx,DWORD PTR [eax+0x511de]
  19ccf4:	85 c9                	test   ecx,ecx
  19ccf6:	7e 08                	jle    19cd00 <road_timers_before_speed+0x3c>
  19ccf8:	29 f1                	sub    ecx,esi
  19ccfa:	89 88 de 11 05 00    	mov    DWORD PTR [eax+0x511de],ecx
  19cd00:	8b 88 e2 11 05 00    	mov    ecx,DWORD PTR [eax+0x511e2]
  19cd06:	85 c9                	test   ecx,ecx
  19cd08:	7e 08                	jle    19cd12 <road_timers_before_speed+0x4e>
  19cd0a:	29 f1                	sub    ecx,esi
  19cd0c:	89 88 e2 11 05 00    	mov    DWORD PTR [eax+0x511e2],ecx
  19cd12:	8b b0 da 11 05 00    	mov    esi,DWORD PTR [eax+0x511da]
  19cd18:	81 fe ff ef 00 00    	cmp    esi,0xefff
  19cd1e:	7e 22                	jle    19cd42 <road_timers_before_speed+0x7e>
  19cd20:	8d 88 de 11 05 00    	lea    ecx,[eax+0x511de]
  19cd26:	81 fe 00 20 01 00    	cmp    esi,0x12000
  19cd2c:	7e 06                	jle    19cd34 <road_timers_before_speed+0x70>
  19cd2e:	8d 88 e2 11 05 00    	lea    ecx,[eax+0x511e2]
  19cd34:	c7 01 c8 00 00 00    	mov    DWORD PTR [ecx],0xc8
  19cd3a:	31 c9                	xor    ecx,ecx
  19cd3c:	89 88 da 11 05 00    	mov    DWORD PTR [eax+0x511da],ecx
  19cd42:	8b 42 08             	mov    eax,DWORD PTR [edx+0x8]
  19cd45:	a8 01                	test   al,0x1
  19cd47:	74 1b                	je     19cd64 <road_timers_before_speed+0xa0>
  19cd49:	83 bb e4 00 00 00 ff 	cmp    DWORD PTR [ebx+0xe4],0xffffffff
  19cd50:	74 12                	je     19cd64 <road_timers_before_speed+0xa0>
  19cd52:	81 a3 cc 00 00 00 ff 	and    DWORD PTR [ebx+0xcc],0xdfffffff
  19cd59:	ff ff df
  19cd5c:	25 ff ff ff df       	and    eax,0xdfffffff
  19cd61:	89 42 08             	mov    DWORD PTR [edx+0x8],eax
  19cd64:	5b                   	pop    ebx
  19cd65:	5e                   	pop    esi
  19cd66:	5d                   	pop    ebp
  19cd67:	c3                   	ret

0019cd68 <road_timers_store_flags>:
  19cd68:	55                   	push   ebp
  19cd69:	89 e5                	mov    ebp,esp
  19cd6b:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19cd6e:	81 a0 cc 00 00 00 ff 	and    DWORD PTR [eax+0xcc],0xf7f77fff
  19cd75:	7f f7 f7
  19cd78:	8b 55 0c             	mov    edx,DWORD PTR [ebp+0xc]
  19cd7b:	89 90 d0 00 00 00    	mov    DWORD PTR [eax+0xd0],edx
  19cd81:	5d                   	pop    ebp
  19cd82:	c3                   	ret

0019cd83 <road_timers_icon>:
  19cd83:	55                   	push   ebp
  19cd84:	89 e5                	mov    ebp,esp
  19cd86:	57                   	push   edi
  19cd87:	56                   	push   esi
  19cd88:	53                   	push   ebx
  19cd89:	8b 75 08             	mov    esi,DWORD PTR [ebp+0x8]
  19cd8c:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
  19cd8f:	8b 7d 10             	mov    edi,DWORD PTR [ebp+0x10]
  19cd92:	8b 86 14 01 00 00    	mov    eax,DWORD PTR [esi+0x114]
  19cd98:	8d 50 09             	lea    edx,[eax+0x9]
  19cd9b:	8b 86 0c 01 00 00    	mov    eax,DWORD PTR [esi+0x10c]
  19cda1:	85 c0                	test   eax,eax
  19cda3:	7e 36                	jle    19cddb <road_timers_icon+0x58>
  19cda5:	2b 81 00 42 01 00    	sub    eax,DWORD PTR [ecx+0x14200]
  19cdab:	89 86 0c 01 00 00    	mov    DWORD PTR [esi+0x10c],eax
  19cdb1:	8b 46 44             	mov    eax,DWORD PTR [esi+0x44]
  19cdb4:	0b 46 48             	or     eax,DWORD PTR [esi+0x48]
  19cdb7:	33 46 24             	xor    eax,DWORD PTR [esi+0x24]
  19cdba:	03 46 28             	add    eax,DWORD PTR [esi+0x28]
  19cdbd:	2b 46 60             	sub    eax,DWORD PTR [esi+0x60]
  19cdc0:	0f af 81 5c 80 06 00 	imul   eax,DWORD PTR [ecx+0x6805c]
  19cdc7:	89 c6                	mov    esi,eax
  19cdc9:	c1 ee 08             	shr    esi,0x8
  19cdcc:	01 c6                	add    esi,eax
  19cdce:	83 e6 07             	and    esi,0x7
  19cdd1:	89 f3                	mov    ebx,esi
  19cdd3:	88 da                	mov    dl,bl
  19cdd5:	80 c2 08             	add    dl,0x8
  19cdd8:	89 47 10             	mov    DWORD PTR [edi+0x10],eax
  19cddb:	88 91 c0 a0 04 00    	mov    BYTE PTR [ecx+0x4a0c0],dl
  19cde1:	89 57 1c             	mov    DWORD PTR [edi+0x1c],edx
  19cde4:	5b                   	pop    ebx
  19cde5:	5e                   	pop    esi
  19cde6:	5f                   	pop    edi
  19cde7:	5d                   	pop    ebp
  19cde8:	c3                   	ret

0019cde9 <road_timers_after_command>:
  19cde9:	55                   	push   ebp
  19cdea:	89 e5                	mov    ebp,esp
  19cdec:	57                   	push   edi
  19cded:	56                   	push   esi
  19cdee:	53                   	push   ebx
  19cdef:	83 ec 10             	sub    esp,0x10
  19cdf2:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  19cdf5:	8b 7d 10             	mov    edi,DWORD PTR [ebp+0x10]
  19cdf8:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19cdfb:	8b 98 00 42 01 00    	mov    ebx,DWORD PTR [eax+0x14200]
  19ce01:	0f b7 90 ca 29 05 00 	movzx  edx,WORD PTR [eax+0x529ca]
  19ce08:	85 d2                	test   edx,edx
  19ce0a:	74 6f                	je     19ce7b <road_timers_after_command+0x92>
  19ce0c:	8d 14 d0             	lea    edx,[eax+edx*8]
  19ce0f:	89 55 e4             	mov    DWORD PTR [ebp-0x1c],edx
  19ce12:	8b 90 cc 29 05 00    	mov    edx,DWORD PTR [eax+0x529cc]
  19ce18:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
  19ce1b:	8b b0 d0 29 05 00    	mov    esi,DWORD PTR [eax+0x529d0]
  19ce21:	89 75 f0             	mov    DWORD PTR [ebp-0x10],esi
  19ce24:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  19ce27:	0f af f3             	imul   esi,ebx
  19ce2a:	89 75 e8             	mov    DWORD PTR [ebp-0x18],esi
  19ce2d:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
  19ce30:	8b 75 e8             	mov    esi,DWORD PTR [ebp-0x18]
  19ce33:	66 03 72 02          	add    si,WORD PTR [edx+0x2]
  19ce37:	66 89 72 02          	mov    WORD PTR [edx+0x2],si
  19ce3b:	66 81 fe 71 fe       	cmp    si,0xfe71
  19ce40:	7d 08                	jge    19ce4a <road_timers_after_command+0x61>
  19ce42:	83 7d f0 00          	cmp    DWORD PTR [ebp-0x10],0x0
  19ce46:	7f 1a                	jg     19ce62 <road_timers_after_command+0x79>
  19ce48:	eb 0d                	jmp    19ce57 <road_timers_after_command+0x6e>
  19ce4a:	83 7d f0 00          	cmp    DWORD PTR [ebp-0x10],0x0
  19ce4e:	78 12                	js     19ce62 <road_timers_after_command+0x79>
  19ce50:	66 81 fe af 04       	cmp    si,0x4af
  19ce55:	7e 0b                	jle    19ce62 <road_timers_after_command+0x79>
  19ce57:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19ce5a:	f7 da                	neg    edx
  19ce5c:	89 90 d0 29 05 00    	mov    DWORD PTR [eax+0x529d0],edx
  19ce62:	83 c0 08             	add    eax,0x8
  19ce65:	39 45 e4             	cmp    DWORD PTR [ebp-0x1c],eax
  19ce68:	75 a8                	jne    19ce12 <road_timers_after_command+0x29>
  19ce6a:	8b 45 e8             	mov    eax,DWORD PTR [ebp-0x18]
  19ce6d:	89 47 1c             	mov    DWORD PTR [edi+0x1c],eax
  19ce70:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
  19ce73:	89 47 10             	mov    DWORD PTR [edi+0x10],eax
  19ce76:	31 c0                	xor    eax,eax
  19ce78:	89 47 18             	mov    DWORD PTR [edi+0x18],eax
  19ce7b:	8b 81 18 01 00 00    	mov    eax,DWORD PTR [ecx+0x118]
  19ce81:	66 85 c0             	test   ax,ax
  19ce84:	7e 0c                	jle    19ce92 <road_timers_after_command+0xa9>
  19ce86:	29 d8                	sub    eax,ebx
  19ce88:	66 89 81 18 01 00 00 	mov    WORD PTR [ecx+0x118],ax
  19ce8f:	89 5f 1c             	mov    DWORD PTR [edi+0x1c],ebx
  19ce92:	66 8b 81 1a 01 00 00 	mov    ax,WORD PTR [ecx+0x11a]
  19ce99:	66 85 c0             	test   ax,ax
  19ce9c:	7e 0c                	jle    19ceaa <road_timers_after_command+0xc1>
  19ce9e:	29 d8                	sub    eax,ebx
  19cea0:	66 89 81 1a 01 00 00 	mov    WORD PTR [ecx+0x11a],ax
  19cea7:	89 5f 1c             	mov    DWORD PTR [edi+0x1c],ebx
  19ceaa:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19cead:	66 83 b8 4e 29 05 00 	cmp    WORD PTR [eax+0x5294e],0x0
  19ceb4:	00
  19ceb5:	7e 42                	jle    19cef9 <road_timers_after_command+0x110>
  19ceb7:	8b 81 cc 00 00 00    	mov    eax,DWORD PTR [ecx+0xcc]
  19cebd:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  19cec0:	8d 81 68 09 fb ff    	lea    eax,[ecx-0x4f698]
  19cec6:	2b 45 0c             	sub    eax,DWORD PTR [ebp+0xc]
  19cec9:	be 48 01 00 00       	mov    esi,0x148
  19cece:	99                   	cdq
  19cecf:	f7 fe                	idiv   esi
  19ced1:	89 47 1c             	mov    DWORD PTR [edi+0x1c],eax
  19ced4:	c7 47 10 48 01 00 00 	mov    DWORD PTR [edi+0x10],0x148
  19cedb:	89 57 14             	mov    DWORD PTR [edi+0x14],edx
  19cede:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
  19cee1:	66 39 86 4c 29 05 00 	cmp    WORD PTR [esi+0x5294c],ax
  19cee8:	74 0f                	je     19cef9 <road_timers_after_command+0x110>
  19ceea:	8b 75 f0             	mov    esi,DWORD PTR [ebp-0x10]
  19ceed:	81 ce 00 00 00 08    	or     esi,0x8000000
  19cef3:	89 b1 cc 00 00 00    	mov    DWORD PTR [ecx+0xcc],esi
  19cef9:	8b 81 1c 01 00 00    	mov    eax,DWORD PTR [ecx+0x11c]
  19ceff:	66 85 c0             	test   ax,ax
  19cf02:	7e 0c                	jle    19cf10 <road_timers_after_command+0x127>
  19cf04:	29 d8                	sub    eax,ebx
  19cf06:	66 89 81 1c 01 00 00 	mov    WORD PTR [ecx+0x11c],ax
  19cf0d:	89 5f 1c             	mov    DWORD PTR [edi+0x1c],ebx
  19cf10:	81 a1 cc 00 00 00 ff 	and    DWORD PTR [ecx+0xcc],0xfffeffff
  19cf17:	ff fe ff
  19cf1a:	83 c4 10             	add    esp,0x10
  19cf1d:	5b                   	pop    ebx
  19cf1e:	5e                   	pop    esi
  19cf1f:	5f                   	pop    edi
  19cf20:	5d                   	pop    ebp
  19cf21:	c3                   	ret

0019cf22 <road_timers_expire_target>:
  19cf22:	55                   	push   ebp
  19cf23:	89 e5                	mov    ebp,esp
  19cf25:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
  19cf28:	66 83 b8 4c 29 05 00 	cmp    WORD PTR [eax+0x5294c],0xffff
  19cf2f:	ff
  19cf30:	74 2a                	je     19cf5c <road_timers_expire_target+0x3a>
  19cf32:	8b 88 00 42 01 00    	mov    ecx,DWORD PTR [eax+0x14200]
  19cf38:	66 8b 90 4e 29 05 00 	mov    dx,WORD PTR [eax+0x5294e]
  19cf3f:	29 ca                	sub    edx,ecx
  19cf41:	66 89 90 4e 29 05 00 	mov    WORD PTR [eax+0x5294e],dx
  19cf48:	66 85 d2             	test   dx,dx
  19cf4b:	7f 09                	jg     19cf56 <road_timers_expire_target+0x34>
  19cf4d:	66 c7 80 4c 29 05 00 	mov    WORD PTR [eax+0x5294c],0xffff
  19cf54:	ff ff
  19cf56:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19cf59:	89 48 1c             	mov    DWORD PTR [eax+0x1c],ecx
  19cf5c:	5d                   	pop    ebp
  19cf5d:	c3                   	ret
