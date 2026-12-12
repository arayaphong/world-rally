
build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00043315 <setup_audio_refresh>:
   43315:	60                   	pusha
   43316:	c7 05 f6 42 01 00 01 	mov    DWORD PTR ds:0x142f6,0x1
   4331d:	00 00 00

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00043c3f <setup_audio_refresh+0x92a>:
   43c3f:	50                   	push   eax
   43c40:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   43c43:	a2 01 00 01 00       	mov    ds:0x10001,al
   43c48:	3c 20                	cmp    al,0x20
   43c4a:	74 11                	je     43c5d <setup_audio_refresh+0x948>
   43c4c:	3c 21                	cmp    al,0x21
   43c4e:	74 2f                	je     43c7f <setup_audio_refresh+0x96a>
   43c50:	3c 22                	cmp    al,0x22
   43c52:	74 4d                	je     43ca1 <setup_audio_refresh+0x98c>
   43c54:	3c 10                	cmp    al,0x10
   43c56:	74 6b                	je     43cc3 <setup_audio_refresh+0x9ae>
   43c58:	e9 88 00 00 00       	jmp    43ce5 <setup_audio_refresh+0x9d0>
   43c5d:	66 c7 05 02 00 01 00 	mov    WORD PTR ds:0x10002,0x220
   43c64:	20 02
   43c66:	c6 05 04 00 01 00 05 	mov    BYTE PTR ds:0x10004,0x5
   43c6d:	c6 05 05 00 01 00 01 	mov    BYTE PTR ds:0x10005,0x1
   43c74:	66 c7 05 06 00 01 00 	mov    WORD PTR ds:0x10006,0x5622
   43c7b:	22 56
   43c7d:	eb 66                	jmp    43ce5 <setup_audio_refresh+0x9d0>
   43c7f:	66 c7 05 02 00 01 00 	mov    WORD PTR ds:0x10002,0x220
   43c86:	20 02
   43c88:	c6 05 04 00 01 00 05 	mov    BYTE PTR ds:0x10004,0x5
   43c8f:	c6 05 05 00 01 00 01 	mov    BYTE PTR ds:0x10005,0x1
   43c96:	66 c7 05 06 00 01 00 	mov    WORD PTR ds:0x10006,0x5622
   43c9d:	22 56
   43c9f:	eb 44                	jmp    43ce5 <setup_audio_refresh+0x9d0>
   43ca1:	66 c7 05 02 00 01 00 	mov    WORD PTR ds:0x10002,0x220
   43ca8:	20 02
   43caa:	c6 05 04 00 01 00 05 	mov    BYTE PTR ds:0x10004,0x5
   43cb1:	c6 05 05 00 01 00 01 	mov    BYTE PTR ds:0x10005,0x1
   43cb8:	66 c7 05 06 00 01 00 	mov    WORD PTR ds:0x10006,0x5622
   43cbf:	22 56
   43cc1:	eb 22                	jmp    43ce5 <setup_audio_refresh+0x9d0>
   43cc3:	66 c7 05 02 00 01 00 	mov    WORD PTR ds:0x10002,0x220
   43cca:	20 02
   43ccc:	c6 05 04 00 01 00 07 	mov    BYTE PTR ds:0x10004,0x7
   43cd3:	c6 05 05 00 01 00 01 	mov    BYTE PTR ds:0x10005,0x1
   43cda:	66 c7 05 06 00 01 00 	mov    WORD PTR ds:0x10006,0xac44
   43ce1:	44 ac
   43ce3:	eb 00                	jmp    43ce5 <setup_audio_refresh+0x9d0>
   43ce5:	58                   	pop    eax
   43ce6:	e8 2a f6 ff ff       	call   43315 <setup_audio_refresh>
   43ceb:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43cf2:	00 00 00
   43cf5:	c3                   	ret

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00043d2c <setup_audio_refresh+0xa17>:
   43d2c:	50                   	push   eax
   43d2d:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   43d30:	66 a3 02 00 01 00    	mov    ds:0x10002,ax
   43d36:	58                   	pop    eax
   43d37:	e8 d9 f5 ff ff       	call   43315 <setup_audio_refresh>
   43d3c:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43d43:	00 00 00
   43d46:	c3                   	ret

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00043d7d <setup_audio_refresh+0xa68>:
   43d7d:	50                   	push   eax
   43d7e:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   43d81:	a2 04 00 01 00       	mov    ds:0x10004,al
   43d86:	58                   	pop    eax
   43d87:	e8 89 f5 ff ff       	call   43315 <setup_audio_refresh>
   43d8c:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43d93:	00 00 00
   43d96:	c3                   	ret

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00043dcd <setup_audio_refresh+0xab8>:
   43dcd:	50                   	push   eax
   43dce:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   43dd1:	a2 05 00 01 00       	mov    ds:0x10005,al
   43dd6:	58                   	pop    eax
   43dd7:	e8 39 f5 ff ff       	call   43315 <setup_audio_refresh>
   43ddc:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43de3:	00 00 00
   43de6:	c3                   	ret

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00043e1d <setup_audio_refresh+0xb08>:
   43e1d:	50                   	push   eax
   43e1e:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   43e21:	66 a3 06 00 01 00    	mov    ds:0x10006,ax
   43e27:	58                   	pop    eax
   43e28:	e8 e8 f4 ff ff       	call   43315 <setup_audio_refresh>
   43e2d:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43e34:	00 00 00
   43e37:	c3                   	ret

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00043e6e <setup_audio_refresh+0xb59>:
   43e6e:	50                   	push   eax
   43e6f:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   43e72:	a2 0a 00 01 00       	mov    ds:0x1000a,al
   43e77:	58                   	pop    eax
   43e78:	e8 98 f4 ff ff       	call   43315 <setup_audio_refresh>
   43e7d:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43e84:	00 00 00
   43e87:	c3                   	ret

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00043ebe <setup_audio_refresh+0xba9>:
   43ebe:	50                   	push   eax
   43ebf:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   43ec2:	a2 0b 00 01 00       	mov    ds:0x1000b,al
   43ec7:	58                   	pop    eax
   43ec8:	e8 48 f4 ff ff       	call   43315 <setup_audio_refresh>
   43ecd:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43ed4:	00 00 00
   43ed7:	c3                   	ret

build/setup-options/symbolized.elf:     file format elf32-i386


Disassembly of section .text:

00043f0e <setup_audio_refresh+0xbf9>:
   43f0e:	50                   	push   eax
   43f0f:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
   43f12:	a2 0c 00 01 00       	mov    ds:0x1000c,al
   43f17:	58                   	pop    eax
   43f18:	e8 f8 f3 ff ff       	call   43315 <setup_audio_refresh>
   43f1d:	c7 05 fa 42 01 00 01 	mov    DWORD PTR ds:0x142fa,0x1
   43f24:	00 00 00
   43f27:	c3                   	ret
