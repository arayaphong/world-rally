
build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0000e13a <.data+0xe13a>:
    e13a:	66 50                	push   ax
    e13c:	b4 0f                	mov    ah,0xf
    e13e:	cd 10                	int    0x10
    e140:	f8                   	clc
    e141:	3c 13                	cmp    al,0x13
    e143:	75 03                	jne    0xe148
    e145:	f8                   	clc
    e146:	eb 03                	jmp    0xe14b
    e148:	f9                   	stc
    e149:	eb 00                	jmp    0xe14b
    e14b:	66 58                	pop    ax
    e14d:	c3                   	ret
