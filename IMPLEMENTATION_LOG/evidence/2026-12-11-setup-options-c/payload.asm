
build/setup-options/compiled-05/payload.elf:     file format elf32-i386


Disassembly of section .text:

00063af5 <setup_irq_abi>:
   63af5:	60                   	pusha
   63af6:	fc                   	cld
   63af7:	e8 00 00 00 00       	call   63afc <setup_irq_abi+0x7>
   63afc:	58                   	pop    eax
   63afd:	2d fc 3a 06 00       	sub    eax,0x63afc
   63b02:	50                   	push   eax
   63b03:	e8 1c 02 00 00       	call   63d24 <setup_read_keyboard>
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
   63b1c:	e8 d2 03 00 00       	call   63ef3 <setup_draw_menu>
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
   63b35:	e8 37 02 00 00       	call   63d71 <setup_menu_keys>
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
   63b4d:	e8 c6 04 00 00       	call   64018 <setup_draw_cursor>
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
   63b65:	e8 5c 05 00 00       	call   640c6 <setup_draw_background>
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
   63b7d:	e8 d1 05 00 00       	call   64153 <setup_present_frame>
   63b82:	83 c4 04             	add    esp,0x4
   63b85:	61                   	popa
   63b86:	c3                   	ret

00063b87 <setup_choose_option_abi>:
   63b87:	60                   	pusha
   63b88:	fc                   	cld
   63b89:	56                   	push   esi
   63b8a:	e8 00 00 00 00       	call   63b8f <setup_choose_option_abi+0x8>
   63b8f:	58                   	pop    eax
   63b90:	2d 8f 3b 06 00       	sub    eax,0x63b8f
   63b95:	50                   	push   eax
   63b96:	e8 46 07 00 00       	call   642e1 <setup_choose_option>
   63b9b:	83 c4 08             	add    esp,0x8
   63b9e:	61                   	popa
   63b9f:	c3                   	ret

00063ba0 <setup_refresh_graphics_abi>:
   63ba0:	60                   	pusha
   63ba1:	fc                   	cld
   63ba2:	e8 00 00 00 00       	call   63ba7 <setup_refresh_graphics_abi+0x7>
   63ba7:	58                   	pop    eax
   63ba8:	2d a7 3b 06 00       	sub    eax,0x63ba7
   63bad:	50                   	push   eax
   63bae:	e8 77 07 00 00       	call   6432a <setup_refresh_graphics>
   63bb3:	83 c4 04             	add    esp,0x4
   63bb6:	61                   	popa
   63bb7:	c3                   	ret

00063bb8 <setup_save_menu_abi>:
   63bb8:	60                   	pusha
   63bb9:	fc                   	cld
   63bba:	e8 00 00 00 00       	call   63bbf <setup_save_menu_abi+0x7>
   63bbf:	58                   	pop    eax
   63bc0:	2d bf 3b 06 00       	sub    eax,0x63bbf
   63bc5:	50                   	push   eax
   63bc6:	e8 14 08 00 00       	call   643df <setup_save_menu>
   63bcb:	83 c4 04             	add    esp,0x4
   63bce:	61                   	popa
   63bcf:	c3                   	ret

00063bd0 <setup_cursor_resume_abi>:
   63bd0:	61                   	popa
   63bd1:	e9 69 ff ff ff       	jmp    63b3f <setup_cursor_abi>

00063bd6 <setup_screen_text_abi>:
   63bd6:	60                   	pusha
   63bd7:	fc                   	cld
   63bd8:	89 c2                	mov    edx,eax
   63bda:	e8 00 00 00 00       	call   63bdf <setup_screen_text_abi+0x9>
   63bdf:	58                   	pop    eax
   63be0:	2d df 3b 06 00       	sub    eax,0x63bdf
   63be5:	68 40 01 00 00       	push   0x140
   63bea:	57                   	push   edi
   63beb:	52                   	push   edx
   63bec:	50                   	push   eax
   63bed:	e8 92 02 00 00       	call   63e84 <setup_text_line>
   63bf2:	83 c4 10             	add    esp,0x10
   63bf5:	61                   	popa
   63bf6:	c3                   	ret

00063bf7 <setup_cursor_text_abi>:
   63bf7:	60                   	pusha
   63bf8:	fc                   	cld
   63bf9:	89 c2                	mov    edx,eax
   63bfb:	e8 00 00 00 00       	call   63c00 <setup_cursor_text_abi+0x9>
   63c00:	58                   	pop    eax
   63c01:	2d 00 3c 06 00       	sub    eax,0x63c00
   63c06:	ff b0 12 43 00 00    	push   DWORD PTR [eax+0x4312]
   63c0c:	57                   	push   edi
   63c0d:	52                   	push   edx
   63c0e:	50                   	push   eax
   63c0f:	e8 70 02 00 00       	call   63e84 <setup_text_line>
   63c14:	83 c4 10             	add    esp,0x10
   63c17:	61                   	popa
   63c18:	c3                   	ret

00063c19 <setup_draw_glyph>:
   63c19:	60                   	pusha
   63c1a:	8b 5c 24 24          	mov    ebx,DWORD PTR [esp+0x24]
   63c1e:	8b 74 24 28          	mov    esi,DWORD PTR [esp+0x28]
   63c22:	8b 7c 24 2c          	mov    edi,DWORD PTR [esp+0x2c]
   63c26:	8b 54 24 30          	mov    edx,DWORD PTR [esp+0x30]
   63c2a:	ff d3                	call   ebx
   63c2c:	61                   	popa
   63c2d:	c3                   	ret

00063c2e <setup_menu_action>:
   63c2e:	60                   	pusha
   63c2f:	8b 4c 24 24          	mov    ecx,DWORD PTR [esp+0x24]
   63c33:	8b 74 24 28          	mov    esi,DWORD PTR [esp+0x28]
   63c37:	8b 44 24 2c          	mov    eax,DWORD PTR [esp+0x2c]
   63c3b:	ff 51 0c             	call   DWORD PTR [ecx+0xc]
   63c3e:	61                   	popa
   63c3f:	c3                   	ret

00063c40 <setup_open_submenu>:
   63c40:	56                   	push   esi
   63c41:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
   63c45:	e8 04 f3 fc ff       	call   32f4e <setup_legacy_submenu>
   63c4a:	5e                   	pop    esi
   63c4b:	c3                   	ret

00063c4c <press>:
   63c4c:	55                   	push   ebp
   63c4d:	89 e5                	mov    ebp,esp
   63c4f:	53                   	push   ebx
   63c50:	89 d3                	mov    ebx,edx
   63c52:	0f b6 90 6c 41 02 00 	movzx  edx,BYTE PTR [eax+0x2416c]
   63c59:	39 ca                	cmp    edx,ecx
   63c5b:	74 2a                	je     63c87 <press+0x3b>
   63c5d:	83 b8 d0 24 03 00 01 	cmp    DWORD PTR [eax+0x324d0],0x1
   63c64:	75 15                	jne    63c7b <press+0x2f>
   63c66:	80 78 13 01          	cmp    BYTE PTR [eax+0x13],0x1
   63c6a:	75 0f                	jne    63c7b <press+0x2f>
   63c6c:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
   63c6f:	85 90 d8 24 03 00    	test   DWORD PTR [eax+0x324d8],edx
   63c75:	75 10                	jne    63c87 <press+0x3b>
   63c77:	31 d2                	xor    edx,edx
   63c79:	eb 19                	jmp    63c94 <press+0x48>
   63c7b:	8b 55 0c             	mov    edx,DWORD PTR [ebp+0xc]
   63c7e:	66 85 90 cd 0f 03 00 	test   WORD PTR [eax+0x30fcd],dx
   63c85:	eb ee                	jmp    63c75 <press+0x29>
   63c87:	31 d2                	xor    edx,edx
   63c89:	83 3c 18 01          	cmp    DWORD PTR [eax+ebx*1],0x1
   63c8d:	74 08                	je     63c97 <press+0x4b>
   63c8f:	ba 01 00 00 00       	mov    edx,0x1
   63c94:	89 14 18             	mov    DWORD PTR [eax+ebx*1],edx
   63c97:	89 d0                	mov    eax,edx
   63c99:	5b                   	pop    ebx
   63c9a:	5d                   	pop    ebp
   63c9b:	c3                   	ret

00063c9c <advance_scroll>:
   63c9c:	55                   	push   ebp
   63c9d:	89 e5                	mov    ebp,esp
   63c9f:	53                   	push   ebx
   63ca0:	89 c3                	mov    ebx,eax
   63ca2:	89 d0                	mov    eax,edx
   63ca4:	89 ca                	mov    edx,ecx
   63ca6:	8d 0c 03             	lea    ecx,[ebx+eax*1]
   63ca9:	8b 83 70 41 02 00    	mov    eax,DWORD PTR [ebx+0x24170]
   63caf:	0f af 04 13          	imul   eax,DWORD PTR [ebx+edx*1]
   63cb3:	03 01                	add    eax,DWORD PTR [ecx]
   63cb5:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
   63cb8:	8b 14 13             	mov    edx,DWORD PTR [ebx+edx*1]
   63cbb:	c1 e2 10             	shl    edx,0x10
   63cbe:	39 d0                	cmp    eax,edx
   63cc0:	7c 04                	jl     63cc6 <advance_scroll+0x2a>
   63cc2:	29 d0                	sub    eax,edx
   63cc4:	eb f8                	jmp    63cbe <advance_scroll+0x22>
   63cc6:	85 c0                	test   eax,eax
   63cc8:	79 04                	jns    63cce <advance_scroll+0x32>
   63cca:	01 d0                	add    eax,edx
   63ccc:	eb f8                	jmp    63cc6 <advance_scroll+0x2a>
   63cce:	89 01                	mov    DWORD PTR [ecx],eax
   63cd0:	5b                   	pop    ebx
   63cd1:	5d                   	pop    ebp
   63cd2:	c3                   	ret

00063cd3 <move_selection>:
   63cd3:	55                   	push   ebp
   63cd4:	89 e5                	mov    ebp,esp
   63cd6:	57                   	push   edi
   63cd7:	56                   	push   esi
   63cd8:	53                   	push   ebx
   63cd9:	89 c3                	mov    ebx,eax
   63cdb:	89 d0                	mov    eax,edx
   63cdd:	81 38 64 6e 45 4d    	cmp    DWORD PTR [eax],0x4d456e64
   63ce3:	74 05                	je     63cea <move_selection+0x17>
   63ce5:	83 c0 20             	add    eax,0x20
   63ce8:	eb f3                	jmp    63cdd <move_selection+0xa>
   63cea:	29 d0                	sub    eax,edx
   63cec:	c1 f8 05             	sar    eax,0x5
   63cef:	8b b3 f6 42 00 00    	mov    esi,DWORD PTR [ebx+0x42f6]
   63cf5:	01 ce                	add    esi,ecx
   63cf7:	79 05                	jns    63cfe <move_selection+0x2b>
   63cf9:	8d 70 ff             	lea    esi,[eax-0x1]
   63cfc:	eb 06                	jmp    63d04 <move_selection+0x31>
   63cfe:	39 c6                	cmp    esi,eax
   63d00:	75 02                	jne    63d04 <move_selection+0x31>
   63d02:	31 f6                	xor    esi,esi
   63d04:	89 f7                	mov    edi,esi
   63d06:	c1 e7 05             	shl    edi,0x5
   63d09:	f6 04 3a 01          	test   BYTE PTR [edx+edi*1],0x1
   63d0d:	74 e6                	je     63cf5 <move_selection+0x22>
   63d0f:	89 b3 f6 42 00 00    	mov    DWORD PTR [ebx+0x42f6],esi
   63d15:	c7 83 1e 43 00 00 01 	mov    DWORD PTR [ebx+0x431e],0x1
   63d1c:	00 00 00
   63d1f:	5b                   	pop    ebx
   63d20:	5e                   	pop    esi
   63d21:	5f                   	pop    edi
   63d22:	5d                   	pop    ebp
   63d23:	c3                   	ret

00063d24 <setup_read_keyboard>:
   63d24:	55                   	push   ebp
   63d25:	89 e5                	mov    ebp,esp
   63d27:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
   63d2a:	e4 60                	in     al,0x60
   63d2c:	8a 8a 75 04 01 00    	mov    cl,BYTE PTR [edx+0x10475]
   63d32:	3c e0                	cmp    al,0xe0
   63d34:	75 05                	jne    63d3b <setup_read_keyboard+0x17>
   63d36:	f6 c1 fd             	test   cl,0xfd
   63d39:	eb 07                	jmp    63d42 <setup_read_keyboard+0x1e>
   63d3b:	80 f9 01             	cmp    cl,0x1
   63d3e:	75 0d                	jne    63d4d <setup_read_keyboard+0x29>
   63d40:	3c 2a                	cmp    al,0x2a
   63d42:	75 09                	jne    63d4d <setup_read_keyboard+0x29>
   63d44:	41                   	inc    ecx
   63d45:	88 8a 75 04 01 00    	mov    BYTE PTR [edx+0x10475],cl
   63d4b:	eb 1e                	jmp    63d6b <setup_read_keyboard+0x47>
   63d4d:	c6 82 75 04 01 00 00 	mov    BYTE PTR [edx+0x10475],0x0
   63d54:	88 82 6c 41 02 00    	mov    BYTE PTR [edx+0x2416c],al
   63d5a:	89 c1                	mov    ecx,eax
   63d5c:	83 e1 7f             	and    ecx,0x7f
   63d5f:	f7 d0                	not    eax
   63d61:	83 e0 80             	and    eax,0xffffff80
   63d64:	88 84 0a 53 05 01 00 	mov    BYTE PTR [edx+ecx*1+0x10553],al
   63d6b:	b0 20                	mov    al,0x20
   63d6d:	e6 20                	out    0x20,al
   63d6f:	5d                   	pop    ebp
   63d70:	c3                   	ret

00063d71 <setup_menu_keys>:
   63d71:	55                   	push   ebp
   63d72:	89 e5                	mov    ebp,esp
   63d74:	57                   	push   edi
   63d75:	56                   	push   esi
   63d76:	53                   	push   ebx
   63d77:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
   63d7a:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
   63d7d:	6a 04                	push   0x4
   63d7f:	68 00 04 00 00       	push   0x400
   63d84:	b9 48 00 00 00       	mov    ecx,0x48
   63d89:	ba ea 42 00 00       	mov    edx,0x42ea
   63d8e:	89 d8                	mov    eax,ebx
   63d90:	e8 b7 fe ff ff       	call   63c4c <press>
   63d95:	59                   	pop    ecx
   63d96:	5f                   	pop    edi
   63d97:	b9 ff ff ff ff       	mov    ecx,0xffffffff
   63d9c:	85 c0                	test   eax,eax
   63d9e:	75 23                	jne    63dc3 <setup_menu_keys+0x52>
   63da0:	6a 08                	push   0x8
   63da2:	68 00 08 00 00       	push   0x800
   63da7:	b9 50 00 00 00       	mov    ecx,0x50
   63dac:	ba ee 42 00 00       	mov    edx,0x42ee
   63db1:	89 d8                	mov    eax,ebx
   63db3:	e8 94 fe ff ff       	call   63c4c <press>
   63db8:	5f                   	pop    edi
   63db9:	5a                   	pop    edx
   63dba:	85 c0                	test   eax,eax
   63dbc:	74 15                	je     63dd3 <setup_menu_keys+0x62>
   63dbe:	b9 01 00 00 00       	mov    ecx,0x1
   63dc3:	89 f2                	mov    edx,esi
   63dc5:	89 d8                	mov    eax,ebx
   63dc7:	8d 65 f4             	lea    esp,[ebp-0xc]
   63dca:	5b                   	pop    ebx
   63dcb:	5e                   	pop    esi
   63dcc:	5f                   	pop    edi
   63dcd:	5d                   	pop    ebp
   63dce:	e9 00 ff ff ff       	jmp    63cd3 <move_selection>
   63dd3:	8b bb f6 42 00 00    	mov    edi,DWORD PTR [ebx+0x42f6]
   63dd9:	68 f0 00 00 00       	push   0xf0
   63dde:	68 ff 00 00 00       	push   0xff
   63de3:	b9 1c 00 00 00       	mov    ecx,0x1c
   63de8:	ba f2 42 00 00       	mov    edx,0x42f2
   63ded:	89 d8                	mov    eax,ebx
   63def:	e8 58 fe ff ff       	call   63c4c <press>
   63df4:	5a                   	pop    edx
   63df5:	59                   	pop    ecx
   63df6:	85 c0                	test   eax,eax
   63df8:	74 43                	je     63e3d <setup_menu_keys+0xcc>
   63dfa:	89 f8                	mov    eax,edi
   63dfc:	c1 e0 05             	shl    eax,0x5
   63dff:	01 c6                	add    esi,eax
   63e01:	f6 06 01             	test   BYTE PTR [esi],0x1
   63e04:	74 76                	je     63e7c <setup_menu_keys+0x10b>
   63e06:	50                   	push   eax
   63e07:	56                   	push   esi
   63e08:	56                   	push   esi
   63e09:	53                   	push   ebx
   63e0a:	e8 ec 05 00 00       	call   643fb <setup_activate_row>
   63e0f:	83 c4 10             	add    esp,0x10
   63e12:	83 7e 10 00          	cmp    DWORD PTR [esi+0x10],0x0
   63e16:	74 1d                	je     63e35 <setup_menu_keys+0xc4>
   63e18:	c7 83 1e 43 00 00 02 	mov    DWORD PTR [ebx+0x431e],0x2
   63e1f:	00 00 00
   63e22:	ff 76 10             	push   DWORD PTR [esi+0x10]
   63e25:	e8 16 fe ff ff       	call   63c40 <setup_open_submenu>
   63e2a:	c7 83 1e 43 00 00 01 	mov    DWORD PTR [ebx+0x431e],0x1
   63e31:	00 00 00
   63e34:	58                   	pop    eax
   63e35:	89 bb f6 42 00 00    	mov    DWORD PTR [ebx+0x42f6],edi
   63e3b:	eb 3f                	jmp    63e7c <setup_menu_keys+0x10b>
   63e3d:	80 bb 6c 41 02 00 01 	cmp    BYTE PTR [ebx+0x2416c],0x1
   63e44:	75 36                	jne    63e7c <setup_menu_keys+0x10b>
   63e46:	89 f0                	mov    eax,esi
   63e48:	81 38 64 6e 45 4d    	cmp    DWORD PTR [eax],0x4d456e64
   63e4e:	74 05                	je     63e55 <setup_menu_keys+0xe4>
   63e50:	83 c0 20             	add    eax,0x20
   63e53:	eb f3                	jmp    63e48 <setup_menu_keys+0xd7>
   63e55:	f6 40 e0 08          	test   BYTE PTR [eax-0x20],0x8
   63e59:	8d 40 e0             	lea    eax,[eax-0x20]
   63e5c:	74 14                	je     63e72 <setup_menu_keys+0x101>
   63e5e:	50                   	push   eax
   63e5f:	56                   	push   esi
   63e60:	50                   	push   eax
   63e61:	53                   	push   ebx
   63e62:	e8 94 05 00 00       	call   643fb <setup_activate_row>
   63e67:	89 bb f6 42 00 00    	mov    DWORD PTR [ebx+0x42f6],edi
   63e6d:	83 c4 10             	add    esp,0x10
   63e70:	eb 0a                	jmp    63e7c <setup_menu_keys+0x10b>
   63e72:	c7 83 fa 42 00 00 01 	mov    DWORD PTR [ebx+0x42fa],0x1
   63e79:	00 00 00
   63e7c:	8d 65 f4             	lea    esp,[ebp-0xc]
   63e7f:	5b                   	pop    ebx
   63e80:	5e                   	pop    esi
   63e81:	5f                   	pop    edi
   63e82:	5d                   	pop    ebp
   63e83:	c3                   	ret

00063e84 <setup_text_line>:
   63e84:	55                   	push   ebp
   63e85:	89 e5                	mov    ebp,esp
   63e87:	57                   	push   edi
   63e88:	56                   	push   esi
   63e89:	53                   	push   ebx
   63e8a:	83 ec 08             	sub    esp,0x8
   63e8d:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
   63e90:	8b b3 f9 42 02 00    	mov    esi,DWORD PTR [ebx+0x242f9]
   63e96:	8b 83 01 43 02 00    	mov    eax,DWORD PTR [ebx+0x24301]
   63e9c:	8d 14 c6             	lea    edx,[esi+eax*8]
   63e9f:	8b bb fd 42 02 00    	mov    edi,DWORD PTR [ebx+0x242fd]
   63ea5:	8b 45 14             	mov    eax,DWORD PTR [ebp+0x14]
   63ea8:	29 f8                	sub    eax,edi
   63eaa:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   63ead:	ff 45 0c             	inc    DWORD PTR [ebp+0xc]
   63eb0:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
   63eb3:	0f b6 40 ff          	movzx  eax,BYTE PTR [eax-0x1]
   63eb7:	0f b6 84 03 05 43 02 	movzx  eax,BYTE PTR [ebx+eax*1+0x24305]
   63ebe:	00
   63ebf:	ff 75 f0             	push   DWORD PTR [ebp-0x10]
   63ec2:	ff 75 10             	push   DWORD PTR [ebp+0x10]
   63ec5:	8b 0c c6             	mov    ecx,DWORD PTR [esi+eax*8]
   63ec8:	01 d1                	add    ecx,edx
   63eca:	51                   	push   ecx
   63ecb:	89 d1                	mov    ecx,edx
   63ecd:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
   63ed0:	03 4c c6 04          	add    ecx,DWORD PTR [esi+eax*8+0x4]
   63ed4:	51                   	push   ecx
   63ed5:	e8 3f fd ff ff       	call   63c19 <setup_draw_glyph>
   63eda:	01 7d 10             	add    DWORD PTR [ebp+0x10],edi
   63edd:	83 c4 10             	add    esp,0x10
   63ee0:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
   63ee3:	80 38 00             	cmp    BYTE PTR [eax],0x0
   63ee6:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
   63ee9:	7f c2                	jg     63ead <setup_text_line+0x29>
   63eeb:	8d 65 f4             	lea    esp,[ebp-0xc]
   63eee:	5b                   	pop    ebx
   63eef:	5e                   	pop    esi
   63ef0:	5f                   	pop    edi
   63ef1:	5d                   	pop    ebp
   63ef2:	c3                   	ret

00063ef3 <setup_draw_menu>:
   63ef3:	55                   	push   ebp
   63ef4:	89 e5                	mov    ebp,esp
   63ef6:	57                   	push   edi
   63ef7:	56                   	push   esi
   63ef8:	53                   	push   ebx
   63ef9:	83 ec 0c             	sub    esp,0xc
   63efc:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
   63eff:	8b 83 d5 05 01 00    	mov    eax,DWORD PTR [ebx+0x105d5]
   63f05:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
   63f08:	8b 83 f6 42 00 00    	mov    eax,DWORD PTR [ebx+0x42f6]
   63f0e:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
   63f11:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
   63f14:	31 c0                	xor    eax,eax
   63f16:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   63f19:	8b 06                	mov    eax,DWORD PTR [esi]
   63f1b:	3d 64 6e 45 4d       	cmp    eax,0x4d456e64
   63f20:	0f 84 cc 00 00 00    	je     63ff2 <setup_draw_menu+0xff>
   63f26:	a8 02                	test   al,0x2
   63f28:	0f 84 b9 00 00 00    	je     63fe7 <setup_draw_menu+0xf4>
   63f2e:	a8 04                	test   al,0x4
   63f30:	75 12                	jne    63f44 <setup_draw_menu+0x51>
   63f32:	8d 93 98 45 02 00    	lea    edx,[ebx+0x24598]
   63f38:	b8 63 00 00 00       	mov    eax,0x63
   63f3d:	b9 08 00 00 00       	mov    ecx,0x8
   63f42:	eb 10                	jmp    63f54 <setup_draw_menu+0x61>
   63f44:	8d 93 2c 74 02 00    	lea    edx,[ebx+0x2742c]
   63f4a:	b8 2b 00 00 00       	mov    eax,0x2b
   63f4f:	b9 10 00 00 00       	mov    ecx,0x10
   63f54:	89 93 f9 42 02 00    	mov    DWORD PTR [ebx+0x242f9],edx
   63f5a:	89 8b fd 42 02 00    	mov    DWORD PTR [ebx+0x242fd],ecx
   63f60:	89 83 01 43 02 00    	mov    DWORD PTR [ebx+0x24301],eax
   63f66:	8b 56 14             	mov    edx,DWORD PTR [esi+0x14]
   63f69:	83 fa ff             	cmp    edx,0xffffffff
   63f6c:	75 1b                	jne    63f89 <setup_draw_menu+0x96>
   63f6e:	8b 56 04             	mov    edx,DWORD PTR [esi+0x4]
   63f71:	89 d0                	mov    eax,edx
   63f73:	80 38 00             	cmp    BYTE PTR [eax],0x0
   63f76:	74 03                	je     63f7b <setup_draw_menu+0x88>
   63f78:	40                   	inc    eax
   63f79:	eb f8                	jmp    63f73 <setup_draw_menu+0x80>
   63f7b:	29 d0                	sub    eax,edx
   63f7d:	0f af c1             	imul   eax,ecx
   63f80:	d1 e8                	shr    eax,1
   63f82:	ba a0 00 00 00       	mov    edx,0xa0
   63f87:	29 c2                	sub    edx,eax
   63f89:	89 f7                	mov    edi,esi
   63f8b:	31 c9                	xor    ecx,ecx
   63f8d:	8b 47 18             	mov    eax,DWORD PTR [edi+0x18]
   63f90:	83 f8 ff             	cmp    eax,0xffffffff
   63f93:	75 08                	jne    63f9d <setup_draw_menu+0xaa>
   63f95:	83 c1 0a             	add    ecx,0xa
   63f98:	83 ef 20             	sub    edi,0x20
   63f9b:	eb f0                	jmp    63f8d <setup_draw_menu+0x9a>
   63f9d:	01 c8                	add    eax,ecx
   63f9f:	69 c0 40 01 00 00    	imul   eax,eax,0x140
   63fa5:	01 d0                	add    eax,edx
   63fa7:	8b 4d ec             	mov    ecx,DWORD PTR [ebp-0x14]
   63faa:	8d 3c 01             	lea    edi,[ecx+eax*1]
   63fad:	68 40 01 00 00       	push   0x140
   63fb2:	57                   	push   edi
   63fb3:	ff 76 04             	push   DWORD PTR [esi+0x4]
   63fb6:	53                   	push   ebx
   63fb7:	e8 c8 fe ff ff       	call   63e84 <setup_text_line>
   63fbc:	83 c4 10             	add    esp,0x10
   63fbf:	8b 4d e8             	mov    ecx,DWORD PTR [ebp-0x18]
   63fc2:	39 4d f0             	cmp    DWORD PTR [ebp-0x10],ecx
   63fc5:	75 20                	jne    63fe7 <setup_draw_menu+0xf4>
   63fc7:	31 c0                	xor    eax,eax
   63fc9:	8a 94 07 c0 fe ff ff 	mov    dl,BYTE PTR [edi+eax*1-0x140]
   63fd0:	80 fa ef             	cmp    dl,0xef
   63fd3:	76 0a                	jbe    63fdf <setup_draw_menu+0xec>
   63fd5:	83 ea 10             	sub    edx,0x10
   63fd8:	88 94 07 c0 fe ff ff 	mov    BYTE PTR [edi+eax*1-0x140],dl
   63fdf:	40                   	inc    eax
   63fe0:	3d 40 0b 00 00       	cmp    eax,0xb40
   63fe5:	75 e2                	jne    63fc9 <setup_draw_menu+0xd6>
   63fe7:	ff 45 f0             	inc    DWORD PTR [ebp-0x10]
   63fea:	83 c6 20             	add    esi,0x20
   63fed:	e9 27 ff ff ff       	jmp    63f19 <setup_draw_menu+0x26>
   63ff2:	68 40 01 00 00       	push   0x140
   63ff7:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
   63ffa:	05 00 eb 00 00       	add    eax,0xeb00
   63fff:	50                   	push   eax
   64000:	8d 83 38 37 00 00    	lea    eax,[ebx+0x3738]
   64006:	50                   	push   eax
   64007:	53                   	push   ebx
   64008:	e8 77 fe ff ff       	call   63e84 <setup_text_line>
   6400d:	83 c4 10             	add    esp,0x10
   64010:	8d 65 f4             	lea    esp,[ebp-0xc]
   64013:	5b                   	pop    ebx
   64014:	5e                   	pop    esi
   64015:	5f                   	pop    edi
   64016:	5d                   	pop    ebp
   64017:	c3                   	ret

00064018 <setup_draw_cursor>:
   64018:	55                   	push   ebp
   64019:	89 e5                	mov    ebp,esp
   6401b:	57                   	push   edi
   6401c:	56                   	push   esi
   6401d:	53                   	push   ebx
   6401e:	83 ec 14             	sub    esp,0x14
   64021:	8b 75 08             	mov    esi,DWORD PTR [ebp+0x8]
   64024:	8b 86 0e 43 00 00    	mov    eax,DWORD PTR [esi+0x430e]
   6402a:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
   6402d:	8b 86 12 43 00 00    	mov    eax,DWORD PTR [esi+0x4312]
   64033:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   64036:	8b 86 fe 42 00 00    	mov    eax,DWORD PTR [esi+0x42fe]
   6403c:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
   6403f:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
   64042:	c1 e8 10             	shr    eax,0x10
   64045:	03 86 1a 43 00 00    	add    eax,DWORD PTR [esi+0x431a]
   6404b:	89 c7                	mov    edi,eax
   6404d:	69 86 06 43 00 00 40 	imul   eax,DWORD PTR [esi+0x4306],0x140
   64054:	01 00 00
   64057:	03 86 02 43 00 00    	add    eax,DWORD PTR [esi+0x4302]
   6405d:	03 86 d5 05 01 00    	add    eax,DWORD PTR [esi+0x105d5]
   64063:	8d 88 00 0a 00 00    	lea    ecx,[eax+0xa00]
   64069:	89 4d e4             	mov    DWORD PTR [ebp-0x1c],ecx
   6406c:	89 f9                	mov    ecx,edi
   6406e:	89 c2                	mov    edx,eax
   64070:	8b 5d e8             	mov    ebx,DWORD PTR [ebp-0x18]
   64073:	01 c3                	add    ebx,eax
   64075:	89 5d e0             	mov    DWORD PTR [ebp-0x20],ebx
   64078:	3b 55 e0             	cmp    edx,DWORD PTR [ebp-0x20]
   6407b:	74 0c                	je     64089 <setup_draw_cursor+0x71>
   6407d:	8a 19                	mov    bl,BYTE PTR [ecx]
   6407f:	84 db                	test   bl,bl
   64081:	74 02                	je     64085 <setup_draw_cursor+0x6d>
   64083:	88 1a                	mov    BYTE PTR [edx],bl
   64085:	42                   	inc    edx
   64086:	41                   	inc    ecx
   64087:	eb ef                	jmp    64078 <setup_draw_cursor+0x60>
   64089:	03 7d f0             	add    edi,DWORD PTR [ebp-0x10]
   6408c:	05 40 01 00 00       	add    eax,0x140
   64091:	3b 45 e4             	cmp    eax,DWORD PTR [ebp-0x1c]
   64094:	75 d6                	jne    6406c <setup_draw_cursor+0x54>
   64096:	8b 86 70 41 02 00    	mov    eax,DWORD PTR [esi+0x24170]
   6409c:	0f af 86 0a 43 00 00 	imul   eax,DWORD PTR [esi+0x430a]
   640a3:	03 45 ec             	add    eax,DWORD PTR [ebp-0x14]
   640a6:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
   640a9:	81 ea 40 01 00 00    	sub    edx,0x140
   640af:	c1 e2 10             	shl    edx,0x10
   640b2:	39 d0                	cmp    eax,edx
   640b4:	72 02                	jb     640b8 <setup_draw_cursor+0xa0>
   640b6:	31 c0                	xor    eax,eax
   640b8:	89 86 0e 43 00 00    	mov    DWORD PTR [esi+0x430e],eax
   640be:	83 c4 14             	add    esp,0x14
   640c1:	5b                   	pop    ebx
   640c2:	5e                   	pop    esi
   640c3:	5f                   	pop    edi
   640c4:	5d                   	pop    ebp
   640c5:	c3                   	ret

000640c6 <setup_draw_background>:
   640c6:	55                   	push   ebp
   640c7:	89 e5                	mov    ebp,esp
   640c9:	57                   	push   edi
   640ca:	56                   	push   esi
   640cb:	53                   	push   ebx
   640cc:	83 ec 08             	sub    esp,0x8
   640cf:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
   640d2:	8b 83 3a 83 00 00    	mov    eax,DWORD PTR [ebx+0x833a]
   640d8:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   640db:	0f bf 83 24 83 00 00 	movsx  eax,WORD PTR [ebx+0x8324]
   640e2:	03 83 42 83 00 00    	add    eax,DWORD PTR [ebx+0x8342]
   640e8:	0f bf 93 30 83 00 00 	movsx  edx,WORD PTR [ebx+0x8330]
   640ef:	0f af 55 f0          	imul   edx,DWORD PTR [ebp-0x10]
   640f3:	01 d0                	add    eax,edx
   640f5:	8b 93 d5 05 01 00    	mov    edx,DWORD PTR [ebx+0x105d5]
   640fb:	8d ba 00 fa 00 00    	lea    edi,[edx+0xfa00]
   64101:	89 7d ec             	mov    DWORD PTR [ebp-0x14],edi
   64104:	89 d7                	mov    edi,edx
   64106:	89 c6                	mov    esi,eax
   64108:	b9 50 00 00 00       	mov    ecx,0x50
   6410d:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   6410f:	81 c2 40 01 00 00    	add    edx,0x140
   64115:	03 45 f0             	add    eax,DWORD PTR [ebp-0x10]
   64118:	39 55 ec             	cmp    DWORD PTR [ebp-0x14],edx
   6411b:	75 e7                	jne    64104 <setup_draw_background+0x3e>
   6411d:	68 2a 83 00 00       	push   0x832a
   64122:	b9 26 83 00 00       	mov    ecx,0x8326
   64127:	ba 22 83 00 00       	mov    edx,0x8322
   6412c:	89 d8                	mov    eax,ebx
   6412e:	e8 69 fb ff ff       	call   63c9c <advance_scroll>
   64133:	58                   	pop    eax
   64134:	c7 45 08 36 83 00 00 	mov    DWORD PTR [ebp+0x8],0x8336
   6413b:	b9 32 83 00 00       	mov    ecx,0x8332
   64140:	ba 2e 83 00 00       	mov    edx,0x832e
   64145:	89 d8                	mov    eax,ebx
   64147:	8d 65 f4             	lea    esp,[ebp-0xc]
   6414a:	5b                   	pop    ebx
   6414b:	5e                   	pop    esi
   6414c:	5f                   	pop    edi
   6414d:	5d                   	pop    ebp
   6414e:	e9 49 fb ff ff       	jmp    63c9c <advance_scroll>

00064153 <setup_present_frame>:
   64153:	55                   	push   ebp
   64154:	89 e5                	mov    ebp,esp
   64156:	57                   	push   edi
   64157:	56                   	push   esi
   64158:	53                   	push   ebx
   64159:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
   6415c:	8b b1 5a 16 03 00    	mov    esi,DWORD PTR [ecx+0x3165a]
   64162:	85 f6                	test   esi,esi
   64164:	0f 84 a9 00 00 00    	je     64213 <setup_present_frame+0xc0>
   6416a:	83 b9 6a 16 03 00 01 	cmp    DWORD PTR [ecx+0x3166a],0x1
   64171:	75 08                	jne    6417b <setup_present_frame+0x28>
   64173:	8a 91 6f 16 03 00    	mov    dl,BYTE PTR [ecx+0x3166f]
   64179:	eb 14                	jmp    6418f <setup_present_frame+0x3c>
   6417b:	c7 81 6a 16 03 00 01 	mov    DWORD PTR [ecx+0x3166a],0x1
   64182:	00 00 00
   64185:	83 fe 02             	cmp    esi,0x2
   64188:	0f 94 c2             	sete   dl
   6418b:	4a                   	dec    edx
   6418c:	83 e2 3f             	and    edx,0x3f
   6418f:	8b b9 70 41 02 00    	mov    edi,DWORD PTR [ecx+0x24170]
   64195:	89 f8                	mov    eax,edi
   64197:	f6 a1 6e 16 03 00    	mul    BYTE PTR [ecx+0x3166e]
   6419d:	83 fe 02             	cmp    esi,0x2
   641a0:	75 09                	jne    641ab <setup_present_frame+0x58>
   641a2:	01 c2                	add    edx,eax
   641a4:	80 fa 3f             	cmp    dl,0x3f
   641a7:	7f 06                	jg     641af <setup_present_frame+0x5c>
   641a9:	eb 1c                	jmp    641c7 <setup_present_frame+0x74>
   641ab:	28 c2                	sub    dl,al
   641ad:	79 18                	jns    641c7 <setup_present_frame+0x74>
   641af:	31 c0                	xor    eax,eax
   641b1:	89 81 5a 16 03 00    	mov    DWORD PTR [ecx+0x3165a],eax
   641b7:	89 81 6a 16 03 00    	mov    DWORD PTR [ecx+0x3166a],eax
   641bd:	83 fe 02             	cmp    esi,0x2
   641c0:	0f 95 c2             	setne  dl
   641c3:	4a                   	dec    edx
   641c4:	83 e2 3f             	and    edx,0x3f
   641c7:	88 91 6f 16 03 00    	mov    BYTE PTR [ecx+0x3166f],dl
   641cd:	8b b9 79 16 03 00    	mov    edi,DWORD PTR [ecx+0x31679]
   641d3:	31 f6                	xor    esi,esi
   641d5:	8a 04 37             	mov    al,BYTE PTR [edi+esi*1]
   641d8:	29 d0                	sub    eax,edx
   641da:	88 c3                	mov    bl,al
   641dc:	f7 d3                	not    ebx
   641de:	c0 fb 07             	sar    bl,0x7
   641e1:	21 d8                	and    eax,ebx
   641e3:	88 84 31 85 16 03 00 	mov    BYTE PTR [ecx+esi*1+0x31685],al
   641ea:	46                   	inc    esi
   641eb:	81 fe 00 03 00 00    	cmp    esi,0x300
   641f1:	75 e2                	jne    641d5 <setup_present_frame+0x82>
   641f3:	31 c0                	xor    eax,eax
   641f5:	ba c8 03 00 00       	mov    edx,0x3c8
   641fa:	ee                   	out    dx,al
   641fb:	31 f6                	xor    esi,esi
   641fd:	ba c9 03 00 00       	mov    edx,0x3c9
   64202:	8a 84 31 85 16 03 00 	mov    al,BYTE PTR [ecx+esi*1+0x31685]
   64209:	ee                   	out    dx,al
   6420a:	46                   	inc    esi
   6420b:	81 fe 00 03 00 00    	cmp    esi,0x300
   64211:	75 ef                	jne    64202 <setup_present_frame+0xaf>
   64213:	bf 00 00 0a 00       	mov    edi,0xa0000
   64218:	2b b9 c5 00 01 00    	sub    edi,DWORD PTR [ecx+0x100c5]
   6421e:	8b b1 d5 05 01 00    	mov    esi,DWORD PTR [ecx+0x105d5]
   64224:	b9 80 3e 00 00       	mov    ecx,0x3e80
   64229:	f3 a5                	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   6422b:	5b                   	pop    ebx
   6422c:	5e                   	pop    esi
   6422d:	5f                   	pop    edi
   6422e:	5d                   	pop    ebp
   6422f:	c3                   	ret

00064230 <audio_copy>:
   64230:	55                   	push   ebp
   64231:	89 e5                	mov    ebp,esp
   64233:	53                   	push   ebx
   64234:	89 c1                	mov    ecx,eax
   64236:	b8 01 00 00 00       	mov    eax,0x1
   6423b:	8a 1c 02             	mov    bl,BYTE PTR [edx+eax*1]
   6423e:	88 1c 01             	mov    BYTE PTR [ecx+eax*1],bl
   64241:	40                   	inc    eax
   64242:	83 f8 08             	cmp    eax,0x8
   64245:	75 f4                	jne    6423b <audio_copy+0xb>
   64247:	8a 42 0a             	mov    al,BYTE PTR [edx+0xa]
   6424a:	88 41 0a             	mov    BYTE PTR [ecx+0xa],al
   6424d:	8a 42 0b             	mov    al,BYTE PTR [edx+0xb]
   64250:	88 41 0b             	mov    BYTE PTR [ecx+0xb],al
   64253:	8a 42 0c             	mov    al,BYTE PTR [edx+0xc]
   64256:	88 41 0c             	mov    BYTE PTR [ecx+0xc],al
   64259:	5b                   	pop    ebx
   6425a:	5d                   	pop    ebp
   6425b:	c3                   	ret

0006425c <graphics_toggle_label>:
   6425c:	55                   	push   ebp
   6425d:	89 e5                	mov    ebp,esp
   6425f:	56                   	push   esi
   64260:	53                   	push   ebx
   64261:	6b f1 52             	imul   esi,ecx,0x52
   64264:	8d 9e f9 30 00 00    	lea    ebx,[esi+0x30f9]
   6426a:	80 7c 08 3b 00       	cmp    BYTE PTR [eax+ecx*1+0x3b],0x0
   6426f:	74 06                	je     64277 <graphics_toggle_label+0x1b>
   64271:	8d 9e 22 31 00 00    	lea    ebx,[esi+0x3122]
   64277:	c1 e1 05             	shl    ecx,0x5
   6427a:	01 d8                	add    eax,ebx
   6427c:	89 44 0a 24          	mov    DWORD PTR [edx+ecx*1+0x24],eax
   64280:	5b                   	pop    ebx
   64281:	5e                   	pop    esi
   64282:	5d                   	pop    ebp
   64283:	c3                   	ret

00064284 <option_release>:
   64284:	55                   	push   ebp
   64285:	89 e5                	mov    ebp,esp
   64287:	56                   	push   esi
   64288:	53                   	push   ebx
   64289:	89 c3                	mov    ebx,eax
   6428b:	89 d6                	mov    esi,edx
   6428d:	53                   	push   ebx
   6428e:	e8 85 fd ff ff       	call   64018 <setup_draw_cursor>
   64293:	e8 46 c2 fa ff       	call   104de <setup_wait_frame>
   64298:	53                   	push   ebx
   64299:	e8 b5 fe ff ff       	call   64153 <setup_present_frame>
   6429e:	53                   	push   ebx
   6429f:	e8 22 fe ff ff       	call   640c6 <setup_draw_background>
   642a4:	56                   	push   esi
   642a5:	53                   	push   ebx
   642a6:	e8 48 fc ff ff       	call   63ef3 <setup_draw_menu>
   642ab:	83 c4 14             	add    esp,0x14
   642ae:	80 bb 6c 41 02 00 00 	cmp    BYTE PTR [ebx+0x2416c],0x0
   642b5:	79 d6                	jns    6428d <option_release+0x9>
   642b7:	8d 65 f8             	lea    esp,[ebp-0x8]
   642ba:	5b                   	pop    ebx
   642bb:	5e                   	pop    esi
   642bc:	5d                   	pop    ebp
   642bd:	c3                   	ret

000642be <graphics_toggle>:
   642be:	55                   	push   ebp
   642bf:	89 e5                	mov    ebp,esp
   642c1:	53                   	push   ebx
   642c2:	89 c3                	mov    ebx,eax
   642c4:	89 d1                	mov    ecx,edx
   642c6:	8d 90 9c 0e 00 00    	lea    edx,[eax+0xe9c]
   642cc:	80 7c 08 3b 01       	cmp    BYTE PTR [eax+ecx*1+0x3b],0x1
   642d1:	0f 95 44 08 3b       	setne  BYTE PTR [eax+ecx*1+0x3b]
   642d6:	e8 81 ff ff ff       	call   6425c <graphics_toggle_label>
   642db:	89 d8                	mov    eax,ebx
   642dd:	5b                   	pop    ebx
   642de:	5d                   	pop    ebp
   642df:	eb a3                	jmp    64284 <option_release>

000642e1 <setup_choose_option>:
   642e1:	55                   	push   ebp
   642e2:	89 e5                	mov    ebp,esp
   642e4:	56                   	push   esi
   642e5:	53                   	push   ebx
   642e6:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
   642e9:	8b 58 08             	mov    ebx,DWORD PTR [eax+0x8]
   642ec:	8b 70 10             	mov    esi,DWORD PTR [eax+0x10]
   642ef:	b8 01 00 00 00       	mov    eax,0x1
   642f4:	89 c2                	mov    edx,eax
   642f6:	c1 e2 05             	shl    edx,0x5
   642f9:	01 f2                	add    edx,esi
   642fb:	8b 0a                	mov    ecx,DWORD PTR [edx]
   642fd:	81 f9 64 6e 45 4d    	cmp    ecx,0x4d456e64
   64303:	74 0d                	je     64312 <setup_choose_option+0x31>
   64305:	80 e1 01             	and    cl,0x1
   64308:	74 05                	je     6430f <setup_choose_option+0x2e>
   6430a:	3b 5a 08             	cmp    ebx,DWORD PTR [edx+0x8]
   6430d:	74 05                	je     64314 <setup_choose_option+0x33>
   6430f:	40                   	inc    eax
   64310:	eb e2                	jmp    642f4 <setup_choose_option+0x13>
   64312:	31 c0                	xor    eax,eax
   64314:	85 c0                	test   eax,eax
   64316:	75 05                	jne    6431d <setup_choose_option+0x3c>
   64318:	b8 01 00 00 00       	mov    eax,0x1
   6431d:	8b 55 08             	mov    edx,DWORD PTR [ebp+0x8]
   64320:	89 82 f6 42 00 00    	mov    DWORD PTR [edx+0x42f6],eax
   64326:	5b                   	pop    ebx
   64327:	5e                   	pop    esi
   64328:	5d                   	pop    ebp
   64329:	c3                   	ret

0006432a <setup_refresh_graphics>:
   6432a:	55                   	push   ebp
   6432b:	89 e5                	mov    ebp,esp
   6432d:	57                   	push   edi
   6432e:	56                   	push   esi
   6432f:	53                   	push   ebx
   64330:	83 ec 08             	sub    esp,0x8
   64333:	8b 7d 08             	mov    edi,DWORD PTR [ebp+0x8]
   64336:	8d 87 9c 0e 00 00    	lea    eax,[edi+0xe9c]
   6433c:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
   6433f:	8d 87 c0 0e 00 00    	lea    eax,[edi+0xec0]
   64345:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   64348:	31 db                	xor    ebx,ebx
   6434a:	43                   	inc    ebx
   6434b:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
   6434e:	8b 40 0c             	mov    eax,DWORD PTR [eax+0xc]
   64351:	0f b6 74 1f 3a       	movzx  esi,BYTE PTR [edi+ebx*1+0x3a]
   64356:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
   64359:	89 71 04             	mov    DWORD PTR [ecx+0x4],esi
   6435c:	b9 01 00 00 00       	mov    ecx,0x1
   64361:	89 ca                	mov    edx,ecx
   64363:	c1 e2 05             	shl    edx,0x5
   64366:	01 c2                	add    edx,eax
   64368:	81 3a 64 6e 45 4d    	cmp    DWORD PTR [edx],0x4d456e64
   6436e:	74 67                	je     643d7 <setup_refresh_graphics+0xad>
   64370:	3b 72 08             	cmp    esi,DWORD PTR [edx+0x8]
   64373:	74 03                	je     64378 <setup_refresh_graphics+0x4e>
   64375:	41                   	inc    ecx
   64376:	eb e9                	jmp    64361 <setup_refresh_graphics+0x37>
   64378:	8b 72 04             	mov    esi,DWORD PTR [edx+0x4]
   6437b:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
   6437e:	8b 08                	mov    ecx,DWORD PTR [eax]
   64380:	8a 11                	mov    dl,BYTE PTR [ecx]
   64382:	84 d2                	test   dl,dl
   64384:	74 16                	je     6439c <setup_refresh_graphics+0x72>
   64386:	80 fa 3a             	cmp    dl,0x3a
   64389:	74 03                	je     6438e <setup_refresh_graphics+0x64>
   6438b:	41                   	inc    ecx
   6438c:	eb f2                	jmp    64380 <setup_refresh_graphics+0x56>
   6438e:	31 d2                	xor    edx,edx
   64390:	8a 04 16             	mov    al,BYTE PTR [esi+edx*1]
   64393:	88 44 11 02          	mov    BYTE PTR [ecx+edx*1+0x2],al
   64397:	42                   	inc    edx
   64398:	84 c0                	test   al,al
   6439a:	75 f4                	jne    64390 <setup_refresh_graphics+0x66>
   6439c:	83 45 f0 20          	add    DWORD PTR [ebp-0x10],0x20
   643a0:	83 fb 03             	cmp    ebx,0x3
   643a3:	75 a5                	jne    6434a <setup_refresh_graphics+0x20>
   643a5:	89 d9                	mov    ecx,ebx
   643a7:	8b 55 ec             	mov    edx,DWORD PTR [ebp-0x14]
   643aa:	89 f8                	mov    eax,edi
   643ac:	e8 ab fe ff ff       	call   6425c <graphics_toggle_label>
   643b1:	43                   	inc    ebx
   643b2:	83 fb 06             	cmp    ebx,0x6
   643b5:	75 ee                	jne    643a5 <setup_refresh_graphics+0x7b>
   643b7:	b8 02 00 00 00       	mov    eax,0x2
   643bc:	83 bf bc 0e 00 00 03 	cmp    DWORD PTR [edi+0xebc],0x3
   643c3:	75 05                	jne    643ca <setup_refresh_graphics+0xa0>
   643c5:	b8 01 00 00 00       	mov    eax,0x1
   643ca:	89 87 f6 42 00 00    	mov    DWORD PTR [edi+0x42f6],eax
   643d0:	58                   	pop    eax
   643d1:	5a                   	pop    edx
   643d2:	5b                   	pop    ebx
   643d3:	5e                   	pop    esi
   643d4:	5f                   	pop    edi
   643d5:	5d                   	pop    ebp
   643d6:	c3                   	ret
   643d7:	8d b7 13 26 00 00    	lea    esi,[edi+0x2613]
   643dd:	eb 9c                	jmp    6437b <setup_refresh_graphics+0x51>

000643df <setup_save_menu>:
   643df:	55                   	push   ebp
   643e0:	89 e5                	mov    ebp,esp
   643e2:	e8 ca e6 fc ff       	call   32ab1 <setup_encode_controls>
   643e7:	e8 66 e6 fc ff       	call   32a52 <setup_write_settings>
   643ec:	8b 45 08             	mov    eax,DWORD PTR [ebp+0x8]
   643ef:	c7 80 fa 42 00 00 01 	mov    DWORD PTR [eax+0x42fa],0x1
   643f6:	00 00 00
   643f9:	5d                   	pop    ebp
   643fa:	c3                   	ret

000643fb <setup_activate_row>:
   643fb:	55                   	push   ebp
   643fc:	89 e5                	mov    ebp,esp
   643fe:	57                   	push   edi
   643ff:	56                   	push   esi
   64400:	53                   	push   ebx
   64401:	83 ec 10             	sub    esp,0x10
   64404:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
   64407:	8b 4d 0c             	mov    ecx,DWORD PTR [ebp+0xc]
   6440a:	8b 75 10             	mov    esi,DWORD PTR [ebp+0x10]
   6440d:	8b 7d 14             	mov    edi,DWORD PTR [ebp+0x14]
   64410:	8b 41 0c             	mov    eax,DWORD PTR [ecx+0xc]
   64413:	29 d8                	sub    eax,ebx
   64415:	3d 0e 3f 03 00       	cmp    eax,0x33f0e
   6441a:	0f 84 62 02 00 00    	je     64682 <setup_activate_row+0x287>
   64420:	0f 87 ad 00 00 00    	ja     644d3 <setup_activate_row+0xd8>
   64426:	3d 7d 3d 03 00       	cmp    eax,0x33d7d
   6442b:	0f 84 39 02 00 00    	je     6466a <setup_activate_row+0x26f>
   64431:	77 5b                	ja     6448e <setup_activate_row+0x93>
   64433:	3d 9e 3b 03 00       	cmp    eax,0x33b9e
   64438:	0f 84 e6 01 00 00    	je     64624 <setup_activate_row+0x229>
   6443e:	77 2c                	ja     6446c <setup_activate_row+0x71>
   64440:	3d 12 30 03 00       	cmp    eax,0x33012
   64445:	0f 84 e3 01 00 00    	je     6462e <setup_activate_row+0x233>
   6444b:	3d bf 32 03 00       	cmp    eax,0x332bf
   64450:	0f 85 ab 03 00 00    	jne    64801 <setup_activate_row+0x406>
   64456:	8d 43 44             	lea    eax,[ebx+0x44]
   64459:	89 da                	mov    edx,ebx
   6445b:	e8 d0 fd ff ff       	call   64230 <audio_copy>
   64460:	8d 65 f4             	lea    esp,[ebp-0xc]
   64463:	5b                   	pop    ebx
   64464:	5e                   	pop    esi
   64465:	5f                   	pop    edi
   64466:	5d                   	pop    ebp
   64467:	e9 a9 ee fc ff       	jmp    33315 <setup_refresh_audio>
   6446c:	3d 3f 3c 03 00       	cmp    eax,0x33c3f
   64471:	0f 84 c3 01 00 00    	je     6463a <setup_activate_row+0x23f>
   64477:	3d 2c 3d 03 00       	cmp    eax,0x33d2c
   6447c:	0f 85 7f 03 00 00    	jne    64801 <setup_activate_row+0x406>
   64482:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   64485:	66 89 43 02          	mov    WORD PTR [ebx+0x2],ax
   64489:	e9 fa 01 00 00       	jmp    64688 <setup_activate_row+0x28d>
   6448e:	3d 6e 3e 03 00       	cmp    eax,0x33e6e
   64493:	0f 84 e1 01 00 00    	je     6467a <setup_activate_row+0x27f>
   64499:	77 22                	ja     644bd <setup_activate_row+0xc2>
   6449b:	3d cd 3d 03 00       	cmp    eax,0x33dcd
   644a0:	0f 84 cc 01 00 00    	je     64672 <setup_activate_row+0x277>
   644a6:	3d 1d 3e 03 00       	cmp    eax,0x33e1d
   644ab:	0f 85 50 03 00 00    	jne    64801 <setup_activate_row+0x406>
   644b1:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   644b4:	66 89 43 06          	mov    WORD PTR [ebx+0x6],ax
   644b8:	e9 cb 01 00 00       	jmp    64688 <setup_activate_row+0x28d>
   644bd:	3d be 3e 03 00       	cmp    eax,0x33ebe
   644c2:	0f 85 39 03 00 00    	jne    64801 <setup_activate_row+0x406>
   644c8:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   644cb:	88 43 0b             	mov    BYTE PTR [ebx+0xb],al
   644ce:	e9 b5 01 00 00       	jmp    64688 <setup_activate_row+0x28d>
   644d3:	3d 77 65 03 00       	cmp    eax,0x36577
   644d8:	0f 84 08 01 00 00    	je     645e6 <setup_activate_row+0x1eb>
   644de:	77 7d                	ja     6455d <setup_activate_row+0x162>
   644e0:	3d 73 59 03 00       	cmp    eax,0x35973
   644e5:	0f 84 f9 01 00 00    	je     646e4 <setup_activate_row+0x2e9>
   644eb:	77 5b                	ja     64548 <setup_activate_row+0x14d>
   644ed:	3d 04 53 03 00       	cmp    eax,0x35304
   644f2:	0f 84 a4 01 00 00    	je     6469c <setup_activate_row+0x2a1>
   644f8:	3d 03 53 03 00       	cmp    eax,0x35303
   644fd:	0f 86 fe 02 00 00    	jbe    64801 <setup_activate_row+0x406>
   64503:	3d 8f 56 03 00       	cmp    eax,0x3568f
   64508:	0f 84 eb 01 00 00    	je     646f9 <setup_activate_row+0x2fe>
   6450e:	77 1d                	ja     6452d <setup_activate_row+0x132>
   64510:	3d a7 54 03 00       	cmp    eax,0x354a7
   64515:	0f 84 de 01 00 00    	je     646f9 <setup_activate_row+0x2fe>
   6451b:	3d 9b 55 03 00       	cmp    eax,0x3559b
   64520:	0f 84 d3 01 00 00    	je     646f9 <setup_activate_row+0x2fe>
   64526:	3d b3 53 03 00       	cmp    eax,0x353b3
   6452b:	eb 10                	jmp    6453d <setup_activate_row+0x142>
   6452d:	3d 83 57 03 00       	cmp    eax,0x35783
   64532:	0f 84 c1 01 00 00    	je     646f9 <setup_activate_row+0x2fe>
   64538:	3d 77 58 03 00       	cmp    eax,0x35877
   6453d:	0f 84 b6 01 00 00    	je     646f9 <setup_activate_row+0x2fe>
   64543:	e9 b9 02 00 00       	jmp    64801 <setup_activate_row+0x406>
   64548:	3d 58 63 03 00       	cmp    eax,0x36358
   6454d:	74 51                	je     645a0 <setup_activate_row+0x1a5>
   6454f:	31 d2                	xor    edx,edx
   64551:	3d ee 64 03 00       	cmp    eax,0x364ee
   64556:	74 67                	je     645bf <setup_activate_row+0x1c4>
   64558:	e9 a4 02 00 00       	jmp    64801 <setup_activate_row+0x406>
   6455d:	3d 31 66 03 00       	cmp    eax,0x36631
   64562:	0f 84 a2 00 00 00    	je     6460a <setup_activate_row+0x20f>
   64568:	77 1a                	ja     64584 <setup_activate_row+0x189>
   6456a:	3d c7 65 03 00       	cmp    eax,0x365c7
   6456f:	74 7d                	je     645ee <setup_activate_row+0x1f3>
   64571:	3d 17 66 03 00       	cmp    eax,0x36617
   64576:	0f 85 85 02 00 00    	jne    64801 <setup_activate_row+0x406>
   6457c:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   6457f:	88 43 3d             	mov    BYTE PTR [ebx+0x3d],al
   64582:	eb 70                	jmp    645f4 <setup_activate_row+0x1f9>
   64584:	3d 9c 66 03 00       	cmp    eax,0x3669c
   64589:	0f 84 82 00 00 00    	je     64611 <setup_activate_row+0x216>
   6458f:	ba 05 00 00 00       	mov    edx,0x5
   64594:	3d 07 67 03 00       	cmp    eax,0x36707
   64599:	74 7b                	je     64616 <setup_activate_row+0x21b>
   6459b:	e9 61 02 00 00       	jmp    64801 <setup_activate_row+0x406>
   645a0:	31 c0                	xor    eax,eax
   645a2:	8a 54 03 3b          	mov    dl,BYTE PTR [ebx+eax*1+0x3b]
   645a6:	88 54 03 7f          	mov    BYTE PTR [ebx+eax*1+0x7f],dl
   645aa:	40                   	inc    eax
   645ab:	83 f8 06             	cmp    eax,0x6
   645ae:	75 f2                	jne    645a2 <setup_activate_row+0x1a7>
   645b0:	89 5d 08             	mov    DWORD PTR [ebp+0x8],ebx
   645b3:	8d 65 f4             	lea    esp,[ebp-0xc]
   645b6:	5b                   	pop    ebx
   645b7:	5e                   	pop    esi
   645b8:	5f                   	pop    edi
   645b9:	5d                   	pop    ebp
   645ba:	e9 6b fd ff ff       	jmp    6432a <setup_refresh_graphics>
   645bf:	8a 44 13 7f          	mov    al,BYTE PTR [ebx+edx*1+0x7f]
   645c3:	88 44 13 3b          	mov    BYTE PTR [ebx+edx*1+0x3b],al
   645c7:	42                   	inc    edx
   645c8:	83 fa 06             	cmp    edx,0x6
   645cb:	75 f2                	jne    645bf <setup_activate_row+0x1c4>
   645cd:	c7 83 fa 42 00 00 01 	mov    DWORD PTR [ebx+0x42fa],0x1
   645d4:	00 00 00
   645d7:	c7 83 f6 42 00 00 01 	mov    DWORD PTR [ebx+0x42f6],0x1
   645de:	00 00 00
   645e1:	e9 30 02 00 00       	jmp    64816 <setup_activate_row+0x41b>
   645e6:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   645e9:	88 43 3b             	mov    BYTE PTR [ebx+0x3b],al
   645ec:	eb 06                	jmp    645f4 <setup_activate_row+0x1f9>
   645ee:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   645f1:	88 43 3c             	mov    BYTE PTR [ebx+0x3c],al
   645f4:	53                   	push   ebx
   645f5:	e8 30 fd ff ff       	call   6432a <setup_refresh_graphics>
   645fa:	c7 83 fa 42 00 00 01 	mov    DWORD PTR [ebx+0x42fa],0x1
   64601:	00 00 00
   64604:	58                   	pop    eax
   64605:	e9 0c 02 00 00       	jmp    64816 <setup_activate_row+0x41b>
   6460a:	ba 03 00 00 00       	mov    edx,0x3
   6460f:	eb 05                	jmp    64616 <setup_activate_row+0x21b>
   64611:	ba 04 00 00 00       	mov    edx,0x4
   64616:	89 d8                	mov    eax,ebx
   64618:	8d 65 f4             	lea    esp,[ebp-0xc]
   6461b:	5b                   	pop    ebx
   6461c:	5e                   	pop    esi
   6461d:	5f                   	pop    edi
   6461e:	5d                   	pop    ebp
   6461f:	e9 9a fc ff ff       	jmp    642be <graphics_toggle>
   64624:	8d 53 44             	lea    edx,[ebx+0x44]
   64627:	89 d8                	mov    eax,ebx
   64629:	e8 02 fc ff ff       	call   64230 <audio_copy>
   6462e:	c7 83 f6 42 00 00 01 	mov    DWORD PTR [ebx+0x42f6],0x1
   64635:	00 00 00
   64638:	eb 53                	jmp    6468d <setup_activate_row+0x292>
   6463a:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   6463d:	88 43 01             	mov    BYTE PTR [ebx+0x1],al
   64640:	8d 50 e0             	lea    edx,[eax-0x20]
   64643:	80 fa 02             	cmp    dl,0x2
   64646:	77 0f                	ja     64657 <setup_activate_row+0x25c>
   64648:	c7 43 02 20 02 05 01 	mov    DWORD PTR [ebx+0x2],0x1050220
   6464f:	66 c7 43 06 22 56    	mov    WORD PTR [ebx+0x6],0x5622
   64655:	eb 31                	jmp    64688 <setup_activate_row+0x28d>
   64657:	3c 10                	cmp    al,0x10
   64659:	75 2d                	jne    64688 <setup_activate_row+0x28d>
   6465b:	c7 43 02 20 02 07 01 	mov    DWORD PTR [ebx+0x2],0x1070220
   64662:	66 c7 43 06 44 ac    	mov    WORD PTR [ebx+0x6],0xac44
   64668:	eb 1e                	jmp    64688 <setup_activate_row+0x28d>
   6466a:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   6466d:	88 43 04             	mov    BYTE PTR [ebx+0x4],al
   64670:	eb 16                	jmp    64688 <setup_activate_row+0x28d>
   64672:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   64675:	88 43 05             	mov    BYTE PTR [ebx+0x5],al
   64678:	eb 0e                	jmp    64688 <setup_activate_row+0x28d>
   6467a:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   6467d:	88 43 0a             	mov    BYTE PTR [ebx+0xa],al
   64680:	eb 06                	jmp    64688 <setup_activate_row+0x28d>
   64682:	8b 41 08             	mov    eax,DWORD PTR [ecx+0x8]
   64685:	88 43 0c             	mov    BYTE PTR [ebx+0xc],al
   64688:	e8 88 ec fc ff       	call   33315 <setup_refresh_audio>
   6468d:	c7 83 fa 42 00 00 01 	mov    DWORD PTR [ebx+0x42fa],0x1
   64694:	00 00 00
   64697:	e9 7a 01 00 00       	jmp    64816 <setup_activate_row+0x41b>
   6469c:	8b 51 10             	mov    edx,DWORD PTR [ecx+0x10]
   6469f:	81 c2 e0 00 00 00    	add    edx,0xe0
   646a5:	31 c0                	xor    eax,eax
   646a7:	0f b6 4c 03 0d       	movzx  ecx,BYTE PTR [ebx+eax*1+0xd]
   646ac:	88 4c 03 51          	mov    BYTE PTR [ebx+eax*1+0x51],cl
   646b0:	8d b3 cb 3e 00 00    	lea    esi,[ebx+0x3ecb]
   646b6:	8b 3e                	mov    edi,DWORD PTR [esi]
   646b8:	83 ff ff             	cmp    edi,0xffffffff
   646bb:	74 09                	je     646c6 <setup_activate_row+0x2cb>
   646bd:	39 cf                	cmp    edi,ecx
   646bf:	74 05                	je     646c6 <setup_activate_row+0x2cb>
   646c1:	83 c6 08             	add    esi,0x8
   646c4:	eb f0                	jmp    646b6 <setup_activate_row+0x2bb>
   646c6:	8b 4e 04             	mov    ecx,DWORD PTR [esi+0x4]
   646c9:	89 4a 04             	mov    DWORD PTR [edx+0x4],ecx
   646cc:	40                   	inc    eax
   646cd:	83 c2 20             	add    edx,0x20
   646d0:	83 f8 06             	cmp    eax,0x6
   646d3:	75 d2                	jne    646a7 <setup_activate_row+0x2ac>
   646d5:	c7 83 f6 42 00 00 07 	mov    DWORD PTR [ebx+0x42f6],0x7
   646dc:	00 00 00
   646df:	e9 32 01 00 00       	jmp    64816 <setup_activate_row+0x41b>
   646e4:	31 c0                	xor    eax,eax
   646e6:	8a 54 03 51          	mov    dl,BYTE PTR [ebx+eax*1+0x51]
   646ea:	88 54 03 0d          	mov    BYTE PTR [ebx+eax*1+0xd],dl
   646ee:	40                   	inc    eax
   646ef:	83 f8 06             	cmp    eax,0x6
   646f2:	75 f2                	jne    646e6 <setup_activate_row+0x2eb>
   646f4:	e9 d4 fe ff ff       	jmp    645cd <setup_activate_row+0x1d2>
   646f9:	8d b3 d4 0a 00 00    	lea    esi,[ebx+0xad4]
   646ff:	89 cf                	mov    edi,ecx
   64701:	89 4d f0             	mov    DWORD PTR [ebp-0x10],ecx
   64704:	29 f7                	sub    edi,esi
   64706:	c1 ff 05             	sar    edi,0x5
   64709:	c7 83 6f 59 03 00 0a 	mov    DWORD PTR [ebx+0x3596f],0xa
   64710:	00 00 00
   64713:	31 c0                	xor    eax,eax
   64715:	89 83 6b 59 03 00    	mov    DWORD PTR [ebx+0x3596b],eax
   6471b:	89 f2                	mov    edx,esi
   6471d:	89 d8                	mov    eax,ebx
   6471f:	e8 60 fb ff ff       	call   64284 <option_release>
   64724:	53                   	push   ebx
   64725:	e8 ee f8 ff ff       	call   64018 <setup_draw_cursor>
   6472a:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
   6472d:	8b 41 04             	mov    eax,DWORD PTR [ecx+0x4]
   64730:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
   64733:	8d 83 13 26 00 00    	lea    eax,[ebx+0x2613]
   64739:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
   6473c:	58                   	pop    eax
   6473d:	8d 44 3b 06          	lea    eax,[ebx+edi*1+0x6]
   64741:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
   64744:	89 4d e4             	mov    DWORD PTR [ebp-0x1c],ecx
   64747:	e8 92 bd fa ff       	call   104de <setup_wait_frame>
   6474c:	53                   	push   ebx
   6474d:	e8 01 fa ff ff       	call   64153 <setup_present_frame>
   64752:	53                   	push   ebx
   64753:	e8 6e f9 ff ff       	call   640c6 <setup_draw_background>
   64758:	8b 83 6b 59 03 00    	mov    eax,DWORD PTR [ebx+0x3596b]
   6475e:	2b 83 70 41 02 00    	sub    eax,DWORD PTR [ebx+0x24170]
   64764:	5a                   	pop    edx
   64765:	59                   	pop    ecx
   64766:	85 c0                	test   eax,eax
   64768:	8b 4d e4             	mov    ecx,DWORD PTR [ebp-0x1c]
   6476b:	7f 12                	jg     6477f <setup_activate_row+0x384>
   6476d:	8b 83 6f 59 03 00    	mov    eax,DWORD PTR [ebx+0x3596f]
   64773:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
   64776:	8b 7d ec             	mov    edi,DWORD PTR [ebp-0x14]
   64779:	89 7d f0             	mov    DWORD PTR [ebp-0x10],edi
   6477c:	89 55 ec             	mov    DWORD PTR [ebp-0x14],edx
   6477f:	89 83 6b 59 03 00    	mov    DWORD PTR [ebx+0x3596b],eax
   64785:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
   64788:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   6478b:	89 4d e4             	mov    DWORD PTR [ebp-0x1c],ecx
   6478e:	56                   	push   esi
   6478f:	53                   	push   ebx
   64790:	e8 5e f7 ff ff       	call   63ef3 <setup_draw_menu>
   64795:	53                   	push   ebx
   64796:	e8 7d f8 ff ff       	call   64018 <setup_draw_cursor>
   6479b:	0f b6 83 6c 41 02 00 	movzx  eax,BYTE PTR [ebx+0x2416c]
   647a2:	8d 93 cb 3e 00 00    	lea    edx,[ebx+0x3ecb]
   647a8:	83 c4 0c             	add    esp,0xc
   647ab:	84 c0                	test   al,al
   647ad:	8b 4d e4             	mov    ecx,DWORD PTR [ebp-0x1c]
   647b0:	78 92                	js     64744 <setup_activate_row+0x349>
   647b2:	8b 7d e8             	mov    edi,DWORD PTR [ebp-0x18]
   647b5:	88 07                	mov    BYTE PTR [edi],al
   647b7:	8b 3a                	mov    edi,DWORD PTR [edx]
   647b9:	83 ff ff             	cmp    edi,0xffffffff
   647bc:	74 09                	je     647c7 <setup_activate_row+0x3cc>
   647be:	39 c7                	cmp    edi,eax
   647c0:	74 05                	je     647c7 <setup_activate_row+0x3cc>
   647c2:	83 c2 08             	add    edx,0x8
   647c5:	eb f0                	jmp    647b7 <setup_activate_row+0x3bc>
   647c7:	8b 42 04             	mov    eax,DWORD PTR [edx+0x4]
   647ca:	89 41 04             	mov    DWORD PTR [ecx+0x4],eax
   647cd:	80 38 9c             	cmp    BYTE PTR [eax],0x9c
   647d0:	0f 84 6e ff ff ff    	je     64744 <setup_activate_row+0x349>
   647d6:	e8 03 bd fa ff       	call   104de <setup_wait_frame>
   647db:	53                   	push   ebx
   647dc:	e8 72 f9 ff ff       	call   64153 <setup_present_frame>
   647e1:	53                   	push   ebx
   647e2:	e8 df f8 ff ff       	call   640c6 <setup_draw_background>
   647e7:	56                   	push   esi
   647e8:	53                   	push   ebx
   647e9:	e8 05 f7 ff ff       	call   63ef3 <setup_draw_menu>
   647ee:	83 c4 10             	add    esp,0x10
   647f1:	89 f2                	mov    edx,esi
   647f3:	89 d8                	mov    eax,ebx
   647f5:	8d 65 f4             	lea    esp,[ebp-0xc]
   647f8:	5b                   	pop    ebx
   647f9:	5e                   	pop    esi
   647fa:	5f                   	pop    edi
   647fb:	5d                   	pop    ebp
   647fc:	e9 83 fa ff ff       	jmp    64284 <option_release>
   64801:	89 7d 10             	mov    DWORD PTR [ebp+0x10],edi
   64804:	89 75 0c             	mov    DWORD PTR [ebp+0xc],esi
   64807:	89 4d 08             	mov    DWORD PTR [ebp+0x8],ecx
   6480a:	8d 65 f4             	lea    esp,[ebp-0xc]
   6480d:	5b                   	pop    ebx
   6480e:	5e                   	pop    esi
   6480f:	5f                   	pop    edi
   64810:	5d                   	pop    ebp
   64811:	e9 18 f4 ff ff       	jmp    63c2e <setup_menu_action>
   64816:	8d 65 f4             	lea    esp,[ebp-0xc]
   64819:	5b                   	pop    ebx
   6481a:	5e                   	pop    esi
   6481b:	5f                   	pop    edi
   6481c:	5d                   	pop    ebp
   6481d:	c3                   	ret
