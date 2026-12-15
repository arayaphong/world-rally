
ROAD.LE:     file format binary


Disassembly of section .data:

0004cc93 <.data>:
   4cc93:	83 bd 14 01 00 00 ff 	cmp    DWORD PTR [ebp+0x114],0xffffffff
   4cc9a:	0f 85 b9 00 00 00    	jne    0x4cd59
   4cca0:	c7 85 0c 01 00 00 00 	mov    DWORD PTR [ebp+0x10c],0x0
   4cca7:	00 00 00

ROAD.LE:     file format binary


Disassembly of section .data:

00051e64 <.data>:
   51e64:	8b 86 14 01 00 00    	mov    eax,DWORD PTR [esi+0x114]
   51e6a:	83 c0 09             	add    eax,0x9
   51e6d:	83 be 0c 01 00 00 00 	cmp    DWORD PTR [esi+0x10c],0x0
   51e74:	7e 2a                	jle    0x51ea0
   51e76:	8b 1d 00 42 01 00    	mov    ebx,DWORD PTR ds:0x14200
   51e7c:	29 9e 0c 01 00 00    	sub    DWORD PTR [esi+0x10c],ebx

ROAD.LE:     file format binary


Disassembly of section .data:

00052a4d <.data>:
   52a4d:	83 be 0c 01 00 00 00 	cmp    DWORD PTR [esi+0x10c],0x0
   52a54:	7e 0a                	jle    0x52a60
   52a56:	81 a6 cc 00 00 00 ff 	and    DWORD PTR [esi+0xcc],0xfffeffff
   52a5d:	ff fe ff
