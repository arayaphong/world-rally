
build/road/phase-1-3-9/render-lap-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

0019e90c <road_hud_lap_abi>:
  19e90c:	60                   	pusha
  19e90d:	fc                   	cld
  19e90e:	89 e1                	mov    ecx,esp
  19e910:	e8 00 00 00 00       	call   19e915 <road_hud_lap_abi+0x9>
  19e915:	58                   	pop    eax
  19e916:	2d 15 e9 19 00       	sub    eax,0x19e915
  19e91b:	51                   	push   ecx
  19e91c:	50                   	push   eax
  19e91d:	e8 34 00 00 00       	call   19e956 <road_hud_draw_lap>
  19e922:	83 c4 08             	add    esp,0x8
  19e925:	61                   	popa
  19e926:	e9 96 b5 ea ff       	jmp    49ec1 <road_hud_lap_continue>

0019e92b <road_lap_draw_text>:
  19e92b:	57                   	push   edi
  19e92c:	8b 44 24 08          	mov    eax,DWORD PTR [esp+0x8]
  19e930:	8b 7c 24 0c          	mov    edi,DWORD PTR [esp+0xc]
  19e934:	e8 f4 59 e7 ff       	call   1432d <road_le_lap_text>
  19e939:	5f                   	pop    edi
  19e93a:	c3                   	ret

0019e93b <road_lap_draw_digit>:
  19e93b:	55                   	push   ebp
  19e93c:	57                   	push   edi
  19e93d:	56                   	push   esi
  19e93e:	53                   	push   ebx
  19e93f:	8b 44 24 14          	mov    eax,DWORD PTR [esp+0x14]
  19e943:	8b 7c 24 18          	mov    edi,DWORD PTR [esp+0x18]
  19e947:	bb 01 00 00 00       	mov    ebx,0x1
  19e94c:	e8 54 59 e7 ff       	call   142a5 <road_le_lap_number>
  19e951:	5b                   	pop    ebx
  19e952:	5e                   	pop    esi
  19e953:	5f                   	pop    edi
  19e954:	5d                   	pop    ebp
  19e955:	c3                   	ret

0019e956 <road_hud_draw_lap>:
  19e956:	55                   	push   ebp
  19e957:	89 e5                	mov    ebp,esp
  19e959:	57                   	push   edi
  19e95a:	56                   	push   esi
  19e95b:	53                   	push   ebx
  19e95c:	50                   	push   eax
  19e95d:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
  19e960:	8b b3 65 06 00 00    	mov    esi,DWORD PTR [ebx+0x665]
  19e966:	8d 83 28 46 01 00    	lea    eax,[ebx+0x14628]
  19e96c:	89 83 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],eax
  19e972:	c7 83 8d 43 01 00 08 	mov    DWORD PTR [ebx+0x1438d],0x8
  19e979:	00 00 00
  19e97c:	c7 83 91 43 01 00 63 	mov    DWORD PTR [ebx+0x14391],0x63
  19e983:	00 00 00
  19e986:	8d 86 98 5c 00 00    	lea    eax,[esi+0x5c98]
  19e98c:	50                   	push   eax
  19e98d:	8d 83 09 9e 04 00    	lea    eax,[ebx+0x49e09]
  19e993:	50                   	push   eax
  19e994:	e8 92 ff ff ff       	call   19e92b <road_lap_draw_text>
  19e999:	66 8b 93 4e 95 05 00 	mov    dx,WORD PTR [ebx+0x5954e]
  19e9a0:	0f b7 83 60 80 06 00 	movzx  eax,WORD PTR [ebx+0x68060]
  19e9a7:	59                   	pop    ecx
  19e9a8:	5f                   	pop    edi
  19e9a9:	66 39 d0             	cmp    ax,dx
  19e9ac:	7e 03                	jle    19e9b1 <road_hud_draw_lap+0x5b>
  19e9ae:	0f b7 c2             	movzx  eax,dx
  19e9b1:	8d 93 18 6c 01 00    	lea    edx,[ebx+0x16c18]
  19e9b7:	89 93 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],edx
  19e9bd:	89 55 f0             	mov    DWORD PTR [ebp-0x10],edx
  19e9c0:	c7 83 8d 43 01 00 08 	mov    DWORD PTR [ebx+0x1438d],0x8
  19e9c7:	00 00 00
  19e9ca:	c7 83 91 43 01 00 0b 	mov    DWORD PTR [ebx+0x14391],0xb
  19e9d1:	00 00 00
  19e9d4:	8d 8e d8 67 00 00    	lea    ecx,[esi+0x67d8]
  19e9da:	51                   	push   ecx
  19e9db:	50                   	push   eax
  19e9dc:	e8 5a ff ff ff       	call   19e93b <road_lap_draw_digit>
  19e9e1:	8d be e0 67 00 00    	lea    edi,[esi+0x67e0]
  19e9e7:	57                   	push   edi
  19e9e8:	8d 8b bc a0 04 00    	lea    ecx,[ebx+0x4a0bc]
  19e9ee:	51                   	push   ecx
  19e9ef:	e8 37 ff ff ff       	call   19e92b <road_lap_draw_text>
  19e9f4:	8b 55 f0             	mov    edx,DWORD PTR [ebp-0x10]
  19e9f7:	89 93 89 43 01 00    	mov    DWORD PTR [ebx+0x14389],edx
  19e9fd:	c7 83 8d 43 01 00 08 	mov    DWORD PTR [ebx+0x1438d],0x8
  19ea04:	00 00 00
  19ea07:	c7 83 91 43 01 00 0b 	mov    DWORD PTR [ebx+0x14391],0xb
  19ea0e:	00 00 00
  19ea11:	0f b7 9b 4e 95 05 00 	movzx  ebx,WORD PTR [ebx+0x5954e]
  19ea18:	81 c6 e8 67 00 00    	add    esi,0x67e8
  19ea1e:	56                   	push   esi
  19ea1f:	53                   	push   ebx
  19ea20:	e8 16 ff ff ff       	call   19e93b <road_lap_draw_digit>
  19ea25:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19ea28:	89 58 1c             	mov    DWORD PTR [eax+0x1c],ebx
  19ea2b:	89 38                	mov    DWORD PTR [eax],edi
  19ea2d:	83 c4 18             	add    esp,0x18
  19ea30:	8d 65 f4             	lea    esp,[ebp-0xc]
  19ea33:	5b                   	pop    ebx
  19ea34:	5e                   	pop    esi
  19ea35:	5f                   	pop    edi
  19ea36:	5d                   	pop    ebp
  19ea37:	c3                   	ret
