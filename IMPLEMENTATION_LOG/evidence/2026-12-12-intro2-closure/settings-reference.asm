# DOS roots and directory services 33998–33a36
build/intro2-closure/analysis/intro2-config.elf:     file format elf32-i386


Disassembly of section .text:

00033998 <intro2_directory_reference>:
   33998:	52                   	push   edx
   33999:	8a 12                	mov    dl,BYTE PTR [edx]
   3399b:	80 ea 41             	sub    dl,0x41
   3399e:	80 fa 1a             	cmp    dl,0x1a
   339a1:	7e 03                	jle    339a6 <intro2_directory_reference+0xe>
   339a3:	80 ea 20             	sub    dl,0x20
   339a6:	b4 0e                	mov    ah,0xe
   339a8:	cd 21                	int    0x21
   339aa:	5a                   	pop    edx
   339ab:	e8 2c ea ff ff       	call   323dc <wrf_entry+0x21d93>
   339b0:	83 3d b9 2e 03 00 14 	cmp    DWORD PTR ds:0x32eb9,0x14
   339b7:	7d 0d                	jge    339c6 <intro2_directory_reference+0x2e>
   339b9:	e8 7e ea ff ff       	call   3243c <wrf_entry+0x21df3>
   339be:	b4 3b                	mov    ah,0x3b
   339c0:	cd 21                	int    0x21
   339c2:	72 02                	jb     339c6 <intro2_directory_reference+0x2e>
   339c4:	f8                   	clc
   339c5:	c3                   	ret
   339c6:	f9                   	stc
   339c7:	c3                   	ret
   339c8:	c3                   	ret
   339c9:	52                   	push   edx
   339ca:	8a 12                	mov    dl,BYTE PTR [edx]
   339cc:	80 ea 41             	sub    dl,0x41
   339cf:	80 fa 1a             	cmp    dl,0x1a
   339d2:	7e 03                	jle    339d7 <intro2_directory_reference+0x3f>
   339d4:	80 ea 20             	sub    dl,0x20
   339d7:	b4 0e                	mov    ah,0xe
   339d9:	cd 21                	int    0x21
   339db:	5a                   	pop    edx
   339dc:	b4 3b                	mov    ah,0x3b
   339de:	cd 21                	int    0x21
   339e0:	72 02                	jb     339e4 <intro2_directory_reference+0x4c>
   339e2:	f8                   	clc
   339e3:	c3                   	ret
   339e4:	f9                   	stc
   339e5:	c3                   	ret
   339e6:	c3                   	ret

000339e7 <intro2_roots_reference>:
   339e7:	60                   	pusha
   339e8:	ba c9 37 03 00       	mov    edx,0x337c9
   339ed:	e8 11 ce fd ff       	call   10803 <wrf_entry+0x1ba>
   339f2:	ba c9 35 03 00       	mov    edx,0x335c9
   339f7:	b9 00 02 00 00       	mov    ecx,0x200
   339fc:	e8 b4 ce fd ff       	call   108b5 <wrf_entry+0x26c>
   33a01:	e8 5c ce fd ff       	call   10862 <wrf_entry+0x219>
   33a06:	bf c9 35 03 00       	mov    edi,0x335c9
   33a0b:	89 3d d3 37 03 00    	mov    DWORD PTR ds:0x337d3,edi
   33a11:	b0 0d                	mov    al,0xd
   33a13:	e8 f4 fd ff ff       	call   3380c <wrf_entry+0x231c3>
   33a18:	8b f8                	mov    edi,eax
   33a1a:	c6 07 00             	mov    BYTE PTR [edi],0x0
   33a1d:	83 c7 02             	add    edi,0x2
   33a20:	89 3d d7 37 03 00    	mov    DWORD PTR ds:0x337d7,edi
   33a26:	b0 0d                	mov    al,0xd
   33a28:	e8 df fd ff ff       	call   3380c <wrf_entry+0x231c3>
   33a2d:	8b f8                	mov    edi,eax
   33a2f:	c6 07 00             	mov    BYTE PTR [edi],0x0
   33a32:	83 c7 02             	add    edi,0x2
   33a35:	61                   	popa
   33a36:	c3                   	ret

# Configuration reader and applied settings 33a37–33d08
build/intro2-closure/analysis/intro2-config.elf:     file format elf32-i386


Disassembly of section .text:

00033a37 <intro2_config_reference>:
   33a37:	60                   	pusha
   33a38:	e8 aa ff ff ff       	call   339e7 <intro2_roots_reference>
   33a3d:	ba b9 35 03 00       	mov    edx,0x335b9
   33a42:	e8 a4 d1 fd ff       	call   10beb <wrf_entry+0x5a2>
   33a47:	72 1b                	jb     33a64 <intro2_config_reference+0x2d>
   33a49:	e8 b5 cd fd ff       	call   10803 <wrf_entry+0x1ba>
   33a4e:	72 14                	jb     33a64 <intro2_config_reference+0x2d>
   33a50:	ba 75 35 03 00       	mov    edx,0x33575
   33a55:	b9 44 00 00 00       	mov    ecx,0x44
   33a5a:	e8 56 ce fd ff       	call   108b5 <wrf_entry+0x26c>
   33a5f:	e8 fe cd fd ff       	call   10862 <wrf_entry+0x219>
   33a64:	c7 05 10 20 03 00 00 	mov    DWORD PTR ds:0x32010,0x0
   33a6b:	00 00 00
   33a6e:	80 3d 88 35 03 00 01 	cmp    BYTE PTR ds:0x33588,0x1
   33a75:	75 0d                	jne    33a84 <intro2_config_reference+0x4d>
   33a77:	e4 21                	in     al,0x21
   33a79:	66 50                	push   ax
   33a7b:	e8 cc e5 ff ff       	call   3204c <wrf_entry+0x21a03>
   33a80:	66 58                	pop    ax
   33a82:	e6 21                	out    0x21,al
   33a84:	8b 15 d7 37 03 00    	mov    edx,DWORD PTR ds:0x337d7
   33a8a:	e8 09 ff ff ff       	call   33998 <intro2_directory_reference>
   33a8f:	0f 82 71 02 00 00    	jb     33d06 <intro2_config_reference+0x2cf>
   33a95:	a0 7f 35 03 00       	mov    al,ds:0x3357f
   33a9a:	a2 fa 26 03 00       	mov    ds:0x326fa,al
   33a9f:	a0 76 35 03 00       	mov    al,ds:0x33576
   33aa4:	a2 83 39 05 00       	mov    ds:0x53983,al
   33aa9:	66 a1 77 35 03 00    	mov    ax,ds:0x33577
   33aaf:	66 a3 85 39 05 00    	mov    ds:0x53985,ax
   33ab5:	a0 79 35 03 00       	mov    al,ds:0x33579
   33aba:	a2 89 39 05 00       	mov    ds:0x53989,al
   33abf:	a0 7a 35 03 00       	mov    al,ds:0x3357a
   33ac4:	a2 8b 39 05 00       	mov    ds:0x5398b,al
   33ac9:	66 a1 7b 35 03 00    	mov    ax,ds:0x3357b
   33acf:	66 a3 87 39 05 00    	mov    ds:0x53987,ax
   33ad5:	0f b6 05 80 35 03 00 	movzx  eax,BYTE PTR ds:0x33580
   33adc:	a3 a1 39 05 00       	mov    ds:0x539a1,eax
   33ae1:	c7 05 9d 39 05 00 04 	mov    DWORD PTR ds:0x5399d,0x4
   33ae8:	00 00 00
   33aeb:	80 3d 7d 35 03 00 00 	cmp    BYTE PTR ds:0x3357d,0x0
   33af2:	75 0a                	jne    33afe <intro2_config_reference+0xc7>
   33af4:	c7 05 9d 39 05 00 00 	mov    DWORD PTR ds:0x5399d,0x0
   33afb:	00 00 00
   33afe:	a1 9d 39 05 00       	mov    eax,ds:0x5399d
   33b03:	03 05 a1 39 05 00    	add    eax,DWORD PTR ds:0x539a1
   33b09:	83 f8 00             	cmp    eax,0x0
   33b0c:	75 07                	jne    33b15 <intro2_config_reference+0xde>
   33b0e:	c6 05 83 39 05 00 00 	mov    BYTE PTR ds:0x53983,0x0
   33b15:	80 3d 83 39 05 00 00 	cmp    BYTE PTR ds:0x53983,0x0
   33b1c:	74 28                	je     33b46 <intro2_config_reference+0x10f>
   33b1e:	b8 00 00 00 00       	mov    eax,0x0
   33b23:	8a 15 7e 35 03 00    	mov    dl,BYTE PTR ds:0x3357e
   33b29:	3b 05 9d 39 05 00    	cmp    eax,DWORD PTR ds:0x5399d
   33b2f:	73 09                	jae    33b3a <intro2_config_reference+0x103>
   33b31:	e8 e1 6a 02 00       	call   5a617 <intro2_config_reference+0x26be0>
   33b36:	fe c0                	inc    al
   33b38:	eb ef                	jmp    33b29 <intro2_config_reference+0xf2>
   33b3a:	0f b6 05 81 35 03 00 	movzx  eax,BYTE PTR ds:0x33581
   33b41:	a3 99 39 05 00       	mov    ds:0x53999,eax
   33b46:	a0 82 35 03 00       	mov    al,ds:0x33582
   33b4b:	a2 42 00 01 00       	mov    ds:0x10042,al
   33b50:	a0 83 35 03 00       	mov    al,ds:0x33583
   33b55:	a2 43 00 01 00       	mov    ds:0x10043,al
   33b5a:	a0 84 35 03 00       	mov    al,ds:0x33584
   33b5f:	a2 44 00 01 00       	mov    ds:0x10044,al
   33b64:	a0 85 35 03 00       	mov    al,ds:0x33585
   33b69:	a2 45 00 01 00       	mov    ds:0x10045,al
   33b6e:	a0 86 35 03 00       	mov    al,ds:0x33586
   33b73:	a2 46 00 01 00       	mov    ds:0x10046,al
   33b78:	a0 87 35 03 00       	mov    al,ds:0x33587
   33b7d:	a2 47 00 01 00       	mov    ds:0x10047,al
   33b82:	83 3d 10 20 03 00 01 	cmp    DWORD PTR ds:0x32010,0x1
   33b89:	0f 85 84 00 00 00    	jne    33c13 <intro2_config_reference+0x1dc>
   33b8f:	c6 05 65 16 03 00 00 	mov    BYTE PTR ds:0x31665,0x0
   33b96:	a0 8a 35 03 00       	mov    al,ds:0x3358a
   33b9b:	a2 40 20 03 00       	mov    ds:0x32040,al
   33ba0:	a0 8b 35 03 00       	mov    al,ds:0x3358b
   33ba5:	a2 41 20 03 00       	mov    ds:0x32041,al
   33baa:	a0 8c 35 03 00       	mov    al,ds:0x3358c
   33baf:	a2 42 20 03 00       	mov    ds:0x32042,al
   33bb4:	a0 8d 35 03 00       	mov    al,ds:0x3358d
   33bb9:	a2 43 20 03 00       	mov    ds:0x32043,al
   33bbe:	a0 8e 35 03 00       	mov    al,ds:0x3358e
   33bc3:	a2 44 20 03 00       	mov    ds:0x32044,al
   33bc8:	a0 8f 35 03 00       	mov    al,ds:0x3358f
   33bcd:	a2 45 20 03 00       	mov    ds:0x32045,al
   33bd2:	a0 90 35 03 00       	mov    al,ds:0x33590
   33bd7:	a2 46 20 03 00       	mov    ds:0x32046,al
   33bdc:	a0 91 35 03 00       	mov    al,ds:0x33591
   33be1:	a2 47 20 03 00       	mov    ds:0x32047,al
   33be6:	a0 92 35 03 00       	mov    al,ds:0x33592
   33beb:	a2 48 20 03 00       	mov    ds:0x32048,al
   33bf0:	a0 93 35 03 00       	mov    al,ds:0x33593
   33bf5:	a2 49 20 03 00       	mov    ds:0x32049,al
   33bfa:	a0 94 35 03 00       	mov    al,ds:0x33594
   33bff:	a2 4a 20 03 00       	mov    ds:0x3204a,al
   33c04:	a0 95 35 03 00       	mov    al,ds:0x33595
   33c09:	a2 4b 20 03 00       	mov    ds:0x3204b,al
   33c0e:	e9 a2 00 00 00       	jmp    33cb5 <intro2_config_reference+0x27e>
   33c13:	a0 89 35 03 00       	mov    al,ds:0x33589
   33c18:	a2 65 16 03 00       	mov    ds:0x31665,al
   33c1d:	a0 8a 35 03 00       	mov    al,ds:0x3358a
   33c22:	a2 67 16 03 00       	mov    ds:0x31667,al
   33c27:	a0 8b 35 03 00       	mov    al,ds:0x3358b
   33c2c:	a2 69 16 03 00       	mov    ds:0x31669,al
   33c31:	a0 8c 35 03 00       	mov    al,ds:0x3358c
   33c36:	a2 6b 16 03 00       	mov    ds:0x3166b,al
   33c3b:	a0 8d 35 03 00       	mov    al,ds:0x3358d
   33c40:	a2 6d 16 03 00       	mov    ds:0x3166d,al
   33c45:	a0 8e 35 03 00       	mov    al,ds:0x3358e
   33c4a:	a2 6f 16 03 00       	mov    ds:0x3166f,al
   33c4f:	a0 8f 35 03 00       	mov    al,ds:0x3358f
   33c54:	a2 71 16 03 00       	mov    ds:0x31671,al
   33c59:	a0 90 35 03 00       	mov    al,ds:0x33590
   33c5e:	a2 73 16 03 00       	mov    ds:0x31673,al
   33c63:	a0 91 35 03 00       	mov    al,ds:0x33591
   33c68:	a2 75 16 03 00       	mov    ds:0x31675,al
   33c6d:	66 a1 96 35 03 00    	mov    ax,ds:0x33596
   33c73:	66 a3 9b 16 03 00    	mov    ds:0x3169b,ax
   33c79:	66 a1 98 35 03 00    	mov    ax,ds:0x33598
   33c7f:	66 a3 a1 16 03 00    	mov    ds:0x316a1,ax
   33c85:	66 a1 9a 35 03 00    	mov    ax,ds:0x3359a
   33c8b:	66 a3 9d 16 03 00    	mov    ds:0x3169d,ax
   33c91:	66 a1 9c 35 03 00    	mov    ax,ds:0x3359c
   33c97:	66 a3 a3 16 03 00    	mov    ds:0x316a3,ax
   33c9d:	66 a1 9e 35 03 00    	mov    ax,ds:0x3359e
   33ca3:	66 a3 9f 16 03 00    	mov    ds:0x3169f,ax
   33ca9:	66 a1 a0 35 03 00    	mov    ax,ds:0x335a0
   33caf:	66 a3 a5 16 03 00    	mov    ds:0x316a5,ax
   33cb5:	a0 b0 35 03 00       	mov    al,ds:0x335b0
   33cba:	a2 27 00 01 00       	mov    ds:0x10027,al
   33cbf:	a0 b1 35 03 00       	mov    al,ds:0x335b1
   33cc4:	a2 28 00 01 00       	mov    ds:0x10028,al
   33cc9:	0f b6 05 b2 35 03 00 	movzx  eax,BYTE PTR ds:0x335b2
   33cd0:	a3 29 00 01 00       	mov    ds:0x10029,eax
   33cd5:	a0 b3 35 03 00       	mov    al,ds:0x335b3
   33cda:	a2 2d 00 01 00       	mov    ds:0x1002d,al
   33cdf:	0f b6 05 b4 35 03 00 	movzx  eax,BYTE PTR ds:0x335b4
   33ce6:	a3 2e 00 01 00       	mov    ds:0x1002e,eax
   33ceb:	0f b6 05 b5 35 03 00 	movzx  eax,BYTE PTR ds:0x335b5
   33cf2:	a3 32 00 01 00       	mov    ds:0x10032,eax
   33cf7:	0f b6 05 b6 35 03 00 	movzx  eax,BYTE PTR ds:0x335b6
   33cfe:	a3 24 48 02 00       	mov    ds:0x24824,eax
   33d03:	61                   	popa
   33d04:	f8                   	clc
   33d05:	c3                   	ret
   33d06:	61                   	popa
   33d07:	f9                   	stc
   33d08:	c3                   	ret

# Mixer channel level write 5a617–5a639
build/intro2-closure/analysis/intro2-config.elf:     file format elf32-i386


Disassembly of section .text:

0005a617 <intro2_config_reference+0x26be0>:
   5a617:	80 fa 40             	cmp    dl,0x40
   5a61a:	7f 1d                	jg     5a639 <intro2_config_reference+0x26c02>
   5a61c:	80 fa 00             	cmp    dl,0x0
   5a61f:	7c 18                	jl     5a639 <intro2_config_reference+0x26c02>
   5a621:	50                   	push   eax
   5a622:	53                   	push   ebx
   5a623:	0f b6 c0             	movzx  eax,al
   5a626:	bb 4a 00 00 00       	mov    ebx,0x4a
   5a62b:	0f af d8             	imul   ebx,eax
   5a62e:	81 c3 14 41 05 00    	add    ebx,0x54114
   5a634:	88 53 1a             	mov    BYTE PTR [ebx+0x1a],dl
   5a637:	5b                   	pop    ebx
   5a638:	58                   	pop    eax
   5a639:	c3                   	ret
