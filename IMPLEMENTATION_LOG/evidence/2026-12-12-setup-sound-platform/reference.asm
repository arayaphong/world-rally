
build/setup-sound-platform/reference-symbolized.elf:     file format elf32-i386


Disassembly of section .text:

0004381c <setup_accept_sound_reference>:
   4381c:	50                   	push   eax
   4381d:	a0 01 00 01 00       	mov    al,ds:0x10001
   43822:	a2 83 d5 05 00       	mov    ds:0x5d583,al
   43827:	66 a1 02 00 01 00    	mov    ax,ds:0x10002
   4382d:	66 a3 85 d5 05 00    	mov    ds:0x5d585,ax
   43833:	80 3d 83 d5 05 00 00 	cmp    BYTE PTR ds:0x5d583,0x0
   4383a:	74 38                	je     43874 <setup_accept_sound_reference+0x58>
   4383c:	80 3d 83 d5 05 00 10 	cmp    BYTE PTR ds:0x5d583,0x10
   43843:	74 1d                	je     43862 <setup_accept_sound_reference+0x46>
   43845:	80 3d 83 d5 05 00 20 	cmp    BYTE PTR ds:0x5d583,0x20
   4384c:	74 1d                	je     4386b <setup_accept_sound_reference+0x4f>
   4384e:	80 3d 83 d5 05 00 21 	cmp    BYTE PTR ds:0x5d583,0x21
   43855:	74 14                	je     4386b <setup_accept_sound_reference+0x4f>
   43857:	80 3d 83 d5 05 00 22 	cmp    BYTE PTR ds:0x5d583,0x22
   4385e:	74 0b                	je     4386b <setup_accept_sound_reference+0x4f>
   43860:	eb 28                	jmp    4388a <setup_accept_sound_reference+0x6e>
   43862:	e8 c1 ff 02 00       	call   73828 <setup_gf1_probe_reference>
   43867:	72 21                	jb     4388a <setup_accept_sound_reference+0x6e>
   43869:	eb 09                	jmp    43874 <setup_accept_sound_reference+0x58>
   4386b:	e8 e2 fc 02 00       	call   73552 <setup_dsp_probe_reference>
   43870:	72 18                	jb     4388a <setup_accept_sound_reference+0x6e>
   43872:	eb 00                	jmp    43874 <setup_accept_sound_reference+0x58>
   43874:	c7 05 f6 42 01 00 01 	mov    DWORD PTR ds:0x142f6,0x1
   4387b:	00 00 00
   4387e:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43885:	00 00 00
   43888:	58                   	pop    eax
   43889:	c3                   	ret

build/setup-sound-platform/reference-symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00073552 <setup_dsp_probe_reference>:
   73552:	66 8b 15 85 d5 05 00 	mov    dx,WORD PTR ds:0x5d585
   73559:	66 83 c2 06          	add    dx,0x6
   7355d:	b0 01                	mov    al,0x1
   7355f:	ee                   	out    dx,al
   73560:	ec                   	in     al,dx
   73561:	ec                   	in     al,dx
   73562:	ec                   	in     al,dx
   73563:	ec                   	in     al,dx
   73564:	32 c0                	xor    al,al
   73566:	ee                   	out    dx,al
   73567:	66 83 c2 08          	add    dx,0x8
   7356b:	66 b9 e0 2e          	mov    cx,0x2ee0
   7356f:	ec                   	in     al,dx
   73570:	66 49                	dec    cx
   73572:	74 17                	je     7358b <setup_dsp_probe_reference+0x39>
   73574:	a8 80                	test   al,0x80
   73576:	74 f7                	je     7356f <setup_dsp_probe_reference+0x1d>
   73578:	66 b9 10 27          	mov    cx,0x2710
   7357c:	66 83 ea 04          	sub    dx,0x4
   73580:	ec                   	in     al,dx
   73581:	66 49                	dec    cx
   73583:	74 06                	je     7358b <setup_dsp_probe_reference+0x39>
   73585:	3c aa                	cmp    al,0xaa
   73587:	75 f7                	jne    73580 <setup_dsp_probe_reference+0x2e>
   73589:	f8                   	clc
   7358a:	c3                   	ret
   7358b:	f9                   	stc
   7358c:	c3                   	ret

build/setup-sound-platform/reference-symbolized.elf:     file format elf32-i386


Disassembly of section .text:

000737b2 <setup_dsp_probe_reference+0x260>:
   737b2:	66 52                	push   dx
   737b4:	66 50                	push   ax
   737b6:	66 ba 00 03          	mov    dx,0x300
   737ba:	ec                   	in     al,dx
   737bb:	ec                   	in     al,dx
   737bc:	ec                   	in     al,dx
   737bd:	ec                   	in     al,dx
   737be:	ec                   	in     al,dx
   737bf:	ec                   	in     al,dx
   737c0:	ec                   	in     al,dx
   737c1:	66 58                	pop    ax
   737c3:	66 5a                	pop    dx
   737c5:	c3                   	ret
   737c6:	66 52                	push   dx
   737c8:	66 8b 15 85 d5 05 00 	mov    dx,WORD PTR ds:0x5d585
   737cf:	66 81 c2 03 01       	add    dx,0x103
   737d4:	b0 43                	mov    al,0x43
   737d6:	ee                   	out    dx,al
   737d7:	66 42                	inc    dx
   737d9:	66 8b c3             	mov    ax,bx
   737dc:	66 ef                	out    dx,ax
   737de:	66 4a                	dec    dx
   737e0:	b0 44                	mov    al,0x44
   737e2:	ee                   	out    dx,al
   737e3:	66 83 c2 02          	add    dx,0x2
   737e7:	8b c3                	mov    eax,ebx
   737e9:	c1 e8 10             	shr    eax,0x10
   737ec:	ee                   	out    dx,al
   737ed:	66 83 c2 02          	add    dx,0x2
   737f1:	ec                   	in     al,dx
   737f2:	66 5a                	pop    dx
   737f4:	c3                   	ret
   737f5:	66 52                	push   dx
   737f7:	66 50                	push   ax
   737f9:	66 8b 15 85 d5 05 00 	mov    dx,WORD PTR ds:0x5d585
   73800:	66 81 c2 03 01       	add    dx,0x103
   73805:	b0 43                	mov    al,0x43
   73807:	ee                   	out    dx,al
   73808:	66 42                	inc    dx
   7380a:	66 8b c3             	mov    ax,bx
   7380d:	66 ef                	out    dx,ax
   7380f:	66 4a                	dec    dx
   73811:	b0 44                	mov    al,0x44
   73813:	ee                   	out    dx,al
   73814:	66 83 c2 02          	add    dx,0x2
   73818:	8b c3                	mov    eax,ebx
   7381a:	c1 e8 10             	shr    eax,0x10
   7381d:	ee                   	out    dx,al
   7381e:	66 83 c2 02          	add    dx,0x2
   73822:	66 58                	pop    ax
   73824:	ee                   	out    dx,al
   73825:	66 5a                	pop    dx
   73827:	c3                   	ret

00073828 <setup_gf1_probe_reference>:
   73828:	66 8b 15 85 d5 05 00 	mov    dx,WORD PTR ds:0x5d585
   7382f:	66 81 c2 03 01       	add    dx,0x103
   73834:	b0 4c                	mov    al,0x4c
   73836:	ee                   	out    dx,al
   73837:	66 83 c2 02          	add    dx,0x2
   7383b:	b0 00                	mov    al,0x0
   7383d:	ee                   	out    dx,al
   7383e:	e8 6f ff ff ff       	call   737b2 <setup_dsp_probe_reference+0x260>
   73843:	e8 6a ff ff ff       	call   737b2 <setup_dsp_probe_reference+0x260>
   73848:	66 83 ea 02          	sub    dx,0x2
   7384c:	b0 4c                	mov    al,0x4c
   7384e:	ee                   	out    dx,al
   7384f:	66 83 c2 02          	add    dx,0x2
   73853:	b0 01                	mov    al,0x1
   73855:	ee                   	out    dx,al
   73856:	b0 aa                	mov    al,0xaa
   73858:	bb 00 00 00 00       	mov    ebx,0x0
   7385d:	e8 93 ff ff ff       	call   737f5 <setup_dsp_probe_reference+0x2a3>
   73862:	b0 55                	mov    al,0x55
   73864:	bb 01 00 00 00       	mov    ebx,0x1
   73869:	e8 87 ff ff ff       	call   737f5 <setup_dsp_probe_reference+0x2a3>
   7386e:	bb 00 00 00 00       	mov    ebx,0x0
   73873:	e8 4e ff ff ff       	call   737c6 <setup_dsp_probe_reference+0x274>
   73878:	66 50                	push   ax
   7387a:	b0 00                	mov    al,0x0
   7387c:	e8 74 ff ff ff       	call   737f5 <setup_dsp_probe_reference+0x2a3>
   73881:	66 83 ea 02          	sub    dx,0x2
   73885:	b0 4c                	mov    al,0x4c
   73887:	ee                   	out    dx,al
   73888:	66 83 c2 02          	add    dx,0x2
   7388c:	b0 00                	mov    al,0x0
   7388e:	ee                   	out    dx,al
   7388f:	66 58                	pop    ax
   73891:	3c aa                	cmp    al,0xaa
   73893:	75 02                	jne    73897 <setup_gf1_probe_reference+0x6f>
   73895:	f8                   	clc
   73896:	c3                   	ret
   73897:	f9                   	stc
   73898:	c3                   	ret
