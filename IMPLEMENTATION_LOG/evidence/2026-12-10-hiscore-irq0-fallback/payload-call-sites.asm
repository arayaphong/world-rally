2013-  150e5e:	89 9e db 2f 02 00    	mov    DWORD PTR [esi+0x22fdb],ebx
2014-  150e64:	ff 75 0c             	push   DWORD PTR [ebp+0xc]
2015-  150e67:	56                   	push   esi
2016:  150e68:	e8 a4 f8 ff ff       	call   150711 <hiscore_timer_start>
2017-  150e6d:	5a                   	pop    edx
2018-  150e6e:	59                   	pop    ecx
2019-  150e6f:	85 c0                	test   eax,eax
2020-  150e71:	75 05                	jne    150e78 <hiscore_run_scene+0xca>
2021:  150e73:	e8 13 ea ff ff       	call   14f88b <hiscore_start_legacy_timer>
2022-  150e78:	80 be 61 13 02 00 00 	cmp    BYTE PTR [esi+0x21361],0x0
2023-  150e7f:	74 0c                	je     150e8d <hiscore_run_scene+0xdf>
2024-  150e81:	56                   	push   esi
2112-  150f2a:	0f 84 95 00 00 00    	je     150fc5 <hiscore_run_scene+0x167>
2113-  150f30:	56                   	push   esi
2114:  150f31:	e8 99 eb ff ff       	call   14facf <hiscore_music_stop>
2115-  150f36:	58                   	pop    eax
2116-  150f37:	e9 89 00 00 00       	jmp    150fc5 <hiscore_run_scene+0x167>
--
2171-  150fe2:	e8 ac ea ff ff       	call   14fa93 <hiscore_music_fade>
2172-  150fe7:	56                   	push   esi
2173:  150fe8:	e8 e2 ea ff ff       	call   14facf <hiscore_music_stop>
2174-  150fed:	5a                   	pop    edx
2175-  150fee:	59                   	pop    ecx
157-  14f93c:	83 c4 08             	add    esp,0x8
158-  14f93f:	e9 da 0e eb ff       	jmp    81e <hiscore_le_keyboard_ack>
159-
160:0014f944 <hiscore_timer_error_message>:
161-  14f944:	48                   	dec    eax
162-  14f945:	49                   	dec    ecx
163-  14f946:	53                   	push   ebx
--
1326-  15061f:	53                   	push   ebx
1327-  150620:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
1328-  150623:	53                   	push   ebx
1329:  150624:	e8 ca ff ff ff       	call   1505f3 <hiscore_restore_shared>
1330-  150629:	c6 83 f1 2c 02 00 01 	mov    BYTE PTR [ebx+0x22cf1],0x1
1331-  150630:	c6 83 ef 2c 02 00 00 	mov    BYTE PTR [ebx+0x22cef],0x0
1332-  150637:	58                   	pop    eax
--
2103-  150f0e:	89 9e db 2f 02 00    	mov    DWORD PTR [esi+0x22fdb],ebx
2104-  150f14:	ff 75 0c             	push   DWORD PTR [ebp+0xc]
2105-  150f17:	56                   	push   esi
2106:  150f18:	e8 ae f8 ff ff       	call   1507cb <hiscore_timer_start>
2107-  150f1d:	5a                   	pop    edx
2108-  150f1e:	59                   	pop    ecx
2109-  150f1f:	85 c0                	test   eax,eax
--
2158-  150fbf:	74 2c                	je     150fed <hiscore_run_scene+0x18f>
2159-  150fc1:	eb 13                	jmp    150fd6 <hiscore_run_scene+0x178>
2160-  150fc3:	56                   	push   esi
2161:  150fc4:	e8 2a f6 ff ff       	call   1505f3 <hiscore_restore_shared>
2162-  150fc9:	c7 86 75 2b 02 00 0a 	mov    DWORD PTR [esi+0x22b75],0xa
2163-  150fd0:	00 00 00
2164-  150fd3:	5b                   	pop    ebx
