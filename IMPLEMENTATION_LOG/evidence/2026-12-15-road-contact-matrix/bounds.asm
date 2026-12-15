   4c32c:	b9 04 00 00 00       	mov    ecx,0x4
   4c331:	83 3b ff             	cmp    DWORD PTR [ebx],0xffffffff
   4c334:	0f 84 f0 02 00 00    	je     0x4c62a
   4c33a:	0f bf 46 02          	movsx  eax,WORD PTR [esi+0x2]
   4c33e:	2d 90 01 00 00       	sub    eax,0x190
   4c343:	66 03 03             	add    ax,WORD PTR [ebx]
   4c346:	8b 55 44             	mov    edx,DWORD PTR [ebp+0x44]
   4c349:	66 83 c2 29          	add    dx,0x29
   4c34d:	66 3b c2             	cmp    ax,dx
   4c350:	0f 8f c8 02 00 00    	jg     0x4c61e
   4c356:	66 83 ea 52          	sub    dx,0x52
   4c35a:	66 2b 03             	sub    ax,WORD PTR [ebx]
   4c35d:	66 03 43 04          	add    ax,WORD PTR [ebx+0x4]
   4c3b5:	0f bf 46 04          	movsx  eax,WORD PTR [esi+0x4]
   4c3b9:	2b c2                	sub    eax,edx
   4c3bb:	66 03 43 02          	add    ax,WORD PTR [ebx+0x2]
   4c3bf:	8b 55 60             	mov    edx,DWORD PTR [ebp+0x60]
   4c3c2:	f7 da                	neg    edx
   4c3c4:	2b 55 78             	sub    edx,DWORD PTR [ebp+0x78]
   4c3c7:	03 55 7c             	add    edx,DWORD PTR [ebp+0x7c]
   4c3ca:	c1 fa 10             	sar    edx,0x10
   4c3cd:	66 3b d0             	cmp    dx,ax
   4c3d0:	0f 8c 48 02 00 00    	jl     0x4c61e
   4c3d6:	66 2b 43 02          	sub    ax,WORD PTR [ebx+0x2]
   4c3da:	66 03 43 06          	add    ax,WORD PTR [ebx+0x6]
   4c3de:	83 ea 2e             	sub    edx,0x2e
   4c3e1:	66 3b d0             	cmp    dx,ax
   4c3e4:	0f 8f 34 02 00 00    	jg     0x4c61e
   4c98e:	66 c1 ef 0c          	shr    di,0xc
   4c992:	81 3b 00 80 00 80    	cmp    DWORD PTR [ebx],0x80008000
   4c998:	0f 84 c9 03 00 00    	je     0x4cd67
   4c99e:	0f bf 46 02          	movsx  eax,WORD PTR [esi+0x2]
   4c9a2:	2d 90 01 00 00       	sub    eax,0x190
   4c9a7:	66 03 03             	add    ax,WORD PTR [ebx]
   4c9aa:	8b 55 44             	mov    edx,DWORD PTR [ebp+0x44]
   4c9ad:	66 83 c2 29          	add    dx,0x29
   4c9b1:	66 3b c2             	cmp    ax,dx
   4c9b4:	0f 8f a1 03 00 00    	jg     0x4cd5b
   4c9ba:	66 83 ea 52          	sub    dx,0x52
   4c9be:	66 2b 03             	sub    ax,WORD PTR [ebx]
   4c9c1:	66 03 43 04          	add    ax,WORD PTR [ebx+0x4]
   4c9c5:	66 3b c2             	cmp    ax,dx
   4c9fb:	8b d0                	mov    edx,eax
   4c9fd:	59                   	pop    ecx
   4c9fe:	0f bf 46 04          	movsx  eax,WORD PTR [esi+0x4]
   4ca02:	66 03 43 02          	add    ax,WORD PTR [ebx+0x2]
   4ca06:	66 2b c2             	sub    ax,dx
   4ca09:	8b 55 60             	mov    edx,DWORD PTR [ebp+0x60]
   4ca0c:	f7 da                	neg    edx
   4ca0e:	2b 55 78             	sub    edx,DWORD PTR [ebp+0x78]
   4ca11:	03 55 7c             	add    edx,DWORD PTR [ebp+0x7c]
   4ca14:	c1 fa 10             	sar    edx,0x10
   4ca17:	66 3b d0             	cmp    dx,ax
   4ca1a:	0f 8c 3b 03 00 00    	jl     0x4cd5b
   4ca20:	66 2b 43 02          	sub    ax,WORD PTR [ebx+0x2]
   4ca24:	66 03 43 06          	add    ax,WORD PTR [ebx+0x6]
   4ca28:	83 ea 2e             	sub    edx,0x2e
   4ca2b:	66 3b d0             	cmp    dx,ax
   4ca2e:	0f 8f 27 03 00 00    	jg     0x4cd5b
   4ca34:	0f ba a5 cc 00 00 00 	bt     DWORD PTR [ebp+0xcc],0x1
   4ca3b:	01
