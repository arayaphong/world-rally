
build/road/phase-1-3-9/surface-c/release/payload.elf:     file format elf32-i386


Disassembly of section .text:

00199ede <road_surface_abi>:
  199ede:	60                   	pusha
  199edf:	e8 00 00 00 00       	call   199ee4 <road_surface_abi+0x6>
  199ee4:	58                   	pop    eax
  199ee5:	2d e4 9e 19 00       	sub    eax,0x199ee4
  199eea:	50                   	push   eax
  199eeb:	56                   	push   esi
  199eec:	e8 16 00 00 00       	call   199f07 <road_surface_update>
  199ef1:	83 c4 08             	add    esp,0x8
  199ef4:	89 04 24             	mov    DWORD PTR [esp],eax
  199ef7:	8b 86 cc 00 00 00    	mov    eax,DWORD PTR [esi+0xcc]
  199efd:	89 44 24 08          	mov    DWORD PTR [esp+0x8],eax
  199f01:	61                   	popa
  199f02:	e9 32 68 eb ff       	jmp    50739 <road_surface_resume>

00199f07 <road_surface_update>:
  199f07:	55                   	push   ebp
  199f08:	89 e5                	mov    ebp,esp
  199f0a:	57                   	push   edi
  199f0b:	56                   	push   esi
  199f0c:	53                   	push   ebx
  199f0d:	83 ec 08             	sub    esp,0x8
  199f10:	8b 4d 08             	mov    ecx,DWORD PTR [ebp+0x8]
  199f13:	8b 41 24             	mov    eax,DWORD PTR [ecx+0x24]
  199f16:	c1 e8 06             	shr    eax,0x6
  199f19:	6b c0 0e             	imul   eax,eax,0xe
  199f1c:	8b 7d 0c             	mov    edi,DWORD PTR [ebp+0xc]
  199f1f:	8d 84 07 fe 84 06 00 	lea    eax,[edi+eax*1+0x684fe]
  199f26:	8b 59 44             	mov    ebx,DWORD PTR [ecx+0x44]
  199f29:	81 fb 70 fe ff ff    	cmp    ebx,0xfffffe70
  199f2f:	7d 06                	jge    199f37 <road_surface_update+0x30>
  199f31:	66 8b 40 04          	mov    ax,WORD PTR [eax+0x4]
  199f35:	eb 12                	jmp    199f49 <road_surface_update+0x42>
  199f37:	81 fb 90 01 00 00    	cmp    ebx,0x190
  199f3d:	7f 06                	jg     199f45 <road_surface_update+0x3e>
  199f3f:	66 8b 40 06          	mov    ax,WORD PTR [eax+0x6]
  199f43:	eb 04                	jmp    199f49 <road_surface_update+0x42>
  199f45:	66 8b 40 08          	mov    ax,WORD PTR [eax+0x8]
  199f49:	66 d1 e8             	shr    ax,1
  199f4c:	0f b7 c0             	movzx  eax,ax
  199f4f:	c1 e0 05             	shl    eax,0x5
  199f52:	8b 75 0c             	mov    esi,DWORD PTR [ebp+0xc]
  199f55:	8d bc 06 96 d2 04 00 	lea    edi,[esi+eax*1+0x4d296]
  199f5c:	8b 81 cc 00 00 00    	mov    eax,DWORD PTR [ecx+0xcc]
  199f62:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
  199f65:	0f b7 47 1c          	movzx  eax,WORD PTR [edi+0x1c]
  199f69:	66 85 c0             	test   ax,ax
  199f6c:	74 0d                	je     199f7b <road_surface_update+0x74>
  199f6e:	0f ba 65 f0 11       	bt     DWORD PTR [ebp-0x10],0x11
  199f73:	73 06                	jae    199f7b <road_surface_update+0x74>
  199f75:	89 81 3c 01 00 00    	mov    DWORD PTR [ecx+0x13c],eax
  199f7b:	8b 91 3c 01 00 00    	mov    edx,DWORD PTR [ecx+0x13c]
  199f81:	85 d2                	test   edx,edx
  199f83:	7f 0a                	jg     199f8f <road_surface_update+0x88>
  199f85:	31 db                	xor    ebx,ebx
  199f87:	89 99 44 01 00 00    	mov    DWORD PTR [ecx+0x144],ebx
  199f8d:	eb 3a                	jmp    199fc9 <road_surface_update+0xc2>
  199f8f:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  199f92:	8b 80 00 42 01 00    	mov    eax,DWORD PTR [eax+0x14200]
  199f98:	81 c3 7c 01 00 00    	add    ebx,0x17c
  199f9e:	81 fb f8 02 00 00    	cmp    ebx,0x2f8
  199fa4:	77 02                	ja     199fa8 <road_surface_update+0xa1>
  199fa6:	31 d2                	xor    edx,edx
  199fa8:	29 c2                	sub    edx,eax
  199faa:	89 91 3c 01 00 00    	mov    DWORD PTR [ecx+0x13c],edx
  199fb0:	03 81 40 01 00 00    	add    eax,DWORD PTR [ecx+0x140]
  199fb6:	83 f8 02             	cmp    eax,0x2
  199fb9:	7e 08                	jle    199fc3 <road_surface_update+0xbc>
  199fbb:	f7 91 44 01 00 00    	not    DWORD PTR [ecx+0x144]
  199fc1:	31 c0                	xor    eax,eax
  199fc3:	89 81 40 01 00 00    	mov    DWORD PTR [ecx+0x140],eax
  199fc9:	8b 41 78             	mov    eax,DWORD PTR [ecx+0x78]
  199fcc:	03 41 60             	add    eax,DWORD PTR [ecx+0x60]
  199fcf:	2b 41 7c             	sub    eax,DWORD PTR [ecx+0x7c]
  199fd2:	ba 00 00 24 ff       	mov    edx,0xff240000
  199fd7:	3d 00 00 c2 ff       	cmp    eax,0xffc20000
  199fdc:	7c 09                	jl     199fe7 <road_surface_update+0xe0>
  199fde:	66 83 7f 10 02       	cmp    WORD PTR [edi+0x10],0x2
  199fe3:	74 02                	je     199fe7 <road_surface_update+0xe0>
  199fe5:	31 d2                	xor    edx,edx
  199fe7:	89 91 c4 00 00 00    	mov    DWORD PTR [ecx+0xc4],edx
  199fed:	2b 41 70             	sub    eax,DWORD PTR [ecx+0x70]
  199ff0:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  199ff3:	3d ff ff 01 00       	cmp    eax,0x1ffff
  199ff8:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  199ffb:	0f 9e 80 85 06 05 00 	setle  BYTE PTR [eax+0x50685]
  19a002:	7e 06                	jle    19a00a <road_surface_update+0x103>
  19a004:	8d b8 76 d2 04 00    	lea    edi,[eax+0x4d276]
  19a00a:	66 8b 47 08          	mov    ax,WORD PTR [edi+0x8]
  19a00e:	66 89 81 ac 00 00 00 	mov    WORD PTR [ecx+0xac],ax
  19a015:	8b 37                	mov    esi,DWORD PTR [edi]
  19a017:	89 f0                	mov    eax,esi
  19a019:	f7 69 34             	imul   DWORD PTR [ecx+0x34]
  19a01c:	89 c3                	mov    ebx,eax
  19a01e:	0f ac d3 10          	shrd   ebx,edx,0x10
  19a022:	89 f0                	mov    eax,esi
  19a024:	f7 69 38             	imul   DWORD PTR [ecx+0x38]
  19a027:	89 c6                	mov    esi,eax
  19a029:	0f ac d6 10          	shrd   esi,edx,0x10
  19a02d:	66 83 b9 18 01 00 00 	cmp    WORD PTR [ecx+0x118],0x0
  19a034:	00 
  19a035:	7e 09                	jle    19a040 <road_surface_update+0x139>
  19a037:	89 d8                	mov    eax,ebx
  19a039:	c1 e8 02             	shr    eax,0x2
  19a03c:	01 c3                	add    ebx,eax
  19a03e:	01 f6                	add    esi,esi
  19a040:	81 7d ec ff ff 01 00 	cmp    DWORD PTR [ebp-0x14],0x1ffff
  19a047:	7f 19                	jg     19a062 <road_surface_update+0x15b>
  19a049:	8b 41 6c             	mov    eax,DWORD PTR [ecx+0x6c]
  19a04c:	89 c2                	mov    edx,eax
  19a04e:	d1 fa                	sar    edx,1
  19a050:	29 d3                	sub    ebx,edx
  19a052:	c1 f8 08             	sar    eax,0x8
  19a055:	0f ba 65 f0 1d       	bt     DWORD PTR [ebp-0x10],0x1d
  19a05a:	73 04                	jae    19a060 <road_surface_update+0x159>
  19a05c:	29 c6                	sub    esi,eax
  19a05e:	eb 02                	jmp    19a062 <road_surface_update+0x15b>
  19a060:	01 c6                	add    esi,eax
  19a062:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
  19a065:	80 b8 c0 ca 05 00 00 	cmp    BYTE PTR [eax+0x5cac0],0x0
  19a06c:	75 1f                	jne    19a08d <road_surface_update+0x186>
  19a06e:	f6 45 f0 01          	test   BYTE PTR [ebp-0x10],0x1
  19a072:	74 19                	je     19a08d <road_surface_update+0x186>
  19a074:	89 d8                	mov    eax,ebx
  19a076:	bb 0a 00 00 00       	mov    ebx,0xa
  19a07b:	99                   	cdq
  19a07c:	f7 fb                	idiv   ebx
  19a07e:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
  19a081:	8d 04 d2             	lea    eax,[edx+edx*8]
  19a084:	99                   	cdq
  19a085:	f7 fb                	idiv   ebx
  19a087:	6b 5d ec 09          	imul   ebx,DWORD PTR [ebp-0x14],0x9
  19a08b:	01 c3                	add    ebx,eax
  19a08d:	89 59 3c             	mov    DWORD PTR [ecx+0x3c],ebx
  19a090:	89 71 30             	mov    DWORD PTR [ecx+0x30],esi
  19a093:	8b 41 2c             	mov    eax,DWORD PTR [ecx+0x2c]
  19a096:	39 d8                	cmp    eax,ebx
  19a098:	7e 13                	jle    19a0ad <road_surface_update+0x1a6>
  19a09a:	29 f0                	sub    eax,esi
  19a09c:	89 41 2c             	mov    DWORD PTR [ecx+0x2c],eax
  19a09f:	8b 45 f0             	mov    eax,DWORD PTR [ebp-0x10]
  19a0a2:	25 ff ff ff df       	and    eax,0xdfffffff
  19a0a7:	89 81 cc 00 00 00    	mov    DWORD PTR [ecx+0xcc],eax
  19a0ad:	89 f8                	mov    eax,edi
  19a0af:	5a                   	pop    edx
  19a0b0:	59                   	pop    ecx
  19a0b1:	5b                   	pop    ebx
  19a0b2:	5e                   	pop    esi
  19a0b3:	5f                   	pop    edi
  19a0b4:	5d                   	pop    ebp
  19a0b5:	c3                   	ret
