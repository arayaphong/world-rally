
build/setup-sound-closure/analysis/sound.elf:     file format elf32-i386


Disassembly of section .text:

0004381c <setup_sound_accept_ref>:
   4381c:	50                   	push   eax
   4381d:	a0 01 00 01 00       	mov    al,ds:0x10001
   43822:	a2 83 d5 05 00       	mov    ds:0x5d583,al
   43827:	66 a1 02 00 01 00    	mov    ax,ds:0x10002
   4382d:	66 a3 85 d5 05 00    	mov    ds:0x5d585,ax
   43833:	80 3d 83 d5 05 00 00 	cmp    BYTE PTR ds:0x5d583,0x0
   4383a:	74 38                	je     43874 <setup_sound_accept_ref+0x58>
   4383c:	80 3d 83 d5 05 00 10 	cmp    BYTE PTR ds:0x5d583,0x10
   43843:	74 1d                	je     43862 <setup_sound_accept_ref+0x46>
   43845:	80 3d 83 d5 05 00 20 	cmp    BYTE PTR ds:0x5d583,0x20
   4384c:	74 1d                	je     4386b <setup_sound_accept_ref+0x4f>
   4384e:	80 3d 83 d5 05 00 21 	cmp    BYTE PTR ds:0x5d583,0x21
   43855:	74 14                	je     4386b <setup_sound_accept_ref+0x4f>
   43857:	80 3d 83 d5 05 00 22 	cmp    BYTE PTR ds:0x5d583,0x22
   4385e:	74 0b                	je     4386b <setup_sound_accept_ref+0x4f>
   43860:	eb 28                	jmp    4388a <setup_sound_accept_ref+0x6e>
   43862:	e8 c1 ff 02 00       	call   73828 <_binary_image_bin_size+0xfd33>
   43867:	72 21                	jb     4388a <setup_sound_accept_ref+0x6e>
   43869:	eb 09                	jmp    43874 <setup_sound_accept_ref+0x58>
   4386b:	e8 e2 fc 02 00       	call   73552 <_binary_image_bin_size+0xfa5d>
   43870:	72 18                	jb     4388a <setup_sound_accept_ref+0x6e>
   43872:	eb 00                	jmp    43874 <setup_sound_accept_ref+0x58>
   43874:	c7 05 f6 42 01 00 01 	mov    DWORD PTR ds:0x142f6,0x1
   4387b:	00 00 00
   4387e:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43885:	00 00 00
   43888:	58                   	pop    eax
   43889:	c3                   	ret
   4388a:	e8 4f cc fd ff       	call   204de <wrf_entry+0x56e>
   4388f:	e8 51 f9 ff ff       	call   431e5 <cfg_save+0x793>
   43894:	e8 03 f8 ff ff       	call   4309c <cfg_save+0x64a>
   43899:	50                   	push   eax
   4389a:	51                   	push   ecx
   4389b:	57                   	push   edi
   4389c:	c7 05 f9 42 03 00 98 	mov    DWORD PTR ds:0x342f9,0x34598
   438a3:	45 03 00
   438a6:	c7 05 fd 42 03 00 08 	mov    DWORD PTR ds:0x342fd,0x8
   438ad:	00 00 00
   438b0:	c7 05 01 43 03 00 63 	mov    DWORD PTR ds:0x34301,0x63
   438b7:	00 00 00
   438ba:	b8 2f 3c 01 00       	mov    eax,0x13c2f
   438bf:	b9 ff ff ff ff       	mov    ecx,0xffffffff
   438c4:	83 f9 ff             	cmp    ecx,0xffffffff
   438c7:	75 29                	jne    438f2 <setup_sound_accept_ref+0xd6>
   438c9:	50                   	push   eax
   438ca:	8b f8                	mov    edi,eax
   438cc:	b0 00                	mov    al,0x0
   438ce:	b9 ff ff 00 00       	mov    ecx,0xffff
   438d3:	57                   	push   edi
   438d4:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   438d6:	5f                   	pop    edi
   438d7:	f7 d9                	neg    ecx
   438d9:	81 c1 ff ff 00 00    	add    ecx,0xffff
   438df:	49                   	dec    ecx
   438e0:	0f af 0d fd 42 03 00 	imul   ecx,DWORD PTR ds:0x342fd
   438e7:	d1 e9                	shr    ecx,1
   438e9:	f7 d9                	neg    ecx
   438eb:	81 c1 a0 00 00 00    	add    ecx,0xa0
   438f1:	58                   	pop    eax
   438f2:	bf 5c 00 00 00       	mov    edi,0x5c
   438f7:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   438fd:	03 f9                	add    edi,ecx
   438ff:	03 3d d5 05 02 00    	add    edi,DWORD PTR ds:0x205d5
   43905:	e8 93 09 ff ff       	call   3429d <wrf_entry+0x1432d>
   4390a:	5f                   	pop    edi
   4390b:	59                   	pop    ecx
   4390c:	58                   	pop    eax
   4390d:	50                   	push   eax
   4390e:	51                   	push   ecx
   4390f:	57                   	push   edi
   43910:	c7 05 f9 42 03 00 98 	mov    DWORD PTR ds:0x342f9,0x34598
   43917:	45 03 00
   4391a:	c7 05 fd 42 03 00 08 	mov    DWORD PTR ds:0x342fd,0x8
   43921:	00 00 00
   43924:	c7 05 01 43 03 00 63 	mov    DWORD PTR ds:0x34301,0x63
   4392b:	00 00 00
   4392e:	b8 58 3c 01 00       	mov    eax,0x13c58
   43933:	b9 ff ff ff ff       	mov    ecx,0xffffffff
   43938:	83 f9 ff             	cmp    ecx,0xffffffff
   4393b:	75 29                	jne    43966 <setup_sound_accept_ref+0x14a>
   4393d:	50                   	push   eax
   4393e:	8b f8                	mov    edi,eax
   43940:	b0 00                	mov    al,0x0
   43942:	b9 ff ff 00 00       	mov    ecx,0xffff
   43947:	57                   	push   edi
   43948:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   4394a:	5f                   	pop    edi
   4394b:	f7 d9                	neg    ecx
   4394d:	81 c1 ff ff 00 00    	add    ecx,0xffff
   43953:	49                   	dec    ecx
   43954:	0f af 0d fd 42 03 00 	imul   ecx,DWORD PTR ds:0x342fd
   4395b:	d1 e9                	shr    ecx,1
   4395d:	f7 d9                	neg    ecx
   4395f:	81 c1 a0 00 00 00    	add    ecx,0xa0
   43965:	58                   	pop    eax
   43966:	bf 66 00 00 00       	mov    edi,0x66
   4396b:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   43971:	03 f9                	add    edi,ecx
   43973:	03 3d d5 05 02 00    	add    edi,DWORD PTR ds:0x205d5
   43979:	e8 1f 09 ff ff       	call   3429d <wrf_entry+0x1432d>
   4397e:	5f                   	pop    edi
   4397f:	59                   	pop    ecx
   43980:	58                   	pop    eax
   43981:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   43986:	0f ba e0 07          	bt     eax,0x7
   4398a:	0f 83 fa fe ff ff    	jae    4388a <setup_sound_accept_ref+0x6e>
   43990:	e8 49 cb fd ff       	call   204de <wrf_entry+0x56e>
   43995:	e8 4b f8 ff ff       	call   431e5 <cfg_save+0x793>
   4399a:	e8 fd f6 ff ff       	call   4309c <cfg_save+0x64a>
   4399f:	50                   	push   eax
   439a0:	51                   	push   ecx
   439a1:	57                   	push   edi
   439a2:	c7 05 f9 42 03 00 98 	mov    DWORD PTR ds:0x342f9,0x34598
   439a9:	45 03 00
   439ac:	c7 05 fd 42 03 00 08 	mov    DWORD PTR ds:0x342fd,0x8
   439b3:	00 00 00
   439b6:	c7 05 01 43 03 00 63 	mov    DWORD PTR ds:0x34301,0x63
   439bd:	00 00 00
   439c0:	b8 2f 3c 01 00       	mov    eax,0x13c2f
   439c5:	b9 ff ff ff ff       	mov    ecx,0xffffffff
   439ca:	83 f9 ff             	cmp    ecx,0xffffffff
   439cd:	75 29                	jne    439f8 <setup_sound_accept_ref+0x1dc>
   439cf:	50                   	push   eax
   439d0:	8b f8                	mov    edi,eax
   439d2:	b0 00                	mov    al,0x0
   439d4:	b9 ff ff 00 00       	mov    ecx,0xffff
   439d9:	57                   	push   edi
   439da:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   439dc:	5f                   	pop    edi
   439dd:	f7 d9                	neg    ecx
   439df:	81 c1 ff ff 00 00    	add    ecx,0xffff
   439e5:	49                   	dec    ecx
   439e6:	0f af 0d fd 42 03 00 	imul   ecx,DWORD PTR ds:0x342fd
   439ed:	d1 e9                	shr    ecx,1
   439ef:	f7 d9                	neg    ecx
   439f1:	81 c1 a0 00 00 00    	add    ecx,0xa0
   439f7:	58                   	pop    eax
   439f8:	bf 5c 00 00 00       	mov    edi,0x5c
   439fd:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   43a03:	03 f9                	add    edi,ecx
   43a05:	03 3d d5 05 02 00    	add    edi,DWORD PTR ds:0x205d5
   43a0b:	e8 8d 08 ff ff       	call   3429d <wrf_entry+0x1432d>
   43a10:	5f                   	pop    edi
   43a11:	59                   	pop    ecx
   43a12:	58                   	pop    eax
   43a13:	50                   	push   eax
   43a14:	51                   	push   ecx
   43a15:	57                   	push   edi
   43a16:	c7 05 f9 42 03 00 98 	mov    DWORD PTR ds:0x342f9,0x34598
   43a1d:	45 03 00
   43a20:	c7 05 fd 42 03 00 08 	mov    DWORD PTR ds:0x342fd,0x8
   43a27:	00 00 00
   43a2a:	c7 05 01 43 03 00 63 	mov    DWORD PTR ds:0x34301,0x63
   43a31:	00 00 00
   43a34:	b8 58 3c 01 00       	mov    eax,0x13c58
   43a39:	b9 ff ff ff ff       	mov    ecx,0xffffffff
   43a3e:	83 f9 ff             	cmp    ecx,0xffffffff
   43a41:	75 29                	jne    43a6c <setup_sound_accept_ref+0x250>
   43a43:	50                   	push   eax
   43a44:	8b f8                	mov    edi,eax
   43a46:	b0 00                	mov    al,0x0
   43a48:	b9 ff ff 00 00       	mov    ecx,0xffff
   43a4d:	57                   	push   edi
   43a4e:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   43a50:	5f                   	pop    edi
   43a51:	f7 d9                	neg    ecx
   43a53:	81 c1 ff ff 00 00    	add    ecx,0xffff
   43a59:	49                   	dec    ecx
   43a5a:	0f af 0d fd 42 03 00 	imul   ecx,DWORD PTR ds:0x342fd
   43a61:	d1 e9                	shr    ecx,1
   43a63:	f7 d9                	neg    ecx
   43a65:	81 c1 a0 00 00 00    	add    ecx,0xa0
   43a6b:	58                   	pop    eax
   43a6c:	bf 66 00 00 00       	mov    edi,0x66
   43a71:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   43a77:	03 f9                	add    edi,ecx
   43a79:	03 3d d5 05 02 00    	add    edi,DWORD PTR ds:0x205d5
   43a7f:	e8 19 08 ff ff       	call   3429d <wrf_entry+0x1432d>
   43a84:	5f                   	pop    edi
   43a85:	59                   	pop    ecx
   43a86:	58                   	pop    eax
   43a87:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   43a8c:	0f ba e0 07          	bt     eax,0x7
   43a90:	0f 82 fa fe ff ff    	jb     43990 <setup_sound_accept_ref+0x174>
   43a96:	e8 43 ca fd ff       	call   204de <wrf_entry+0x56e>
   43a9b:	e8 45 f7 ff ff       	call   431e5 <cfg_save+0x793>
   43aa0:	e8 f7 f5 ff ff       	call   4309c <cfg_save+0x64a>
   43aa5:	50                   	push   eax
   43aa6:	51                   	push   ecx
   43aa7:	57                   	push   edi
   43aa8:	c7 05 f9 42 03 00 98 	mov    DWORD PTR ds:0x342f9,0x34598
   43aaf:	45 03 00
   43ab2:	c7 05 fd 42 03 00 08 	mov    DWORD PTR ds:0x342fd,0x8
   43ab9:	00 00 00
   43abc:	c7 05 01 43 03 00 63 	mov    DWORD PTR ds:0x34301,0x63
   43ac3:	00 00 00
   43ac6:	b8 2f 3c 01 00       	mov    eax,0x13c2f
   43acb:	b9 ff ff ff ff       	mov    ecx,0xffffffff
   43ad0:	83 f9 ff             	cmp    ecx,0xffffffff
   43ad3:	75 29                	jne    43afe <setup_sound_accept_ref+0x2e2>
   43ad5:	50                   	push   eax
   43ad6:	8b f8                	mov    edi,eax
   43ad8:	b0 00                	mov    al,0x0
   43ada:	b9 ff ff 00 00       	mov    ecx,0xffff
   43adf:	57                   	push   edi
   43ae0:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   43ae2:	5f                   	pop    edi
   43ae3:	f7 d9                	neg    ecx
   43ae5:	81 c1 ff ff 00 00    	add    ecx,0xffff
   43aeb:	49                   	dec    ecx
   43aec:	0f af 0d fd 42 03 00 	imul   ecx,DWORD PTR ds:0x342fd
   43af3:	d1 e9                	shr    ecx,1
   43af5:	f7 d9                	neg    ecx
   43af7:	81 c1 a0 00 00 00    	add    ecx,0xa0
   43afd:	58                   	pop    eax
   43afe:	bf 5c 00 00 00       	mov    edi,0x5c
   43b03:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   43b09:	03 f9                	add    edi,ecx
   43b0b:	03 3d d5 05 02 00    	add    edi,DWORD PTR ds:0x205d5
   43b11:	e8 87 07 ff ff       	call   3429d <wrf_entry+0x1432d>
   43b16:	5f                   	pop    edi
   43b17:	59                   	pop    ecx
   43b18:	58                   	pop    eax
   43b19:	50                   	push   eax
   43b1a:	51                   	push   ecx
   43b1b:	57                   	push   edi
   43b1c:	c7 05 f9 42 03 00 98 	mov    DWORD PTR ds:0x342f9,0x34598
   43b23:	45 03 00
   43b26:	c7 05 fd 42 03 00 08 	mov    DWORD PTR ds:0x342fd,0x8
   43b2d:	00 00 00
   43b30:	c7 05 01 43 03 00 63 	mov    DWORD PTR ds:0x34301,0x63
   43b37:	00 00 00
   43b3a:	b8 58 3c 01 00       	mov    eax,0x13c58
   43b3f:	b9 ff ff ff ff       	mov    ecx,0xffffffff
   43b44:	83 f9 ff             	cmp    ecx,0xffffffff
   43b47:	75 29                	jne    43b72 <setup_sound_accept_ref+0x356>
   43b49:	50                   	push   eax
   43b4a:	8b f8                	mov    edi,eax
   43b4c:	b0 00                	mov    al,0x0
   43b4e:	b9 ff ff 00 00       	mov    ecx,0xffff
   43b53:	57                   	push   edi
   43b54:	f2 ae                	repnz scas al,BYTE PTR es:[edi]
   43b56:	5f                   	pop    edi
   43b57:	f7 d9                	neg    ecx
   43b59:	81 c1 ff ff 00 00    	add    ecx,0xffff
   43b5f:	49                   	dec    ecx
   43b60:	0f af 0d fd 42 03 00 	imul   ecx,DWORD PTR ds:0x342fd
   43b67:	d1 e9                	shr    ecx,1
   43b69:	f7 d9                	neg    ecx
   43b6b:	81 c1 a0 00 00 00    	add    ecx,0xa0
   43b71:	58                   	pop    eax
   43b72:	bf 66 00 00 00       	mov    edi,0x66
   43b77:	69 ff 40 01 00 00    	imul   edi,edi,0x140
   43b7d:	03 f9                	add    edi,ecx
   43b7f:	03 3d d5 05 02 00    	add    edi,DWORD PTR ds:0x205d5
   43b85:	e8 13 07 ff ff       	call   3429d <wrf_entry+0x1432d>
   43b8a:	5f                   	pop    edi
   43b8b:	59                   	pop    ecx
   43b8c:	58                   	pop    eax
   43b8d:	a0 6c 41 03 00       	mov    al,ds:0x3416c
   43b92:	0f ba e0 07          	bt     eax,0x7
   43b96:	0f 83 fa fe ff ff    	jae    43a96 <setup_sound_accept_ref+0x27a>
   43b9c:	58                   	pop    eax
   43b9d:	c3                   	ret
