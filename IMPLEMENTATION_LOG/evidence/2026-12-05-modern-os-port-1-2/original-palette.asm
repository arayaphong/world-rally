
original-palette.bin:     file format binary


Disassembly of section .data:

0000026d <.data>:
 26d:	c8 00 00 00          	enter  $0x0,$0x0
 271:	1e                   	push   %ds
 272:	56                   	push   %si
 273:	c5 76 06             	lds    0x6(%bp),%si
 276:	ba c6 03             	mov    $0x3c6,%dx
 279:	b0 ff                	mov    $0xff,%al
 27b:	ee                   	out    %al,(%dx)
 27c:	b2 c8                	mov    $0xc8,%dl
 27e:	8b 4e 0c             	mov    0xc(%bp),%cx
 281:	8b 5e 0a             	mov    0xa(%bp),%bx
 284:	8a c3                	mov    %bl,%al
 286:	ee                   	out    %al,(%dx)
 287:	42                   	inc    %dx
 288:	ac                   	lods   %ds:(%si),%al
 289:	c0 e8 02             	shr    $0x2,%al
 28c:	ee                   	out    %al,(%dx)
 28d:	ac                   	lods   %ds:(%si),%al
 28e:	c0 e8 02             	shr    $0x2,%al
 291:	ee                   	out    %al,(%dx)
 292:	ac                   	lods   %ds:(%si),%al
 293:	c0 e8 02             	shr    $0x2,%al
 296:	ee                   	out    %al,(%dx)
 297:	4a                   	dec    %dx
 298:	43                   	inc    %bx
 299:	49                   	dec    %cx
 29a:	75 e8                	jne    0x284
 29c:	5e                   	pop    %si
 29d:	1f                   	pop    %ds
 29e:	c9                   	leave
 29f:	cb                   	lret
