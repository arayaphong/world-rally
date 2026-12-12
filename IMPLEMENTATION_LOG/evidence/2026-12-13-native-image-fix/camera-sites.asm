
build/native-camera-repair/road.bin:     file format binary


Disassembly of section .data:

00030cb8 <.data+0x30cb8>:
   30cb8:	8b 46 4c             	mov    eax,DWORD PTR [esi+0x4c]
   30cbb:	a3 d8 91 04 00       	mov    ds:0x491d8,eax
   30cc0:	c7 05 c4 0f 03 00 01 	mov    DWORD PTR ds:0x30fc4,0x1
   30cc7:	00 00 00
   30cca:	c7 05 e4 0f 03 00 00 	mov    DWORD PTR ds:0x30fe4,0x0
   30cd1:	00 00 00
   30cd4:	8b 46 60             	mov    eax,DWORD PTR [esi+0x60]
   30cd7:	8b 5e 78             	mov    ebx,DWORD PTR [esi+0x78]
   30cda:	3b 5e 7c             	cmp    ebx,DWORD PTR [esi+0x7c]
   30cdd:	7d 06                	jge    0x30ce5
   30cdf:	03 46 78             	add    eax,DWORD PTR [esi+0x78]
   30ce2:	2b 46 7c             	sub    eax,DWORD PTR [esi+0x7c]
   30ce5:	3b 46 70             	cmp    eax,DWORD PTR [esi+0x70]
   30ce8:	7d 03                	jge    0x30ced
   30cea:	8b 46 70             	mov    eax,DWORD PTR [esi+0x70]
   30ced:	c1 f8 10             	sar    eax,0x10
   30cf0:	83 c0 63             	add    eax,0x63
   30cf3:	2b 05 f8 0f 03 00    	sub    eax,DWORD PTR ds:0x30ff8
   30cf9:	a3 e4 0f 03 00       	mov    ds:0x30fe4,eax

build/native-camera-repair/road.bin:     file format binary


Disassembly of section .data:

00030d58 <.data+0x30d58>:
   30d58:	8b 0d f0 0f 03 00    	mov    ecx,DWORD PTR ds:0x30ff0
   30d5e:	2b 0d ec 0f 03 00    	sub    ecx,DWORD PTR ds:0x30fec
   30d64:	81 f9 00 00 d0 02    	cmp    ecx,0x2d00000
   30d6a:	7c 0a                	jl     0x30d76
   30d6c:	81 2d f0 0f 03 00 00 	sub    DWORD PTR ds:0x30ff0,0x5a00000
   30d73:	00 a0 05
   30d76:	81 f9 00 00 30 fd    	cmp    ecx,0xfd300000
   30d7c:	7f 0a                	jg     0x30d88
   30d7e:	81 05 f0 0f 03 00 00 	add    DWORD PTR ds:0x30ff0,0x5a00000
   30d85:	00 a0 05
   30d88:	b9 01 00 00 00       	mov    ecx,0x1
   30d8d:	33 c0                	xor    eax,eax
   30d8f:	8b 1d ec 0f 03 00    	mov    ebx,DWORD PTR ds:0x30fec
   30d95:	2b 1d f0 0f 03 00    	sub    ebx,DWORD PTR ds:0x30ff0
   30d9b:	83 3d 3c 47 06 00 02 	cmp    DWORD PTR ds:0x6473c,0x2
   30da2:	7c 03                	jl     0x30da7
   30da4:	c1 fb 02             	sar    ebx,0x2
   30da7:	01 1d f0 0f 03 00    	add    DWORD PTR ds:0x30ff0,ebx
   30dad:	03 c3                	add    eax,ebx
   30daf:	e2 de                	loop   0x30d8f
   30db1:	8b c8                	mov    ecx,eax
   30db3:	8b d8                	mov    ebx,eax
   30db5:	c1 f8 10             	sar    eax,0x10
   30db8:	c1 e3 10             	shl    ebx,0x10
   30dbb:	a3 24 06 03 00       	mov    ds:0x30624,eax
   30dc0:	89 1d 34 06 03 00    	mov    DWORD PTR ds:0x30634,ebx
   30dc6:	8b c1                	mov    eax,ecx
   30dc8:	8b d8                	mov    ebx,eax
   30dca:	c1 f8 0f             	sar    eax,0xf
   30dcd:	c1 e3 11             	shl    ebx,0x11
   30dd0:	a3 28 06 03 00       	mov    ds:0x30628,eax
   30dd5:	89 1d 38 06 03 00    	mov    DWORD PTR ds:0x30638,ebx
   30ddb:	8b c1                	mov    eax,ecx
   30ddd:	8b d8                	mov    ebx,eax
   30ddf:	c1 f8 11             	sar    eax,0x11
   30de2:	c1 e3 0f             	shl    ebx,0xf
   30de5:	29 1d 38 06 03 00    	sub    DWORD PTR ds:0x30638,ebx
   30deb:	19 05 28 06 03 00    	sbb    DWORD PTR ds:0x30628,eax
   30df1:	a1 e0 0f 03 00       	mov    eax,ds:0x30fe0
   30df6:	01 05 f4 0f 03 00    	add    DWORD PTR ds:0x30ff4,eax
   30dfc:	a1 e4 0f 03 00       	mov    eax,ds:0x30fe4
   30e01:	01 05 f8 0f 03 00    	add    DWORD PTR ds:0x30ff8,eax

build/native-camera-repair/road.bin:     file format binary


Disassembly of section .data:

00030e83 <.data+0x30e83>:
   30e83:	83 3d c4 0f 03 00 00 	cmp    DWORD PTR ds:0x30fc4,0x0
   30e8a:	74 1f                	je     0x30eab
   30e8c:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   30e92:	8b 46 6c             	mov    eax,DWORD PTR [esi+0x6c]
   30e95:	2b 05 34 35 05 00    	sub    eax,DWORD PTR ds:0x53534
   30e9b:	c1 f8 03             	sar    eax,0x3
   30e9e:	01 05 34 35 05 00    	add    DWORD PTR ds:0x53534,eax
   30ea4:	e2 ec                	loop   0x30e92

build/native-camera-repair/road.bin:     file format binary


Disassembly of section .data:

00030f7d <.data+0x30f7d>:
   30f7d:	83 3d c0 0f 03 00 00 	cmp    DWORD PTR ds:0x30fc0,0x0
   30f84:	7e 37                	jle    0x30fbd
   30f86:	8b 0d 00 42 01 00    	mov    ecx,DWORD PTR ds:0x14200
   30f8c:	a1 c0 0f 03 00       	mov    eax,ds:0x30fc0
   30f91:	c1 f8 05             	sar    eax,0x5
   30f94:	29 05 c0 0f 03 00    	sub    DWORD PTR ds:0x30fc0,eax
   30f9a:	83 3d c0 0f 03 00 00 	cmp    DWORD PTR ds:0x30fc0,0x0
   30fa1:	7d 0a                	jge    0x30fad
   30fa3:	c7 05 c0 0f 03 00 00 	mov    DWORD PTR ds:0x30fc0,0x0
   30faa:	00 00 00
   30fad:	e2 dd                	loop   0x30f8c
   30faf:	a1 c0 0f 03 00       	mov    eax,ds:0x30fc0
   30fb4:	c1 f8 10             	sar    eax,0x10
   30fb7:	01 05 f8 0f 03 00    	add    DWORD PTR ds:0x30ff8,eax
   30fbd:	c3                   	ret

build/native-camera-repair/road.bin:     file format binary


Disassembly of section .data:

00059bde <.data+0x59bde>:
   59bde:	81 3d c0 0f 03 00 00 	cmp    DWORD PTR ds:0x30fc0,0x20000
   59be5:	00 02 00
   59be8:	0f 8f d9 00 00 00    	jg     0x59cc7
   59bee:	83 3d de 93 05 00 ba 	cmp    DWORD PTR ds:0x593de,0xffffffba
   59bf5:	0f 8e cc 00 00 00    	jle    0x59cc7
   59bfb:	a1 00 42 01 00       	mov    eax,ds:0x14200
   59c00:	29 05 de 93 05 00    	sub    DWORD PTR ds:0x593de,eax

build/native-camera-repair/road.bin:     file format binary


Disassembly of section .data:

00068047 <.data+0x68047>:
   68047:	c7 05 c0 0f 03 00 00 	mov    DWORD PTR ds:0x30fc0,0xc80000
   6804e:	00 c8 00
