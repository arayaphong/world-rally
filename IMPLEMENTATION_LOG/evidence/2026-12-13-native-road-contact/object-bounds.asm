
0004cde9 <.data+0x4cde9>:
   4cde9:	60                   	pusha
   4cdea:	bf ee bc 05 00       	mov    edi,0x5bcee
   4cdef:	0f b7 0d fe 58 04 00 	movzx  ecx,WORD PTR ds:0x458fe
   4cdf6:	bb e0 40 04 00       	mov    ebx,0x440e0
   4cdfb:	51                   	push   ecx
   4cdfc:	8b 33                	mov    esi,DWORD PTR [ebx]
   4cdfe:	83 c6 20             	add    esi,0x20
   4ce01:	ad                   	lods   eax,DWORD PTR ds:[esi]
   4ce02:	3d 54 41 4e 47       	cmp    eax,0x474e4154
   4ce07:	75 23                	jne    0x4ce2c
   4ce09:	b9 24 00 00 00       	mov    ecx,0x24
   4ce0e:	f3 a4                	rep movs BYTE PTR es:[edi],BYTE PTR ds:[esi]
   4ce10:	83 c3 04             	add    ebx,0x4
   4ce13:	59                   	pop    ecx
   4ce14:	e2 e5                	loop   0x4cdfb
   4ce16:	81 ff 6a c2 05 00    	cmp    edi,0x5c26a
   4ce1c:	7d 0e                	jge    0x4ce2c
   4ce1e:	c6 07 ff             	mov    BYTE PTR [edi],0xff
   4ce21:	47                   	inc    edi
   4ce22:	81 ff 6a c2 05 00    	cmp    edi,0x5c26a
   4ce28:	75 f4                	jne    0x4ce1e
   4ce2a:	61                   	popa
   4ce2b:	c3                   	ret
