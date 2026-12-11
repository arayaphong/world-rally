
build/setup-menu-c/compiled-02/payload.elf:     file format elf32-i386


Disassembly of section .text:

00063af5 <setup_irq_abi>:
   63af5:	60                   	pusha
   63af6:	fc                   	cld
   63af7:	e8 00 00 00 00       	call   63afc <setup_irq_abi+0x7>
   63afc:	58                   	pop    eax
   63afd:	2d fc 3a 06 00       	sub    eax,0x63afc
   63b02:	50                   	push   eax
   63b03:	e8 d0 01 00 00       	call   63cd8 <setup_read_keyboard>
   63b08:	83 c4 04             	add    esp,0x4
   63b0b:	61                   	popa
   63b0c:	cf                   	iret

00063b0d <setup_draw_abi>:
   63b0d:	60                   	pusha
   63b0e:	fc                   	cld
   63b0f:	56                   	push   esi
   63b10:	e8 00 00 00 00       	call   63b15 <setup_draw_abi+0x8>
   63b15:	58                   	pop    eax
   63b16:	2d 15 3b 06 00       	sub    eax,0x63b15
   63b1b:	50                   	push   eax
   63b1c:	e8 84 03 00 00       	call   63ea5 <setup_draw_menu>
   63b21:	83 c4 08             	add    esp,0x8
   63b24:	61                   	popa
   63b25:	c3                   	ret

00063b26 <setup_keys_abi>:
   63b26:	60                   	pusha
   63b27:	fc                   	cld
   63b28:	56                   	push   esi
   63b29:	e8 00 00 00 00       	call   63b2e <setup_keys_abi+0x8>
   63b2e:	58                   	pop    eax
   63b2f:	2d 2e 3b 06 00       	sub    eax,0x63b2e
   63b34:	50                   	push   eax
   63b35:	e8 eb 01 00 00       	call   63d25 <setup_menu_keys>
   63b3a:	83 c4 08             	add    esp,0x8
   63b3d:	61                   	popa
   63b3e:	c3                   	ret

00063b3f <setup_cursor_abi>:
   63b3f:	60                   	pusha
   63b40:	fc                   	cld
   63b41:	e8 00 00 00 00       	call   63b46 <setup_cursor_abi+0x7>
   63b46:	58                   	pop    eax
   63b47:	2d 46 3b 06 00       	sub    eax,0x63b46
   63b4c:	50                   	push   eax
   63b4d:	e8 78 04 00 00       	call   63fca <setup_draw_cursor>
   63b52:	83 c4 04             	add    esp,0x4
   63b55:	61                   	popa
   63b56:	c3                   	ret

00063b57 <setup_bg_abi>:
   63b57:	60                   	pusha
   63b58:	fc                   	cld
   63b59:	e8 00 00 00 00       	call   63b5e <setup_bg_abi+0x7>
   63b5e:	58                   	pop    eax
   63b5f:	2d 5e 3b 06 00       	sub    eax,0x63b5e
   63b64:	50                   	push   eax
   63b65:	e8 0e 05 00 00       	call   64078 <setup_draw_background>
   63b6a:	83 c4 04             	add    esp,0x4
   63b6d:	61                   	popa
   63b6e:	c3                   	ret

00063b6f <setup_present_abi>:
   63b6f:	60                   	pusha
   63b70:	fc                   	cld
   63b71:	e8 00 00 00 00       	call   63b76 <setup_present_abi+0x7>
   63b76:	58                   	pop    eax
   63b77:	2d 76 3b 06 00       	sub    eax,0x63b76
   63b7c:	50                   	push   eax
   63b7d:	e8 83 05 00 00       	call   64105 <setup_present_frame>
   63b82:	83 c4 04             	add    esp,0x4
   63b85:	61                   	popa
   63b86:	c3                   	ret

00063b87 <setup_cursor_resume_abi>:
   63b87:	61                   	popa
   63b88:	eb b5                	jmp    63b3f <setup_cursor_abi>

00063b8a <setup_screen_text_abi>:
   63b8a:	60                   	pusha
   63b8b:	fc                   	cld
   63b8c:	89 c2                	mov    edx,eax
   63b8e:	e8 00 00 00 00       	call   63b93 <setup_screen_text_abi+0x9>
   63b93:	58                   	pop    eax
   63b94:	2d 93 3b 06 00       	sub    eax,0x63b93
   63b99:	68 40 01 00 00       	push   0x140
   63b9e:	57                   	push   edi
   63b9f:	52                   	push   edx
   63ba0:	50                   	push   eax
   63ba1:	e8 90 02 00 00       	call   63e36 <setup_text_line>
   63ba6:	83 c4 10             	add    esp,0x10
   63ba9:	61                   	popa
   63baa:	c3                   	ret

00063bab <setup_cursor_text_abi>:
   63bab:	60                   	pusha
   63bac:	fc                   	cld
   63bad:	89 c2                	mov    edx,eax
   63baf:	e8 00 00 00 00       	call   63bb4 <setup_cursor_text_abi+0x9>
   63bb4:	58                   	pop    eax
   63bb5:	2d b4 3b 06 00       	sub    eax,0x63bb4
   63bba:	ff b0 12 43 00 00    	push   DWORD PTR [eax+0x4312]
   63bc0:	57                   	push   edi
   63bc1:	52                   	push   edx
   63bc2:	50                   	push   eax
   63bc3:	e8 6e 02 00 00       	call   63e36 <setup_text_line>
   63bc8:	83 c4 10             	add    esp,0x10
   63bcb:	61                   	popa
   63bcc:	c3                   	ret

00063bcd <setup_draw_glyph>:
   63bcd:	60                   	pusha
   63bce:	8b 5c 24 24          	mov    ebx,DWORD PTR [esp+0x24]
   63bd2:	8b 74 24 28          	mov    esi,DWORD PTR [esp+0x28]
   63bd6:	8b 7c 24 2c          	mov    edi,DWORD PTR [esp+0x2c]
   63bda:	8b 54 24 30          	mov    edx,DWORD PTR [esp+0x30]
   63bde:	ff d3                	call   ebx
   63be0:	61                   	popa
   63be1:	c3                   	ret

00063be2 <setup_menu_action>:
   63be2:	60                   	pusha
   63be3:	8b 4c 24 24          	mov    ecx,DWORD PTR [esp+0x24]
   63be7:	8b 74 24 28          	mov    esi,DWORD PTR [esp+0x28]
   63beb:	8b 44 24 2c          	mov    eax,DWORD PTR [esp+0x2c]
   63bef:	ff 51 0c             	call   DWORD PTR [ecx+0xc]
   63bf2:	61                   	popa
   63bf3:	c3                   	ret

00063bf4 <setup_open_submenu>:
   63bf4:	56                   	push   esi
   63bf5:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
   63bf9:	e8 50 f3 fc ff       	call   32f4e <setup_legacy_submenu>
   63bfe:	5e                   	pop    esi
   63bff:	c3                   	ret

00063c00 <press>:
   63c00:	55                   	push   ebp
   63c01:	89 e5                	mov    ebp,esp
   63c03:	53                   	push   ebx
   63c04:	89 d3                	mov    ebx,edx
   63c06:	0f b6 90 6c 41 02 00 	movzx  edx,BYTE PTR [eax+0x2416c]
   63c0d:	39 ca                	cmp    edx,ecx
   63c0f:	74 2a                	je     63c3b <press+0x3b>
   63c11:	83 b8 d0 24 03 00 01 	cmp    DWORD PTR [eax+0x324d0],0x1
   63c18:	75 15                	jne    63c2f <press+0x2f>
   63c1a:	80 78 13 01          	cmp    BYTE PTR [eax+0x13],0x1
   63c1e:	75 0f                	jne    63c2f <press+0x2f>
   63c20:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
   63c23:	85 90 d8 24 03 00    	test   DWORD PTR [eax+0x324d8],edx
   63c29:	75 10                	jne    63c3b <press+0x3b>
   63c2b:	31 d2                	xor    edx,edx
   63c2d:	eb 19                	jmp    63c48 <press+0x48>
   63c2f:	8b 55 0c             	mov    edx,DWORD PTR [ebp+0xc]
   63c32:	66 85 90 cd 0f 03 00 	test   WORD PTR [eax+0x30fcd],dx
   63c39:	eb ee                	jmp    63c29 <press+0x29>
   63c3b:	31 d2                	xor    edx,edx
   63c3d:	83 3c 18 01          	cmp    DWORD PTR [eax+ebx*1],0x1
   63c41:	74 08                	je     63c4b <press+0x4b>
   63c43:	ba 01 00 00 00       	mov    edx,0x1
   63c48:	89 14 18             	mov    DWORD PTR [eax+ebx*1],edx
   63c4b:	89 d0                	mov    eax,edx
   63c4d:	5b                   	pop    ebx
   63c4e:	5d                   	pop    ebp
   63c4f:	c3                   	ret

00063c50 <advance_scroll>:
   63c50:	55                   	push   ebp
   63c51:	89 e5                	mov    ebp,esp
   63c53:	53                   	push   ebx
   63c54:	89 c3                	mov    ebx,eax
   63c56:	89 d0                	mov    eax,edx
   63c58:	89 ca                	mov    edx,ecx
   63c5a:	8d 0c 03             	lea    ecx,[ebx+eax*1]
   63c5d:	8b 83 70 41 02 00    	mov    eax,DWORD PTR [ebx+0x24170]
   63c63:	0f af 04 13          	imul   eax,DWORD PTR [ebx+edx*1]
   63c67:	03 01                	add    eax,DWORD PTR [ecx]
   63c69:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
   63c6c:	8b 14 13             	mov    edx,DWORD PTR [ebx+edx*1]
   63c6f:	c1 e2 10             	shl    edx,0x10
   63c72:	39 d0                	cmp    eax,edx
   63c74:	7c 04                	jl     63c7a <advance_scroll+0x2a>
   63c76:	29 d0                	sub    eax,edx
   63c78:	eb f8                	jmp    63c72 <advance_scroll+0x22>
   63c7a:	85 c0                	test   eax,eax
   63c7c:	79 04                	jns    63c82 <advance_scroll+0x32>
   63c7e:	01 d0                	add    eax,edx
   63c80:	eb f8                	jmp    63c7a <advance_scroll+0x2a>
   63c82:	89 01                	mov    DWORD PTR [ecx],eax
   63c84:	5b                   	pop    ebx
   63c85:	5d                   	pop    ebp
   63c86:	c3                   	ret

00063c87 <move_selection>:
   63c87:	55                   	push   ebp
   63c88:	89 e5                	mov    ebp,esp
   63c8a:	57                   	push   edi
   63c8b:	56                   	push   esi
   63c8c:	53                   	push   ebx
   63c8d:	89 c3                	mov    ebx,eax
   63c8f:	89 d0                	mov    eax,edx
   63c91:	81 38 64 6e 45 4d    	cmp    DWORD PTR [eax],0x4d456e64
   63c97:	74 05                	je     63c9e <move_selection+0x17>
   63c99:	83 c0 20             	add    eax,0x20
   63c9c:	eb f3                	jmp    63c91 <move_selection+0xa>
   63c9e:	29 d0                	sub    eax,edx
   63ca0:	c1 f8 05             	sar    eax,0x5
   63ca3:	8b b3 f6 42 00 00    	mov    esi,DWORD PTR [ebx+0x42f6]
   63ca9:	01 ce                	add    esi,ecx
   63cab:	79 05                	jns    63cb2 <move_selection+0x2b>
   63cad:	8d 70 ff             	lea    esi,[eax-0x1]
   63cb0:	eb 06                	jmp    63cb8 <move_selection+0x31>
   63cb2:	39 c6                	cmp    esi,eax
   63cb4:	75 02                	jne    63cb8 <move_selection+0x31>
   63cb6:	31 f6                	xor    esi,esi
   63cb8:	89 f7                	mov    edi,esi
   63cba:	c1 e7 05             	shl    edi,0x5
   63cbd:	f6 04 3a 01          	test   BYTE PTR [edx+edi*1],0x1
   63cc1:	74 e6                	je     63ca9 <move_selection+0x22>
   63cc3:	89 b3 f6 42 00 00    	mov    DWORD PTR [ebx+0x42f6],esi
   63cc9:	c7 83 1e 43 00 00 01 	mov    DWORD PTR [ebx+0x431e],0x1
   63cd0:	00 00 00
   63cd3:	5b                   	pop    ebx
   63cd4:	5e                   	pop    esi
   63cd5:	5f                   	pop    edi
   63cd6:	5d                   	pop    ebp
   63cd7:	c3                   	ret

00063cd8 <setup_read_keyboard>:
   63cd8:	55                   	push   ebp
   63cd9:	89 e5                	mov    ebp,esp
   63cdb:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
   63cde:	e4 60                	in     al,0x60
   63ce0:	8a 8a 75 04 01 00    	mov    cl,BYTE PTR [edx+0x10475]
   63ce6:	3c e0                	cmp    al,0xe0
   63ce8:	75 05                	jne    63cef <setup_read_keyboard+0x17>
   63cea:	f6 c1 fd             	test   cl,0xfd
   63ced:	eb 07                	jmp    63cf6 <setup_read_keyboard+0x1e>
   63cef:	80 f9 01             	cmp    cl,0x1
   63cf2:	75 0d                	jne    63d01 <setup_read_keyboard+0x29>
   63cf4:	3c 2a                	cmp    al,0x2a
   63cf6:	75 09                	jne    63d01 <setup_read_keyboard+0x29>
   63cf8:	41                   	inc    ecx
   63cf9:	88 8a 75 04 01 00    	mov    BYTE PTR [edx+0x10475],cl
   63cff:	eb 1e                	jmp    63d1f <setup_read_keyboard+0x47>
   63d01:	c6 82 75 04 01 00 00 	mov    BYTE PTR [edx+0x10475],0x0
   63d08:	88 82 6c 41 02 00    	mov    BYTE PTR [edx+0x2416c],al
   63d0e:	89 c1                	mov    ecx,eax
   63d10:	83 e1 7f             	and    ecx,0x7f
   63d13:	f7 d0                	not    eax
   63d15:	83 e0 80             	and    eax,0xffffff80
   63d18:	88 84 0a 53 05 01 00 	mov    BYTE PTR [edx+ecx*1+0x10553],al
   63d1f:	b0 20                	mov    al,0x20
   63d21:	e6 20                	out    0x20,al
   63d23:	5d                   	pop    ebp
   63d24:	c3                   	ret

00063d25 <setup_menu_keys>:
   63d25:	55                   	push   ebp
   63d26:	89 e5                	mov    ebp,esp
   63d28:	57                   	push   edi
   63d29:	56                   	push   esi
   63d2a:	53                   	push   ebx
   63d2b:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
   63d2e:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
   63d31:	6a 04                	push   0x4
   63d33:	68 00 04 00 00       	push   0x400
   63d38:	b9 48 00 00 00       	mov    ecx,0x48
   63d3d:	ba ea 42 00 00       	mov    edx,0x42ea
   63d42:	89 d8                	mov    eax,ebx
   63d44:	e8 b7 fe ff ff       	call   63c00 <press>
   63d49:	59                   	pop    ecx
   63d4a:	5f                   	pop    edi
   63d4b:	b9 ff ff ff ff       	mov    ecx,0xffffffff
   63d50:	85 c0                	test   eax,eax
   63d52:	75 23                	jne    63d77 <setup_menu_keys+0x52>
   63d54:	6a 08                	push   0x8
   63d56:	68 00 08 00 00       	push   0x800
   63d5b:	b9 50 00 00 00       	mov    ecx,0x50
   63d60:	ba ee 42 00 00       	mov    edx,0x42ee
   63d65:	89 d8                	mov    eax,ebx
   63d67:	e8 94 fe ff ff       	call   63c00 <press>
   63d6c:	5f                   	pop    edi
   63d6d:	5a                   	pop    edx
   63d6e:	85 c0                	test   eax,eax
   63d70:	74 15                	je     63d87 <setup_menu_keys+0x62>
   63d72:	b9 01 00 00 00       	mov    ecx,0x1
   63d77:	89 f2                	mov    edx,esi
   63d79:	89 d8                	mov    eax,ebx
   63d7b:	8d 65 f4             	lea    esp,[ebp-0xc]
   63d7e:	5b                   	pop    ebx
   63d7f:	5e                   	pop    esi
   63d80:	5f                   	pop    edi
   63d81:	5d                   	pop    ebp
   63d82:	e9 00 ff ff ff       	jmp    63c87 <move_selection>
   63d87:	8b bb f6 42 00 00    	mov    edi,DWORD PTR [ebx+0x42f6]
   63d8d:	68 f0 00 00 00       	push   0xf0
   63d92:	68 ff 00 00 00       	push   0xff
   63d97:	b9 1c 00 00 00       	mov    ecx,0x1c
   63d9c:	ba f2 42 00 00       	mov    edx,0x42f2
   63da1:	89 d8                	mov    eax,ebx
   63da3:	e8 58 fe ff ff       	call   63c00 <press>
   63da8:	5a                   	pop    edx
   63da9:	59                   	pop    ecx
   63daa:	85 c0                	test   eax,eax
   63dac:	74 42                	je     63df0 <setup_menu_keys+0xcb>
   63dae:	89 f8                	mov    eax,edi
   63db0:	c1 e0 05             	shl    eax,0x5
   63db3:	01 c6                	add    esi,eax
   63db5:	f6 06 01             	test   BYTE PTR [esi],0x1
   63db8:	74 74                	je     63e2e <setup_menu_keys+0x109>
   63dba:	50                   	push   eax
   63dbb:	56                   	push   esi
   63dbc:	56                   	push   esi
   63dbd:	e8 20 fe ff ff       	call   63be2 <setup_menu_action>
   63dc2:	83 c4 0c             	add    esp,0xc
   63dc5:	83 7e 10 00          	cmp    DWORD PTR [esi+0x10],0x0
   63dc9:	74 1d                	je     63de8 <setup_menu_keys+0xc3>
   63dcb:	c7 83 1e 43 00 00 02 	mov    DWORD PTR [ebx+0x431e],0x2
   63dd2:	00 00 00
   63dd5:	ff 76 10             	push   DWORD PTR [esi+0x10]
   63dd8:	e8 17 fe ff ff       	call   63bf4 <setup_open_submenu>
   63ddd:	c7 83 1e 43 00 00 01 	mov    DWORD PTR [ebx+0x431e],0x1
   63de4:	00 00 00
   63de7:	58                   	pop    eax
   63de8:	89 bb f6 42 00 00    	mov    DWORD PTR [ebx+0x42f6],edi
   63dee:	eb 3e                	jmp    63e2e <setup_menu_keys+0x109>
   63df0:	80 bb 6c 41 02 00 01 	cmp    BYTE PTR [ebx+0x2416c],0x1
   63df7:	75 35                	jne    63e2e <setup_menu_keys+0x109>
   63df9:	89 f0                	mov    eax,esi
   63dfb:	81 38 64 6e 45 4d    	cmp    DWORD PTR [eax],0x4d456e64
   63e01:	74 05                	je     63e08 <setup_menu_keys+0xe3>
   63e03:	83 c0 20             	add    eax,0x20
   63e06:	eb f3                	jmp    63dfb <setup_menu_keys+0xd6>
   63e08:	f6 40 e0 08          	test   BYTE PTR [eax-0x20],0x8
   63e0c:	8d 40 e0             	lea    eax,[eax-0x20]
   63e0f:	74 13                	je     63e24 <setup_menu_keys+0xff>
   63e11:	50                   	push   eax
   63e12:	56                   	push   esi
   63e13:	50                   	push   eax
   63e14:	e8 c9 fd ff ff       	call   63be2 <setup_menu_action>
   63e19:	89 bb f6 42 00 00    	mov    DWORD PTR [ebx+0x42f6],edi
   63e1f:	83 c4 0c             	add    esp,0xc
   63e22:	eb 0a                	jmp    63e2e <setup_menu_keys+0x109>
   63e24:	c7 83 fa 42 00 00 01 	mov    DWORD PTR [ebx+0x42fa],0x1
   63e2b:	00 00 00
   63e2e:	8d 65 f4             	lea    esp,[ebp-0xc]
   63e31:	5b                   	pop    ebx
   63e32:	5e                   	pop    esi
   63e33:	5f                   	pop    edi
   63e34:	5d                   	pop    ebp
   63e35:	c3                   	ret

00063e36 <setup_text_line>:
   63e36:	55                   	push   ebp
   63e37:	89 e5                	mov    ebp,esp
   63e39:	57                   	push   edi
   63e3a:	56                   	push   esi
   63e3b:	53                   	push   ebx
   63e3c:	83 ec 08             	sub    esp,0x8
   63e3f:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
   63e42:	8b b3 f9 42 02 00    	mov    esi,DWORD PTR [ebx+0x242f9]
   63e48:	8b 83 01 43 02 00    	mov    eax,DWORD PTR [ebx+0x24301]
   63e4e:	8d 14 c6             	lea    edx,[esi+eax*8]
   63e51:	8b bb fd 42 02 00    	mov    edi,DWORD PTR [ebx+0x242fd]
   63e57:	8b 45 14             	mov    eax,DWORD PTR [ebp+0x14]
   63e5a:	29 f8                	sub    eax,edi
   63e5c:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   63e5f:	ff 45 0c             	inc    DWORD PTR [ebp+0xc]
   63e62:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
   63e65:	0f b6 40 ff          	movzx  eax,BYTE PTR [eax-0x1]
   63e69:	0f b6 84 03 05 43 02 	movzx  eax,BYTE PTR [ebx+eax*1+0x24305]
   63e70:	00
   63e71:	ff 75 f0             	push   DWORD PTR [ebp-0x10]
   63e74:	ff 75 10             	push   DWORD PTR [ebp+0x10]
   63e77:	8b 0c c6             	mov    ecx,DWORD PTR [esi+eax*8]
   63e7a:	01 d1                	add    ecx,edx
   63e7c:	51                   	push   ecx
   63e7d:	89 d1                	mov    ecx,edx
   63e7f:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
   63e82:	03 4c c6 04          	add    ecx,DWORD PTR [esi+eax*8+0x4]
   63e86:	51                   	push   ecx
   63e87:	e8 41 fd ff ff       	call   63bcd <setup_draw_glyph>
   63e8c:	01 7d 10             	add    DWORD PTR [ebp+0x10],edi
   63e8f:	83 c4 10             	add    esp,0x10
   63e92:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
   63e95:	80 38 00             	cmp    BYTE PTR [eax],0x0
   63e98:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
   63e9b:	7f c2                	jg     63e5f <setup_text_line+0x29>
   63e9d:	8d 65 f4             	lea    esp,[ebp-0xc]
   63ea0:	5b                   	pop    ebx
   63ea1:	5e                   	pop    esi
   63ea2:	5f                   	pop    edi
   63ea3:	5d                   	pop    ebp
   63ea4:	c3                   	ret

00063ea5 <setup_draw_menu>:
   63ea5:	55                   	push   ebp
   63ea6:	89 e5                	mov    ebp,esp
   63ea8:	57                   	push   edi
   63ea9:	56                   	push   esi
   63eaa:	53                   	push   ebx
   63eab:	83 ec 0c             	sub    esp,0xc
   63eae:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
   63eb1:	8b 83 d5 05 01 00    	mov    eax,DWORD PTR [ebx+0x105d5]
   63eb7:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
   63eba:	8b 83 f6 42 00 00    	mov    eax,DWORD PTR [ebx+0x42f6]
   63ec0:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
   63ec3:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
   63ec6:	31 c0                	xor    eax,eax
   63ec8:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   63ecb:	8b 06                	mov    eax,DWORD PTR [esi]
   63ecd:	3d 64 6e 45 4d       	cmp    eax,0x4d456e64
   63ed2:	0f 84 cc 00 00 00    	je     63fa4 <setup_draw_menu+0xff>
   63ed8:	a8 02                	test   al,0x2
   63eda:	0f 84 b9 00 00 00    	je     63f99 <setup_draw_menu+0xf4>
   63ee0:	a8 04                	test   al,0x4
   63ee2:	75 12                	jne    63ef6 <setup_draw_menu+0x51>
   63ee4:	8d 93 98 45 02 00    	lea    edx,[ebx+0x24598]
   63eea:	b8 63 00 00 00       	mov    eax,0x63
   63eef:	b9 08 00 00 00       	mov    ecx,0x8
   63ef4:	eb 10                	jmp    63f06 <setup_draw_menu+0x61>
   63ef6:	8d 93 2c 74 02 00    	lea    edx,[ebx+0x2742c]
   63efc:	b8 2b 00 00 00       	mov    eax,0x2b
   63f01:	b9 10 00 00 00       	mov    ecx,0x10
   63f06:	89 93 f9 42 02 00    	mov    DWORD PTR [ebx+0x242f9],edx
   63f0c:	89 8b fd 42 02 00    	mov    DWORD PTR [ebx+0x242fd],ecx
   63f12:	89 83 01 43 02 00    	mov    DWORD PTR [ebx+0x24301],eax
   63f18:	8b 56 14             	mov    edx,DWORD PTR [esi+0x14]
   63f1b:	83 fa ff             	cmp    edx,0xffffffff
   63f1e:	75 1b                	jne    63f3b <setup_draw_menu+0x96>
   63f20:	8b 56 04             	mov    edx,DWORD PTR [esi+0x4]
   63f23:	89 d0                	mov    eax,edx
   63f25:	80 38 00             	cmp    BYTE PTR [eax],0x0
   63f28:	74 03                	je     63f2d <setup_draw_menu+0x88>
   63f2a:	40                   	inc    eax
   63f2b:	eb f8                	jmp    63f25 <setup_draw_menu+0x80>
   63f2d:	29 d0                	sub    eax,edx
   63f2f:	0f af c1             	imul   eax,ecx
   63f32:	d1 e8                	shr    eax,1
   63f34:	ba a0 00 00 00       	mov    edx,0xa0
   63f39:	29 c2                	sub    edx,eax
   63f3b:	89 f7                	mov    edi,esi
   63f3d:	31 c9                	xor    ecx,ecx
   63f3f:	8b 47 18             	mov    eax,DWORD PTR [edi+0x18]
   63f42:	83 f8 ff             	cmp    eax,0xffffffff
   63f45:	75 08                	jne    63f4f <setup_draw_menu+0xaa>
   63f47:	83 c1 0a             	add    ecx,0xa
   63f4a:	83 ef 20             	sub    edi,0x20
   63f4d:	eb f0                	jmp    63f3f <setup_draw_menu+0x9a>
   63f4f:	01 c8                	add    eax,ecx
   63f51:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   63f57:	01 d0                	add    eax,edx
   63f59:	8b 4d ec             	mov    ecx,DWORD PTR [ebp-0x14]
   63f5c:	8d 3c 01             	lea    edi,[ecx+eax*1]
   63f5f:	68 40 01 00 00       	push   0x140
   63f64:	57                   	push   edi
   63f65:	ff 76 04             	push   DWORD PTR [esi+0x4]
   63f68:	53                   	push   ebx
   63f69:	e8 c8 fe ff ff       	call   63e36 <setup_text_line>
   63f6e:	83 c4 10             	add    esp,0x10
   63f71:	8b 4d e8             	mov    ecx,DWORD PTR [ebp-0x18]
   63f74:	39 4d f0             	cmp    DWORD PTR [ebp-0x10],ecx
   63f77:	75 20                	jne    63f99 <setup_draw_menu+0xf4>
   63f79:	31 c0                	xor    eax,eax
   63f7b:	8a 94 07 c0 fe ff ff 	mov    dl,BYTE PTR [edi+eax*1-0x140]
   63f82:	80 fa ef             	cmp    dl,0xef
   63f85:	76 0a                	jbe    63f91 <setup_draw_menu+0xec>
   63f87:	83 ea 10             	sub    edx,0x10
   63f8a:	88 94 07 c0 fe ff ff 	mov    BYTE PTR [edi+eax*1-0x140],dl
   63f91:	40                   	inc    eax
   63f92:	3d 40 0b 00 00       	cmp    eax,0xb40
   63f97:	75 e2                	jne    63f7b <setup_draw_menu+0xd6>
   63f99:	ff 45 f0             	inc    DWORD PTR [ebp-0x10]
   63f9c:	83 c6 20             	add    esi,0x20
   63f9f:	e9 27 ff ff ff       	jmp    63ecb <setup_draw_menu+0x26>
   63fa4:	68 40 01 00 00       	push   0x140
   63fa9:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
   63fac:	05 00 eb 00 00       	add    eax,0xeb00
   63fb1:	50                   	push   eax
   63fb2:	8d 83 38 37 00 00    	lea    eax,[ebx+0x3738]
   63fb8:	50                   	push   eax
   63fb9:	53                   	push   ebx
   63fba:	e8 77 fe ff ff       	call   63e36 <setup_text_line>
   63fbf:	83 c4 10             	add    esp,0x10
   63fc2:	8d 65 f4             	lea    esp,[ebp-0xc]
   63fc5:	5b                   	pop    ebx
   63fc6:	5e                   	pop    esi
   63fc7:	5f                   	pop    edi
   63fc8:	5d                   	pop    ebp
   63fc9:	c3                   	ret

00063fca <setup_draw_cursor>:
   63fca:	55                   	push   ebp
   63fcb:	89 e5                	mov    ebp,esp
   63fcd:	57                   	push   edi
   63fce:	56                   	push   esi
   63fcf:	53                   	push   ebx
   63fd0:	83 ec 14             	sub    esp,0x14
   63fd3:	8b 75 08             	mov    esi,DWORD PTR [ebp+0x8]
   63fd6:	8b 86 0e 43 00 00    	mov    eax,DWORD PTR [esi+0x430e]
   63fdc:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
   63fdf:	8b 86 12 43 00 00    	mov    eax,DWORD PTR [esi+0x4312]
   63fe5:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   63fe8:	8b 86 fe 42 00 00    	mov    eax,DWORD PTR [esi+0x42fe]
   63fee:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
   63ff1:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
   63ff4:	c1 e8 10             	shr    eax,0x10
   63ff7:	03 86 1a 43 00 00    	add    eax,DWORD PTR [esi+0x431a]
   63ffd:	89 c7                	mov    edi,eax
   63fff:	69 86 06 43 00 00 40 	imul   eax,DWORD PTR [esi+0x4306],0x140
   64006:	01 00 00
   64009:	03 86 02 43 00 00    	add    eax,DWORD PTR [esi+0x4302]
   6400f:	03 86 d5 05 01 00    	add    eax,DWORD PTR [esi+0x105d5]
   64015:	8d 88 00 0a 00 00    	lea    ecx,[eax+0xa00]
   6401b:	89 4d e4             	mov    DWORD PTR [ebp-0x1c],ecx
   6401e:	89 f9                	mov    ecx,edi
   64020:	89 c2                	mov    edx,eax
   64022:	8b 5d e8             	mov    ebx,DWORD PTR [ebp-0x18]
   64025:	01 c3                	add    ebx,eax
   64027:	89 5d e0             	mov    DWORD PTR [ebp-0x20],ebx
   6402a:	3b 55 e0             	cmp    edx,DWORD PTR [ebp-0x20]
   6402d:	74 0c                	je     6403b <setup_draw_cursor+0x71>
   6402f:	8a 19                	mov    bl,BYTE PTR [ecx]
   64031:	84 db                	test   bl,bl
   64033:	74 02                	je     64037 <setup_draw_cursor+0x6d>
   64035:	88 1a                	mov    BYTE PTR [edx],bl
   64037:	42                   	inc    edx
   64038:	41                   	inc    ecx
   64039:	eb ef                	jmp    6402a <setup_draw_cursor+0x60>
   6403b:	03 7d f0             	add    edi,DWORD PTR [ebp-0x10]
   6403e:	05 40 01 00 00       	add    eax,0x140
   64043:	3b 45 e4             	cmp    eax,DWORD PTR [ebp-0x1c]
   64046:	75 d6                	jne    6401e <setup_draw_cursor+0x54>
   64048:	8b 86 70 41 02 00    	mov    eax,DWORD PTR [esi+0x24170]
   6404e:	0f af 86 0a 43 00 00 	imul   eax,DWORD PTR [esi+0x430a]
   64055:	03 45 ec             	add    eax,DWORD PTR [ebp-0x14]
   64058:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
   6405b:	81 ea 40 01 00 00    	sub    edx,0x140
   64061:	c1 e2 10             	shl    edx,0x10
   64064:	39 d0                	cmp    eax,edx
   64066:	72 02                	jb     6406a <setup_draw_cursor+0xa0>
   64068:	31 c0                	xor    eax,eax
   6406a:	89 86 0e 43 00 00    	mov    DWORD PTR [esi+0x430e],eax
   64070:	83 c4 14             	add    esp,0x14
   64073:	5b                   	pop    ebx
   64074:	5e                   	pop    esi
   64075:	5f                   	pop    edi
   64076:	5d                   	pop    ebp
   64077:	c3                   	ret

00064078 <setup_draw_background>:
   64078:	55                   	push   ebp
   64079:	89 e5                	mov    ebp,esp
   6407b:	57                   	push   edi
   6407c:	56                   	push   esi
   6407d:	53                   	push   ebx
   6407e:	83 ec 08             	sub    esp,0x8
   64081:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
   64084:	8b 83 3a 83 00 00    	mov    eax,DWORD PTR [ebx+0x833a]
   6408a:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   6408d:	0f bf 83 24 83 00 00 	movsx  eax,WORD PTR [ebx+0x8324]
   64094:	03 83 42 83 00 00    	add    eax,DWORD PTR [ebx+0x8342]
   6409a:	0f bf 93 30 83 00 00 	movsx  edx,WORD PTR [ebx+0x8330]
   640a1:	0f af 55 f0          	imul   edx,DWORD PTR [ebp-0x10]
   640a5:	01 d0                	add    eax,edx
   640a7:	8b 93 d5 05 01 00    	mov    edx,DWORD PTR [ebx+0x105d5]
   640ad:	8d ba 00 fa 00 00    	lea    edi,[edx+0xfa00]
   640b3:	89 7d ec             	mov    DWORD PTR [ebp-0x14],edi
   640b6:	89 d7                	mov    edi,edx
   640b8:	89 c6                	mov    esi,eax
   640ba:	b9 50 00 00 00       	mov    ecx,0x50
   640bf:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   640c1:	81 c2 40 01 00 00    	add    edx,0x140
   640c7:	03 45 f0             	add    eax,DWORD PTR [ebp-0x10]
   640ca:	39 55 ec             	cmp    DWORD PTR [ebp-0x14],edx
   640cd:	75 e7                	jne    640b6 <setup_draw_background+0x3e>
   640cf:	68 2a 83 00 00       	push   0x832a
   640d4:	b9 26 83 00 00       	mov    ecx,0x8326
   640d9:	ba 22 83 00 00       	mov    edx,0x8322
   640de:	89 d8                	mov    eax,ebx
   640e0:	e8 6b fb ff ff       	call   63c50 <advance_scroll>
   640e5:	58                   	pop    eax
   640e6:	c7 45 08 36 83 00 00 	mov    DWORD PTR [ebp+0x8],0x8336
   640ed:	b9 32 83 00 00       	mov    ecx,0x8332
   640f2:	ba 2e 83 00 00       	mov    edx,0x832e
   640f7:	89 d8                	mov    eax,ebx
   640f9:	8d 65 f4             	lea    esp,[ebp-0xc]
   640fc:	5b                   	pop    ebx
   640fd:	5e                   	pop    esi
   640fe:	5f                   	pop    edi
   640ff:	5d                   	pop    ebp
   64100:	e9 4b fb ff ff       	jmp    63c50 <advance_scroll>

00064105 <setup_present_frame>:
   64105:	55                   	push   ebp
   64106:	89 e5                	mov    ebp,esp
   64108:	57                   	push   edi
   64109:	56                   	push   esi
   6410a:	53                   	push   ebx
   6410b:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
   6410e:	8b b1 5a 16 03 00    	mov    esi,DWORD PTR [ecx+0x3165a]
   64114:	85 f6                	test   esi,esi
   64116:	0f 84 a9 00 00 00    	je     641c5 <setup_present_frame+0xc0>
   6411c:	83 b9 6a 16 03 00 01 	cmp    DWORD PTR [ecx+0x3166a],0x1
   64123:	75 08                	jne    6412d <setup_present_frame+0x28>
   64125:	8a 91 6f 16 03 00    	mov    dl,BYTE PTR [ecx+0x3166f]
   6412b:	eb 14                	jmp    64141 <setup_present_frame+0x3c>
   6412d:	c7 81 6a 16 03 00 01 	mov    DWORD PTR [ecx+0x3166a],0x1
   64134:	00 00 00
   64137:	83 fe 02             	cmp    esi,0x2
   6413a:	0f 94 c2             	sete   dl
   6413d:	4a                   	dec    edx
   6413e:	83 e2 3f             	and    edx,0x3f
   64141:	8b b9 70 41 02 00    	mov    edi,DWORD PTR [ecx+0x24170]
   64147:	89 f8                	mov    eax,edi
   64149:	f6 a1 6e 16 03 00    	mul    BYTE PTR [ecx+0x3166e]
   6414f:	83 fe 02             	cmp    esi,0x2
   64152:	75 09                	jne    6415d <setup_present_frame+0x58>
   64154:	01 c2                	add    edx,eax
   64156:	80 fa 3f             	cmp    dl,0x3f
   64159:	7f 06                	jg     64161 <setup_present_frame+0x5c>
   6415b:	eb 1c                	jmp    64179 <setup_present_frame+0x74>
   6415d:	28 c2                	sub    dl,al
   6415f:	79 18                	jns    64179 <setup_present_frame+0x74>
   64161:	31 c0                	xor    eax,eax
   64163:	89 81 5a 16 03 00    	mov    DWORD PTR [ecx+0x3165a],eax
   64169:	89 81 6a 16 03 00    	mov    DWORD PTR [ecx+0x3166a],eax
   6416f:	83 fe 02             	cmp    esi,0x2
   64172:	0f 95 c2             	setne  dl
   64175:	4a                   	dec    edx
   64176:	83 e2 3f             	and    edx,0x3f
   64179:	88 91 6f 16 03 00    	mov    BYTE PTR [ecx+0x3166f],dl
   6417f:	8b b9 79 16 03 00    	mov    edi,DWORD PTR [ecx+0x31679]
   64185:	31 f6                	xor    esi,esi
   64187:	8a 04 37             	mov    al,BYTE PTR [edi+esi*1]
   6418a:	29 d0                	sub    eax,edx
   6418c:	88 c3                	mov    bl,al
   6418e:	f7 d3                	not    ebx
   64190:	c0 fb 07             	sar    bl,0x7
   64193:	21 d8                	and    eax,ebx
   64195:	88 84 31 85 16 03 00 	mov    BYTE PTR [ecx+esi*1+0x31685],al
   6419c:	46                   	inc    esi
   6419d:	81 fe 00 03 00 00    	cmp    esi,0x300
   641a3:	75 e2                	jne    64187 <setup_present_frame+0x82>
   641a5:	31 c0                	xor    eax,eax
   641a7:	ba c8 03 00 00       	mov    edx,0x3c8
   641ac:	ee                   	out    dx,al
   641ad:	31 f6                	xor    esi,esi
   641af:	ba c9 03 00 00       	mov    edx,0x3c9
   641b4:	8a 84 31 85 16 03 00 	mov    al,BYTE PTR [ecx+esi*1+0x31685]
   641bb:	ee                   	out    dx,al
   641bc:	46                   	inc    esi
   641bd:	81 fe 00 03 00 00    	cmp    esi,0x300
   641c3:	75 ef                	jne    641b4 <setup_present_frame+0xaf>
   641c5:	bf 00 00 0a 00       	mov    edi,0xa0000
   641ca:	2b b9 c5 00 01 00    	sub    edi,DWORD PTR [ecx+0x100c5]
   641d0:	8b b1 d5 05 01 00    	mov    esi,DWORD PTR [ecx+0x105d5]
   641d6:	b9 80 3e 00 00       	mov    ecx,0x3e80
   641db:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   641dd:	5b                   	pop    ebx
   641de:	5e                   	pop    esi
   641df:	5f                   	pop    edi
   641e0:	5d                   	pop    ebp
   641e1:	c3                   	ret
