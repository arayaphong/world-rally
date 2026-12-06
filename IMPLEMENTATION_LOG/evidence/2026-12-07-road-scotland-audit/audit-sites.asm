
# Build rank list · LE object 1 0x5c285, file 0x6a085
6a085: 66833d5295050000               cmp    WORD PTR ds:0x59552,0x0
6a08d: 0f85d0000000                   jne    0x6a163
6a093: bf64c30500                     mov    edi,0x5c364
6a098: b908000000                     mov    ecx,0x8
6a09d: c74704ffffffff                 mov    DWORD PTR [edi+0x4],0xffffffff
6a0a4: 83c608                         add    esi,0x8
6a0a7: e2f4                           loop   0x6a09d
6a0a9: a1f6840600                     mov    eax,ds:0x684f6
6a0ae: 2dfe840600                     sub    eax,0x684fe
6a0b3: 99                             cdq
6a0b4: bb0e000000                     mov    ebx,0xe
6a0b9: f7fb                           idiv   ebx
6a0bb: c1e006                         shl    eax,0x6
6a0be: 8be8                           mov    ebp,eax
6a0c0: be98f60400                     mov    esi,0x4f698
6a0c5: b908000000                     mov    ecx,0x8
6a0ca: 51                             push   ecx
6a0cb: 0fbf86a2000000                 movsx  eax,WORD PTR [esi+0xa2]
6a0d2: 0fafc5                         imul   eax,ebp
6a0d5: 034624                         add    eax,DWORD PTR [esi+0x24]
6a0d8: bf64c30500                     mov    edi,0x5c364
6a0dd: b907000000                     mov    ecx,0x7
6a0e2: 3b4704                         cmp    eax,DWORD PTR [edi+0x4]
6a0e5: 7f05                           jg     0x6a0ec
6a0e7: 83c708                         add    edi,0x8
6a0ea: e2f6                           loop   0x6a0e2
6a0ec: 56                             push   esi
6a0ed: 8bcf                           mov    ecx,edi
6a0ef: bfa4c30500                     mov    edi,0x5c3a4
6a0f4: 83ef08                         sub    edi,0x8
6a0f7: 8bf7                           mov    esi,edi
6a0f9: 83ee08                         sub    esi,0x8
6a0fc: 3bcf                           cmp    ecx,edi
6a0fe: 7412                           je     0x6a112
6a100: 8b1e                           mov    ebx,DWORD PTR [esi]
6a102: 891f                           mov    DWORD PTR [edi],ebx
6a104: 8b5e04                         mov    ebx,DWORD PTR [esi+0x4]
6a107: 895f04                         mov    DWORD PTR [edi+0x4],ebx
6a10a: 83ee08                         sub    esi,0x8
6a10d: 83ef08                         sub    edi,0x8
6a110: ebea                           jmp    0x6a0fc
6a112: 5e                             pop    esi
6a113: 8937                           mov    DWORD PTR [edi],esi
6a115: 894704                         mov    DWORD PTR [edi+0x4],eax
6a118: 81c648010000                   add    esi,0x148
6a11e: 59                             pop    ecx
6a11f: e2a9                           loop   0x6a0ca
6a121: be64c30500                     mov    esi,0x5c364
6a126: b908000000                     mov    ecx,0x8
6a12b: 8b06                           mov    eax,DWORD PTR [esi]
6a12d: 0fbaa0cc00000001               bt     DWORD PTR [eax+0xcc],0x1
6a135: 7205                           jb     0x6a13c
6a137: 83c608                         add    esi,0x8
6a13a: e2ef                           loop   0x6a12b
6a13c: 83b8e4000000ff                 cmp    DWORD PTR [eax+0xe4],0xffffffff
6a143: 7408                           je     0x6a14d
6a145: 8b80e4000000                   mov    eax,DWORD PTR [eax+0xe4]
6a14b: eb10                           jmp    0x6a15d
6a14d: 81ee64c30500                   sub    esi,0x5c364
6a153: 8bc6                           mov    eax,esi
6a155: 99                             cdq
6a156: bb08000000                     mov    ebx,0x8
6a15b: f7fb                           idiv   ebx
6a15d: 66a36c800600                   mov    ds:0x6806c,ax
6a163: c3                             ret

# Update moving objects · LE object 1 0x56594, file 0x64394
64394: beb4700500                     mov    esi,0x570b4
64399: 66833eff                       cmp    WORD PTR [esi],0xffff
6439d: 0f8456050000                   je     0x648f9
643a3: 807e0a00                       cmp    BYTE PTR [esi+0xa],0x0
643a7: 7558                           jne    0x64401
643a9: 817e1000800000                 cmp    DWORD PTR [esi+0x10],0x8000
643b0: 7d06                           jge    0x643b8
643b2: 66c7460affff                   mov    WORD PTR [esi+0xa],0xffff
643b8: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
643be: 8b460c                         mov    eax,DWORD PTR [esi+0xc]
643c1: 8bd8                           mov    ebx,eax
643c3: c1f805                         sar    eax,0x5
643c6: 29460c                         sub    DWORD PTR [esi+0xc],eax
643c9: 2b5e0c                         sub    ebx,DWORD PTR [esi+0xc]
643cc: 668bc3                         mov    ax,bx
643cf: c1fb10                         sar    ebx,0x10
643d2: 66014614                       add    WORD PTR [esi+0x14],ax
643d6: 66115e02                       adc    WORD PTR [esi+0x2],bx
643da: 8b4610                         mov    eax,DWORD PTR [esi+0x10]
643dd: 8bd8                           mov    ebx,eax
643df: c1f805                         sar    eax,0x5
643e2: 294610                         sub    DWORD PTR [esi+0x10],eax
643e5: 2b5e10                         sub    ebx,DWORD PTR [esi+0x10]
643e8: 668bc3                         mov    ax,bx
643eb: c1fb10                         sar    ebx,0x10
643ee: 66014616                       add    WORD PTR [esi+0x16],ax
643f2: 115e06                         adc    DWORD PTR [esi+0x6],ebx
643f5: e2c7                           loop   0x643be
643f7: e873050000                     call   0x6496f
643fc: e9f0040000                     jmp    0x648f1
64401: 807e0a01                       cmp    BYTE PTR [esi+0xa],0x1
64405: 0f8541010000                   jne    0x6454c
6440b: 0fb65e0b                       movzx  ebx,BYTE PTR [esi+0xb]
6440f: c1e303                         shl    ebx,0x3
64412: 81c334650500                   add    ebx,0x56534
64418: 43                             inc    ebx
64419: b900000000                     mov    ecx,0x0
6441e: ba07000000                     mov    edx,0x7
64423: 803b00                         cmp    BYTE PTR [ebx],0x0
64426: 7405                           je     0x6442d
64428: 41                             inc    ecx
64429: 43                             inc    ebx
6442a: 4a                             dec    edx
6442b: 75f6                           jne    0x64423
6442d: 83f900                         cmp    ecx,0x0
64430: 740d                           je     0x6443f
64432: e8e5040000                     call   0x6491c
64437: 0bc9                           or     ecx,ecx
64439: 0f8508010000                   jne    0x64547
6443f: 8bc6                           mov    eax,esi
64441: bffc6a0500                     mov    edi,0x56afc
64446: b908000000                     mov    ecx,0x8
6444b: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
6444d: 8bf0                           mov    esi,eax
6444f: 56                             push   esi
64450: 0fb65e0b                       movzx  ebx,BYTE PTR [esi+0xb]
64454: c1e303                         shl    ebx,0x3
64457: 81c334650500                   add    ebx,0x56534
6445d: bffc6a0500                     mov    edi,0x56afc
64462: b908000000                     mov    ecx,0x8
64467: 0fb603                         movzx  eax,BYTE PTR [ebx]
6446a: 660307                         add    ax,WORD PTR [edi]
6446d: 668906                         mov    WORD PTR [esi],ax
64470: 69c020050000                   imul   eax,eax,0x520
64476: 0516590300                     add    eax,0x35916
6447b: 0fb700                         movzx  eax,WORD PTR [eax]
6447e: 05b6ed0300                     add    eax,0x3edb6
64483: 668b4002                       mov    ax,WORD PTR [eax+0x2]
64487: 66d1e8                         shr    ax,1
6448a: 66894618                       mov    WORD PTR [esi+0x18],ax
6448e: 660fbe4320                     movsx  ax,BYTE PTR [ebx+0x20]
64493: 66034702                       add    ax,WORD PTR [edi+0x2]
64497: 66894602                       mov    WORD PTR [esi+0x2],ax
6449b: 660fbe4340                     movsx  ax,BYTE PTR [ebx+0x40]
644a0: 66034704                       add    ax,WORD PTR [edi+0x4]
644a4: 66894604                       mov    WORD PTR [esi+0x4],ax
644a8: 8b4706                         mov    eax,DWORD PTR [edi+0x6]
644ab: 894606                         mov    DWORD PTR [esi+0x6],eax
644ae: c6460a02                       mov    BYTE PTR [esi+0xa],0x2
644b2: c6460b04                       mov    BYTE PTR [esi+0xb],0x4
644b6: 66c746140000                   mov    WORD PTR [esi+0x14],0x0
644bc: 66c746160000                   mov    WORD PTR [esi+0x16],0x0
644c2: c6461e00                       mov    BYTE PTR [esi+0x1e],0x0
644c6: c6461f10                       mov    BYTE PTR [esi+0x1f],0x10
644ca: 284e1f                         sub    BYTE PTR [esi+0x1f],cl
644cd: 0fbe5320                       movsx  edx,BYTE PTR [ebx+0x20]
644d1: 0bd2                           or     edx,edx
644d3: 7802                           js     0x644d7
644d5: f7da                           neg    edx
644d7: c1e211                         shl    edx,0x11
644da: 0fbe4340                       movsx  eax,BYTE PTR [ebx+0x40]
644de: c1e012                         shl    eax,0x12
644e1: 03d0                           add    edx,eax
644e3: 8b470c                         mov    eax,DWORD PTR [edi+0xc]
644e6: 6bc032                         imul   eax,eax,0x32
644e9: 03c2                           add    eax,edx
644eb: 83f800                         cmp    eax,0x0
644ee: 7d02                           jge    0x644f2
644f0: 33c0                           xor    eax,eax
644f2: 894610                         mov    DWORD PTR [esi+0x10],eax
644f5: 0fbe5340                       movsx  edx,BYTE PTR [ebx+0x40]
644f9: d1fa                           sar    edx,1
644fb: 0fbe4320                       movsx  eax,BYTE PTR [ebx+0x20]
644ff: 03c2                           add    eax,edx
64501: c1e012                         shl    eax,0x12
64504: 8bd6                           mov    edx,esi
64506: c1ea04                         shr    edx,0x4
64509: 81e200000f00                   and    edx,0xf0000
6450f: 0fbae100                       bt     ecx,0x0
64513: 7302                           jae    0x64517
64515: f7da                           neg    edx
64517: 03c2                           add    eax,edx
64519: 89460c                         mov    DWORD PTR [esi+0xc],eax
6451c: 8bc6                           mov    eax,esi
6451e: c1e803                         shr    eax,0x3
64521: 83e03f                         and    eax,0x3f
64524: 83c03f                         add    eax,0x3f
64527: 88461a                         mov    BYTE PTR [esi+0x1a],al
6452a: c6461b00                       mov    BYTE PTR [esi+0x1b],0x0
6452e: 668b4604                       mov    ax,WORD PTR [esi+0x4]
64532: 6689461c                       mov    WORD PTR [esi+0x1c],ax
64536: 43                             inc    ebx
64537: 803b00                         cmp    BYTE PTR [ebx],0x0
6453a: 740a                           je     0x64546
6453c: 83c620                         add    esi,0x20
6453f: 49                             dec    ecx
64540: 0f8521ffffff                   jne    0x64467
64546: 5e                             pop    esi
64547: e9a5030000                     jmp    0x648f1
6454c: 807e0a02                       cmp    BYTE PTR [esi+0xa],0x2
64550: 0f85e0000000                   jne    0x64636
64556: 807e0b00                       cmp    BYTE PTR [esi+0xb],0x0
6455a: 7510                           jne    0x6456c
6455c: 66c7460affff                   mov    WORD PTR [esi+0xa],0xffff
64562: e8e3030000                     call   0x6494a
64567: e9c5000000                     jmp    0x64631
6456c: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
64572: 8b460c                         mov    eax,DWORD PTR [esi+0xc]
64575: 8bd8                           mov    ebx,eax
64577: c1f805                         sar    eax,0x5
6457a: 29460c                         sub    DWORD PTR [esi+0xc],eax
6457d: 2b5e0c                         sub    ebx,DWORD PTR [esi+0xc]
64580: 668bc3                         mov    ax,bx
64583: c1fb10                         sar    ebx,0x10
64586: 66014614                       add    WORD PTR [esi+0x14],ax
6458a: 66115e02                       adc    WORD PTR [esi+0x2],bx
6458e: 8b4610                         mov    eax,DWORD PTR [esi+0x10]
64591: 8bd8                           mov    ebx,eax
64593: c1f805                         sar    eax,0x5
64596: 3d00000800                     cmp    eax,0x80000
6459b: 7e05                           jle    0x645a2
6459d: b800000800                     mov    eax,0x80000
645a2: 294610                         sub    DWORD PTR [esi+0x10],eax
645a5: 2b5e10                         sub    ebx,DWORD PTR [esi+0x10]
645a8: 668bc3                         mov    ax,bx
645ab: c1fb10                         sar    ebx,0x10
645ae: 66014616                       add    WORD PTR [esi+0x16],ax
645b2: 115e06                         adc    DWORD PTR [esi+0x6],ebx
645b5: 0fb65e1a                       movzx  ebx,BYTE PTR [esi+0x1a]
645b9: d1eb                           shr    ebx,1
645bb: 0fb6461b                       movzx  eax,BYTE PTR [esi+0x1b]
645bf: fe461b                         inc    BYTE PTR [esi+0x1b]
645c2: 2bc3                           sub    eax,ebx
645c4: 0fafc0                         imul   eax,eax
645c7: c1e804                         shr    eax,0x4
645ca: 0fafdb                         imul   ebx,ebx
645cd: c1eb04                         shr    ebx,0x4
645d0: 2bd8                           sub    ebx,eax
645d2: f7db                           neg    ebx
645d4: 66035e1c                       add    bx,WORD PTR [esi+0x1c]
645d8: 668b4618                       mov    ax,WORD PTR [esi+0x18]
645dc: 66f7d8                         neg    ax
645df: 663bd8                         cmp    bx,ax
645e2: 7c13                           jl     0x645f7
645e4: 668bd8                         mov    bx,ax
645e7: 6648                           dec    ax
645e9: 6689461c                       mov    WORD PTR [esi+0x1c],ax
645ed: fe4e0b                         dec    BYTE PTR [esi+0xb]
645f0: c6461b00                       mov    BYTE PTR [esi+0x1b],0x0
645f4: d06e1a                         shr    BYTE PTR [esi+0x1a],1
645f7: 66895e04                       mov    WORD PTR [esi+0x4],bx
645fb: 49                             dec    ecx
645fc: 0f8570ffffff                   jne    0x64572
64602: 0fbe461f                       movsx  eax,BYTE PTR [esi+0x1f]
64606: 83e801                         sub    eax,0x1
64609: 3a461e                         cmp    al,BYTE PTR [esi+0x1e]
6460c: 7802                           js     0x64610
6460e: eb19                           jmp    0x64629
64610: 66c746040040                   mov    WORD PTR [esi+0x4],0x4000
64616: b010                           mov    al,0x10
64618: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
6461e: 005e1e                         add    BYTE PTR [esi+0x1e],bl
64621: 38461e                         cmp    BYTE PTR [esi+0x1e],al
64624: 7c03                           jl     0x64629
64626: 285e1e                         sub    BYTE PTR [esi+0x1e],bl
64629: 88461f                         mov    BYTE PTR [esi+0x1f],al
6462c: e83e030000                     call   0x6496f
64631: e9bb020000                     jmp    0x648f1
64636: 807e0a03                       cmp    BYTE PTR [esi+0xa],0x3
6463a: 0f85ae000000                   jne    0x646ee
64640: 668b5e12                       mov    bx,WORD PTR [esi+0x12]
64644: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
6464a: 668bc3                         mov    ax,bx
6464d: 662b4602                       sub    ax,WORD PTR [esi+0x2]
64651: 66c1f804                       sar    ax,0x4
64655: 66014602                       add    WORD PTR [esi+0x2],ax
64659: e2ef                           loop   0x6464a
6465b: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
64661: c1e30e                         shl    ebx,0xe
64664: 8b4e0c                         mov    ecx,DWORD PTR [esi+0xc]
64667: 03cb                           add    ecx,ebx
64669: 894e0c                         mov    DWORD PTR [esi+0xc],ecx
6466c: c1f910                         sar    ecx,0x10
6466f: 668b4604                       mov    ax,WORD PTR [esi+0x4]
64673: 66034610                       add    ax,WORD PTR [esi+0x10]
64677: 663d0000                       cmp    ax,0x0
6467b: 7d04                           jge    0x64681
6467d: 66014e04                       add    WORD PTR [esi+0x4],cx
64681: 8b4606                         mov    eax,DWORD PTR [esi+0x6]
64684: c1e806                         shr    eax,0x6
64687: 6bc00e                         imul   eax,eax,0xe
6468a: 05fe840600                     add    eax,0x684fe
6468f: 66837e0200                     cmp    WORD PTR [esi+0x2],0x0
64694: 7c0e                           jl     0x646a4
64696: 66817e022003                   cmp    WORD PTR [esi+0x2],0x320
6469c: 7f0c                           jg     0x646aa
6469e: 0fb75806                       movzx  ebx,WORD PTR [eax+0x6]
646a2: eb0a                           jmp    0x646ae
646a4: 0fb75804                       movzx  ebx,WORD PTR [eax+0x4]
646a8: eb04                           jmp    0x646ae
646aa: 0fb75808                       movzx  ebx,WORD PTR [eax+0x8]
646ae: 6683fb18                       cmp    bx,0x18
646b2: 7c1c                           jl     0x646d0
646b4: 66014e04                       add    WORD PTR [esi+0x4],cx
646b8: 66837e0432                     cmp    WORD PTR [esi+0x4],0x32
646bd: 7c2a                           jl     0x646e9
646bf: c7460c00000000                 mov    DWORD PTR [esi+0xc],0x0
646c6: c6460a01                       mov    BYTE PTR [esi+0xa],0x1
646ca: c6460b00                       mov    BYTE PTR [esi+0xb],0x0
646ce: eb19                           jmp    0x646e9
646d0: 668b4604                       mov    ax,WORD PTR [esi+0x4]
646d4: 66034610                       add    ax,WORD PTR [esi+0x10]
646d8: 663d0000                       cmp    ax,0x0
646dc: 7e0b                           jle    0x646e9
646de: 668b5e10                       mov    bx,WORD PTR [esi+0x10]
646e2: 66f7db                         neg    bx
646e5: 66895e04                       mov    WORD PTR [esi+0x4],bx
646e9: e903020000                     jmp    0x648f1
646ee: 807e0a04                       cmp    BYTE PTR [esi+0xa],0x4
646f2: 0f85f9000000                   jne    0x647f1
646f8: bd00000000                     mov    ebp,0x0
646fd: 837e1800                       cmp    DWORD PTR [esi+0x18],0x0
64701: 7e11                           jle    0x64714
64703: 8b2d00420100                   mov    ebp,DWORD PTR ds:0x14200
64709: c1e502                         shl    ebp,0x2
6470c: 296e18                         sub    DWORD PTR [esi+0x18],ebp
6470f: eb7f                           jmp    0x64790
64714: 8b7e02                         mov    edi,DWORD PTR [esi+0x2]
64717: 8b5606                         mov    edx,DWORD PTR [esi+0x6]
6471a: b905000000                     mov    ecx,0x5
6471f: e8f8010000                     call   0x6491c
64724: 83f900                         cmp    ecx,0x0
64727: 7562                           jne    0x6478b
64729: 56                             push   esi
6472a: b906000000                     mov    ecx,0x6
6472f: b8bb6a0500                     mov    eax,0x56abb
64734: 8b1df4a20500                   mov    ebx,DWORD PTR ds:0x5a2f4
6473a: 83c306                         add    ebx,0x6
6473d: 66891e                         mov    WORD PTR [esi],bx
64740: c6460a06                       mov    BYTE PTR [esi+0xa],0x6
64744: 897e14                         mov    DWORD PTR [esi+0x14],edi
64747: 83c003                         add    eax,0x3
6474a: 894610                         mov    DWORD PTR [esi+0x10],eax
6474d: 83e803                         sub    eax,0x3
64750: 8a18                           mov    bl,BYTE PTR [eax]
64752: 885e0b                         mov    BYTE PTR [esi+0xb],bl
64755: 0fbe5801                       movsx  ebx,BYTE PTR [eax+0x1]
64759: 6603df                         add    bx,di
6475c: 66895e02                       mov    WORD PTR [esi+0x2],bx
64760: c1cf10                         ror    edi,0x10
64763: 0fbe5802                       movsx  ebx,BYTE PTR [eax+0x2]
64767: 6603df                         add    bx,di
6476a: 66895e04                       mov    WORD PTR [esi+0x4],bx
6476e: c1c710                         rol    edi,0x10
64771: c6460c04                       mov    BYTE PTR [esi+0xc],0x4
64775: c6460d00                       mov    BYTE PTR [esi+0xd],0x0
64779: 8a5e0b                         mov    bl,BYTE PTR [esi+0xb]
6477c: 885e0e                         mov    BYTE PTR [esi+0xe],bl
6477f: 895606                         mov    DWORD PTR [esi+0x6],edx
64782: 83c009                         add    eax,0x9
64785: 83c620                         add    esi,0x20
64788: e2aa                           loop   0x64734
6478a: 5e                             pop    esi
6478b: e961010000                     jmp    0x648f1
64790: 837e14ff                       cmp    DWORD PTR [esi+0x14],0xffffffff
64794: 7505                           jne    0x6479b
64796: 016e06                         add    DWORD PTR [esi+0x6],ebp
64799: eb28                           jmp    0x647c3
6479b: 8b5e14                         mov    ebx,DWORD PTR [esi+0x14]
6479e: 8b5b24                         mov    ebx,DWORD PTR [ebx+0x24]
647a1: 2b5e18                         sub    ebx,DWORD PTR [esi+0x18]
647a4: 83fb00                         cmp    ebx,0x0
647a7: 7d17                           jge    0x647c0
647a9: a1f6840600                     mov    eax,ds:0x684f6
647ae: 2dfe840600                     sub    eax,0x684fe
647b3: c1e806                         shr    eax,0x6
647b6: 99                             cdq
647b7: b90e000000                     mov    ecx,0xe
647bc: f7f9                           idiv   ecx
647be: 03d8                           add    ebx,eax
647c0: 895e06                         mov    DWORD PTR [esi+0x6],ebx
647c3: 8b4618                         mov    eax,DWORD PTR [esi+0x18]
647c6: 8b5e0c                         mov    ebx,DWORD PTR [esi+0xc]
647c9: d1fb                           sar    ebx,1
647cb: 2bc3                           sub    eax,ebx
647cd: 0fafc0                         imul   eax,eax
647d0: 8b5e0c                         mov    ebx,DWORD PTR [esi+0xc]
647d3: d1fb                           sar    ebx,1
647d5: 0fafdb                         imul   ebx,ebx
647d8: 2bd8                           sub    ebx,eax
647da: c1fb07                         sar    ebx,0x7
647dd: 0fbf561c                       movsx  edx,WORD PTR [esi+0x1c]
647e1: 2bd3                           sub    edx,ebx
647e3: 66895604                       mov    WORD PTR [esi+0x4],dx
647e7: e883010000                     call   0x6496f
647ec: e900010000                     jmp    0x648f1
647f1: 807e0a05                       cmp    BYTE PTR [esi+0xa],0x5
647f5: 755f                           jne    0x64856
647f7: 0fb7460e                       movzx  eax,WORD PTR [esi+0xe]
647fb: 25ff030000                     and    eax,0x3ff
64800: 2d00020000                     sub    eax,0x200
64805: f7e8                           imul   eax
64807: bb00800000                     mov    ebx,0x8000
6480c: f7fb                           idiv   ebx
6480e: 66817e0eff03                   cmp    WORD PTR [esi+0xe],0x3ff
64814: 7e05                           jle    0x6481b
64816: f7d8                           neg    eax
64818: 83c010                         add    eax,0x10
6481b: 6603460c                       add    ax,WORD PTR [esi+0xc]
6481f: 66894604                       mov    WORD PTR [esi+0x4],ax
64823: 0fb7460e                       movzx  eax,WORD PTR [esi+0xe]
64827: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
6482d: c1e306                         shl    ebx,0x6
64830: 03c3                           add    eax,ebx
64832: 3d00080000                     cmp    eax,0x800
64837: 7c05                           jl     0x6483e
64839: 2d00080000                     sub    eax,0x800
6483e: 6689460e                       mov    WORD PTR [esi+0xe],ax
64842: 807e0b00                       cmp    BYTE PTR [esi+0xb],0x0
64846: 0f84a5000000                   je     0x648f1
6484c: e8f9000000                     call   0x6494a
64851: e99b000000                     jmp    0x648f1
64856: 807e0a06                       cmp    BYTE PTR [esi+0xa],0x6
6485a: 0f8591000000                   jne    0x648f1
64860: a100420100                     mov    eax,ds:0x14200
64865: 8a5e0e                         mov    bl,BYTE PTR [esi+0xe]
64868: 2ad8                           sub    bl,al
6486a: 793a                           jns    0x648a6
6486c: 8a5e0b                         mov    bl,BYTE PTR [esi+0xb]
6486f: fe460d                         inc    BYTE PTR [esi+0xd]
64872: 80660d01                       and    BYTE PTR [esi+0xd],0x1
64876: 752e                           jne    0x648a6
64878: 8b4610                         mov    eax,DWORD PTR [esi+0x10]
6487b: 83461002                       add    DWORD PTR [esi+0x10],0x2
6487f: 8b7e14                         mov    edi,DWORD PTR [esi+0x14]
64882: 0fbe08                         movsx  ecx,BYTE PTR [eax]
64885: 6603cf                         add    cx,di
64888: 66894e02                       mov    WORD PTR [esi+0x2],cx
6488c: c1ef10                         shr    edi,0x10
6488f: 0fbe4801                       movsx  ecx,BYTE PTR [eax+0x1]
64893: 6603cf                         add    cx,di
64896: 66894e04                       mov    WORD PTR [esi+0x4],cx
6489a: fe4e0c                         dec    BYTE PTR [esi+0xc]
6489d: 7507                           jne    0x648a6
6489f: e8a6000000                     call   0x6494a
648a4: eb4b                           jmp    0x648f1
648a6: 885e0e                         mov    BYTE PTR [esi+0xe],bl
648a9: 0fb6460d                       movzx  eax,BYTE PTR [esi+0xd]
648ad: 0305f4a20500                   add    eax,DWORD PTR ds:0x5a2f4
648b3: 83c006                         add    eax,0x6
648b6: 668906                         mov    WORD PTR [esi],ax
648b9: eb36                           jmp    0x648f1
648f1: 83c620                         add    esi,0x20
648f4: e9a0faffff                     jmp    0x64399
648f9: c3                             ret

# Reserve object entries · LE object 1 0x56b1c, file 0x6491c
6491c: 53                             push   ebx
6491d: 56                             push   esi
6491e: 57                             push   edi
6491f: 6bc920                         imul   ecx,ecx,0x20
64922: bf94900500                     mov    edi,0x59094
64927: 2bf9                           sub    edi,ecx
64929: 3bf7                           cmp    esi,edi
6492b: 7d19                           jge    0x64946
6492d: 8bde                           mov    ebx,esi
6492f: 8bf7                           mov    esi,edi
64931: 03f9                           add    edi,ecx
64933: b908000000                     mov    ecx,0x8
64938: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
6493a: 83ee40                         sub    esi,0x40
6493d: 83ef40                         sub    edi,0x40
64940: 3bfb                           cmp    edi,ebx
64942: 75ef                           jne    0x64933
64944: 33c9                           xor    ecx,ecx
64946: 5f                             pop    edi
64947: 5e                             pop    esi
64948: 5b                             pop    ebx
64949: c3                             ret

# Remove object entry · LE object 1 0x56b4a, file 0x6494a
6494a: 56                             push   esi
6494b: 8bfe                           mov    edi,esi
6494d: 83c620                         add    esi,0x20
64950: b9b4900500                     mov    ecx,0x590b4
64955: 2bcf                           sub    ecx,edi
64957: 8bd9                           mov    ebx,ecx
64959: c1e902                         shr    ecx,0x2
6495c: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
6495e: 5e                             pop    esi
6495f: 3b35806c0500                   cmp    esi,DWORD PTR ds:0x56c80
64965: 7d07                           jge    0x6496e
64967: 832d806c050020                 sub    DWORD PTR ds:0x56c80,0x20
6496e: c3                             ret

# Wrap and sort object entry · LE object 1 0x56b6f, file 0x6496f
6496f: a1f6840600                     mov    eax,ds:0x684f6
64974: 2dfe840600                     sub    eax,0x684fe
64979: bb0e000000                     mov    ebx,0xe
6497e: 99                             cdq
6497f: f7fb                           idiv   ebx
64981: 6bc040                         imul   eax,eax,0x40
64984: 394606                         cmp    DWORD PTR [esi+0x6],eax
64987: 7c03                           jl     0x6498c
64989: 294606                         sub    DWORD PTR [esi+0x6],eax
6498c: 837e0600                       cmp    DWORD PTR [esi+0x6],0x0
64990: 7d03                           jge    0x64995
64992: 014606                         add    DWORD PTR [esi+0x6],eax
64995: 33db                           xor    ebx,ebx
64997: 8b4606                         mov    eax,DWORD PTR [esi+0x6]
6499a: 837ee6ff                       cmp    DWORD PTR [esi-0x1a],0xffffffff
6499e: 7407                           je     0x649a7
649a0: 3946e6                         cmp    DWORD PTR [esi-0x1a],eax
649a3: 7c02                           jl     0x649a7
649a5: f6d3                           not    bl
649a7: 837e26ff                       cmp    DWORD PTR [esi+0x26],0xffffffff
649ab: 7407                           je     0x649b4
649ad: 394626                         cmp    DWORD PTR [esi+0x26],eax
649b0: 7d02                           jge    0x649b4
649b2: f6d7                           not    bh
649b4: 6683fb00                       cmp    bx,0x0
649b8: 744b                           je     0x64a05
649ba: 6683fbff                       cmp    bx,0xffff
649be: 0f8482000000                   je     0x64a46
649c4: 80fbff                         cmp    bl,0xff
649c7: 743d                           je     0x64a06
649c9: 56                             push   esi
649ca: b908000000                     mov    ecx,0x8
649cf: bffc6a0500                     mov    edi,0x56afc
649d4: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
649d6: 8bfe                           mov    edi,esi
649d8: 83ef20                         sub    edi,0x20
649db: 33c9                           xor    ecx,ecx
649dd: 8b4706                         mov    eax,DWORD PTR [edi+0x6]
649e0: 8bdf                           mov    ebx,edi
649e2: 83c320                         add    ebx,0x20
649e5: 83c108                         add    ecx,0x8
649e8: 837b06ff                       cmp    DWORD PTR [ebx+0x6],0xffffffff
649ec: 7405                           je     0x649f3
649ee: 3b4306                         cmp    eax,DWORD PTR [ebx+0x6]
649f1: 7fef                           jg     0x649e2
649f3: 83e908                         sub    ecx,0x8
649f6: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
649f8: befc6a0500                     mov    esi,0x56afc
649fd: b908000000                     mov    ecx,0x8
64a02: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
64a04: 5e                             pop    esi
64a05: c3                             ret
64a06: 56                             push   esi
64a07: b908000000                     mov    ecx,0x8
64a0c: bffc6a0500                     mov    edi,0x56afc
64a11: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
64a13: 83ee20                         sub    esi,0x20
64a16: 8bfe                           mov    edi,esi
64a18: 83ee20                         sub    esi,0x20
64a1b: 8b4706                         mov    eax,DWORD PTR [edi+0x6]
64a1e: 837e06ff                       cmp    DWORD PTR [esi+0x6],0xffffffff
64a22: 7414                           je     0x64a38
64a24: 3b4606                         cmp    eax,DWORD PTR [esi+0x6]
64a27: 7d0f                           jge    0x64a38
64a29: b908000000                     mov    ecx,0x8
64a2e: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
64a30: 83ee40                         sub    esi,0x40
64a33: 83ef40                         sub    edi,0x40
64a36: ebe6                           jmp    0x64a1e
64a38: befc6a0500                     mov    esi,0x56afc
64a3d: b908000000                     mov    ecx,0x8
64a42: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
64a44: 5e                             pop    esi
64a45: c3                             ret
64a46: 6650                           push   ax
64a48: 6652                           push   dx
64a4a: 66bac803                       mov    dx,0x3c8
64a4e: b000                           mov    al,0x0
64a50: ee                             out    dx,al
64a51: 66bac903                       mov    dx,0x3c9
64a55: b03f                           mov    al,0x3f
64a57: ee                             out    dx,al
64a58: b000                           mov    al,0x0
64a5a: ee                             out    dx,al
64a5b: b000                           mov    al,0x0
64a5d: ee                             out    dx,al
64a5e: 665a                           pop    dx
64a60: 6658                           pop    ax
64a62: 6650                           push   ax
64a64: 6652                           push   dx
64a66: 66bac803                       mov    dx,0x3c8
64a6a: b000                           mov    al,0x0
64a6c: ee                             out    dx,al
64a6d: 66bac903                       mov    dx,0x3c9
64a71: b000                           mov    al,0x0
64a73: ee                             out    dx,al
64a74: b000                           mov    al,0x0
64a76: ee                             out    dx,al
64a77: b03f                           mov    al,0x3f
64a79: ee                             out    dx,al
64a7a: 665a                           pop    dx
64a7c: 6658                           pop    ax
64a7e: ebc6                           jmp    0x64a46

# Deliver scheduled command · LE object 1 0x5c424, file 0x6a224
6a224: 833d5dc4050000                 cmp    DWORD PTR ds:0x5c45d,0x0
6a22b: 7c2f                           jl     0x6a25c
6a22d: a100420100                     mov    eax,ds:0x14200
6a232: 29055dc40500                   sub    DWORD PTR ds:0x5c45d,eax
6a238: 833d5dc4050000                 cmp    DWORD PTR ds:0x5c45d,0x0
6a23f: 7d1b                           jge    0x6a25c
6a241: a165c40500                     mov    eax,ds:0x5c465
6a246: 8b1d61c40500                   mov    ebx,DWORD PTR ds:0x5c461
6a24c: 898314010000                   mov    DWORD PTR [ebx+0x114],eax
6a252: 818bcc00000000000100           or     DWORD PTR [ebx+0xcc],0x10000
6a25c: c3                             ret

# Schedule opposing car command · LE object 1 0x5c486, file 0x6a286
6a286: 833d6cca050000                 cmp    DWORD PTR ds:0x5ca6c,0x0
6a28d: 7f0a                           jg     0x6a299
6a28f: c7056cc5050001000000           mov    DWORD PTR ds:0x5c56c,0x1
6a299: 833d6cc5050001                 cmp    DWORD PTR ds:0x5c56c,0x1
6a2a0: 0f85c3000000                   jne    0x6a369
6a2a6: bb64c30500                     mov    ebx,0x5c364
6a2ab: b908000000                     mov    ecx,0x8
6a2b0: 8b03                           mov    eax,DWORD PTR [ebx]
6a2b2: 0fbaa0cc00000000               bt     DWORD PTR [eax+0xcc],0x0
6a2ba: 0f82a9000000                   jb     0x6a369
6a2c0: 8b03                           mov    eax,DWORD PTR [ebx]
6a2c2: 0fbaa0cc00000000               bt     DWORD PTR [eax+0xcc],0x0
6a2ca: 7205                           jb     0x6a2d1
6a2cc: 83c308                         add    ebx,0x8
6a2cf: e2ef                           loop   0x6a2c0
6a2d1: 8b4304                         mov    eax,DWORD PTR [ebx+0x4]
6a2d4: 8b2b                           mov    ebp,DWORD PTR [ebx]
6a2d6: 83eb08                         sub    ebx,0x8
6a2d9: 8b5304                         mov    edx,DWORD PTR [ebx+0x4]
6a2dc: 2bd0                           sub    edx,eax
6a2de: 8b1b                           mov    ebx,DWORD PTR [ebx]
6a2e0: 81fa80020000                   cmp    edx,0x280
6a2e6: 0f8f7d000000                   jg     0x6a369
6a2ec: 81fa80000000                   cmp    edx,0x80
6a2f2: 7c75                           jl     0x6a369
6a2f4: 90                             nop
6a2f5: 90                             nop
6a2f6: 90                             nop
6a2f7: 90                             nop
6a2f8: 8b0d70c50500                   mov    ecx,DWORD PTR ds:0x5c570
6a2fe: 83f9ff                         cmp    ecx,0xffffffff
6a301: 7509                           jne    0x6a30c
6a303: 8b0d5c800600                   mov    ecx,DWORD PTR ds:0x6805c
6a309: 83e10f                         and    ecx,0xf
6a30c: 41                             inc    ecx
6a30d: 83f913                         cmp    ecx,0x13
6a310: 7c05                           jl     0x6a317
6a312: b900000000                     mov    ecx,0x0
6a317: 890d70c50500                   mov    DWORD PTR ds:0x5c570,ecx
6a31d: 81fa00010000                   cmp    edx,0x100
6a323: 7c08                           jl     0x6a32d
6a325: 81c174c50500                   add    ecx,0x5c574
6a32b: eb06                           jmp    0x6a333
6a32d: 81c187c50500                   add    ecx,0x5c587
6a333: 66833d5095050000               cmp    WORD PTR ds:0x59550,0x0
6a33b: 752c                           jne    0x6a369
6a33d: 0fb601                         movzx  eax,BYTE PTR [ecx]
6a340: a365c40500                     mov    ds:0x5c465,eax
6a345: 891d61c40500                   mov    DWORD PTR ds:0x5c461,ebx
6a34b: c7055dc4050023000000           mov    DWORD PTR ds:0x5c45d,0x23
6a355: e85377fcff                     call   0x31aad
6a35a: c7056cc5050000000000           mov    DWORD PTR ds:0x5c56c,0x0
6a364: e800ffffff                     call   0x6a269
6a369: c3                             ret

# Target expiry and palette · LE object 1 0x530bc, file 0x60ebc
60ebc: 66833d4c290500ff               cmp    WORD PTR ds:0x5294c,0xffff
60ec4: 741f                           je     0x60ee5
60ec6: a100420100                     mov    eax,ds:0x14200
60ecb: 6629054e290500                 sub    WORD PTR ds:0x5294e,ax
60ed2: 66833d4e29050000               cmp    WORD PTR ds:0x5294e,0x0
60eda: 7f09                           jg     0x60ee5
60edc: 66c7054c290500ffff             mov    WORD PTR ds:0x5294c,0xffff
60ee5: c7055029050000000000           mov    DWORD PTR ds:0x52950,0x0
60eef: 66833d4c290500ff               cmp    WORD PTR ds:0x5294c,0xffff
60ef7: 0f8490000000                   je     0x60f8d
60efd: 66bac803                       mov    dx,0x3c8
60f01: b0c0                           mov    al,0xc0
60f03: ee                             out    dx,al
60f04: 66bac903                       mov    dx,0x3c9
60f08: 8b3546450600                   mov    esi,DWORD PTR ds:0x64546
60f0e: 81c640ffffff                   add    esi,0xffffff40
60f14: b920000000                     mov    ecx,0x20
60f19: 66833d4e29050010               cmp    WORD PTR ds:0x5294e,0x10
60f21: 7c18                           jl     0x60f3b
60f23: 66833d11bc050000               cmp    WORD PTR ds:0x5bc11,0x0
60f2b: 7c0e                           jl     0x60f3b
60f2d: ac                             lods   al,BYTE PTR ds:[esi]
60f2e: ee                             out    dx,al
60f2f: b000                           mov    al,0x0
60f31: 46                             inc    esi
60f32: ee                             out    dx,al
60f33: b000                           mov    al,0x0
60f35: 46                             inc    esi
60f36: ee                             out    dx,al
60f37: e2f4                           loop   0x60f2d
60f39: eb08                           jmp    0x60f43
60f3b: ac                             lods   al,BYTE PTR ds:[esi]
60f3c: ee                             out    dx,al
60f3d: ac                             lods   al,BYTE PTR ds:[esi]
60f3e: ee                             out    dx,al
60f3f: ac                             lods   al,BYTE PTR ds:[esi]
60f40: ee                             out    dx,al
60f41: e2f8                           loop   0x60f3b
60f43: 813dd8840600f0840600           cmp    DWORD PTR ds:0x684d8,0x684f0
60f4d: 7c0a                           jl     0x60f59
60f4f: c705d8840600de840600           mov    DWORD PTR ds:0x684d8,0x684de
60f59: a190310500                     mov    eax,ds:0x53190
60f5e: 0fbe00                         movsx  eax,BYTE PTR [eax]
60f61: a350290500                     mov    ds:0x52950,eax
60f66: 2905f80f0300                   sub    DWORD PTR ds:0x30ff8,eax
60f6c: a100420100                     mov    eax,ds:0x14200
60f71: 010590310500                   add    DWORD PTR ds:0x53190,eax
60f77: 813d90310500a9310500           cmp    DWORD PTR ds:0x53190,0x531a9
60f81: 7c0a                           jl     0x60f8d
60f83: c7059031050094310500           mov    DWORD PTR ds:0x53190,0x53194
60f8d: c3                             ret
