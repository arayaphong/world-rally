
build/phase-1-4-4/observer/rally-observer.bin:     file format binary


Disassembly of section .data:

000017e3 <.data>:
    17e3:	9c                   	pushf
    17e4:	66 60                	pushad
    17e6:	1e                   	push   ds
    17e7:	06                   	push   es
    17e8:	fc                   	cld
    17e9:	0e                   	push   cs
    17ea:	07                   	pop    es
    17eb:	89 d6                	mov    si,dx
    17ed:	bf b6 18             	mov    di,0x18b6
    17f0:	b9 3f 00             	mov    cx,0x3f
    17f3:	ac                   	lods   al,BYTE PTR ds:[si]
    17f4:	aa                   	stos   BYTE PTR es:[di],al
    17f5:	84 c0                	test   al,al
    17f7:	74 06                	je     0x17ff
    17f9:	e2 f8                	loop   0x17f3
    17fb:	26 c6 05 00          	mov    BYTE PTR es:[di],0x0
    17ff:	0e                   	push   cs
    1800:	1f                   	pop    ds
    1801:	c6 06 ae 18 00       	mov    BYTE PTR ds:0x18ae,0x0
    1806:	c7 06 b0 18 ff ff    	mov    WORD PTR ds:0x18b0,0xffff
    180c:	e8 39 00             	call   0x1848
    180f:	07                   	pop    es
    1810:	1f                   	pop    ds
    1811:	66 61                	popad
    1813:	9d                   	popf
    1814:	b8 00 4b             	mov    ax,0x4b00
    1817:	cd 21                	int    0x21
    1819:	e9 1c f2             	jmp    0xa38
    181c:	b8 00 4d             	mov    ax,0x4d00
    181f:	cd 21                	int    0x21
    1821:	9c                   	pushf
    1822:	66 60                	pushad
    1824:	1e                   	push   ds
    1825:	06                   	push   es
    1826:	fc                   	cld
    1827:	0e                   	push   cs
    1828:	1f                   	pop    ds
    1829:	80 3e b6 18 00       	cmp    BYTE PTR ds:0x18b6,0x0
    182e:	74 10                	je     0x1840
    1830:	a3 b0 18             	mov    ds:0x18b0,ax
    1833:	c6 06 ae 18 01       	mov    BYTE PTR ds:0x18ae,0x1
    1838:	e8 0d 00             	call   0x1848
    183b:	c6 06 b6 18 00       	mov    BYTE PTR ds:0x18b6,0x0
    1840:	07                   	pop    es
    1841:	1f                   	pop    ds
    1842:	66 61                	popad
    1844:	9d                   	popf
    1845:	e9 0f f2             	jmp    0xa57
    1848:	a0 f1 04             	mov    al,ds:0x4f1
    184b:	a2 af 18             	mov    ds:0x18af,al
    184e:	b8 40 00             	mov    ax,0x40
    1851:	8e c0                	mov    es,ax
    1853:	26 66 a1 6c 00       	mov    eax,es:0x6c
    1858:	66 a3 b2 18          	mov    ds:0x18b2,eax
    185c:	b8 00 a0             	mov    ax,0xa000
    185f:	8e d8                	mov    ds,ax
    1861:	0e                   	push   cs
    1862:	07                   	pop    es
    1863:	be 00 fa             	mov    si,0xfa00
    1866:	bf f6 18             	mov    di,0x18f6
    1869:	b9 db 00             	mov    cx,0xdb
    186c:	f3 a4                	rep movs BYTE PTR es:[di],BYTE PTR ds:[si]
    186e:	0e                   	push   cs
    186f:	1f                   	pop    ds
    1870:	ba 9f 18             	mov    dx,0x189f
    1873:	b8 02 3d             	mov    ax,0x3d02
    1876:	cd 21                	int    0x21
    1878:	73 09                	jae    0x1883
    187a:	b8 00 3c             	mov    ax,0x3c00
    187d:	31 c9                	xor    cx,cx
    187f:	cd 21                	int    0x21
    1881:	72 1b                	jb     0x189e
    1883:	89 c3                	mov    bx,ax
    1885:	31 c9                	xor    cx,cx
    1887:	31 d2                	xor    dx,dx
    1889:	b8 02 42             	mov    ax,0x4202
    188c:	cd 21                	int    0x21
    188e:	ba ae 18             	mov    dx,0x18ae
    1891:	b9 23 01             	mov    cx,0x123
    1894:	b8 00 40             	mov    ax,0x4000
    1897:	cd 21                	int    0x21
    1899:	b8 00 3e             	mov    ax,0x3e00
    189c:	cd 21                	int    0x21
    189e:	c3                   	ret
    189f:	43                   	inc    bx
    18a0:	3a 5c 48             	cmp    bl,BYTE PTR [si+0x48]
    18a3:	41                   	inc    cx
    18a4:	4e                   	dec    si
    18a5:	44                   	inc    sp
    18a6:	4f                   	dec    di
    18a7:	46                   	inc    si
    18a8:	46                   	inc    si
    18a9:	2e 42                	cs inc dx
    18ab:	49                   	dec    cx
    18ac:	4e                   	dec    si
	...
    19d1:	00 00                	add    BYTE PTR [bx+si],al
    19d3:	00 04                	add    BYTE PTR [si],al
    19d5:	00 00                	add    BYTE PTR [bx+si],al
    19d7:	00 18                	add    BYTE PTR [bx+si],bl
    19d9:	00 00                	add    BYTE PTR [bx+si],al
    19db:	00 05                	add    BYTE PTR [di],al
    19dd:	00 00                	add    BYTE PTR [bx+si],al
    19df:	00 47 4e             	add    BYTE PTR [bx+0x4e],al
    19e2:	55                   	push   bp
    19e3:	00 02                	add    BYTE PTR [bp+si],al
    19e5:	00 01                	add    BYTE PTR [bx+di],al
    19e7:	c0 04 00             	rol    BYTE PTR [si],0x0
    19ea:	00 00                	add    BYTE PTR [bx+si],al
    19ec:	00 00                	add    BYTE PTR [bx+si],al
    19ee:	00 00                	add    BYTE PTR [bx+si],al
    19f0:	01 00                	add    WORD PTR [bx+si],ax
    19f2:	01 c0                	add    ax,ax
    19f4:	04 00                	add    al,0x0
    19f6:	00 00                	add    BYTE PTR [bx+si],al
    19f8:	01 00                	add    WORD PTR [bx+si],ax
	...
