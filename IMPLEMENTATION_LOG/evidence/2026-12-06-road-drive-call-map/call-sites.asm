
# Wait for race ticks · LE object 1 0x56e, file 0xe36e
0e36e: 50                             push   eax
0e36f: 0fb705fe410100                 movzx  eax,WORD PTR ds:0x141fe
0e376: 663b05fe410100                 cmp    ax,WORD PTR ds:0x141fe
0e37d: 74f7                           je     0xe376
0e37f: 0fb705fe410100                 movzx  eax,WORD PTR ds:0x141fe
0e386: 3b0504420100                   cmp    eax,DWORD PTR ds:0x14204
0e38c: 7d0e                           jge    0xe39c
0e38e: a104420100                     mov    eax,ds:0x14204
0e393: 663905fe410100                 cmp    WORD PTR ds:0x141fe,ax
0e39a: 7cf7                           jl     0xe393
0e39c: a300420100                     mov    ds:0x14200,eax
0e3a1: 66c705fe4101000000             mov    WORD PTR ds:0x141fe,0x0
0e3aa: 58                             pop    eax
0e3ab: c3                             ret

# Outer race loop · LE object 1 0x22af0, file 0x308f0
308f0: 66833d0182060000               cmp    WORD PTR ds:0x68201,0x0
308f8: 750a                           jne    0x30904
308fa: e86fdafdff                     call   0xe36e
308ff: e85e610700                     call   0xa6a62
30904: 803d1a2b020001                 cmp    BYTE PTR ds:0x22b1a,0x1
3090b: 740e                           je     0x3091b
3090d: 803d182b020001                 cmp    BYTE PTR ds:0x22b18,0x1
30914: 7405                           je     0x3091b
30916: ebd8                           jmp    0x308f0

# WAV wrapper · LE object 1 0x98c62, file 0xa6a62
a6a62: 9c                             pushf
a6a63: 60                             pusha
a6a64: 06                             push   es
a6a65: 1e                             push   ds
a6a66: 07                             pop    es
a6a67: fc                             cld
a6a68: e86a060000                     call   0xa70d7
a6a6d: 07                             pop    es
a6a6e: 61                             popa
a6a6f: 9d                             popf
a6a70: e9d7b9fcff                     jmp    0x7244c

# Update race scene · LE object 1 0x6464c, file 0x7244c
7244c: 833d3c47060000                 cmp    DWORD PTR ds:0x6473c,0x0
72453: 750f                           jne    0x72464
72455: e8caf0fbff                     call   0x31524
7245a: c7055c80060000000000           mov    DWORD PTR ds:0x6805c,0x0
72464: e8eb4effff                     call   0x67354
72469: 813dc00f030000001400           cmp    DWORD PTR ds:0x30fc0,0x140000
72473: 7f05                           jg     0x7247a
72475: e87156ffff                     call   0x67aeb
7247a: 833d3c47060002                 cmp    DWORD PTR ds:0x6473c,0x2
72481: 7c05                           jl     0x72488
72483: e8a150feff                     call   0x57529
72488: 833d809f050001                 cmp    DWORD PTR ds:0x59f80,0x1
7248f: 7464                           je     0x724f5
72491: e8ef7bffff                     call   0x6a085
72496: e83dbafeff                     call   0x5ded8
7249b: e81ceafeff                     call   0x60ebc
724a0: e86fc5fcff                     call   0x3ea14
724a5: e8ffeafeff                     call   0x60fa9
724aa: e801c3fcff                     call   0x3e7b0
724af: e8e67effff                     call   0x6a39a
724b4: e8db1effff                     call   0x64394
724b9: e8e8d7feff                     call   0x5fca6
724be: e8e388feff                     call   0x5ada6
724c3: e8a67bfeff                     call   0x5a06e
724c8: e853010000                     call   0x72620
724cd: e82debfeff                     call   0x60fff
724d2: e84d320000                     call   0x75724
724d7: e858ebfdff                     call   0x51034
724dc: e8f349ffff                     call   0x66ed4
724e1: e8b7f6ffff                     call   0x71b9d
724e6: e89958ffff                     call   0x67d84
724eb: e8ee54ffff                     call   0x679de
724f0: e89874ffff                     call   0x6998d
724f5: e8cab7fcff                     call   0x3dcc4
724fa: c6055f4c06007c                 mov    BYTE PTR ds:0x64c5f,0x7c
72501: e810050000                     call   0x72a16
72506: e839eefeff                     call   0x61344
7250b: e88013feff                     call   0x53890
72510: c6055f4c06007f                 mov    BYTE PTR ds:0x64c5f,0x7f
72517: e8fa040000                     call   0x72a16
7251c: e827000000                     call   0x72548
72521: e8e1fafbff                     call   0x32007
72526: e8c1e8feff                     call   0x60dec
7252b: e80bf0fbff                     call   0x3153b
72530: be98f60400                     mov    esi,0x4f698
72535: ff053c470600                   inc    DWORD PTR ds:0x6473c
7253b: c3                             ret

# Update eight cars · LE object 1 0x500d8, file 0x5ded8
5ded8: be98f60400                     mov    esi,0x4f698
5dedd: b908000000                     mov    ecx,0x8
5dee2: 51                             push   ecx
5dee3: 8b4624                         mov    eax,DWORD PTR [esi+0x24]
5dee6: 8906                           mov    DWORD PTR [esi],eax
5dee8: 8b4628                         mov    eax,DWORD PTR [esi+0x28]
5deeb: 894604                         mov    DWORD PTR [esi+0x4],eax
5deee: 8b4644                         mov    eax,DWORD PTR [esi+0x44]
5def1: 894608                         mov    DWORD PTR [esi+0x8],eax
5def4: 8b4648                         mov    eax,DWORD PTR [esi+0x48]
5def7: 89460c                         mov    DWORD PTR [esi+0xc],eax
5defa: 8b86cc000000                   mov    eax,DWORD PTR [esi+0xcc]
5df00: 25ffffff0f                     and    eax,0xfffffff
5df05: 0fbae000                       bt     eax,0x0
5df09: 0f83a2000000                   jae    0x5dfb1
5df0f: 0fbae001                       bt     eax,0x1
5df13: 0f8398000000                   jae    0x5dfb1
5df19: 0fb61d14290500                 movzx  ebx,BYTE PTR ds:0x52914
5df20: 80bbe305000000                 cmp    BYTE PTR [ebx+0x5e3],0x0
5df27: 7405                           je     0x5df2e
5df29: 0d00000020                     or     eax,0x20000000
5df2e: 0fb61d15290500                 movzx  ebx,BYTE PTR ds:0x52915
5df35: 80bbe305000000                 cmp    BYTE PTR [ebx+0x5e3],0x0
5df3c: 7405                           je     0x5df43
5df3e: 0d00000010                     or     eax,0x10000000
5df43: b900000080                     mov    ecx,0x80000000
5df48: ba00000040                     mov    edx,0x40000000
5df4d: 6683be1a01000000               cmp    WORD PTR [esi+0x11a],0x0
5df55: 7e02                           jle    0x5df59
5df57: 87ca                           xchg   edx,ecx
5df59: 0fb61d16290500                 movzx  ebx,BYTE PTR ds:0x52916
5df60: 80bbe305000000                 cmp    BYTE PTR [ebx+0x5e3],0x0
5df67: 7402                           je     0x5df6b
5df69: 0bc1                           or     eax,ecx
5df6b: 0fb61d17290500                 movzx  ebx,BYTE PTR ds:0x52917
5df72: 80bbe305000000                 cmp    BYTE PTR [ebx+0x5e3],0x0
5df79: 7402                           je     0x5df7d
5df7b: 0bc2                           or     eax,edx
5df7d: 0fb61d18290500                 movzx  ebx,BYTE PTR ds:0x52918
5df84: 80bbe305000000                 cmp    BYTE PTR [ebx+0x5e3],0x0
5df8b: 740f                           je     0x5df9c
5df8d: 66833d5095050000               cmp    WORD PTR ds:0x59550,0x0
5df95: 7505                           jne    0x5df9c
5df97: 0d00000008                     or     eax,0x8000000
5df9c: 0fb61d19290500                 movzx  ebx,BYTE PTR ds:0x52919
5dfa3: 80bbe305000000                 cmp    BYTE PTR [ebx+0x5e3],0x0
5dfaa: 7405                           je     0x5dfb1
5dfac: 0d00000100                     or     eax,0x10000
5dfb1: 8986cc000000                   mov    DWORD PTR [esi+0xcc],eax
5dfb7: 0fbae000                       bt     eax,0x0
5dfbb: 7205                           jb     0x5dfc2
5dfbd: e85dbd0000                     call   0x69d1f
5dfc2: e8ba38fdff                     call   0x31881
5dfc7: e8af030000                     call   0x5e37b
5dfcc: e816000000                     call   0x5dfe7
5dfd1: e876280000                     call   0x6084c
5dfd6: 81c648010000                   add    esi,0x148
5dfdc: 59                             pop    ecx
5dfdd: e202                           loop   0x5dfe1
5dfdf: eb05                           jmp    0x5dfe6
5dfe1: e9fcfeffff                     jmp    0x5dee2
5dfe6: c3                             ret

# Reset two per-car outputs · LE object 1 0x23a81, file 0x31881
31881: 66c78634010000ffff             mov    WORD PTR [esi+0x134],0xffff
3188a: 66c7862e010000ffff             mov    WORD PTR [esi+0x12e],0xffff
31893: c3                             ret

# Update car motion and lap · LE object 1 0x5057b, file 0x5e37b
5e37b: 8baecc000000                   mov    ebp,DWORD PTR [esi+0xcc]
5e381: 8b4624                         mov    eax,DWORD PTR [esi+0x24]
5e384: c1e806                         shr    eax,0x6
5e387: 6bc00e                         imul   eax,eax,0xe
5e38a: 05fe840600                     add    eax,0x684fe
5e38f: 8b5e44                         mov    ebx,DWORD PTR [esi+0x44]
5e392: 81fb70feffff                   cmp    ebx,0xfffffe70
5e398: 7c0e                           jl     0x5e3a8
5e39a: 81fb90010000                   cmp    ebx,0x190
5e3a0: 7f0c                           jg     0x5e3ae
5e3a2: 0fb75806                       movzx  ebx,WORD PTR [eax+0x6]
5e3a6: eb0c                           jmp    0x5e3b4
5e3a8: 0fb75804                       movzx  ebx,WORD PTR [eax+0x4]
5e3ac: eb06                           jmp    0x5e3b4
5e3ae: 0fb75808                       movzx  ebx,WORD PTR [eax+0x8]
5e3b2: eb00                           jmp    0x5e3b4
5e3b4: bf96d20400                     mov    edi,0x4d296
5e3b9: d1eb                           shr    ebx,1
5e3bb: 6bdb20                         imul   ebx,ebx,0x20
5e3be: 03fb                           add    edi,ebx
5e3c0: 66837f1c00                     cmp    WORD PTR [edi+0x1c],0x0
5e3c5: 7410                           je     0x5e3d7
5e3c7: 0fbae511                       bt     ebp,0x11
5e3cb: 730a                           jae    0x5e3d7
5e3cd: 0fb7471c                       movzx  eax,WORD PTR [edi+0x1c]
5e3d1: 89863c010000                   mov    DWORD PTR [esi+0x13c],eax
5e3d7: 83be3c01000000                 cmp    DWORD PTR [esi+0x13c],0x0
5e3de: 7f0c                           jg     0x5e3ec
5e3e0: c7864401000000000000           mov    DWORD PTR [esi+0x144],0x0
5e3ea: eb46                           jmp    0x5e432
5e3ec: 817e4484feffff                 cmp    DWORD PTR [esi+0x44],0xfffffe84
5e3f3: 7c13                           jl     0x5e408
5e3f5: 817e447c010000                 cmp    DWORD PTR [esi+0x44],0x17c
5e3fc: 7f0a                           jg     0x5e408
5e3fe: c7863c01000000000000           mov    DWORD PTR [esi+0x13c],0x0
5e408: a100420100                     mov    eax,ds:0x14200
5e40d: 29863c010000                   sub    DWORD PTR [esi+0x13c],eax
5e413: 8b8640010000                   mov    eax,DWORD PTR [esi+0x140]
5e419: 030500420100                   add    eax,DWORD PTR ds:0x14200
5e41f: 83f803                         cmp    eax,0x3
5e422: 7c08                           jl     0x5e42c
5e424: 2bc0                           sub    eax,eax
5e426: f79644010000                   not    DWORD PTR [esi+0x144]
5e42c: 898640010000                   mov    DWORD PTR [esi+0x140],eax
5e432: 8b4660                         mov    eax,DWORD PTR [esi+0x60]
5e435: 034678                         add    eax,DWORD PTR [esi+0x78]
5e438: 2b467c                         sub    eax,DWORD PTR [esi+0x7c]
5e43b: 3d0000c2ff                     cmp    eax,0xffc20000
5e440: 7c11                           jl     0x5e453
5e442: c786c400000000000000           mov    DWORD PTR [esi+0xc4],0x0
5e44c: 66837f1002                     cmp    WORD PTR [edi+0x10],0x2
5e451: 750a                           jne    0x5e45d
5e453: c786c4000000000024ff           mov    DWORD PTR [esi+0xc4],0xff240000
5e45d: 8b4660                         mov    eax,DWORD PTR [esi+0x60]
5e460: 034678                         add    eax,DWORD PTR [esi+0x78]
5e463: 2b467c                         sub    eax,DWORD PTR [esi+0x7c]
5e466: 2b4670                         sub    eax,DWORD PTR [esi+0x70]
5e469: c6058506050001                 mov    BYTE PTR ds:0x50685,0x1
5e470: 3d00000200                     cmp    eax,0x20000
5e475: 7c0c                           jl     0x5e483
5e477: bf76d20400                     mov    edi,0x4d276
5e47c: c6058506050000                 mov    BYTE PTR ds:0x50685,0x0
5e483: eb01                           jmp    0x5e486
5e486: 8b4708                         mov    eax,DWORD PTR [edi+0x8]
5e489: 668986ac000000                 mov    WORD PTR [esi+0xac],ax
5e490: 8b07                           mov    eax,DWORD PTR [edi]
5e492: 8b5e34                         mov    ebx,DWORD PTR [esi+0x34]
5e495: f7eb                           imul   ebx
5e497: 668bc2                         mov    ax,dx
5e49a: c1c010                         rol    eax,0x10
5e49d: 6683be1801000000               cmp    WORD PTR [esi+0x118],0x0
5e4a5: 7e07                           jle    0x5e4ae
5e4a7: 8bd8                           mov    ebx,eax
5e4a9: c1eb02                         shr    ebx,0x2
5e4ac: 03c3                           add    eax,ebx
5e4ae: 803d8506050001                 cmp    BYTE PTR ds:0x50685,0x1
5e4b5: 7507                           jne    0x5e4be
5e4b7: 8b5e6c                         mov    ebx,DWORD PTR [esi+0x6c]
5e4ba: d1fb                           sar    ebx,1
5e4bc: 2bc3                           sub    eax,ebx
5e4be: 89463c                         mov    DWORD PTR [esi+0x3c],eax
5e4c1: 8b07                           mov    eax,DWORD PTR [edi]
5e4c3: 8b5e38                         mov    ebx,DWORD PTR [esi+0x38]
5e4c6: f7eb                           imul   ebx
5e4c8: 668bc2                         mov    ax,dx
5e4cb: c1c010                         rol    eax,0x10
5e4ce: 6683be1801000000               cmp    WORD PTR [esi+0x118],0x0
5e4d6: 7e04                           jle    0x5e4dc
5e4d8: 8bd8                           mov    ebx,eax
5e4da: 03c3                           add    eax,ebx
5e4dc: 803d8506050001                 cmp    BYTE PTR ds:0x50685,0x1
5e4e3: 7510                           jne    0x5e4f5
5e4e5: 8b5e6c                         mov    ebx,DWORD PTR [esi+0x6c]
5e4e8: c1fb08                         sar    ebx,0x8
5e4eb: 0fbae51d                       bt     ebp,0x1d
5e4ef: 7202                           jb     0x5e4f3
5e4f1: f7db                           neg    ebx
5e4f3: 2bc3                           sub    eax,ebx
5e4f5: 894630                         mov    DWORD PTR [esi+0x30],eax
5e4f8: 803dc0ca050000                 cmp    BYTE PTR ds:0x5cac0,0x0
5e4ff: 751a                           jne    0x5e51b
5e501: 0fbae500                       bt     ebp,0x0
5e505: 7314                           jae    0x5e51b
5e507: 8b463c                         mov    eax,DWORD PTR [esi+0x3c]
5e50a: bb5a000000                     mov    ebx,0x5a
5e50f: f7eb                           imul   ebx
5e511: bb64000000                     mov    ebx,0x64
5e516: f7fb                           idiv   ebx
5e518: 89463c                         mov    DWORD PTR [esi+0x3c],eax
5e51b: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5e51e: 3b463c                         cmp    eax,DWORD PTR [esi+0x3c]
5e521: 7e16                           jle    0x5e539
5e523: 8b4630                         mov    eax,DWORD PTR [esi+0x30]
5e526: 29462c                         sub    DWORD PTR [esi+0x2c],eax
5e529: 81e5ffffffdf                   and    ebp,0xdfffffff
5e52f: 81a6cc000000ffffffdf           and    DWORD PTR [esi+0xcc],0xdfffffff
5e539: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5e53c: c1c810                         ror    eax,0x10
5e53f: 0fbfd0                         movsx  edx,ax
5e542: 662bc0                         sub    ax,ax
5e545: 8b5e34                         mov    ebx,DWORD PTR [esi+0x34]
5e548: f7fb                           idiv   ebx
5e54a: 0fbae500                       bt     ebp,0x0
5e54e: 7315                           jae    0x5e565
5e550: 50                             push   eax
5e551: 8b4654                         mov    eax,DWORD PTR [esi+0x54]
5e554: 0fbae51d                       bt     ebp,0x1d
5e558: 7207                           jb     0x5e561
5e55a: 8bd8                           mov    ebx,eax
5e55c: c1fb02                         sar    ebx,0x2
5e55f: 03c3                           add    eax,ebx
5e561: 89465c                         mov    DWORD PTR [esi+0x5c],eax
5e564: 58                             pop    eax
5e565: 8b5e58                         mov    ebx,DWORD PTR [esi+0x58]
5e568: f7eb                           imul   ebx
5e56a: 668bc2                         mov    ax,dx
5e56d: c1c010                         rol    eax,0x10
5e570: 3b4658                         cmp    eax,DWORD PTR [esi+0x58]
5e573: 7e03                           jle    0x5e578
5e575: 8b4658                         mov    eax,DWORD PTR [esi+0x58]
5e578: 894650                         mov    DWORD PTR [esi+0x50],eax
5e57b: 0fb74f1e                       movzx  ecx,WORD PTR [edi+0x1e]
5e57f: 0fbae501                       bt     ebp,0x1
5e583: 730b                           jae    0x5e590
5e585: 890d34430200                   mov    DWORD PTR ds:0x24334,ecx
5e58b: b9ffffffff                     mov    ecx,0xffffffff
5e590: c74618ffffffff                 mov    DWORD PTR [esi+0x18],0xffffffff
5e597: 833d0440020000                 cmp    DWORD PTR ds:0x24004,0x0
5e59e: 7464                           je     0x5e604
5e5a0: 837e2c00                       cmp    DWORD PTR [esi+0x2c],0x0
5e5a4: 7454                           je     0x5e5fa
5e5a6: 837e1c00                       cmp    DWORD PTR [esi+0x1c],0x0
5e5aa: 7e29                           jle    0x5e5d5
5e5ac: 8bdd                           mov    ebx,ebp
5e5ae: 81e300000003                   and    ebx,0x3000000
5e5b4: 81fb00000003                   cmp    ebx,0x3000000
5e5ba: 750e                           jne    0x5e5ca
5e5bc: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
5e5c2: c1e304                         shl    ebx,0x4
5e5c5: 895e1c                         mov    DWORD PTR [esi+0x1c],ebx
5e5c8: eb08                           jmp    0x5e5d2
5e5ca: f7c50000000e                   test   ebp,0xe000000
5e5d0: 7528                           jne    0x5e5fa
5e5d2: 894e18                         mov    DWORD PTR [esi+0x18],ecx
5e5d5: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
5e5db: 295e1c                         sub    DWORD PTR [esi+0x1c],ebx
5e5de: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
5e5e4: c1e302                         shl    ebx,0x2
5e5e7: f7db                           neg    ebx
5e5e9: 395e1c                         cmp    DWORD PTR [esi+0x1c],ebx
5e5ec: 7f0c                           jg     0x5e5fa
5e5ee: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
5e5f4: c1e304                         shl    ebx,0x4
5e5f7: 895e1c                         mov    DWORD PTR [esi+0x1c],ebx
5e5fa: 0fb79ef6000000                 movzx  ebx,WORD PTR [esi+0xf6]
5e601: 895e20                         mov    DWORD PTR [esi+0x20],ebx
5e604: e8d034fdff                     call   0x31ad9
5e609: 66b80900                       mov    ax,0x9
5e60d: 668986a0000000                 mov    WORD PTR [esi+0xa0],ax
5e614: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
5e61a: bb64000000                     mov    ebx,0x64
5e61f: 662b9e22010000                 sub    bx,WORD PTR [esi+0x122]
5e626: c1fb05                         sar    ebx,0x5
5e629: 66019e22010000                 add    WORD PTR [esi+0x122],bx
5e630: e2e8                           loop   0x5e61a
5e632: f7c50000000e                   test   ebp,0xe000000
5e638: 7509                           jne    0x5e643
5e63a: 66c786220100000000             mov    WORD PTR [esi+0x122],0x0
5e643: 0fbae511                       bt     ebp,0x11
5e647: 727d                           jb     0x5e6c6
5e649: 90                             nop
5e64a: 90                             nop
5e64b: 90                             nop
5e64c: 90                             nop
5e64d: 6683be9800000000               cmp    WORD PTR [esi+0x98],0x0
5e655: 7f0b                           jg     0x5e662
5e657: 83be0801000000                 cmp    DWORD PTR [esi+0x108],0x0
5e65e: 7f02                           jg     0x5e662
5e660: eb64                           jmp    0x5e6c6
5e662: a1a2080500                     mov    eax,ds:0x508a2
5e667: 8b0d9e080500                   mov    ecx,DWORD PTR ds:0x5089e
5e66d: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
5e673: 8bd3                           mov    edx,ebx
5e675: c1eb02                         shr    ebx,0x2
5e678: c1e21e                         shl    edx,0x1e
5e67b: 03ca                           add    ecx,edx
5e67d: 13c3                           adc    eax,ebx
5e67f: 3dc6080500                     cmp    eax,0x508c6
5e684: 7c05                           jl     0x5e68b
5e686: b8a5080500                     mov    eax,0x508a5
5e68b: 890d9e080500                   mov    DWORD PTR ds:0x5089e,ecx
5e691: a3a2080500                     mov    ds:0x508a2,eax
5e696: 0fbe00                         movsx  eax,BYTE PTR [eax]
5e699: 014644                         add    DWORD PTR [esi+0x44],eax
5e69c: eb28                           jmp    0x5e6c6
5e6c6: 83be0801000000                 cmp    DWORD PTR [esi+0x108],0x0
5e6cd: 7e0b                           jle    0x5e6da
5e6cf: a100420100                     mov    eax,ds:0x14200
5e6d4: 298608010000                   sub    DWORD PTR [esi+0x108],eax
5e6da: 0fb78698000000                 movzx  eax,WORD PTR [esi+0x98]
5e6e1: a3e8080500                     mov    ds:0x508e8,eax
5e6e6: eb04                           jmp    0x5e6ec
5e6ec: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5e6ef: 3b4640                         cmp    eax,DWORD PTR [esi+0x40]
5e6f2: 7d03                           jge    0x5e6f7
5e6f4: 894640                         mov    DWORD PTR [esi+0x40],eax
5e6f7: 66837f1200                     cmp    WORD PTR [edi+0x12],0x0
5e6fc: 745d                           je     0x5e75b
5e6fe: 668b4f12                       mov    cx,WORD PTR [edi+0x12]
5e702: c1e110                         shl    ecx,0x10
5e705: 398eb8000000                   cmp    DWORD PTR [esi+0xb8],ecx
5e70b: 744c                           je     0x5e759
5e70d: 81e5fffffff7                   and    ebp,0xf7ffffff
5e713: f7c50000000e                   test   ebp,0xe000000
5e719: 0f8581000000                   jne    0x5e7a0
5e71f: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5e722: f72d00420100                   imul   DWORD PTR ds:0x14200
5e728: c1e804                         shr    eax,0x4
5e72b: 66c786a00000000000             mov    WORD PTR [esi+0xa0],0x0
5e734: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
5e73a: c1e30e                         shl    ebx,0xe
5e73d: 3bc3                           cmp    eax,ebx
5e73f: 7d02                           jge    0x5e743
5e741: 8bc3                           mov    eax,ebx
5e743: 0186b8000000                   add    DWORD PTR [esi+0xb8],eax
5e749: 398eb8000000                   cmp    DWORD PTR [esi+0xb8],ecx
5e74f: 7e06                           jle    0x5e757
5e751: 898eb8000000                   mov    DWORD PTR [esi+0xb8],ecx
5e757: eb47                           jmp    0x5e7a0
5e759: eb45                           jmp    0x5e7a0
5e75b: 83beb800000000                 cmp    DWORD PTR [esi+0xb8],0x0
5e762: 743c                           je     0x5e7a0
5e764: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5e767: f72d00420100                   imul   DWORD PTR ds:0x14200
5e76d: c1e802                         shr    eax,0x2
5e770: 66c786a00000001200             mov    WORD PTR [esi+0xa0],0x12
5e779: 0fbae517                       bt     ebp,0x17
5e77d: 7308                           jae    0x5e787
5e77f: a100420100                     mov    eax,ds:0x14200
5e784: c1e010                         shl    eax,0x10
5e787: 2986b8000000                   sub    DWORD PTR [esi+0xb8],eax
5e78d: 83beb800000000                 cmp    DWORD PTR [esi+0xb8],0x0
5e794: 7d0a                           jge    0x5e7a0
5e796: c786b800000000000000           mov    DWORD PTR [esi+0xb8],0x0
5e7a0: 0fbae517                       bt     ebp,0x17
5e7a4: 0f8388020000                   jae    0x5ea32
5e7aa: 0fbaa6d000000017               bt     DWORD PTR [esi+0xd0],0x17
5e7b2: 0f8294000000                   jb     0x5e84c
5e7b8: 66c786180100000000             mov    WORD PTR [esi+0x118],0x0
5e7c1: 66c7861a0100000000             mov    WORD PTR [esi+0x11a],0x0
5e7ca: 66c7861c0100000000             mov    WORD PTR [esi+0x11c],0x0
5e7d3: 8b4624                         mov    eax,DWORD PTR [esi+0x24]
5e7d6: c1e806                         shr    eax,0x6
5e7d9: 6bc00e                         imul   eax,eax,0xe
5e7dc: 05fe840600                     add    eax,0x684fe
5e7e1: c786fc00000000004000           mov    DWORD PTR [esi+0xfc],0x400000
5e7eb: 83c00e                         add    eax,0xe
5e7ee: 0fb75806                       movzx  ebx,WORD PTR [eax+0x6]
5e7f2: d1eb                           shr    ebx,1
5e7f4: 6bdb20                         imul   ebx,ebx,0x20
5e7f7: 81c396d20400                   add    ebx,0x4d296
5e7fd: 66837b1000                     cmp    WORD PTR [ebx+0x10],0x0
5e802: 741c                           je     0x5e820
5e804: 8186fc00000000004000           add    DWORD PTR [esi+0xfc],0x400000
5e80e: 83c00e                         add    eax,0xe
5e811: 3b05f6840600                   cmp    eax,DWORD PTR ds:0x684f6
5e817: 7505                           jne    0x5e81e
5e819: b8fe840600                     mov    eax,0x684fe
5e81e: ebce                           jmp    0x5e7ee
5e820: 66c786ae0000005000             mov    WORD PTR [esi+0xae],0x50
5e829: 66c786b00000000000             mov    WORD PTR [esi+0xb0],0x0
5e832: 0fbae501                       bt     ebp,0x1
5e836: 7314                           jae    0x5e84c
5e838: 0fbaa6cc00000001               bt     DWORD PTR [esi+0xcc],0x1
5e840: 730a                           jae    0x5e84c
5e842: c705d8840600de840600           mov    DWORD PTR ds:0x684d8,0x684de
5e84c: 0fbae514                       bt     ebp,0x14
5e850: 735e                           jae    0x5e8b0
5e852: 0fbaa6d000000014               bt     DWORD PTR [esi+0xd0],0x14
5e85a: 7212                           jb     0x5e86e
5e85c: c7467800000000                 mov    DWORD PTR [esi+0x78],0x0
5e863: 8b86c4000000                   mov    eax,DWORD PTR [esi+0xc4]
5e869: f7d8                           neg    eax
5e86b: 89467c                         mov    DWORD PTR [esi+0x7c],eax
5e86e: a100420100                     mov    eax,ds:0x14200
5e873: c1e011                         shl    eax,0x11
5e876: 29467c                         sub    DWORD PTR [esi+0x7c],eax
5e879: 837e7c00                       cmp    DWORD PTR [esi+0x7c],0x0
5e87d: 7f07                           jg     0x5e886
5e87f: c7467c00000000                 mov    DWORD PTR [esi+0x7c],0x0
5e886: 81a6cc000000fffff7f1           and    DWORD PTR [esi+0xcc],0xf1f7ffff
5e890: 81e5fffff7f1                   and    ebp,0xf1f7ffff
5e896: 818ecc00000000000001           or     DWORD PTR [esi+0xcc],0x1000000
5e8a0: 81cd00000001                   or     ebp,0x1000000
5e8a6: c7868000000000000000           mov    DWORD PTR [esi+0x80],0x0
5e8b0: c78604010000ffffffff           mov    DWORD PTR [esi+0x104],0xffffffff
5e8ba: c78600010000ffffffff           mov    DWORD PTR [esi+0x100],0xffffffff
5e8c4: 66c786980000000000             mov    WORD PTR [esi+0x98],0x0
5e8cd: c7860801000000000000           mov    DWORD PTR [esi+0x108],0x0
5e8d7: c7467400000000                 mov    DWORD PTR [esi+0x74],0x0
5e8de: c7868c00000000000000           mov    DWORD PTR [esi+0x8c],0x0
5e8e8: c7869000000000000000           mov    DWORD PTR [esi+0x90],0x0
5e8f2: c7869400000000000000           mov    DWORD PTR [esi+0x94],0x0
5e8fc: c7464c00000000                 mov    DWORD PTR [esi+0x4c],0x0
5e903: c7462c00000000                 mov    DWORD PTR [esi+0x2c],0x0
5e90a: c7464000000000                 mov    DWORD PTR [esi+0x40],0x0
5e911: 81e5ffffff07                   and    ebp,0x7ffffff
5e917: a100420100                     mov    eax,ds:0x14200
5e91c: 662986ae000000                 sub    WORD PTR [esi+0xae],ax
5e923: f7c50000000e                   test   ebp,0xe000000
5e929: 0f8503010000                   jne    0x5ea32
5e92f: 6681beae0000008200             cmp    WORD PTR [esi+0xae],0x82
5e938: 7e09                           jle    0x5e943
5e93a: 66c786a00000000000             mov    WORD PTR [esi+0xa0],0x0
5e943: 6683beae00000000               cmp    WORD PTR [esi+0xae],0x0
5e94b: 0f8de1000000                   jge    0x5ea32
5e951: 0fb786f8000000                 movzx  eax,WORD PTR [esi+0xf8]
5e958: 030500420100                   add    eax,DWORD PTR ds:0x14200
5e95e: 83f808                         cmp    eax,0x8
5e961: 7c09                           jl     0x5e96c
5e963: 33c0                           xor    eax,eax
5e965: 66f796fa000000                 not    WORD PTR [esi+0xfa]
5e96c: 668986f8000000                 mov    WORD PTR [esi+0xf8],ax
5e973: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
5e979: 8b86fc000000                   mov    eax,DWORD PTR [esi+0xfc]
5e97f: c1f805                         sar    eax,0x5
5e982: c1c810                         ror    eax,0x10
5e985: 0fb7d0                         movzx  edx,ax
5e988: 6633c0                         xor    ax,ax
5e98b: bb04000000                     mov    ebx,0x4
5e990: 3bd3                           cmp    edx,ebx
5e992: 7e04                           jle    0x5e998
5e994: 8bd3                           mov    edx,ebx
5e996: 33c0                           xor    eax,eax
5e998: 014628                         add    DWORD PTR [esi+0x28],eax
5e99b: 115624                         adc    DWORD PTR [esi+0x24],edx
5e99e: 668bc2                         mov    ax,dx
5e9a1: c1c010                         rol    eax,0x10
5e9a4: 2986fc000000                   sub    DWORD PTR [esi+0xfc],eax
5e9aa: e2cd                           loop   0x5e979
5e9ac: 8b86fc000000                   mov    eax,DWORD PTR [esi+0xfc]
5e9b2: c1e810                         shr    eax,0x10
5e9b5: 034624                         add    eax,DWORD PTR [esi+0x24]
5e9b8: c1e806                         shr    eax,0x6
5e9bb: 6bc00e                         imul   eax,eax,0xe
5e9be: 05fe840600                     add    eax,0x684fe
5e9c3: 668b400c                       mov    ax,WORD PTR [eax+0xc]
5e9c7: c1e014                         shl    eax,0x14
5e9ca: c1f814                         sar    eax,0x14
5e9cd: 8bd0                           mov    edx,eax
5e9cf: 83e802                         sub    eax,0x2
5e9d2: 83c202                         add    edx,0x2
5e9d5: 394644                         cmp    DWORD PTR [esi+0x44],eax
5e9d8: 7c24                           jl     0x5e9fe
5e9da: 395644                         cmp    DWORD PTR [esi+0x44],edx
5e9dd: 7f1f                           jg     0x5e9fe
5e9df: 6683befe00000000               cmp    WORD PTR [esi+0xfe],0x0
5e9e7: 7f15                           jg     0x5e9fe
5e9e9: 81a6cc000000ffff6fff           and    DWORD PTR [esi+0xcc],0xff6fffff
5e9f3: 66c786fa0000000000             mov    WORD PTR [esi+0xfa],0x0
5e9fc: eb34                           jmp    0x5ea32
5e9fe: 83ea02                         sub    edx,0x2
5ea01: 2bc0                           sub    eax,eax
5ea03: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
5ea09: 50                             push   eax
5ea0a: 52                             push   edx
5ea0b: 2b4648                         sub    eax,DWORD PTR [esi+0x48]
5ea0e: 1b5644                         sbb    edx,DWORD PTR [esi+0x44]
5ea11: 668bc2                         mov    ax,dx
5ea14: c1c010                         rol    eax,0x10
5ea17: 99                             cdq
5ea18: bb1e000000                     mov    ebx,0x1e
5ea1d: f7fb                           idiv   ebx
5ea1f: c1c810                         ror    eax,0x10
5ea22: 0fbfd0                         movsx  edx,ax
5ea25: 6633c0                         xor    ax,ax
5ea28: 014648                         add    DWORD PTR [esi+0x48],eax
5ea2b: 115644                         adc    DWORD PTR [esi+0x44],edx
5ea2e: 5a                             pop    edx
5ea2f: 58                             pop    eax
5ea30: e2d7                           loop   0x5ea09
5ea32: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5ea35: f72d00420100                   imul   DWORD PTR ds:0x14200
5ea3b: c1e810                         shr    eax,0x10
5ea3e: 660186a8000000                 add    WORD PTR [esi+0xa8],ax
5ea45: 6683bea800000012               cmp    WORD PTR [esi+0xa8],0x12
5ea4d: 7e10                           jle    0x5ea5f
5ea4f: 66c786a80000000000             mov    WORD PTR [esi+0xa8],0x0
5ea58: 66f796aa000000                 not    WORD PTR [esi+0xaa]
5ea5f: 397e14                         cmp    DWORD PTR [esi+0x14],edi
5ea62: 741e                           je     0x5ea82
5ea64: c7868c00000000000000           mov    DWORD PTR [esi+0x8c],0x0
5ea6e: c7869000000000000000           mov    DWORD PTR [esi+0x90],0x0
5ea78: c7869400000000000000           mov    DWORD PTR [esi+0x94],0x0
5ea82: 897e14                         mov    DWORD PTR [esi+0x14],edi
5ea85: 83be9400000000                 cmp    DWORD PTR [esi+0x94],0x0
5ea8c: 7471                           je     0x5eaff
5ea8e: 90                             nop
5ea8f: 90                             nop
5ea90: 90                             nop
5ea91: 90                             nop
5ea92: 7f37                           jg     0x5eacb
5ea94: a100420100                     mov    eax,ds:0x14200
5ea99: c1e010                         shl    eax,0x10
5ea9c: 018694000000                   add    DWORD PTR [esi+0x94],eax
5eaa2: 83be9400000000                 cmp    DWORD PTR [esi+0x94],0x0
5eaa9: 7e0a                           jle    0x5eab5
5eaab: c7869400000000000000           mov    DWORD PTR [esi+0x94],0x0
5eab5: 8b464c                         mov    eax,DWORD PTR [esi+0x4c]
5eab8: f7d8                           neg    eax
5eaba: 038690000000                   add    eax,DWORD PTR [esi+0x90]
5eac0: 89868c000000                   mov    DWORD PTR [esi+0x8c],eax
5eac6: e98d000000                     jmp    0x5eb58
5eacb: a100420100                     mov    eax,ds:0x14200
5ead0: c1e010                         shl    eax,0x10
5ead3: 298694000000                   sub    DWORD PTR [esi+0x94],eax
5ead9: 83be9400000000                 cmp    DWORD PTR [esi+0x94],0x0
5eae0: 7d0a                           jge    0x5eaec
5eae2: c7869400000000000000           mov    DWORD PTR [esi+0x94],0x0
5eaec: 8b464c                         mov    eax,DWORD PTR [esi+0x4c]
5eaef: f7d8                           neg    eax
5eaf1: 038690000000                   add    eax,DWORD PTR [esi+0x90]
5eaf7: 89868c000000                   mov    DWORD PTR [esi+0x8c],eax
5eafd: eb59                           jmp    0x5eb58
5eaff: 83be8c00000000                 cmp    DWORD PTR [esi+0x8c],0x0
5eb06: 7450                           je     0x5eb58
5eb08: 7f28                           jg     0x5eb32
5eb0a: a100420100                     mov    eax,ds:0x14200
5eb0f: b801000000                     mov    eax,0x1
5eb14: c1e00d                         shl    eax,0xd
5eb17: 01868c000000                   add    DWORD PTR [esi+0x8c],eax
5eb1d: 83be8c00000000                 cmp    DWORD PTR [esi+0x8c],0x0
5eb24: 7e32                           jle    0x5eb58
5eb26: c7868c00000000000000           mov    DWORD PTR [esi+0x8c],0x0
5eb30: eb26                           jmp    0x5eb58
5eb32: a100420100                     mov    eax,ds:0x14200
5eb37: b801000000                     mov    eax,0x1
5eb3c: c1e00d                         shl    eax,0xd
5eb3f: 29868c000000                   sub    DWORD PTR [esi+0x8c],eax
5eb45: 83be8c00000000                 cmp    DWORD PTR [esi+0x8c],0x0
5eb4c: 7d0a                           jge    0x5eb58
5eb4e: c7868c00000000000000           mov    DWORD PTR [esi+0x8c],0x0
5eb58: f7c50000900f                   test   ebp,0xf900000
5eb5e: 7513                           jne    0x5eb73
5eb60: 66c7869c0000000300             mov    WORD PTR [esi+0x9c],0x3
5eb69: 818ecc00000000000002           or     DWORD PTR [esi+0xcc],0x2000000
5eb73: 0fbae512                       bt     ebp,0x12
5eb77: 731a                           jae    0x5eb93
5eb79: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5eb7c: 03c0                           add    eax,eax
5eb7e: 99                             cdq
5eb7f: bb03000000                     mov    ebx,0x3
5eb84: f7fb                           idiv   ebx
5eb86: 89462c                         mov    DWORD PTR [esi+0x2c],eax
5eb89: 81a6cc000000fffffbff           and    DWORD PTR [esi+0xcc],0xfffbffff
5eb93: 0fbae51a                       bt     ebp,0x1a
5eb97: 0f83d2000000                   jae    0x5ec6f
5eb9d: c7869400000000000000           mov    DWORD PTR [esi+0x94],0x0
5eba7: 66c786ac0000000000             mov    WORD PTR [esi+0xac],0x0
5ebb0: 0fbae518                       bt     ebp,0x18
5ebb4: 7248                           jb     0x5ebfe
5ebb6: 8b8680000000                   mov    eax,DWORD PTR [esi+0x80]
5ebbc: f7e8                           imul   eax
5ebbe: 668bc2                         mov    ax,dx
5ebc1: c1c810                         ror    eax,0x10
5ebc4: c1f802                         sar    eax,0x2
5ebc7: 8bd8                           mov    ebx,eax
5ebc9: 8b8688000000                   mov    eax,DWORD PTR [esi+0x88]
5ebcf: f7e8                           imul   eax
5ebd1: 668bc2                         mov    ax,dx
5ebd4: c1c810                         ror    eax,0x10
5ebd7: c1f802                         sar    eax,0x2
5ebda: 2bc3                           sub    eax,ebx
5ebdc: 894678                         mov    DWORD PTR [esi+0x78],eax
5ebdf: a100420100                     mov    eax,ds:0x14200
5ebe4: c1e010                         shl    eax,0x10
5ebe7: 99                             cdq
5ebe8: bb02000000                     mov    ebx,0x2
5ebed: f7fb                           idiv   ebx
5ebef: 298680000000                   sub    DWORD PTR [esi+0x80],eax
5ebf5: 83be8000000000                 cmp    DWORD PTR [esi+0x80],0x0
5ebfc: 7d28                           jge    0x5ec26
5ebfe: c7868000000000000000           mov    DWORD PTR [esi+0x80],0x0
5ec08: 81a6cc000000fffffffb           and    DWORD PTR [esi+0xcc],0xfbffffff
5ec12: 818ecc00000000000002           or     DWORD PTR [esi+0xcc],0x2000000
5ec1c: 81a6cc000000fffffffe           and    DWORD PTR [esi+0xcc],0xfeffffff
5ec26: 8b8680000000                   mov    eax,DWORD PTR [esi+0x80]
5ec2c: c1c010                         rol    eax,0x10
5ec2f: 0fbfd0                         movsx  edx,ax
5ec32: 6633c0                         xor    ax,ax
5ec35: 8b9e88000000                   mov    ebx,DWORD PTR [esi+0x88]
5ec3b: 83fb00                         cmp    ebx,0x0
5ec3e: 740d                           je     0x5ec4d
5ec40: 3bd8                           cmp    ebx,eax
5ec42: 7412                           je     0x5ec56
5ec44: f7fb                           idiv   ebx
5ec46: 3d00800000                     cmp    eax,0x8000
5ec4b: 7e09                           jle    0x5ec56
5ec4d: 66c786a00000001200             mov    WORD PTR [esi+0xa0],0x12
5ec56: 0fbae517                       bt     ebp,0x17
5ec5a: 0f82ef030000                   jb     0x5f04f
5ec60: 0fbae500                       bt     ebp,0x0
5ec64: 0f8346020000                   jae    0x5eeb0
5ec6a: e976060000                     jmp    0x5f2e5
5ec6f: 0fbae519                       bt     ebp,0x19
5ec73: 0f832b010000                   jae    0x5eda4
5ec79: 0fbae514                       bt     ebp,0x14
5ec7d: 0f8221010000                   jb     0x5eda4
5ec83: 66c786ac0000000000             mov    WORD PTR [esi+0xac],0x0
5ec8c: c7869400000000000000           mov    DWORD PTR [esi+0x94],0x0
5ec96: 0fbae518                       bt     ebp,0x18
5ec9a: 722f                           jb     0x5eccb
5ec9c: 8b8680000000                   mov    eax,DWORD PTR [esi+0x80]
5eca2: f7e8                           imul   eax
5eca4: 668bc2                         mov    ax,dx
5eca7: c1c810                         ror    eax,0x10
5ecaa: c1f802                         sar    eax,0x2
5ecad: 89467c                         mov    DWORD PTR [esi+0x7c],eax
5ecb0: a100420100                     mov    eax,ds:0x14200
5ecb5: c1e010                         shl    eax,0x10
5ecb8: 99                             cdq
5ecb9: bb02000000                     mov    ebx,0x2
5ecbe: f7fb                           idiv   ebx
5ecc0: 018680000000                   add    DWORD PTR [esi+0x80],eax
5ecc6: e99e000000                     jmp    0x5ed69
5eccb: e82e2cfdff                     call   0x318fe
5ecd0: 81e5fffffffd                   and    ebp,0xfdffffff
5ecd6: 81a6cc000000fffffffd           and    DWORD PTR [esi+0xcc],0xfdffffff
5ece0: 8b4660                         mov    eax,DWORD PTR [esi+0x60]
5ece3: 034678                         add    eax,DWORD PTR [esi+0x78]
5ece6: 2b467c                         sub    eax,DWORD PTR [esi+0x7c]
5ece9: 894660                         mov    DWORD PTR [esi+0x60],eax
5ecec: c7467800000000                 mov    DWORD PTR [esi+0x78],0x0
5ecf3: c7467c00000000                 mov    DWORD PTR [esi+0x7c],0x0
5ecfa: 66837f1200                     cmp    WORD PTR [edi+0x12],0x0
5ecff: 7413                           je     0x5ed14
5ed01: 66c7869c0000000100             mov    WORD PTR [esi+0x9c],0x1
5ed0a: c705d8840600f0840600           mov    DWORD PTR ds:0x684d8,0x684f0
5ed14: 81be8000000000001800           cmp    DWORD PTR [esi+0x80],0x180000
5ed1e: 7f07                           jg     0x5ed27
5ed20: 66ff8e9c000000                 dec    WORD PTR [esi+0x9c]
5ed27: 6683be9c00000000               cmp    WORD PTR [esi+0x9c],0x0
5ed2f: 7450                           je     0x5ed81
5ed31: 66c786220100000000             mov    WORD PTR [esi+0x122],0x0
5ed3a: 8b8680000000                   mov    eax,DWORD PTR [esi+0x80]
5ed40: d1f8                           sar    eax,1
5ed42: 8bd8                           mov    ebx,eax
5ed44: c1fb02                         sar    ebx,0x2
5ed47: 2bc3                           sub    eax,ebx
5ed49: 898680000000                   mov    DWORD PTR [esi+0x80],eax
5ed4f: 898688000000                   mov    DWORD PTR [esi+0x88],eax
5ed55: 818ecc00000000000004           or     DWORD PTR [esi+0xcc],0x4000000
5ed5f: 81a6cc000000fffffffe           and    DWORD PTR [esi+0xcc],0xfeffffff
5ed69: 66c786a00000000000             mov    WORD PTR [esi+0xa0],0x0
5ed72: 0fbae517                       bt     ebp,0x17
5ed76: 0f82d3020000                   jb     0x5f04f
5ed7c: e964050000                     jmp    0x5f2e5
5ed81: 818ecc00000000000001           or     DWORD PTR [esi+0xcc],0x1000000
5ed8b: 0fbae517                       bt     ebp,0x17
5ed8f: 0f82ba020000                   jb     0x5f04f
5ed95: 0fbae500                       bt     ebp,0x0
5ed99: 0f8311010000                   jae    0x5eeb0
5ed9f: e941050000                     jmp    0x5f2e5
5eda4: 0fbae513                       bt     ebp,0x13
5eda8: 7302                           jae    0x5edac
5edaa: eb17                           jmp    0x5edc3
5edac: 0fbae50f                       bt     ebp,0xf
5edb0: 7302                           jae    0x5edb4
5edb2: eb0f                           jmp    0x5edc3
5edb4: 0fbae51b                       bt     ebp,0x1b
5edb8: 0f83f2000000                   jae    0x5eeb0
5edbe: e8c12bfdff                     call   0x31984
5edc3: 837e2c00                       cmp    DWORD PTR [esi+0x2c],0x0
5edc7: 0f84e3000000                   je     0x5eeb0
5edcd: 66c786a40000000000             mov    WORD PTR [esi+0xa4],0x0
5edd6: 66c7869c0000000300             mov    WORD PTR [esi+0x9c],0x3
5eddf: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5ede2: 03c0                           add    eax,eax
5ede4: 3b4634                         cmp    eax,DWORD PTR [esi+0x34]
5ede7: 7e03                           jle    0x5edec
5ede9: 8b4634                         mov    eax,DWORD PTR [esi+0x34]
5edec: 99                             cdq
5eded: 8b5e34                         mov    ebx,DWORD PTR [esi+0x34]
5edf0: c1fb10                         sar    ebx,0x10
5edf3: f7fb                           idiv   ebx
5edf5: 8b9e84000000                   mov    ebx,DWORD PTR [esi+0x84]
5edfb: 803dc0ca050000                 cmp    BYTE PTR ds:0x5cac0,0x0
5ee02: 7511                           jne    0x5ee15
5ee04: c1fb02                         sar    ebx,0x2
5ee07: 0fbae500                       bt     ebp,0x0
5ee0b: 7302                           jae    0x5ee0f
5ee0d: d1fb                           sar    ebx,1
5ee0f: 039e84000000                   add    ebx,DWORD PTR [esi+0x84]
5ee15: 0fbae513                       bt     ebp,0x13
5ee19: 7208                           jb     0x5ee23
5ee1b: 0fbae50f                       bt     ebp,0xf
5ee1f: 7326                           jae    0x5ee47
5ee21: d1fb                           sar    ebx,1
5ee23: 0fbae50f                       bt     ebp,0xf
5ee27: 721a                           jb     0x5ee43
5ee29: d17e2c                         sar    DWORD PTR [esi+0x2c],1
5ee2c: d17e40                         sar    DWORD PTR [esi+0x40],1
5ee2f: 0fbaa6cc00000001               bt     DWORD PTR [esi+0xcc],0x1
5ee37: 730a                           jae    0x5ee43
5ee39: c705d8840600ec840600           mov    DWORD PTR ds:0x684d8,0x684ec
5ee43: d1fb                           sar    ebx,1
5ee45: eb2d                           jmp    0x5ee74
5ee47: 66833d4e29050000               cmp    WORD PTR ds:0x5294e,0x0
5ee4f: 7e23                           jle    0x5ee74
5ee51: 50                             push   eax
5ee52: 51                             push   ecx
5ee53: 8bc6                           mov    eax,esi
5ee55: 2d98f60400                     sub    eax,0x4f698
5ee5a: 99                             cdq
5ee5b: b948010000                     mov    ecx,0x148
5ee60: f7f9                           idiv   ecx
5ee62: 8bd0                           mov    edx,eax
5ee64: 59                             pop    ecx
5ee65: 58                             pop    eax
5ee66: 663b154c290500                 cmp    dx,WORD PTR ds:0x5294c
5ee6d: 7405                           je     0x5ee74
5ee6f: 8b4634                         mov    eax,DWORD PTR [esi+0x34]
5ee72: d1f8                           sar    eax,1
5ee74: f7eb                           imul   ebx
5ee76: 668bc2                         mov    ax,dx
5ee79: c1c810                         ror    eax,0x10
5ee7c: c7467800000000                 mov    DWORD PTR [esi+0x78],0x0
5ee83: c7467c00000000                 mov    DWORD PTR [esi+0x7c],0x0
5ee8a: 898680000000                   mov    DWORD PTR [esi+0x80],eax
5ee90: 898688000000                   mov    DWORD PTR [esi+0x88],eax
5ee96: 81cd00000004                   or     ebp,0x4000000
5ee9c: 818ecc00000000000004           or     DWORD PTR [esi+0xcc],0x4000000
5eea6: 81a6cc000000fffffffe           and    DWORD PTR [esi+0xcc],0xfeffffff
5eeb0: a100420100                     mov    eax,ds:0x14200
5eeb5: c1e008                         shl    eax,0x8
5eeb8: c1e802                         shr    eax,0x2
5eebb: 660186a4000000                 add    WORD PTR [esi+0xa4],ax
5eec2: 6681bea4000000000c             cmp    WORD PTR [esi+0xa4],0xc00
5eecb: 7e09                           jle    0x5eed6
5eecd: 66c786a4000000000c             mov    WORD PTR [esi+0xa4],0xc00
5eed6: 833dde93050000                 cmp    DWORD PTR ds:0x593de,0x0
5eedd: 7f79                           jg     0x5ef58
5eedf: 90                             nop
5eee0: 90                             nop
5eee1: 90                             nop
5eee2: 90                             nop
5eee3: 0fbae500                       bt     ebp,0x0
5eee7: 736f                           jae    0x5ef58
5eee9: 90                             nop
5eeea: 90                             nop
5eeeb: 90                             nop
5eeec: 90                             nop
5eeed: 0fbae501                       bt     ebp,0x1
5eef1: 7365                           jae    0x5ef58
5eef3: a100420100                     mov    eax,ds:0x14200
5eef8: 833dde11050000                 cmp    DWORD PTR ds:0x511de,0x0
5eeff: 7e06                           jle    0x5ef07
5ef01: 2905de110500                   sub    DWORD PTR ds:0x511de,eax
5ef07: 833de211050000                 cmp    DWORD PTR ds:0x511e2,0x0
5ef0e: 7e06                           jle    0x5ef16
5ef10: 2905e2110500                   sub    DWORD PTR ds:0x511e2,eax
5ef16: 813dda11050000f00000           cmp    DWORD PTR ds:0x511da,0xf000
5ef20: 7c36                           jl     0x5ef58
5ef22: 813dda11050000200100           cmp    DWORD PTR ds:0x511da,0x12000
5ef2c: 7f16                           jg     0x5ef44
5ef2e: c705de110500c8000000           mov    DWORD PTR ds:0x511de,0xc8
5ef38: c705da11050000000000           mov    DWORD PTR ds:0x511da,0x0
5ef42: eb14                           jmp    0x5ef58
5ef44: c705e2110500c8000000           mov    DWORD PTR ds:0x511e2,0xc8
5ef4e: c705da11050000000000           mov    DWORD PTR ds:0x511da,0x0
5ef58: 0fbae500                       bt     ebp,0x0
5ef5c: 7319                           jae    0x5ef77
5ef5e: 83bee4000000ff                 cmp    DWORD PTR [esi+0xe4],0xffffffff
5ef65: 7410                           je     0x5ef77
5ef67: 81a6cc000000ffffffdf           and    DWORD PTR [esi+0xcc],0xdfffffff
5ef71: 81e5ffffffdf                   and    ebp,0xdfffffff
5ef77: 0fbae51d                       bt     ebp,0x1d
5ef7b: 7369                           jae    0x5efe6
5ef7d: 90                             nop
5ef7e: 90                             nop
5ef7f: 90                             nop
5ef80: 90                             nop
5ef81: 8d5e2c                         lea    ebx,[esi+0x2c]
5ef84: 833dde93050000                 cmp    DWORD PTR ds:0x593de,0x0
5ef8b: 7e11                           jle    0x5ef9e
5ef8d: 0fbae500                       bt     ebp,0x0
5ef91: 7353                           jae    0x5efe6
5ef93: 0fbae501                       bt     ebp,0x1
5ef97: 734d                           jae    0x5efe6
5ef99: bbda110500                     mov    ebx,0x511da
5ef9e: 8b4630                         mov    eax,DWORD PTR [esi+0x30]
5efa1: 0faf0500420100                 imul   eax,DWORD PTR ds:0x14200
5efa8: 0fbae500                       bt     ebp,0x0
5efac: 731e                           jae    0x5efcc
5efae: 0fbae501                       bt     ebp,0x1
5efb2: 7318                           jae    0x5efcc
5efb4: 833dde11050000                 cmp    DWORD PTR ds:0x511de,0x0
5efbb: 7e03                           jle    0x5efc0
5efbd: c1e002                         shl    eax,0x2
5efc0: 833de211050000                 cmp    DWORD PTR ds:0x511e2,0x0
5efc7: 7e03                           jle    0x5efcc
5efc9: c1e802                         shr    eax,0x2
5efcc: 0303                           add    eax,DWORD PTR [ebx]
5efce: 3b463c                         cmp    eax,DWORD PTR [esi+0x3c]
5efd1: 7e03                           jle    0x5efd6
5efd3: 8b463c                         mov    eax,DWORD PTR [esi+0x3c]
5efd6: 8903                           mov    DWORD PTR [ebx],eax
5efd8: eb63                           jmp    0x5f03d
5efe6: 8d4e2c                         lea    ecx,[esi+0x2c]
5efe9: 833dde93050000                 cmp    DWORD PTR ds:0x593de,0x0
5eff0: 7e11                           jle    0x5f003
5eff2: 0fbae500                       bt     ebp,0x0
5eff6: 7345                           jae    0x5f03d
5eff8: 0fbae501                       bt     ebp,0x1
5effc: 733f                           jae    0x5f03d
5effe: b9da110500                     mov    ecx,0x511da
5f003: 8b01                           mov    eax,DWORD PTR [ecx]
5f005: 8b5e30                         mov    ebx,DWORD PTR [esi+0x30]
5f008: 0faf1d00420100                 imul   ebx,DWORD PTR ds:0x14200
5f00f: 2bc3                           sub    eax,ebx
5f011: 0fbae51c                       bt     ebp,0x1c
5f015: 731a                           jae    0x5f031
5f017: 6bdb03                         imul   ebx,ebx,0x3
5f01a: 2bc3                           sub    eax,ebx
5f01c: c786f000000000000000           mov    DWORD PTR [esi+0xf0],0x0
5f026: 837e2c00                       cmp    DWORD PTR [esi+0x2c],0x0
5f02a: 7e05                           jle    0x5f031
5f02c: e8cd29fdff                     call   0x319fe
5f031: 83f800                         cmp    eax,0x0
5f034: 7d05                           jge    0x5f03b
5f036: b800000000                     mov    eax,0x0
5f03b: 8901                           mov    DWORD PTR [ecx],eax
5f03d: 837e2c00                       cmp    DWORD PTR [esi+0x2c],0x0
5f041: 750c                           jne    0x5f04f
5f043: c7464c00000000                 mov    DWORD PTR [esi+0x4c],0x0
5f04a: e996020000                     jmp    0x5f2e5
5f04f: 8bc5                           mov    eax,ebp
5f051: 25000000c0                     and    eax,0xc0000000
5f056: 3d000000c0                     cmp    eax,0xc0000000
5f05b: 7510                           jne    0x5f06d
5f05d: 81e5ffffff3f                   and    ebp,0x3fffffff
5f063: 81a6cc000000ffffff3f           and    DWORD PTR [esi+0xcc],0x3fffffff
5f06d: 0fbae51f                       bt     ebp,0x1f
5f071: 7265                           jb     0x5f0d8
5f073: 0fbae51e                       bt     ebp,0x1e
5f077: 725f                           jb     0x5f0d8
5f079: 66c786980000000000             mov    WORD PTR [esi+0x98],0x0
5f082: c7467400000000                 mov    DWORD PTR [esi+0x74],0x0
5f089: 8b4640                         mov    eax,DWORD PTR [esi+0x40]
5f08c: 29462c                         sub    DWORD PTR [esi+0x2c],eax
5f08f: c7464000000000                 mov    DWORD PTR [esi+0x40],0x0
5f096: 8b464c                         mov    eax,DWORD PTR [esi+0x4c]
5f099: 83f800                         cmp    eax,0x0
5f09c: 7f1d                           jg     0x5f0bb
5f09e: 8b5e50                         mov    ebx,DWORD PTR [esi+0x50]
5f0a1: c1eb02                         shr    ebx,0x2
5f0a4: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
5f0aa: 03c3                           add    eax,ebx
5f0ac: 49                             dec    ecx
5f0ad: 75fb                           jne    0x5f0aa
5f0af: 83f800                         cmp    eax,0x0
5f0b2: 7e24                           jle    0x5f0d8
5f0b4: b800000000                     mov    eax,0x0
5f0b9: eb1d                           jmp    0x5f0d8
5f0bb: 8b5e50                         mov    ebx,DWORD PTR [esi+0x50]
5f0be: c1eb02                         shr    ebx,0x2
5f0c1: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
5f0c7: 2bc3                           sub    eax,ebx
5f0c9: 49                             dec    ecx
5f0ca: 75fb                           jne    0x5f0c7
5f0cc: 83f800                         cmp    eax,0x0
5f0cf: 7d07                           jge    0x5f0d8
5f0d1: b800000000                     mov    eax,0x0
5f0d6: eb00                           jmp    0x5f0d8
5f0d8: 0fbae51f                       bt     ebp,0x1f
5f0dc: 0f8300010000                   jae    0x5f1e2
5f0e2: 8b4e4c                         mov    ecx,DWORD PTR [esi+0x4c]
5f0e5: 8b5e50                         mov    ebx,DWORD PTR [esi+0x50]
5f0e8: a100420100                     mov    eax,ds:0x14200
5f0ed: 2bcb                           sub    ecx,ebx
5f0ef: 48                             dec    eax
5f0f0: 75fb                           jne    0x5f0ed
5f0f2: 8b5e5c                         mov    ebx,DWORD PTR [esi+0x5c]
5f0f5: f7db                           neg    ebx
5f0f7: 3bcb                           cmp    ecx,ebx
5f0f9: 7d1d                           jge    0x5f118
5f0fb: 8bcb                           mov    ecx,ebx
5f0fd: 8b562c                         mov    edx,DWORD PTR [esi+0x2c]
5f100: 8b463c                         mov    eax,DWORD PTR [esi+0x3c]
5f103: 2d00800200                     sub    eax,0x28000
5f108: 3bd0                           cmp    edx,eax
5f10a: 7c0c                           jl     0x5f118
5f10c: 8b96d0000000                   mov    edx,DWORD PTR [esi+0xd0]
5f112: 0fbae21f                       bt     edx,0x1f
5f116: 721f                           jb     0x5f137
5f118: 8b4640                         mov    eax,DWORD PTR [esi+0x40]
5f11b: 29462c                         sub    DWORD PTR [esi+0x2c],eax
5f11e: c7464000000000                 mov    DWORD PTR [esi+0x40],0x0
5f125: 66c786980000000000             mov    WORD PTR [esi+0x98],0x0
5f12e: c7467400000000                 mov    DWORD PTR [esi+0x74],0x0
5f135: eb5e                           jmp    0x5f195
5f137: 8b1500420100                   mov    edx,DWORD PTR ds:0x14200
5f13d: 66019698000000                 add    WORD PTR [esi+0x98],dx
5f144: 0fbf869a000000                 movsx  eax,WORD PTR [esi+0x9a]
5f14b: f76f04                         imul   DWORD PTR [edi+0x4]
5f14e: c1f810                         sar    eax,0x10
5f151: 66398698000000                 cmp    WORD PTR [esi+0x98],ax
5f158: 7c3b                           jl     0x5f195
5f15a: 51                             push   ecx
5f15b: f7d9                           neg    ecx
5f15d: 894e74                         mov    DWORD PTR [esi+0x74],ecx
5f160: 59                             pop    ecx
5f161: 8b5e30                         mov    ebx,DWORD PTR [esi+0x30]
5f164: 0fb7c3                         movzx  eax,bx
5f167: c1c010                         rol    eax,0x10
5f16a: c1cb10                         ror    ebx,0x10
5f16d: 0fb7d3                         movzx  edx,bx
5f170: 8b5f0c                         mov    ebx,DWORD PTR [edi+0xc]
5f173: f7fb                           idiv   ebx
5f175: 8bd8                           mov    ebx,eax
5f177: 035e40                         add    ebx,DWORD PTR [esi+0x40]
5f17a: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5f17d: c1e802                         shr    eax,0x2
5f180: 3bd8                           cmp    ebx,eax
5f182: 7c04                           jl     0x5f188
5f184: 8bd8                           mov    ebx,eax
5f186: eb0a                           jmp    0x5f192
5f188: c786f000000000000000           mov    DWORD PTR [esi+0xf0],0x0
5f192: 895e40                         mov    DWORD PTR [esi+0x40],ebx
5f195: 0fbaa6d00000001f               bt     DWORD PTR [esi+0xd0],0x1f
5f19d: 723b                           jb     0x5f1da
5f19f: 8b464c                         mov    eax,DWORD PTR [esi+0x4c]
5f1a2: 03868c000000                   add    eax,DWORD PTR [esi+0x8c]
5f1a8: 898690000000                   mov    DWORD PTR [esi+0x90],eax
5f1ae: c7868c00000000000000           mov    DWORD PTR [esi+0x8c],0x0
5f1b8: b800001e00                     mov    eax,0x1e0000
5f1bd: 8b5f0c                         mov    ebx,DWORD PTR [edi+0xc]
5f1c0: 83be0801000000                 cmp    DWORD PTR [esi+0x108],0x0
5f1c7: 7e03                           jle    0x5f1cc
5f1c9: c1e303                         shl    ebx,0x3
5f1cc: f7eb                           imul   ebx
5f1ce: 668bc2                         mov    ax,dx
5f1d1: c1c010                         rol    eax,0x10
5f1d4: 898694000000                   mov    DWORD PTR [esi+0x94],eax
5f1da: 894e4c                         mov    DWORD PTR [esi+0x4c],ecx
5f1dd: e903010000                     jmp    0x5f2e5
5f1e2: 0fbae51e                       bt     ebp,0x1e
5f1e6: 0f83f9000000                   jae    0x5f2e5
5f1ec: 8b4e4c                         mov    ecx,DWORD PTR [esi+0x4c]
5f1ef: 8b5e50                         mov    ebx,DWORD PTR [esi+0x50]
5f1f2: a100420100                     mov    eax,ds:0x14200
5f1f7: 03cb                           add    ecx,ebx
5f1f9: 48                             dec    eax
5f1fa: 75fb                           jne    0x5f1f7
5f1fc: 8b5e5c                         mov    ebx,DWORD PTR [esi+0x5c]
5f1ff: 3bcb                           cmp    ecx,ebx
5f201: 7e1d                           jle    0x5f220
5f203: 8bcb                           mov    ecx,ebx
5f205: 8b562c                         mov    edx,DWORD PTR [esi+0x2c]
5f208: 8b463c                         mov    eax,DWORD PTR [esi+0x3c]
5f20b: 2d00800200                     sub    eax,0x28000
5f210: 3bd0                           cmp    edx,eax
5f212: 7c0c                           jl     0x5f220
5f214: 8b96d0000000                   mov    edx,DWORD PTR [esi+0xd0]
5f21a: 0fbae21e                       bt     edx,0x1e
5f21e: 721f                           jb     0x5f23f
5f220: 8b4640                         mov    eax,DWORD PTR [esi+0x40]
5f223: 29462c                         sub    DWORD PTR [esi+0x2c],eax
5f226: c7464000000000                 mov    DWORD PTR [esi+0x40],0x0
5f22d: 66c786980000000000             mov    WORD PTR [esi+0x98],0x0
5f236: c7467400000000                 mov    DWORD PTR [esi+0x74],0x0
5f23d: eb5e                           jmp    0x5f29d
5f23f: 8b1500420100                   mov    edx,DWORD PTR ds:0x14200
5f245: 66019698000000                 add    WORD PTR [esi+0x98],dx
5f24c: 0fbf869a000000                 movsx  eax,WORD PTR [esi+0x9a]
5f253: f76f04                         imul   DWORD PTR [edi+0x4]
5f256: c1f810                         sar    eax,0x10
5f259: 66398698000000                 cmp    WORD PTR [esi+0x98],ax
5f260: 7c3b                           jl     0x5f29d
5f262: 51                             push   ecx
5f263: f7d9                           neg    ecx
5f265: 894e74                         mov    DWORD PTR [esi+0x74],ecx
5f268: 59                             pop    ecx
5f269: 8b5e30                         mov    ebx,DWORD PTR [esi+0x30]
5f26c: 0fb7c3                         movzx  eax,bx
5f26f: c1c010                         rol    eax,0x10
5f272: c1cb10                         ror    ebx,0x10
5f275: 0fb7d3                         movzx  edx,bx
5f278: 8b5f0c                         mov    ebx,DWORD PTR [edi+0xc]
5f27b: f7fb                           idiv   ebx
5f27d: 8bd8                           mov    ebx,eax
5f27f: 035e40                         add    ebx,DWORD PTR [esi+0x40]
5f282: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5f285: c1e802                         shr    eax,0x2
5f288: 3bd8                           cmp    ebx,eax
5f28a: 7c04                           jl     0x5f290
5f28c: 8bd8                           mov    ebx,eax
5f28e: eb0a                           jmp    0x5f29a
5f290: c786f000000000000000           mov    DWORD PTR [esi+0xf0],0x0
5f29a: 895e40                         mov    DWORD PTR [esi+0x40],ebx
5f29d: 0fbaa6d00000001e               bt     DWORD PTR [esi+0xd0],0x1e
5f2a5: 723b                           jb     0x5f2e2
5f2a7: 8b464c                         mov    eax,DWORD PTR [esi+0x4c]
5f2aa: 03868c000000                   add    eax,DWORD PTR [esi+0x8c]
5f2b0: 898690000000                   mov    DWORD PTR [esi+0x90],eax
5f2b6: c7868c00000000000000           mov    DWORD PTR [esi+0x8c],0x0
5f2c0: b800001e00                     mov    eax,0x1e0000
5f2c5: 8b5f0c                         mov    ebx,DWORD PTR [edi+0xc]
5f2c8: 83be0801000000                 cmp    DWORD PTR [esi+0x108],0x0
5f2cf: 7e03                           jle    0x5f2d4
5f2d1: c1e303                         shl    ebx,0x3
5f2d4: f7eb                           imul   ebx
5f2d6: 668bc2                         mov    ax,dx
5f2d9: c1c010                         rol    eax,0x10
5f2dc: 898694000000                   mov    DWORD PTR [esi+0x94],eax
5f2e2: 894e4c                         mov    DWORD PTR [esi+0x4c],ecx
5f2e5: 83be0801000000                 cmp    DWORD PTR [esi+0x108],0x0
5f2ec: 7e16                           jle    0x5f304
5f2ee: f7860801000010000000           test   DWORD PTR [esi+0x108],0x10
5f2f8: 740a                           je     0x5f304
5f2fa: c786f000000000000000           mov    DWORD PTR [esi+0xf0],0x0
5f304: 833de808050000                 cmp    DWORD PTR ds:0x508e8,0x0
5f30b: 742e                           je     0x5f33b
5f30d: 6683be9800000000               cmp    WORD PTR [esi+0x98],0x0
5f315: 7524                           jne    0x5f33b
5f317: a1e8080500                     mov    eax,ds:0x508e8
5f31c: c1e002                         shl    eax,0x2
5f31f: 018608010000                   add    DWORD PTR [esi+0x108],eax
5f325: 81be08010000d2000000           cmp    DWORD PTR [esi+0x108],0xd2
5f32f: 7c0a                           jl     0x5f33b
5f331: c78608010000d2000000           mov    DWORD PTR [esi+0x108],0xd2
5f33b: 0fbae511                       bt     ebp,0x11
5f33f: 7300                           jae    0x5f341
5f341: 668b86a6000000                 mov    ax,WORD PTR [esi+0xa6]
5f348: 66c786a60000000000             mov    WORD PTR [esi+0xa6],0x0
5f351: 0fbaa6d000000011               bt     DWORD PTR [esi+0xd0],0x11
5f359: 7313                           jae    0x5f36e
5f35b: 0fbaa6cc00000011               bt     DWORD PTR [esi+0xcc],0x11
5f363: 7309                           jae    0x5f36e
5f365: 6640                           inc    ax
5f367: 668986a6000000                 mov    WORD PTR [esi+0xa6],ax
5f36e: 0fbae516                       bt     ebp,0x16
5f372: 0f83a7000000                   jae    0x5f41f
5f378: 0fbae511                       bt     ebp,0x11
5f37c: 730d                           jae    0x5f38b
5f37e: 837e4c00                       cmp    DWORD PTR [esi+0x4c],0x0
5f382: 7d07                           jge    0x5f38b
5f384: c7464c00000100                 mov    DWORD PTR [esi+0x4c],0x10000
5f38b: 33c0                           xor    eax,eax
5f38d: 0fbae511                       bt     ebp,0x11
5f391: 7218                           jb     0x5f3ab
5f393: 8b464c                         mov    eax,DWORD PTR [esi+0x4c]
5f396: 83f800                         cmp    eax,0x0
5f399: 7d02                           jge    0x5f39d
5f39b: f7d8                           neg    eax
5f39d: c1c010                         rol    eax,0x10
5f3a0: 0fb7d0                         movzx  edx,ax
5f3a3: 6633c0                         xor    ax,ax
5f3a6: 8b5e54                         mov    ebx,DWORD PTR [esi+0x54]
5f3a9: f7fb                           idiv   ebx
5f3ab: 83be00010000ff                 cmp    DWORD PTR [esi+0x100],0xffffffff
5f3b2: 7405                           je     0x5f3b9
5f3b4: 0533830000                     add    eax,0x8333
5f3b9: 0500400000                     add    eax,0x4000
5f3be: 3d00800100                     cmp    eax,0x18000
5f3c3: 7e05                           jle    0x5f3ca
5f3c5: b800800100                     mov    eax,0x18000
5f3ca: bbf0000000                     mov    ebx,0xf0
5f3cf: f7eb                           imul   ebx
5f3d1: 8986bc000000                   mov    DWORD PTR [esi+0xbc],eax
5f3d7: c786c000000000000000           mov    DWORD PTR [esi+0xc0],0x0
5f3e1: 81a6cc000000ffffbfff           and    DWORD PTR [esi+0xcc],0xffbfffff
5f3eb: 6683be1c01000000               cmp    WORD PTR [esi+0x11c],0x0
5f3f3: 7e06                           jle    0x5f3fb
5f3f5: 0fbae50e                       bt     ebp,0xe
5f3f9: 7210                           jb     0x5f40b
5f3fb: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5f3fe: d1f8                           sar    eax,1
5f400: 29462c                         sub    DWORD PTR [esi+0x2c],eax
5f403: 8b4640                         mov    eax,DWORD PTR [esi+0x40]
5f406: d1f8                           sar    eax,1
5f408: 294640                         sub    DWORD PTR [esi+0x40],eax
5f40b: 0fbaa6cc00000001               bt     DWORD PTR [esi+0xcc],0x1
5f413: 730a                           jae    0x5f41f
5f415: c705d8840600ea840600           mov    DWORD PTR ds:0x684d8,0x684ea
5f41f: 83bebc00000000                 cmp    DWORD PTR [esi+0xbc],0x0
5f426: 747a                           je     0x5f4a2
5f428: 90                             nop
5f429: 90                             nop
5f42a: 90                             nop
5f42b: 90                             nop
5f42c: 7c74                           jl     0x5f4a2
5f42e: c7860801000000000000           mov    DWORD PTR [esi+0x108],0x0
5f438: 66c786980000000000             mov    WORD PTR [esi+0x98],0x0
5f441: c7467400000000                 mov    DWORD PTR [esi+0x74],0x0
5f448: c7868c00000000000000           mov    DWORD PTR [esi+0x8c],0x0
5f452: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
5f458: 8b86bc000000                   mov    eax,DWORD PTR [esi+0xbc]
5f45e: 2b86c0000000                   sub    eax,DWORD PTR [esi+0xc0]
5f464: 99                             cdq
5f465: bb0a000000                     mov    ebx,0xa
5f46a: f7fb                           idiv   ebx
5f46c: 0186c0000000                   add    DWORD PTR [esi+0xc0],eax
5f472: c1c810                         ror    eax,0x10
5f475: 0fbfd0                         movsx  edx,ax
5f478: 6633c0                         xor    ax,ax
5f47b: 014648                         add    DWORD PTR [esi+0x48],eax
5f47e: 115644                         adc    DWORD PTR [esi+0x44],edx
5f481: 8b86bc000000                   mov    eax,DWORD PTR [esi+0xbc]
5f487: 2d00000200                     sub    eax,0x20000
5f48c: 3986c0000000                   cmp    DWORD PTR [esi+0xc0],eax
5f492: 7c0c                           jl     0x5f4a0
5f494: c786bc00000000000000           mov    DWORD PTR [esi+0xbc],0x0
5f49e: eb02                           jmp    0x5f4a2
5f4a0: e2b6                           loop   0x5f458
5f4a2: 0fbae515                       bt     ebp,0x15
5f4a6: 0f83a7000000                   jae    0x5f553
5f4ac: 0fbae511                       bt     ebp,0x11
5f4b0: 730d                           jae    0x5f4bf
5f4b2: 837e4c00                       cmp    DWORD PTR [esi+0x4c],0x0
5f4b6: 7e07                           jle    0x5f4bf
5f4b8: c7464c0000ffff                 mov    DWORD PTR [esi+0x4c],0xffff0000
5f4bf: 33c0                           xor    eax,eax
5f4c1: 0fbae511                       bt     ebp,0x11
5f4c5: 7218                           jb     0x5f4df
5f4c7: 8b464c                         mov    eax,DWORD PTR [esi+0x4c]
5f4ca: 83f800                         cmp    eax,0x0
5f4cd: 7d02                           jge    0x5f4d1
5f4cf: f7d8                           neg    eax
5f4d1: c1c010                         rol    eax,0x10
5f4d4: 0fb7d0                         movzx  edx,ax
5f4d7: 6633c0                         xor    ax,ax
5f4da: 8b5e54                         mov    ebx,DWORD PTR [esi+0x54]
5f4dd: f7fb                           idiv   ebx
5f4df: 83be00010000ff                 cmp    DWORD PTR [esi+0x100],0xffffffff
5f4e6: 7405                           je     0x5f4ed
5f4e8: 0533830000                     add    eax,0x8333
5f4ed: 0500400000                     add    eax,0x4000
5f4f2: 3d00800100                     cmp    eax,0x18000
5f4f7: 7e05                           jle    0x5f4fe
5f4f9: b800800100                     mov    eax,0x18000
5f4fe: bb10ffffff                     mov    ebx,0xffffff10
5f503: f7eb                           imul   ebx
5f505: 8986bc000000                   mov    DWORD PTR [esi+0xbc],eax
5f50b: c786c000000000000000           mov    DWORD PTR [esi+0xc0],0x0
5f515: 81a6cc000000ffffdfff           and    DWORD PTR [esi+0xcc],0xffdfffff
5f51f: 6683be1c01000000               cmp    WORD PTR [esi+0x11c],0x0
5f527: 7e06                           jle    0x5f52f
5f529: 0fbae50e                       bt     ebp,0xe
5f52d: 7210                           jb     0x5f53f
5f52f: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5f532: d1f8                           sar    eax,1
5f534: 29462c                         sub    DWORD PTR [esi+0x2c],eax
5f537: 8b4640                         mov    eax,DWORD PTR [esi+0x40]
5f53a: d1f8                           sar    eax,1
5f53c: 294640                         sub    DWORD PTR [esi+0x40],eax
5f53f: 0fbaa6cc00000001               bt     DWORD PTR [esi+0xcc],0x1
5f547: 730a                           jae    0x5f553
5f549: c705d8840600ea840600           mov    DWORD PTR ds:0x684d8,0x684ea
5f553: 83bebc00000000                 cmp    DWORD PTR [esi+0xbc],0x0
5f55a: 747a                           je     0x5f5d6
5f55c: 90                             nop
5f55d: 90                             nop
5f55e: 90                             nop
5f55f: 90                             nop
5f560: 7f74                           jg     0x5f5d6
5f562: c7860801000000000000           mov    DWORD PTR [esi+0x108],0x0
5f56c: 66c786980000000000             mov    WORD PTR [esi+0x98],0x0
5f575: c7467400000000                 mov    DWORD PTR [esi+0x74],0x0
5f57c: c7868c00000000000000           mov    DWORD PTR [esi+0x8c],0x0
5f586: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
5f58c: 8b86bc000000                   mov    eax,DWORD PTR [esi+0xbc]
5f592: 2b86c0000000                   sub    eax,DWORD PTR [esi+0xc0]
5f598: 99                             cdq
5f599: bb0a000000                     mov    ebx,0xa
5f59e: f7fb                           idiv   ebx
5f5a0: 0186c0000000                   add    DWORD PTR [esi+0xc0],eax
5f5a6: c1c810                         ror    eax,0x10
5f5a9: 0fbfd0                         movsx  edx,ax
5f5ac: 6633c0                         xor    ax,ax
5f5af: 014648                         add    DWORD PTR [esi+0x48],eax
5f5b2: 115644                         adc    DWORD PTR [esi+0x44],edx
5f5b5: 8b86bc000000                   mov    eax,DWORD PTR [esi+0xbc]
5f5bb: 0500000200                     add    eax,0x20000
5f5c0: 3986c0000000                   cmp    DWORD PTR [esi+0xc0],eax
5f5c6: 7f0c                           jg     0x5f5d4
5f5c8: c786bc00000000000000           mov    DWORD PTR [esi+0xbc],0x0
5f5d2: eb02                           jmp    0x5f5d6
5f5d4: e2b6                           loop   0x5f58c
5f5d6: 81a6cc000000ffff9fff           and    DWORD PTR [esi+0xcc],0xff9fffff
5f5e0: 81a6cc000000ffbffdff           and    DWORD PTR [esi+0xcc],0xfffdbfff
5f5ea: 8b8600010000                   mov    eax,DWORD PTR [esi+0x100]
5f5f0: 83f8ff                         cmp    eax,0xffffffff
5f5f3: 740a                           je     0x5f5ff
5f5f5: c78600010000ffffffff           mov    DWORD PTR [esi+0x100],0xffffffff
5f5ff: 8b8604010000                   mov    eax,DWORD PTR [esi+0x104]
5f605: 83f8ff                         cmp    eax,0xffffffff
5f608: 7e20                           jle    0x5f62a
5f60a: 3d00000a00                     cmp    eax,0xa0000
5f60f: 7c05                           jl     0x5f616
5f611: b800000a00                     mov    eax,0xa0000
5f616: 89462c                         mov    DWORD PTR [esi+0x2c],eax
5f619: c7464000000000                 mov    DWORD PTR [esi+0x40],0x0
5f620: c78604010000ffffffff           mov    DWORD PTR [esi+0x104],0xffffffff
5f62a: 837e2c00                       cmp    DWORD PTR [esi+0x2c],0x0
5f62e: 7453                           je     0x5f683
5f630: 0fbae51d                       bt     ebp,0x1d
5f634: 7310                           jae    0x5f646
5f636: 817e2c00c00000                 cmp    DWORD PTR [esi+0x2c],0xc000
5f63d: 7d07                           jge    0x5f646
5f63f: b8ffff0000                     mov    eax,0xffff
5f644: eb21                           jmp    0x5f667
5f646: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5f649: 2b4640                         sub    eax,DWORD PTR [esi+0x40]
5f64c: 0faf0500420100                 imul   eax,DWORD PTR ds:0x14200
5f653: 99                             cdq
5f654: bb06000000                     mov    ebx,0x6
5f659: f7fb                           idiv   ebx
5f65b: 3dff9f0000                     cmp    eax,0x9fff
5f660: 7e05                           jle    0x5f667
5f662: b8ff9f0000                     mov    eax,0x9fff
5f667: 0186f0000000                   add    DWORD PTR [esi+0xf0],eax
5f66d: 81bef000000000000200           cmp    DWORD PTR [esi+0xf0],0x20000
5f677: 7e0a                           jle    0x5f683
5f679: 81aef000000000000200           sub    DWORD PTR [esi+0xf0],0x20000
5f683: a100420100                     mov    eax,ds:0x14200
5f688: 660186f4000000                 add    WORD PTR [esi+0xf4],ax
5f68f: 6683bef400000005               cmp    WORD PTR [esi+0xf4],0x5
5f697: 7c11                           jl     0x5f6aa
5f699: 6683b6f600000001               xor    WORD PTR [esi+0xf6],0x1
5f6a1: 66c786f40000000000             mov    WORD PTR [esi+0xf4],0x0
5f6aa: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5f6ad: 83f800                         cmp    eax,0x0
5f6b0: 7509                           jne    0x5f6bb
5f6b2: 66c786b00000000000             mov    WORD PTR [esi+0xb0],0x0
5f6bb: e81025fdff                     call   0x31bd0
5f6c0: e86523fdff                     call   0x31a2a
5f6c5: 0fbae501                       bt     ebp,0x1
5f6c9: 7377                           jae    0x5f742
5f6cb: 90                             nop
5f6cc: 90                             nop
5f6cd: 90                             nop
5f6ce: 90                             nop
5f6cf: 8b3e                           mov    edi,DWORD PTR [esi]
5f6d1: c1ef06                         shr    edi,0x6
5f6d4: 6bff0e                         imul   edi,edi,0xe
5f6d7: 81c7fe840600                   add    edi,0x684fe
5f6dd: 0fbf5f0a                       movsx  ebx,WORD PTR [edi+0xa]
5f6e1: 83c70e                         add    edi,0xe
5f6e4: 3b3df6840600                   cmp    edi,DWORD PTR ds:0x684f6
5f6ea: 7505                           jne    0x5f6f1
5f6ec: bffe840600                     mov    edi,0x684fe
5f6f1: 0fbf470a                       movsx  eax,WORD PTR [edi+0xa]
5f6f5: f7d8                           neg    eax
5f6f7: f7db                           neg    ebx
5f6f9: 8bc8                           mov    ecx,eax
5f6fb: 2bcb                           sub    ecx,ebx
5f6fd: 81f980160000                   cmp    ecx,0x1680
5f703: 7c05                           jl     0x5f70a
5f705: 2d002d0000                     sub    eax,0x2d00
5f70a: 81f980e9ffff                   cmp    ecx,0xffffe980
5f710: 7f05                           jg     0x5f717
5f712: 05002d0000                     add    eax,0x2d00
5f717: 2bc3                           sub    eax,ebx
5f719: 3d80fdffff                     cmp    eax,0xfffffd80
5f71e: 7f05                           jg     0x5f725
5f720: b880fdffff                     mov    eax,0xfffffd80
5f725: 3d80020000                     cmp    eax,0x280
5f72a: 7c05                           jl     0x5f731
5f72c: b880020000                     mov    eax,0x280
5f731: b980020000                     mov    ecx,0x280
5f736: 83f800                         cmp    eax,0x0
5f739: 7d02                           jge    0x5f73d
5f73b: f7d9                           neg    ecx
5f73d: c1f803                         sar    eax,0x3
5f740: 2bc8                           sub    ecx,eax
5f742: 8b564c                         mov    edx,DWORD PTR [esi+0x4c]
5f745: a1fc0f0300                     mov    eax,ds:0x30ffc
5f74a: 0fbae501                       bt     ebp,0x1
5f74e: 7319                           jae    0x5f769
5f750: 52                             push   edx
5f751: f7e9                           imul   ecx
5f753: 83f900                         cmp    ecx,0x0
5f756: 7c07                           jl     0x5f75f
5f758: b980020000                     mov    ecx,0x280
5f75d: eb05                           jmp    0x5f764
5f75f: b980fdffff                     mov    ecx,0xfffffd80
5f764: f7f9                           idiv   ecx
5f766: 5a                             pop    edx
5f767: eb03                           jmp    0x5f76c
5f769: c1f803                         sar    eax,0x3
5f76c: 2bd0                           sub    edx,eax
5f76e: 668bc2                         mov    ax,dx
5f771: c1e010                         shl    eax,0x10
5f774: c1fa10                         sar    edx,0x10
5f777: 8b5e54                         mov    ebx,DWORD PTR [esi+0x54]
5f77a: f7fb                           idiv   ebx
5f77c: 8bd8                           mov    ebx,eax
5f77e: ba00000000                     mov    edx,0x0
5f783: 83fb00                         cmp    ebx,0x0
5f786: 7c37                           jl     0x5f7bf
5f788: 81fb52350000                   cmp    ebx,0x3552
5f78e: 7c0a                           jl     0x5f79a
5f790: ba03000000                     mov    edx,0x3
5f795: eb5a                           jmp    0x5f7f1
5f79a: 81fbaa0a0000                   cmp    ebx,0xaaa
5f7a0: 7c07                           jl     0x5f7a9
5f7a2: ba02000000                     mov    edx,0x2
5f7a7: eb48                           jmp    0x5f7f1
5f7a9: 81fbaa020000                   cmp    ebx,0x2aa
5f7af: 7c07                           jl     0x5f7b8
5f7b1: ba01000000                     mov    edx,0x1
5f7b6: eb39                           jmp    0x5f7f1
5f7b8: ba00000000                     mov    edx,0x0
5f7bd: eb32                           jmp    0x5f7f1
5f7bf: 81fbaecaffff                   cmp    ebx,0xffffcaae
5f7c5: 7f07                           jg     0x5f7ce
5f7c7: bafdffffff                     mov    edx,0xfffffffd
5f7cc: eb23                           jmp    0x5f7f1
5f7ce: 81fb56f5ffff                   cmp    ebx,0xfffff556
5f7d4: 7f07                           jg     0x5f7dd
5f7d6: bafeffffff                     mov    edx,0xfffffffe
5f7db: eb14                           jmp    0x5f7f1
5f7dd: 81fb56fdffff                   cmp    ebx,0xfffffd56
5f7e3: 7f07                           jg     0x5f7ec
5f7e5: baffffffff                     mov    edx,0xffffffff
5f7ea: eb05                           jmp    0x5f7f1
5f7ec: ba00000000                     mov    edx,0x0
5f7f1: b804000000                     mov    eax,0x4
5f7f6: 837e7400                       cmp    DWORD PTR [esi+0x74],0x0
5f7fa: 741a                           je     0x5f816
5f7fc: 7802                           js     0x5f800
5f7fe: f7d8                           neg    eax
5f800: 03d0                           add    edx,eax
5f802: 83fafc                         cmp    edx,0xfffffffc
5f805: 7d05                           jge    0x5f80c
5f807: bafcffffff                     mov    edx,0xfffffffc
5f80c: 83fa04                         cmp    edx,0x4
5f80f: 7e05                           jle    0x5f816
5f811: ba04000000                     mov    edx,0x4
5f816: 83c204                         add    edx,0x4
5f819: 6689969e000000                 mov    WORD PTR [esi+0x9e],dx
5f820: 8b4674                         mov    eax,DWORD PTR [esi+0x74]
5f823: 03868c000000                   add    eax,DWORD PTR [esi+0x8c]
5f829: 03464c                         add    eax,DWORD PTR [esi+0x4c]
5f82c: 0faf0500420100                 imul   eax,DWORD PTR ds:0x14200
5f833: 8b5e10                         mov    ebx,DWORD PTR [esi+0x10]
5f836: 2bd8                           sub    ebx,eax
5f838: 83fb00                         cmp    ebx,0x0
5f83b: 7d02                           jge    0x5f83f
5f83d: f7db                           neg    ebx
5f83f: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5f842: 2b4640                         sub    eax,DWORD PTR [esi+0x40]
5f845: c1e810                         shr    eax,0x10
5f848: 0fafd8                         imul   ebx,eax
5f84b: c1eb03                         shr    ebx,0x3
5f84e: c1eb02                         shr    ebx,0x2
5f851: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5f854: 2b4640                         sub    eax,DWORD PTR [esi+0x40]
5f857: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
5f85d: f7e9                           imul   ecx
5f85f: 2bc3                           sub    eax,ebx
5f861: 83f800                         cmp    eax,0x0
5f864: 7d05                           jge    0x5f86b
5f866: b800000000                     mov    eax,0x0
5f86b: 0fbae500                       bt     ebp,0x0
5f86f: 7339                           jae    0x5f8aa
5f871: bb9cc30500                     mov    ebx,0x5c39c
5f876: 3b33                           cmp    esi,DWORD PTR [ebx]
5f878: 7530                           jne    0x5f8aa
5f87a: 8b4bfc                         mov    ecx,DWORD PTR [ebx-0x4]
5f87d: 2b4b04                         sub    ecx,DWORD PTR [ebx+0x4]
5f880: 83f900                         cmp    ecx,0x0
5f883: 7d05                           jge    0x5f88a
5f885: b900000000                     mov    ecx,0x0
5f88a: 81f980060000                   cmp    ecx,0x680
5f890: 7c05                           jl     0x5f897
5f892: b980060000                     mov    ecx,0x680
5f897: c1e105                         shl    ecx,0x5
5f89a: 50                             push   eax
5f89b: 8bc1                           mov    eax,ecx
5f89d: f76e2c                         imul   DWORD PTR [esi+0x2c]
5f8a0: 8b4e3c                         mov    ecx,DWORD PTR [esi+0x3c]
5f8a3: f7f9                           idiv   ecx
5f8a5: 8bc8                           mov    ecx,eax
5f8a7: 58                             pop    eax
5f8a8: 03c1                           add    eax,ecx
5f8aa: 8bd8                           mov    ebx,eax
5f8ac: c1fb10                         sar    ebx,0x10
5f8af: c1e010                         shl    eax,0x10
5f8b2: 014628                         add    DWORD PTR [esi+0x28],eax
5f8b5: 115e24                         adc    DWORD PTR [esi+0x24],ebx
5f8b8: 8b86c8000000                   mov    eax,DWORD PTR [esi+0xc8]
5f8be: 03c3                           add    eax,ebx
5f8c0: 8986c8000000                   mov    DWORD PTR [esi+0xc8],eax
5f8c6: a1f6840600                     mov    eax,ds:0x684f6
5f8cb: 2dfe840600                     sub    eax,0x684fe
5f8d0: 99                             cdq
5f8d1: bb0e000000                     mov    ebx,0xe
5f8d6: f7fb                           idiv   ebx
5f8d8: 6bc040                         imul   eax,eax,0x40
5f8db: 394624                         cmp    DWORD PTR [esi+0x24],eax
5f8de: 0f8c80000000                   jl     0x5f964
5f8e4: 0fbae501                       bt     ebp,0x1
5f8e8: 7305                           jae    0x5f8ef
5f8ea: e8c520fdff                     call   0x319b4
5f8ef: c78610010000ffffffff           mov    DWORD PTR [esi+0x110],0xffffffff
5f8f9: 66ff86a2000000                 inc    WORD PTR [esi+0xa2]
5f900: 294624                         sub    DWORD PTR [esi+0x24],eax
5f903: 8b86d8000000                   mov    eax,DWORD PTR [esi+0xd8]
5f909: 83bee000000000                 cmp    DWORD PTR [esi+0xe0],0x0
5f910: 7408                           je     0x5f91a
5f912: 3986e0000000                   cmp    DWORD PTR [esi+0xe0],eax
5f918: 7e20                           jle    0x5f93a
5f91a: 6683bea200000001               cmp    WORD PTR [esi+0xa2],0x1
5f922: 7416                           je     0x5f93a
5f924: 0fbae501                       bt     ebp,0x1
5f928: 730a                           jae    0x5f934
5f92a: c705c59d04005e010000           mov    DWORD PTR ds:0x49dc5,0x15e
5f934: 8986e0000000                   mov    DWORD PTR [esi+0xe0],eax
5f93a: c786d800000000000000           mov    DWORD PTR [esi+0xd8],0x0
5f944: 0fbae501                       bt     ebp,0x1
5f948: 731a                           jae    0x5f964
5f94a: 0fb71d4e950500                 movzx  ebx,WORD PTR ds:0x5954e
5f951: 66399ea2000000                 cmp    WORD PTR [esi+0xa2],bx
5f958: 750a                           jne    0x5f964
5f95a: c7056a2605008c000000           mov    DWORD PTR ds:0x5266a,0x8c
5f964: 66833d5295050002               cmp    WORD PTR ds:0x59552,0x2
5f96c: 7410                           je     0x5f97e
5f96e: 0fb71d4e950500                 movzx  ebx,WORD PTR ds:0x5954e
5f975: 66399ea2000000                 cmp    WORD PTR [esi+0xa2],bx
5f97c: 7f22                           jg     0x5f9a0
5f97e: 6683bea200000000               cmp    WORD PTR [esi+0xa2],0x0
5f986: 7441                           je     0x5f9c9
5f988: a100420100                     mov    eax,ds:0x14200
5f98d: 0186d4000000                   add    DWORD PTR [esi+0xd4],eax
5f993: a100420100                     mov    eax,ds:0x14200
5f998: 0186d8000000                   add    DWORD PTR [esi+0xd8],eax
5f99e: eb29                           jmp    0x5f9c9
5f9a0: 83bee4000000ff                 cmp    DWORD PTR [esi+0xe4],0xffffffff
5f9a7: 7520                           jne    0x5f9c9
5f9a9: bb64c30500                     mov    ebx,0x5c364
5f9ae: b908000000                     mov    ecx,0x8
5f9b3: 3b33                           cmp    esi,DWORD PTR [ebx]
5f9b5: 7405                           je     0x5f9bc
5f9b7: 83c308                         add    ebx,0x8
5f9ba: e2f7                           loop   0x5f9b3
5f9bc: b808000000                     mov    eax,0x8
5f9c1: 2bc1                           sub    eax,ecx
5f9c3: 8986e4000000                   mov    DWORD PTR [esi+0xe4],eax
5f9c9: 8b4674                         mov    eax,DWORD PTR [esi+0x74]
5f9cc: 03868c000000                   add    eax,DWORD PTR [esi+0x8c]
5f9d2: 03464c                         add    eax,DWORD PTR [esi+0x4c]
5f9d5: 0fbae501                       bt     ebp,0x1
5f9d9: 736f                           jae    0x5fa4a
5f9db: 50                             push   eax
5f9dc: 2b4674                         sub    eax,DWORD PTR [esi+0x74]
5f9df: 2b868c000000                   sub    eax,DWORD PTR [esi+0x8c]
5f9e5: 8b0d00420100                   mov    ecx,DWORD PTR ds:0x14200
5f9eb: c1e102                         shl    ecx,0x2
5f9ee: 898128100300                   mov    DWORD PTR [ecx+0x31028],eax
5f9f4: 8bd8                           mov    ebx,eax
5f9f6: 2b8124100300                   sub    eax,DWORD PTR [ecx+0x31024]
5f9fc: 99                             cdq
5f9fd: f73d00420100                   idiv   DWORD PTR ds:0x14200
5fa03: 2bd8                           sub    ebx,eax
5fa05: 83e904                         sub    ecx,0x4
5fa08: 83f900                         cmp    ecx,0x0
5fa0b: 7408                           je     0x5fa15
5fa0d: 899928100300                   mov    DWORD PTR [ecx+0x31028],ebx
5fa13: ebee                           jmp    0x5fa03
5fa15: a1fc0f0300                     mov    eax,ds:0x30ffc
5fa1a: 0fb61dcf810400                 movzx  ebx,BYTE PTR ds:0x481cf
5fa21: 6bdb0c                         imul   ebx,ebx,0xc
5fa24: 0fafc3                         imul   eax,ebx
5fa27: 0105ec0f0300                   add    DWORD PTR ds:0x30fec,eax
5fa2d: 56                             push   esi
5fa2e: 57                             push   edi
5fa2f: a100420100                     mov    eax,ds:0x14200
5fa34: c1e002                         shl    eax,0x2
5fa37: bffc0f0300                     mov    edi,0x30ffc
5fa3c: 8bf7                           mov    esi,edi
5fa3e: 03f0                           add    esi,eax
5fa40: b90c000000                     mov    ecx,0xc
5fa45: f3a5                           rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
5fa47: 5f                             pop    edi
5fa48: 5e                             pop    esi
5fa49: 58                             pop    eax
5fa4a: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
5fa50: f7eb                           imul   ebx
5fa52: 8bd8                           mov    ebx,eax
5fa54: c1fb10                         sar    ebx,0x10
5fa57: c1e010                         shl    eax,0x10
5fa5a: 0fbae500                       bt     ebp,0x0
5fa5e: 7306                           jae    0x5fa66
5fa60: 014648                         add    DWORD PTR [esi+0x48],eax
5fa63: 115e44                         adc    DWORD PTR [esi+0x44],ebx
5fa66: 55                             push   ebp
5fa67: 8b6e24                         mov    ebp,DWORD PTR [esi+0x24]
5fa6a: 3b2e                           cmp    ebp,DWORD PTR [esi]
5fa6c: 7d17                           jge    0x5fa85
5fa6e: a1f6840600                     mov    eax,ds:0x684f6
5fa73: 2dfe840600                     sub    eax,0x684fe
5fa78: 99                             cdq
5fa79: bb0e000000                     mov    ebx,0xe
5fa7e: f7fb                           idiv   ebx
5fa80: c1e006                         shl    eax,0x6
5fa83: 03e8                           add    ebp,eax
5fa85: 2b2e                           sub    ebp,DWORD PTR [esi]
5fa87: 8b3e                           mov    edi,DWORD PTR [esi]
5fa89: 8bcf                           mov    ecx,edi
5fa8b: f6d1                           not    cl
5fa8d: 83e163                         and    ecx,0x63
5fa90: fec1                           inc    cl
5fa92: c1ef06                         shr    edi,0x6
5fa95: 6bff0e                         imul   edi,edi,0xe
5fa98: 81c7fe840600                   add    edi,0x684fe
5fa9e: 2bd2                           sub    edx,edx
5faa0: 3bcd                           cmp    ecx,ebp
5faa2: 7d58                           jge    0x5fafc
5faa4: 2be9                           sub    ebp,ecx
5faa6: 0fbf5f0a                       movsx  ebx,WORD PTR [edi+0xa]
5faaa: c1fb02                         sar    ebx,0x2
5faad: 83c70e                         add    edi,0xe
5fab0: 3b3df6840600                   cmp    edi,DWORD PTR ds:0x684f6
5fab6: 7505                           jne    0x5fabd
5fab8: bffe840600                     mov    edi,0x684fe
5fabd: 0fbf470a                       movsx  eax,WORD PTR [edi+0xa]
5fac1: c1f802                         sar    eax,0x2
5fac4: f7d8                           neg    eax
5fac6: f7db                           neg    ebx
5fac8: 51                             push   ecx
5fac9: 8bc8                           mov    ecx,eax
5facb: 2bcb                           sub    ecx,ebx
5facd: 81f9a0050000                   cmp    ecx,0x5a0
5fad3: 7c05                           jl     0x5fada
5fad5: 2d400b0000                     sub    eax,0xb40
5fada: 81f960faffff                   cmp    ecx,0xfffffa60
5fae0: 7f05                           jg     0x5fae7
5fae2: 05400b0000                     add    eax,0xb40
5fae7: 59                             pop    ecx
5fae8: 2bc3                           sub    eax,ebx
5faea: c1e010                         shl    eax,0x10
5faed: c1f806                         sar    eax,0x6
5faf0: 0fafc1                         imul   eax,ecx
5faf3: 03d0                           add    edx,eax
5faf5: b940000000                     mov    ecx,0x40
5fafa: eba4                           jmp    0x5faa0
5fafc: 8bcd                           mov    ecx,ebp
5fafe: 0fbf5f0a                       movsx  ebx,WORD PTR [edi+0xa]
5fb02: c1fb02                         sar    ebx,0x2
5fb05: 83c70e                         add    edi,0xe
5fb08: 3b3df6840600                   cmp    edi,DWORD PTR ds:0x684f6
5fb0e: 7505                           jne    0x5fb15
5fb10: bffe840600                     mov    edi,0x684fe
5fb15: 0fbf470a                       movsx  eax,WORD PTR [edi+0xa]
5fb19: c1f802                         sar    eax,0x2
5fb1c: f7d8                           neg    eax
5fb1e: f7db                           neg    ebx
5fb20: 51                             push   ecx
5fb21: 8bc8                           mov    ecx,eax
5fb23: 2bcb                           sub    ecx,ebx
5fb25: 81f9a0050000                   cmp    ecx,0x5a0
5fb2b: 7c05                           jl     0x5fb32
5fb2d: 2d400b0000                     sub    eax,0xb40
5fb32: 81f960faffff                   cmp    ecx,0xfffffa60
5fb38: 7f05                           jg     0x5fb3f
5fb3a: 05400b0000                     add    eax,0xb40
5fb3f: 59                             pop    ecx
5fb40: 2bc3                           sub    eax,ebx
5fb42: c1e010                         shl    eax,0x10
5fb45: c1f806                         sar    eax,0x6
5fb48: 0fafc1                         imul   eax,ecx
5fb4b: 03d0                           add    edx,eax
5fb4d: 895610                         mov    DWORD PTR [esi+0x10],edx
5fb50: 0fbaa6cc00000000               bt     DWORD PTR [esi+0xcc],0x0
5fb58: 730e                           jae    0x5fb68
5fb5a: 8bc2                           mov    eax,edx
5fb5c: c1fa10                         sar    edx,0x10
5fb5f: c1e010                         shl    eax,0x10
5fb62: 294648                         sub    DWORD PTR [esi+0x48],eax
5fb65: 195644                         sbb    DWORD PTR [esi+0x44],edx
5fb68: 5d                             pop    ebp
5fb69: bae0fcffff                     mov    edx,0xfffffce0
5fb6e: 395644                         cmp    DWORD PTR [esi+0x44],edx
5fb71: 7f0a                           jg     0x5fb7d
5fb73: 895644                         mov    DWORD PTR [esi+0x44],edx
5fb76: c7464800000000                 mov    DWORD PTR [esi+0x48],0x0
5fb7d: ba20030000                     mov    edx,0x320
5fb82: 395644                         cmp    DWORD PTR [esi+0x44],edx
5fb85: 7c0a                           jl     0x5fb91
5fb87: 895644                         mov    DWORD PTR [esi+0x44],edx
5fb8a: c7464800000000                 mov    DWORD PTR [esi+0x48],0x0
5fb91: 0fbae501                       bt     ebp,0x1
5fb95: 7326                           jae    0x5fbbd
5fb97: 8b4644                         mov    eax,DWORD PTR [esi+0x44]
5fb9a: f7d8                           neg    eax
5fb9c: b901000000                     mov    ecx,0x1
5fba1: 8bd8                           mov    ebx,eax
5fba3: 2b1df40f0300                   sub    ebx,DWORD PTR ds:0x30ff4
5fba9: d1fb                           sar    ebx,1
5fbab: 011df40f0300                   add    DWORD PTR ds:0x30ff4,ebx
5fbb1: e2ee                           loop   0x5fba1
5fbb3: c705e00f030000000000           mov    DWORD PTR ds:0x30fe0,0x0
5fbbd: 8b4664                         mov    eax,DWORD PTR [esi+0x64]
5fbc0: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
5fbc6: f7eb                           imul   ebx
5fbc8: 014660                         add    DWORD PTR [esi+0x60],eax
5fbcb: 837e6000                       cmp    DWORD PTR [esi+0x60],0x0
5fbcf: 7d07                           jge    0x5fbd8
5fbd1: c7466000000000                 mov    DWORD PTR [esi+0x60],0x0
5fbd8: 81a6cc000000ff7ff7ff           and    DWORD PTR [esi+0xcc],0xfff77fff
5fbe2: 81a6cc000000fffffff7           and    DWORD PTR [esi+0xcc],0xf7ffffff
5fbec: 89aed0000000                   mov    DWORD PTR [esi+0xd0],ebp
5fbf2: 0fbae501                       bt     ebp,0x1
5fbf6: 0f83a9000000                   jae    0x5fca5
5fbfc: 8b86d4000000                   mov    eax,DWORD PTR [esi+0xd4]
5fc02: a36e800600                     mov    ds:0x6806e,eax
5fc07: 8b86d8000000                   mov    eax,DWORD PTR [esi+0xd8]
5fc0d: a372800600                     mov    ds:0x68072,eax
5fc12: 8b86e0000000                   mov    eax,DWORD PTR [esi+0xe0]
5fc18: a376800600                     mov    ds:0x68076,eax
5fc1d: 8b86e0000000                   mov    eax,DWORD PTR [esi+0xe0]
5fc23: a376800600                     mov    ds:0x68076,eax
5fc28: 8b86c8000000                   mov    eax,DWORD PTR [esi+0xc8]
5fc2e: a364800600                     mov    ds:0x68064,eax
5fc33: 668b86a2000000                 mov    ax,WORD PTR [esi+0xa2]
5fc3a: 66a360800600                   mov    ds:0x68060,ax
5fc40: 668b86a4000000                 mov    ax,WORD PTR [esi+0xa4]
5fc47: 66c1e808                       shr    ax,0x8
5fc4b: 66a362800600                   mov    ds:0x68062,ax
5fc51: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5fc54: 2b4640                         sub    eax,DWORD PTR [esi+0x40]
5fc57: 99                             cdq
5fc58: bbbd0d0000                     mov    ebx,0xdbd
5fc5d: f7fb                           idiv   ebx
5fc5f: a368800600                     mov    ds:0x68068,eax
5fc64: 8b8614010000                   mov    eax,DWORD PTR [esi+0x114]
5fc6a: 83c009                         add    eax,0x9
5fc6d: 83be0c01000000                 cmp    DWORD PTR [esi+0x10c],0x0
5fc74: 7e2a                           jle    0x5fca0
5fc76: 8b1d00420100                   mov    ebx,DWORD PTR ds:0x14200
5fc7c: 299e0c010000                   sub    DWORD PTR [esi+0x10c],ebx
5fc82: 8b5e44                         mov    ebx,DWORD PTR [esi+0x44]
5fc85: 0b5e48                         or     ebx,DWORD PTR [esi+0x48]
5fc88: 335e24                         xor    ebx,DWORD PTR [esi+0x24]
5fc8b: 035e28                         add    ebx,DWORD PTR [esi+0x28]
5fc8e: 2b5e60                         sub    ebx,DWORD PTR [esi+0x60]
5fc91: 0faf1d5c800600                 imul   ebx,DWORD PTR ds:0x6805c
5fc98: 8ac3                           mov    al,bl
5fc9a: 02c7                           add    al,bh
5fc9c: 2407                           and    al,0x7
5fc9e: 0408                           add    al,0x8
5fca0: a2c0a00400                     mov    ds:0x4a0c0,al
5fca5: c3                             ret

# Sample track at updated position · LE object 1 0x501e7, file 0x5dfe7
5dfe7: 60                             pusha
5dfe8: 8b4624                         mov    eax,DWORD PTR [esi+0x24]
5dfeb: 99                             cdq
5dfec: b940000000                     mov    ecx,0x40
5dff1: f7f9                           idiv   ecx
5dff3: 6bc00e                         imul   eax,eax,0xe
5dff6: 05fe840600                     add    eax,0x684fe
5dffb: 8bd0                           mov    edx,eax
5dffd: 83e80e                         sub    eax,0xe
5e000: 3dfe840600                     cmp    eax,0x684fe
5e005: 7d08                           jge    0x5e00f
5e007: a1f6840600                     mov    eax,ds:0x684f6
5e00c: 83e80e                         sub    eax,0xe
5e00f: 0fbf4802                       movsx  ecx,WORD PTR [eax+0x2]
5e013: 0fbf4202                       movsx  eax,WORD PTR [edx+0x2]
5e017: 2bc1                           sub    eax,ecx
5e019: c1e018                         shl    eax,0x18
5e01c: 99                             cdq
5e01d: b940000000                     mov    ecx,0x40
5e022: f7f9                           idiv   ecx
5e024: 89466c                         mov    DWORD PTR [esi+0x6c],eax
5e027: 8b4624                         mov    eax,DWORD PTR [esi+0x24]
5e02a: 99                             cdq
5e02b: b940000000                     mov    ecx,0x40
5e030: f7f9                           idiv   ecx
5e032: 8bfa                           mov    edi,edx
5e034: 6bc00e                         imul   eax,eax,0xe
5e037: 05fe840600                     add    eax,0x684fe
5e03c: 8bd0                           mov    edx,eax
5e03e: 83c00e                         add    eax,0xe
5e041: 3b05f6840600                   cmp    eax,DWORD PTR ds:0x684f6
5e047: 7c05                           jl     0x5e04e
5e049: b8fe840600                     mov    eax,0x684fe
5e04e: 0fbf4002                       movsx  eax,WORD PTR [eax+0x2]
5e052: 0fbf4a02                       movsx  ecx,WORD PTR [edx+0x2]
5e056: 2bc1                           sub    eax,ecx
5e058: c1e018                         shl    eax,0x18
5e05b: 99                             cdq
5e05c: b940000000                     mov    ecx,0x40
5e061: f7f9                           idiv   ecx
5e063: 2b466c                         sub    eax,DWORD PTR [esi+0x6c]
5e066: f7ef                           imul   edi
5e068: 99                             cdq
5e069: f7f9                           idiv   ecx
5e06b: 01466c                         add    DWORD PTR [esi+0x6c],eax
5e06e: c17e6c08                       sar    DWORD PTR [esi+0x6c],0x8
5e072: 8b4624                         mov    eax,DWORD PTR [esi+0x24]
5e075: 99                             cdq
5e076: b940000000                     mov    ecx,0x40
5e07b: f7f9                           idiv   ecx
5e07d: 8bca                           mov    ecx,edx
5e07f: 6bc00e                         imul   eax,eax,0xe
5e082: 05fe840600                     add    eax,0x684fe
5e087: 0fbf5002                       movsx  edx,WORD PTR [eax+0x2]
5e08b: 83c00e                         add    eax,0xe
5e08e: 3b05f6840600                   cmp    eax,DWORD PTR ds:0x684f6
5e094: 7505                           jne    0x5e09b
5e096: b8fe840600                     mov    eax,0x684fe
5e09b: 0fbf4002                       movsx  eax,WORD PTR [eax+0x2]
5e09f: c1e010                         shl    eax,0x10
5e0a2: c1e210                         shl    edx,0x10
5e0a5: 8bfa                           mov    edi,edx
5e0a7: 2bc2                           sub    eax,edx
5e0a9: f7e9                           imul   ecx
5e0ab: b940000000                     mov    ecx,0x40
5e0b0: f7f9                           idiv   ecx
5e0b2: 03f8                           add    edi,eax
5e0b4: 897e70                         mov    DWORD PTR [esi+0x70],edi
5e0b7: 0fbaa6d000000014               bt     DWORD PTR [esi+0xd0],0x14
5e0bf: 0f82af020000                   jb     0x5e374
5e0c5: 8b4660                         mov    eax,DWORD PTR [esi+0x60]
5e0c8: 034678                         add    eax,DWORD PTR [esi+0x78]
5e0cb: 2b467c                         sub    eax,DWORD PTR [esi+0x7c]
5e0ce: 8bd8                           mov    ebx,eax
5e0d0: 0fbaa6cc00000019               bt     DWORD PTR [esi+0xcc],0x19
5e0d8: 0f83cd000000                   jae    0x5e1ab
5e0de: 81beec000000ffffff7f           cmp    DWORD PTR [esi+0xec],0x7fffffff
5e0e8: 743f                           je     0x5e129
5e0ea: 3b86ec000000                   cmp    eax,DWORD PTR [esi+0xec]
5e0f0: 0f8f83020000                   jg     0x5e379
5e0f6: 0500002e00                     add    eax,0x2e0000
5e0fb: 3b86ec000000                   cmp    eax,DWORD PTR [esi+0xec]
5e101: 7c26                           jl     0x5e129
5e103: 818ecc00000000000001           or     DWORD PTR [esi+0xcc],0x1000000
5e10d: 8b86ec000000                   mov    eax,DWORD PTR [esi+0xec]
5e113: 894660                         mov    DWORD PTR [esi+0x60],eax
5e116: c7467800000000                 mov    DWORD PTR [esi+0x78],0x0
5e11d: c7467c00000000                 mov    DWORD PTR [esi+0x7c],0x0
5e124: e950020000                     jmp    0x5e379
5e129: 837e7800                       cmp    DWORD PTR [esi+0x78],0x0
5e12d: 740c                           je     0x5e13b
5e12f: 8b4670                         mov    eax,DWORD PTR [esi+0x70]
5e132: 2b4660                         sub    eax,DWORD PTR [esi+0x60]
5e135: c1f803                         sar    eax,0x3
5e138: 014660                         add    DWORD PTR [esi+0x60],eax
5e13b: 8bc3                           mov    eax,ebx
5e13d: 3bc7                           cmp    eax,edi
5e13f: 0f8f34020000                   jg     0x5e379
5e145: 83bec400000000                 cmp    DWORD PTR [esi+0xc4],0x0
5e14c: 7420                           je     0x5e16e
5e14e: 3b86c4000000                   cmp    eax,DWORD PTR [esi+0xc4]
5e154: 0f8f1f020000                   jg     0x5e379
5e15a: 818ecc00000000009000           or     DWORD PTR [esi+0xcc],0x900000
5e164: e8eb37fdff                     call   0x31954
5e169: e90b020000                     jmp    0x5e379
5e16e: 0fbaa6cc00000001               bt     DWORD PTR [esi+0xcc],0x1
5e176: 7313                           jae    0x5e18b
5e178: 817e7c00001f00                 cmp    DWORD PTR [esi+0x7c],0x1f0000
5e17f: 7c0a                           jl     0x5e18b
5e181: c705d8840600ee840600           mov    DWORD PTR ds:0x684d8,0x684ee
5e18b: 818ecc00000000000001           or     DWORD PTR [esi+0xcc],0x1000000
5e195: 897e60                         mov    DWORD PTR [esi+0x60],edi
5e198: c7467800000000                 mov    DWORD PTR [esi+0x78],0x0
5e19f: c7467c00000000                 mov    DWORD PTR [esi+0x7c],0x0
5e1a6: e9ce010000                     jmp    0x5e379
5e1ab: 0fbaa6cc0000001a               bt     DWORD PTR [esi+0xcc],0x1a
5e1b3: 720a                           jb     0x5e1bf
5e1b5: 0fbaa6cc0000001b               bt     DWORD PTR [esi+0xcc],0x1b
5e1bd: 734c                           jae    0x5e20b
5e1bf: 81beec000000ffffff7f           cmp    DWORD PTR [esi+0xec],0x7fffffff
5e1c9: 7511                           jne    0x5e1dc
5e1cb: 8b4670                         mov    eax,DWORD PTR [esi+0x70]
5e1ce: 2b4660                         sub    eax,DWORD PTR [esi+0x60]
5e1d1: c1f802                         sar    eax,0x2
5e1d4: 014660                         add    DWORD PTR [esi+0x60],eax
5e1d7: e99d010000                     jmp    0x5e379
5e1dc: 8bc3                           mov    eax,ebx
5e1de: 0500003e00                     add    eax,0x3e0000
5e1e3: 3b86ec000000                   cmp    eax,DWORD PTR [esi+0xec]
5e1e9: 7ce0                           jl     0x5e1cb
5e1eb: 2d00002e00                     sub    eax,0x2e0000
5e1f0: 3b86ec000000                   cmp    eax,DWORD PTR [esi+0xec]
5e1f6: 0f8f7d010000                   jg     0x5e379
5e1fc: 818ecc00000000000001           or     DWORD PTR [esi+0xcc],0x1000000
5e206: e96e010000                     jmp    0x5e379
5e20b: 81beec000000ffffff7f           cmp    DWORD PTR [esi+0xec],0x7fffffff
5e215: 744c                           je     0x5e263
5e217: 8bc3                           mov    eax,ebx
5e219: 0500003000                     add    eax,0x300000
5e21e: 3b86ec000000                   cmp    eax,DWORD PTR [esi+0xec]
5e224: 7c3d                           jl     0x5e263
5e226: 8bc3                           mov    eax,ebx
5e228: 2d00003000                     sub    eax,0x300000
5e22d: 3b86ec000000                   cmp    eax,DWORD PTR [esi+0xec]
5e233: 0f8f0b010000                   jg     0x5e344
5e239: 8b4e68                         mov    ecx,DWORD PTR [esi+0x68]
5e23c: 83f900                         cmp    ecx,0x0
5e23f: 7d02                           jge    0x5e243
5e241: f7d9                           neg    ecx
5e243: 81f900800000                   cmp    ecx,0x8000
5e249: 7c0a                           jl     0x5e255
5e24b: 81a6cc000000fffffff7           and    DWORD PTR [esi+0xcc],0xf7ffffff
5e255: 8b86ec000000                   mov    eax,DWORD PTR [esi+0xec]
5e25b: 894660                         mov    DWORD PTR [esi+0x60],eax
5e25e: e916010000                     jmp    0x5e379
5e263: c7466800000000                 mov    DWORD PTR [esi+0x68],0x0
5e26a: 83bec400000000                 cmp    DWORD PTR [esi+0xc4],0x0
5e271: 0f8ccd000000                   jl     0x5e344
5e277: 3bdf                           cmp    ebx,edi
5e279: 7e0f                           jle    0x5e28a
5e27b: 8bc3                           mov    eax,ebx
5e27d: 2d00004e00                     sub    eax,0x4e0000
5e282: 3bc7                           cmp    eax,edi
5e284: 0f8fba000000                   jg     0x5e344
5e28a: 8b6e24                         mov    ebp,DWORD PTR [esi+0x24]
5e28d: c1ed06                         shr    ebp,0x6
5e290: 6bed0e                         imul   ebp,ebp,0xe
5e293: 81c5fe840600                   add    ebp,0x684fe
5e299: 0fbf5502                       movsx  edx,WORD PTR [ebp+0x2]
5e29d: 83ed0e                         sub    ebp,0xe
5e2a0: 81fdfe840600                   cmp    ebp,0x684fe
5e2a6: 7d09                           jge    0x5e2b1
5e2a8: 8b2df6840600                   mov    ebp,DWORD PTR ds:0x684f6
5e2ae: 83ed0e                         sub    ebp,0xe
5e2b1: 0fbf4d02                       movsx  ecx,WORD PTR [ebp+0x2]
5e2b5: 83ed0e                         sub    ebp,0xe
5e2b8: 81fdfe840600                   cmp    ebp,0x684fe
5e2be: 7d09                           jge    0x5e2c9
5e2c0: 8b2df6840600                   mov    ebp,DWORD PTR ds:0x684f6
5e2c6: 83ed0e                         sub    ebp,0xe
5e2c9: 0fbf6d02                       movsx  ebp,WORD PTR [ebp+0x2]
5e2cd: 2bc0                           sub    eax,eax
5e2cf: 3bcd                           cmp    ecx,ebp
5e2d1: 7e02                           jle    0x5e2d5
5e2d3: b002                           mov    al,0x2
5e2d5: 2c01                           sub    al,0x1
5e2d7: 3bca                           cmp    ecx,edx
5e2d9: 7e02                           jle    0x5e2dd
5e2db: b402                           mov    ah,0x2
5e2dd: 80ec01                         sub    ah,0x1
5e2e0: 3d01010000                     cmp    eax,0x101
5e2e5: 754a                           jne    0x5e331
5e2e7: 3c00                           cmp    al,0x0
5e2e9: 7446                           je     0x5e331
5e2eb: 8b6e24                         mov    ebp,DWORD PTR [esi+0x24]
5e2ee: c1ed06                         shr    ebp,0x6
5e2f1: 6bed0e                         imul   ebp,ebp,0xe
5e2f4: 81c5fe840600                   add    ebp,0x684fe
5e2fa: b905000000                     mov    ecx,0x5
5e2ff: 83c50e                         add    ebp,0xe
5e302: 3b2df6840600                   cmp    ebp,DWORD PTR ds:0x684f6
5e308: 7c05                           jl     0x5e30f
5e30a: bdfe840600                     mov    ebp,0x684fe
5e30f: 663b5502                       cmp    dx,WORD PTR [ebp+0x2]
5e313: 7e08                           jle    0x5e31d
5e315: 0fbf5502                       movsx  edx,WORD PTR [ebp+0x2]
5e319: e2e4                           loop   0x5e2ff
5e31b: eb14                           jmp    0x5e331
5e31d: 817e2c00000700                 cmp    DWORD PTR [esi+0x2c],0x70000
5e324: 7c0b                           jl     0x5e331
5e326: 66c7869c0000000200             mov    WORD PTR [esi+0x9c],0x2
5e32f: eb1c                           jmp    0x5e34d
5e331: 897e60                         mov    DWORD PTR [esi+0x60],edi
5e334: c7467800000000                 mov    DWORD PTR [esi+0x78],0x0
5e33b: c7467c00000000                 mov    DWORD PTR [esi+0x7c],0x0
5e342: eb35                           jmp    0x5e379
5e344: 66c7869c0000000400             mov    WORD PTR [esi+0x9c],0x4
5e34d: c7868000000000000000           mov    DWORD PTR [esi+0x80],0x0
5e357: c7466800000000                 mov    DWORD PTR [esi+0x68],0x0
5e35e: 818ecc00000000000002           or     DWORD PTR [esi+0xcc],0x2000000
5e368: 81a6cc000000fffffffe           and    DWORD PTR [esi+0xcc],0xfeffffff
5e372: eb05                           jmp    0x5e379
5e374: 897e60                         mov    DWORD PTR [esi+0x60],edi
5e377: eb00                           jmp    0x5e379
5e379: 61                             popa
5e37a: c3                             ret

# Dispatch car action and update timers · LE object 1 0x52a4c, file 0x6084c
6084c: 60                             pusha
6084d: 83be0c01000000                 cmp    DWORD PTR [esi+0x10c],0x0
60854: 7e0a                           jle    0x60860
60856: 81a6cc000000fffffeff           and    DWORD PTR [esi+0xcc],0xfffeffff
60860: 0fbaa6cc00000010               bt     DWORD PTR [esi+0xcc],0x10
60868: 0f83b5040000                   jae    0x60d23
6086e: 83be14010000ff                 cmp    DWORD PTR [esi+0x114],0xffffffff
60875: 7405                           je     0x6087c
60877: e8f212fdff                     call   0x31b6e
6087c: 8b8614010000                   mov    eax,DWORD PTR [esi+0x114]
60882: c1e002                         shl    eax,0x2
60885: 059a2a0500                     add    eax,0x52a9a
6088a: c78614010000ffffffff           mov    DWORD PTR [esi+0x114],0xffffffff
60894: ff20                           jmp    DWORD PTR [eax]
608ba: 8bde                           mov    ebx,esi
608bc: 8b35806c0500                   mov    esi,DWORD PTR ds:0x56c80
608c2: beb4700500                     mov    esi,0x570b4
608c7: 8b4606                         mov    eax,DWORD PTR [esi+0x6]
608ca: 8b6b24                         mov    ebp,DWORD PTR [ebx+0x24]
608cd: 83ed01                         sub    ebp,0x1
608d0: 83fdff                         cmp    ebp,0xffffffff
608d3: 7d1e                           jge    0x608f3
608d5: 50                             push   eax
608d6: 52                             push   edx
608d7: a1f6840600                     mov    eax,ds:0x684f6
608dc: 2dfe840600                     sub    eax,0x684fe
608e1: 99                             cdq
608e2: b90e000000                     mov    ecx,0xe
608e7: f7f9                           idiv   ecx
608e9: 6bc040                         imul   eax,eax,0x40
608ec: 83c03f                         add    eax,0x3f
608ef: 8be8                           mov    ebp,eax
608f1: 5a                             pop    edx
608f2: 58                             pop    eax
608f3: b901000000                     mov    ecx,0x1
608f8: e81f400000                     call   0x6491c
608fd: 83f900                         cmp    ecx,0x0
60900: 0f851d040000                   jne    0x60d23
60906: a1f4a20500                     mov    eax,ds:0x5a2f4
6090b: 668906                         mov    WORD PTR [esi],ax
6090e: 69c020050000                   imul   eax,eax,0x520
60914: 0516590300                     add    eax,0x35916
60919: 0fb700                         movzx  eax,WORD PTR [eax]
6091c: 05b6ed0300                     add    eax,0x3edb6
60921: 0fb75002                       movzx  edx,WORD PTR [eax+0x2]
60925: d1ea                           shr    edx,1
60927: c7460c00000000                 mov    DWORD PTR [esi+0xc],0x0
6092e: 66895610                       mov    WORD PTR [esi+0x10],dx
60932: 8b4344                         mov    eax,DWORD PTR [ebx+0x44]
60935: 0590010000                     add    eax,0x190
6093a: 66894602                       mov    WORD PTR [esi+0x2],ax
6093e: 66894612                       mov    WORD PTR [esi+0x12],ax
60942: 8b4360                         mov    eax,DWORD PTR [ebx+0x60]
60945: 034378                         add    eax,DWORD PTR [ebx+0x78]
60948: 2b437c                         sub    eax,DWORD PTR [ebx+0x7c]
6094b: 2b4370                         sub    eax,DWORD PTR [ebx+0x70]
6094e: f7d8                           neg    eax
60950: c1f810                         sar    eax,0x10
60953: 2bc2                           sub    eax,edx
60955: 662d2800                       sub    ax,0x28
60959: 66894604                       mov    WORD PTR [esi+0x4],ax
6095d: 668b4604                       mov    ax,WORD PTR [esi+0x4]
60961: 6689461c                       mov    WORD PTR [esi+0x1c],ax
60965: 896e06                         mov    DWORD PTR [esi+0x6],ebp
60968: 8b432c                         mov    eax,DWORD PTR [ebx+0x2c]
6096b: 0500000400                     add    eax,0x40000
60970: 89460c                         mov    DWORD PTR [esi+0xc],eax
60973: c6460a03                       mov    BYTE PTR [esi+0xa],0x3
60977: e8f33f0000                     call   0x6496f
6097c: e9a2030000                     jmp    0x60d23
60981: 8bde                           mov    ebx,esi
60983: 8b6b24                         mov    ebp,DWORD PTR [ebx+0x24]
60986: 83c501                         add    ebp,0x1
60989: a1f6840600                     mov    eax,ds:0x684f6
6098e: 2dfe840600                     sub    eax,0x684fe
60993: 99                             cdq
60994: b90e000000                     mov    ecx,0xe
60999: f7f9                           idiv   ecx
6099b: c1e006                         shl    eax,0x6
6099e: 3be8                           cmp    ebp,eax
609a0: 7c02                           jl     0x609a4
609a2: 2be8                           sub    ebp,eax
609a4: 8bcd                           mov    ecx,ebp
609a6: 81c1000a0000                   add    ecx,0xa00
609ac: 2bd2                           sub    edx,edx
609ae: 3bc8                           cmp    ecx,eax
609b0: 7c02                           jl     0x609b4
609b2: 8bd0                           mov    edx,eax
609b4: c705cc2c050020030000           mov    DWORD PTR ds:0x52ccc,0x320
609be: c705d02c0500ffffffff           mov    DWORD PTR ds:0x52cd0,0xffffffff
609c8: be98f60400                     mov    esi,0x4f698
609cd: b908000000                     mov    ecx,0x8
609d2: 55                             push   ebp
609d3: 8b4624                         mov    eax,DWORD PTR [esi+0x24]
609d6: 3d000a0000                     cmp    eax,0xa00
609db: 7d02                           jge    0x609df
609dd: 03c2                           add    eax,edx
609df: 3bc5                           cmp    eax,ebp
609e1: 7c2a                           jl     0x60a0d
609e3: 81c520030000                   add    ebp,0x320
609e9: 3bc5                           cmp    eax,ebp
609eb: 7f20                           jg     0x60a0d
609ed: 81ed20030000                   sub    ebp,0x320
609f3: 2bc5                           sub    eax,ebp
609f5: 3b05cc2c0500                   cmp    eax,DWORD PTR ds:0x52ccc
609fb: 7f10                           jg     0x60a0d
609fd: 83f830                         cmp    eax,0x30
60a00: 7c0b                           jl     0x60a0d
60a02: a3cc2c0500                     mov    ds:0x52ccc,eax
60a07: 8935d02c0500                   mov    DWORD PTR ds:0x52cd0,esi
60a0d: 5d                             pop    ebp
60a0e: 81c648010000                   add    esi,0x148
60a14: e2bc                           loop   0x609d2
60a16: 032dcc2c0500                   add    ebp,DWORD PTR ds:0x52ccc
60a1c: beb4700500                     mov    esi,0x570b4
60a21: b901000000                     mov    ecx,0x1
60a26: e8f13e0000                     call   0x6491c
60a2b: 83f900                         cmp    ecx,0x0
60a2e: 0f85ef020000                   jne    0x60d23
60a34: a1cc2c0500                     mov    eax,ds:0x52ccc
60a39: 83e0fe                         and    eax,0xfffffffe
60a3c: 894618                         mov    DWORD PTR [esi+0x18],eax
60a3f: 89460c                         mov    DWORD PTR [esi+0xc],eax
60a42: 8b4324                         mov    eax,DWORD PTR [ebx+0x24]
60a45: 894606                         mov    DWORD PTR [esi+0x6],eax
60a48: 8b4344                         mov    eax,DWORD PTR [ebx+0x44]
60a4b: 0590010000                     add    eax,0x190
60a50: 66894602                       mov    WORD PTR [esi+0x2],ax
60a54: 66894612                       mov    WORD PTR [esi+0x12],ax
60a58: a1d02c0500                     mov    eax,ds:0x52cd0
60a5d: 894614                         mov    DWORD PTR [esi+0x14],eax
60a60: 83f8ff                         cmp    eax,0xffffffff
60a63: 7402                           je     0x60a67
60a65: 8bd8                           mov    ebx,eax
60a67: a1f4a20500                     mov    eax,ds:0x5a2f4
60a6c: 83c004                         add    eax,0x4
60a6f: 668906                         mov    WORD PTR [esi],ax
60a72: 69c020050000                   imul   eax,eax,0x520
60a78: 0516590300                     add    eax,0x35916
60a7d: 0fb700                         movzx  eax,WORD PTR [eax]
60a80: 05b6ed0300                     add    eax,0x3edb6
60a85: 0fb75002                       movzx  edx,WORD PTR [eax+0x2]
60a89: d1ea                           shr    edx,1
60a8b: 66895610                       mov    WORD PTR [esi+0x10],dx
60a8f: 8b4344                         mov    eax,DWORD PTR [ebx+0x44]
60a92: 0590010000                     add    eax,0x190
60a97: 66894612                       mov    WORD PTR [esi+0x12],ax
60a9b: 8b4360                         mov    eax,DWORD PTR [ebx+0x60]
60a9e: 034378                         add    eax,DWORD PTR [ebx+0x78]
60aa1: 2b437c                         sub    eax,DWORD PTR [ebx+0x7c]
60aa4: 2b4370                         sub    eax,DWORD PTR [ebx+0x70]
60aa7: f7d8                           neg    eax
60aa9: c1f810                         sar    eax,0x10
60aac: 2bc2                           sub    eax,edx
60aae: 662d0f00                       sub    ax,0xf
60ab2: 66894604                       mov    WORD PTR [esi+0x4],ax
60ab6: 668b4604                       mov    ax,WORD PTR [esi+0x4]
60aba: 6689461c                       mov    WORD PTR [esi+0x1c],ax
60abe: c6460a04                       mov    BYTE PTR [esi+0xa],0x4
60ac2: e8a83e0000                     call   0x6496f
60ac7: e957020000                     jmp    0x60d23
60ad4: 66818618010000c201             add    WORD PTR [esi+0x118],0x1c2
60add: e941020000                     jmp    0x60d23
60ae2: 8bde                           mov    ebx,esi
60ae4: 8b35806c0500                   mov    esi,DWORD PTR ds:0x56c80
60aea: beb4700500                     mov    esi,0x570b4
60aef: 8b4606                         mov    eax,DWORD PTR [esi+0x6]
60af2: 8b6b24                         mov    ebp,DWORD PTR [ebx+0x24]
60af5: 83ed01                         sub    ebp,0x1
60af8: 83fdff                         cmp    ebp,0xffffffff
60afb: 7d1e                           jge    0x60b1b
60afd: 50                             push   eax
60afe: 52                             push   edx
60aff: a1f6840600                     mov    eax,ds:0x684f6
60b04: 2dfe840600                     sub    eax,0x684fe
60b09: 99                             cdq
60b0a: b90e000000                     mov    ecx,0xe
60b0f: f7f9                           idiv   ecx
60b11: 6bc040                         imul   eax,eax,0x40
60b14: 83c03f                         add    eax,0x3f
60b17: 8be8                           mov    ebp,eax
60b19: 5a                             pop    edx
60b1a: 58                             pop    eax
60b1b: b901000000                     mov    ecx,0x1
60b20: e8f73d0000                     call   0x6491c
60b25: 83f900                         cmp    ecx,0x0
60b28: 0f85f5010000                   jne    0x60d23
60b2e: a1f4a20500                     mov    eax,ds:0x5a2f4
60b33: 83c009                         add    eax,0x9
60b36: 668906                         mov    WORD PTR [esi],ax
60b39: 69c020050000                   imul   eax,eax,0x520
60b3f: 0516590300                     add    eax,0x35916
60b44: 0fb700                         movzx  eax,WORD PTR [eax]
60b47: 05b6ed0300                     add    eax,0x3edb6
60b4c: 0fb75002                       movzx  edx,WORD PTR [eax+0x2]
60b50: d1ea                           shr    edx,1
60b52: 8b4344                         mov    eax,DWORD PTR [ebx+0x44]
60b55: 0590010000                     add    eax,0x190
60b5a: 66894602                       mov    WORD PTR [esi+0x2],ax
60b5e: 8b4360                         mov    eax,DWORD PTR [ebx+0x60]
60b61: 034378                         add    eax,DWORD PTR [ebx+0x78]
60b64: 2b437c                         sub    eax,DWORD PTR [ebx+0x7c]
60b67: 2b4370                         sub    eax,DWORD PTR [ebx+0x70]
60b6a: f7d8                           neg    eax
60b6c: c1f810                         sar    eax,0x10
60b6f: 83e812                         sub    eax,0x12
60b72: 2bc2                           sub    eax,edx
60b74: 66894604                       mov    WORD PTR [esi+0x4],ax
60b78: 6689460c                       mov    WORD PTR [esi+0xc],ax
60b7c: 66c7460e0000                   mov    WORD PTR [esi+0xe],0x0
60b82: 896e06                         mov    DWORD PTR [esi+0x6],ebp
60b85: c6460a05                       mov    BYTE PTR [esi+0xa],0x5
60b89: c6460b00                       mov    BYTE PTR [esi+0xb],0x0
60b8d: e8dd3d0000                     call   0x6496f
60b92: e98c010000                     jmp    0x60d23
60b97: c7861401000004000000           mov    DWORD PTR [esi+0x114],0x4
60ba1: f786cc00000000000006           test   DWORD PTR [esi+0xcc],0x6000000
60bab: 0f8572010000                   jne    0x60d23
60bb1: 66833d4c290500ff               cmp    WORD PTR ds:0x5294c,0xffff
60bb9: 0f8564010000                   jne    0x60d23
60bbf: 8bc6                           mov    eax,esi
60bc1: 2d98f60400                     sub    eax,0x4f698
60bc6: 99                             cdq
60bc7: bb48010000                     mov    ebx,0x148
60bcc: f7fb                           idiv   ebx
60bce: 66a34c290500                   mov    ds:0x5294c,ax
60bd4: 66c7054e2905007800             mov    WORD PTR ds:0x5294e,0x78
60bdd: c78614010000ffffffff           mov    DWORD PTR [esi+0x114],0xffffffff
60be7: e937010000                     jmp    0x60d23
60bec: 6681861c010000bc02             add    WORD PTR [esi+0x11c],0x2bc
60bf5: e929010000                     jmp    0x60d23
60bfa: 66833d0d2f050004               cmp    WORD PTR ds:0x52f0d,0x4
60c02: 0f8d03010000                   jge    0x60d0b
60c08: 66ff050d2f0500                 inc    WORD PTR ds:0x52f0d
60c0f: b907000000                     mov    ecx,0x7
60c14: c7050f2f0500132f0500           mov    DWORD PTR ds:0x52f0f,0x52f13
60c1e: 60                             pusha
60c1f: 8bde                           mov    ebx,esi
60c21: 8b35806c0500                   mov    esi,DWORD PTR ds:0x56c80
60c27: beb4700500                     mov    esi,0x570b4
60c2c: 8b4606                         mov    eax,DWORD PTR [esi+0x6]
60c2f: 8b6b24                         mov    ebp,DWORD PTR [ebx+0x24]
60c32: 83ed01                         sub    ebp,0x1
60c35: 83fdff                         cmp    ebp,0xffffffff
60c38: 7d1e                           jge    0x60c58
60c3a: 50                             push   eax
60c3b: 52                             push   edx
60c3c: a1f6840600                     mov    eax,ds:0x684f6
60c41: 2dfe840600                     sub    eax,0x684fe
60c46: 99                             cdq
60c47: b90e000000                     mov    ecx,0xe
60c4c: f7f9                           idiv   ecx
60c4e: 6bc040                         imul   eax,eax,0x40
60c51: 83c03f                         add    eax,0x3f
60c54: 8be8                           mov    ebp,eax
60c56: 5a                             pop    edx
60c57: 58                             pop    eax
60c58: b901000000                     mov    ecx,0x1
60c5d: e8ba3c0000                     call   0x6491c
60c62: 83f900                         cmp    ecx,0x0
60c65: 0f85b8000000                   jne    0x60d23
60c6b: a1f4a20500                     mov    eax,ds:0x5a2f4
60c70: 668906                         mov    WORD PTR [esi],ax
60c73: 69c020050000                   imul   eax,eax,0x520
60c79: 0516590300                     add    eax,0x35916
60c7e: 0fb700                         movzx  eax,WORD PTR [eax]
60c81: 05b6ed0300                     add    eax,0x3edb6
60c86: 0fb75002                       movzx  edx,WORD PTR [eax+0x2]
60c8a: d1ea                           shr    edx,1
60c8c: c7460c00000000                 mov    DWORD PTR [esi+0xc],0x0
60c93: 66895610                       mov    WORD PTR [esi+0x10],dx
60c97: 8b4344                         mov    eax,DWORD PTR [ebx+0x44]
60c9a: 0590010000                     add    eax,0x190
60c9f: 8b0d0f2f0500                   mov    ecx,DWORD PTR ds:0x52f0f
60ca5: 668b09                         mov    cx,WORD PTR [ecx]
60ca8: 66c1f904                       sar    cx,0x4
60cac: 6603c1                         add    ax,cx
60caf: 66894602                       mov    WORD PTR [esi+0x2],ax
60cb3: 8b0d0f2f0500                   mov    ecx,DWORD PTR ds:0x52f0f
60cb9: 83050f2f050002                 add    DWORD PTR ds:0x52f0f,0x2
60cc0: 660301                         add    ax,WORD PTR [ecx]
60cc3: 66894612                       mov    WORD PTR [esi+0x12],ax
60cc7: 8b4360                         mov    eax,DWORD PTR [ebx+0x60]
60cca: 034378                         add    eax,DWORD PTR [ebx+0x78]
60ccd: 2b437c                         sub    eax,DWORD PTR [ebx+0x7c]
60cd0: 2b4370                         sub    eax,DWORD PTR [ebx+0x70]
60cd3: f7d8                           neg    eax
60cd5: c1f810                         sar    eax,0x10
60cd8: 2bc2                           sub    eax,edx
60cda: 662d2800                       sub    ax,0x28
60cde: 66894604                       mov    WORD PTR [esi+0x4],ax
60ce2: 668b4604                       mov    ax,WORD PTR [esi+0x4]
60ce6: 6689461c                       mov    WORD PTR [esi+0x1c],ax
60cea: 896e06                         mov    DWORD PTR [esi+0x6],ebp
60ced: 8b432c                         mov    eax,DWORD PTR [ebx+0x2c]
60cf0: 0500000400                     add    eax,0x40000
60cf5: 89460c                         mov    DWORD PTR [esi+0xc],eax
60cf8: c6460a03                       mov    BYTE PTR [esi+0xa],0x3
60cfc: e86e3c0000                     call   0x6496f
60d01: 61                             popa
60d02: e202                           loop   0x60d06
60d04: eb05                           jmp    0x60d0b
60d06: e913ffffff                     jmp    0x60c1e
60d0b: eb16                           jmp    0x60d23
60d21: eb00                           jmp    0x60d23
60d23: 61                             popa
60d24: 66833dca29050000               cmp    WORD PTR ds:0x529ca,0x0
60d2c: 7445                           je     0x60d73
60d2e: 56                             push   esi
60d2f: becc290500                     mov    esi,0x529cc
60d34: 0fb70dca290500                 movzx  ecx,WORD PTR ds:0x529ca
60d3b: 8b1e                           mov    ebx,DWORD PTR [esi]
60d3d: 8b4604                         mov    eax,DWORD PTR [esi+0x4]
60d40: 0faf0500420100                 imul   eax,DWORD PTR ds:0x14200
60d47: 66014302                       add    WORD PTR [ebx+0x2],ax
60d4b: 66817b0270fe                   cmp    WORD PTR [ebx+0x2],0xfe70
60d51: 7f09                           jg     0x60d5c
60d53: 837e0400                       cmp    DWORD PTR [esi+0x4],0x0
60d57: 7f03                           jg     0x60d5c
60d59: f75e04                         neg    DWORD PTR [esi+0x4]
60d5c: 66817b02b004                   cmp    WORD PTR [ebx+0x2],0x4b0
60d62: 7c09                           jl     0x60d6d
60d64: 837e0400                       cmp    DWORD PTR [esi+0x4],0x0
60d68: 7c03                           jl     0x60d6d
60d6a: f75e04                         neg    DWORD PTR [esi+0x4]
60d6d: 83c608                         add    esi,0x8
60d70: e2c9                           loop   0x60d3b
60d72: 5e                             pop    esi
60d73: 6683be1801000000               cmp    WORD PTR [esi+0x118],0x0
60d7b: 7e0c                           jle    0x60d89
60d7d: a100420100                     mov    eax,ds:0x14200
60d82: 66298618010000                 sub    WORD PTR [esi+0x118],ax
60d89: 6683be1a01000000               cmp    WORD PTR [esi+0x11a],0x0
60d91: 7e0c                           jle    0x60d9f
60d93: a100420100                     mov    eax,ds:0x14200
60d98: 6629861a010000                 sub    WORD PTR [esi+0x11a],ax
60d9f: 66833d4e29050000               cmp    WORD PTR ds:0x5294e,0x0
60da7: 7e22                           jle    0x60dcb
60da9: 8bc6                           mov    eax,esi
60dab: 2d98f60400                     sub    eax,0x4f698
60db0: 99                             cdq
60db1: bb48010000                     mov    ebx,0x148
60db6: f7fb                           idiv   ebx
60db8: 663b054c290500                 cmp    ax,WORD PTR ds:0x5294c
60dbf: 740a                           je     0x60dcb
60dc1: 818ecc00000000000008           or     DWORD PTR [esi+0xcc],0x8000000
60dcb: 6683be1c01000000               cmp    WORD PTR [esi+0x11c],0x0
60dd3: 7e0c                           jle    0x60de1
60dd5: a100420100                     mov    eax,ds:0x14200
60dda: 6629861c010000                 sub    WORD PTR [esi+0x11c],ax
60de1: 81a6cc000000fffffeff           and    DWORD PTR [esi+0xcc],0xfffeffff
60deb: c3                             ret

# Brake effect request · LE object 1 0x23bfe, file 0x319fe
319fe: 53                             push   ebx
319ff: 66bb1801                       mov    bx,0x118
31a03: 66899e2e010000                 mov    WORD PTR [esi+0x12e],bx
31a0a: bb00000000                     mov    ebx,0x0
31a0f: 66899e30010000                 mov    WORD PTR [esi+0x130],bx
31a16: 66c7862c0100002900             mov    WORD PTR [esi+0x12c],0x29
31a1f: 66c786320100003000             mov    WORD PTR [esi+0x132],0x30
31a28: 5b                             pop    ebx
31a29: c3                             ret

# Detect contact between cars · LE object 1 0x4cfa6, file 0x5ada6
5ada6: be98f60400                     mov    esi,0x4f698
5adab: b908000000                     mov    ecx,0x8
5adb0: 51                             push   ecx
5adb1: 8bf9                           mov    edi,ecx
5adb3: 0fbaa6d000000017               bt     DWORD PTR [esi+0xd0],0x17
5adbb: 0f8294020000                   jb     0x5b055
5adc1: bd98f60400                     mov    ebp,0x4f698
5adc6: b908000000                     mov    ecx,0x8
5adcb: 0fbaa5d000000017               bt     DWORD PTR [ebp+0xd0],0x17
5add3: 0f826d020000                   jb     0x5b046
5add9: 3bf9                           cmp    edi,ecx
5addb: 0f8465020000                   je     0x5b046
5ade1: 51                             push   ecx
5ade2: 57                             push   edi
5ade3: 8b4e24                         mov    ecx,DWORD PTR [esi+0x24]
5ade6: 8b5d24                         mov    ebx,DWORD PTR [ebp+0x24]
5ade9: a1f6840600                     mov    eax,ds:0x684f6
5adee: 2dfe840600                     sub    eax,0x684fe
5adf3: 99                             cdq
5adf4: bf0e000000                     mov    edi,0xe
5adf9: f7ff                           idiv   edi
5adfb: 6bc040                         imul   eax,eax,0x40
5adfe: 2d000a0000                     sub    eax,0xa00
5ae03: 3bc8                           cmp    ecx,eax
5ae05: 7e12                           jle    0x5ae19
5ae07: 81fb000a0000                   cmp    ebx,0xa00
5ae0d: 7d1e                           jge    0x5ae2d
5ae0f: 03d8                           add    ebx,eax
5ae11: 81c3000a0000                   add    ebx,0xa00
5ae17: eb14                           jmp    0x5ae2d
5ae19: 3bd8                           cmp    ebx,eax
5ae1b: 7e10                           jle    0x5ae2d
5ae1d: 81f9000a0000                   cmp    ecx,0xa00
5ae23: 7d08                           jge    0x5ae2d
5ae25: 03c8                           add    ecx,eax
5ae27: 81c1000a0000                   add    ecx,0xa00
5ae2d: 891d6ad20400                   mov    DWORD PTR ds:0x4d26a,ebx
5ae33: 890d66d20400                   mov    DWORD PTR ds:0x4d266,ecx
5ae39: 8bc1                           mov    eax,ecx
5ae3b: 83c014                         add    eax,0x14
5ae3e: 3bd8                           cmp    ebx,eax
5ae40: 0f8db6010000                   jge    0x5affc
5ae46: 83e814                         sub    eax,0x14
5ae49: 83c314                         add    ebx,0x14
5ae4c: 3bd8                           cmp    ebx,eax
5ae4e: 0f8ea8010000                   jle    0x5affc
5ae54: 8b4644                         mov    eax,DWORD PTR [esi+0x44]
5ae57: 8b5d44                         mov    ebx,DWORD PTR [ebp+0x44]
5ae5a: 0fbaa6cc00000001               bt     DWORD PTR [esi+0xcc],0x1
5ae62: 7316                           jae    0x5ae7a
5ae64: 8b156ad20400                   mov    edx,DWORD PTR ds:0x4d26a
5ae6a: 2b1566d20400                   sub    edx,DWORD PTR ds:0x4d266
5ae70: 0fbf145528120300               movsx  edx,WORD PTR [edx*2+0x31228]
5ae78: 03da                           add    ebx,edx
5ae7a: a36ed20400                     mov    ds:0x4d26e,eax
5ae7f: 891d72d20400                   mov    DWORD PTR ds:0x4d272,ebx
5ae85: 83e829                         sub    eax,0x29
5ae88: 83c329                         add    ebx,0x29
5ae8b: 3bd8                           cmp    ebx,eax
5ae8d: 0f8c69010000                   jl     0x5affc
5ae93: 83c052                         add    eax,0x52
5ae96: 83eb52                         sub    ebx,0x52
5ae99: 3bc3                           cmp    eax,ebx
5ae9b: 0f8c5b010000                   jl     0x5affc
5aea1: 8b4660                         mov    eax,DWORD PTR [esi+0x60]
5aea4: f7d8                           neg    eax
5aea6: 2b4678                         sub    eax,DWORD PTR [esi+0x78]
5aea9: 03467c                         add    eax,DWORD PTR [esi+0x7c]
5aeac: c1f810                         sar    eax,0x10
5aeaf: 8b5d60                         mov    ebx,DWORD PTR [ebp+0x60]
5aeb2: f7db                           neg    ebx
5aeb4: 2b5d78                         sub    ebx,DWORD PTR [ebp+0x78]
5aeb7: 035d7c                         add    ebx,DWORD PTR [ebp+0x7c]
5aeba: c1fb10                         sar    ebx,0x10
5aebd: 83eb2e                         sub    ebx,0x2e
5aec0: 3bd8                           cmp    ebx,eax
5aec2: 0f8f34010000                   jg     0x5affc
5aec8: 83e82e                         sub    eax,0x2e
5aecb: 83c32e                         add    ebx,0x2e
5aece: 3bc3                           cmp    eax,ebx
5aed0: 0f8f26010000                   jg     0x5affc
5aed6: 818ecc00000000400000           or     DWORD PTR [esi+0xcc],0x4000
5aee0: 0fbaa6cc00000001               bt     DWORD PTR [esi+0xcc],0x1
5aee8: 7348                           jae    0x5af32
5aeea: 837e2c00                       cmp    DWORD PTR [esi+0x2c],0x0
5aeee: 7442                           je     0x5af32
5aef0: 83c017                         add    eax,0x17
5aef3: 83eb17                         sub    ebx,0x17
5aef6: 03c3                           add    eax,ebx
5aef8: d1f8                           sar    eax,1
5aefa: 0305f80f0300                   add    eax,DWORD PTR ds:0x30ff8
5af00: a31c480600                     mov    ds:0x6481c,eax
5af05: a16ed20400                     mov    eax,ds:0x4d26e
5af0a: 8b1d72d20400                   mov    ebx,DWORD PTR ds:0x4d272
5af10: 03c3                           add    eax,ebx
5af12: d1f8                           sar    eax,1
5af14: 0305f40f0300                   add    eax,DWORD PTR ds:0x30ff4
5af1a: a318480600                     mov    ds:0x64818,eax
5af1f: 833d14480600ff                 cmp    DWORD PTR ds:0x64814,0xffffffff
5af26: 750a                           jne    0x5af32
5af28: c7051448060000000000           mov    DWORD PTR ds:0x64814,0x0
5af32: e84a6bfdff                     call   0x31a81
5af37: a172d20400                     mov    eax,ds:0x4d272
5af3c: 39056ed20400                   cmp    DWORD PTR ds:0x4d26e,eax
5af42: 7e11                           jle    0x5af55
5af44: 818ecc00000000004000           or     DWORD PTR [esi+0xcc],0x400000
5af4e: b800000800                     mov    eax,0x80000
5af53: eb0f                           jmp    0x5af64
5af55: 818ecc00000000002000           or     DWORD PTR [esi+0xcc],0x200000
5af5f: b800000800                     mov    eax,0x80000
5af64: 6683bd1c01000000               cmp    WORD PTR [ebp+0x11c],0x0
5af6c: 7e06                           jle    0x5af74
5af6e: 898600010000                   mov    DWORD PTR [esi+0x100],eax
5af74: 8b0d66d20400                   mov    ecx,DWORD PTR ds:0x4d266
5af7a: 8b1d6ad20400                   mov    ebx,DWORD PTR ds:0x4d26a
5af80: 3bcb                           cmp    ecx,ebx
5af82: 7c33                           jl     0x5afb7
5af84: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5af87: 2b4640                         sub    eax,DWORD PTR [esi+0x40]
5af8a: d1e8                           shr    eax,1
5af8c: 6683bd1c01000000               cmp    WORD PTR [ebp+0x11c],0x0
5af94: 7f0f                           jg     0x5afa5
5af96: 8b452c                         mov    eax,DWORD PTR [ebp+0x2c]
5af99: 2b4540                         sub    eax,DWORD PTR [ebp+0x40]
5af9c: c1e802                         shr    eax,0x2
5af9f: 03462c                         add    eax,DWORD PTR [esi+0x2c]
5afa2: 2b4640                         sub    eax,DWORD PTR [esi+0x40]
5afa5: 6683be1c01000000               cmp    WORD PTR [esi+0x11c],0x0
5afad: 7f06                           jg     0x5afb5
5afaf: 898604010000                   mov    DWORD PTR [esi+0x104],eax
5afb5: eb45                           jmp    0x5affc
5afb7: 6683be1c01000000               cmp    WORD PTR [esi+0x11c],0x0
5afbf: 7f2d                           jg     0x5afee
5afc1: 6683bd1c01000000               cmp    WORD PTR [ebp+0x11c],0x0
5afc9: 7f25                           jg     0x5aff0
5afcb: 8b462c                         mov    eax,DWORD PTR [esi+0x2c]
5afce: 2b4640                         sub    eax,DWORD PTR [esi+0x40]
5afd1: 8b5d2c                         mov    ebx,DWORD PTR [ebp+0x2c]
5afd4: 2b5d40                         sub    ebx,DWORD PTR [ebp+0x40]
5afd7: 3bd8                           cmp    ebx,eax
5afd9: 7c02                           jl     0x5afdd
5afdb: 8bd8                           mov    ebx,eax
5afdd: 899e04010000                   mov    DWORD PTR [esi+0x104],ebx
5afe3: c1fb02                         sar    ebx,0x2
5afe6: 299e04010000                   sub    DWORD PTR [esi+0x104],ebx
5afec: eb0e                           jmp    0x5affc
5afee: eb0c                           jmp    0x5affc
5aff0: c7860401000000000000           mov    DWORD PTR [esi+0x104],0x0
5affa: eb00                           jmp    0x5affc
5affc: 83be0001000000                 cmp    DWORD PTR [esi+0x100],0x0
5b003: 753f                           jne    0x5b044
5b005: c7868c00000000000000           mov    DWORD PTR [esi+0x8c],0x0
5b00f: c7869000000000000000           mov    DWORD PTR [esi+0x90],0x0
5b019: c7869400000000000000           mov    DWORD PTR [esi+0x94],0x0
5b023: c7464000000000                 mov    DWORD PTR [esi+0x40],0x0
5b02a: c7860801000000000000           mov    DWORD PTR [esi+0x108],0x0
5b034: 66c786980000000000             mov    WORD PTR [esi+0x98],0x0
5b03d: c7467400000000                 mov    DWORD PTR [esi+0x74],0x0
5b044: 5f                             pop    edi
5b045: 59                             pop    ecx
5b046: 81c548010000                   add    ebp,0x148
5b04c: e202                           loop   0x5b050
5b04e: eb05                           jmp    0x5b055
5b050: e976fdffff                     jmp    0x5adcb
5b055: 81c648010000                   add    esi,0x148
5b05b: 59                             pop    ecx
5b05c: e202                           loop   0x5b060
5b05e: eb05                           jmp    0x5b065
5b060: e94bfdffff                     jmp    0x5adb0
5b065: c3                             ret

# Detect contact with track objects · LE object 1 0x4c26e, file 0x5a06e
5a06e: bd98f60400                     mov    ebp,0x4f698
5a073: b908000000                     mov    ecx,0x8
5a078: 51                             push   ecx
5a079: 0fbaa5d000000017               bt     DWORD PTR [ebp+0xd0],0x17
5a081: 0f82ab030000                   jb     0x5a432
5a087: beb4700500                     mov    esi,0x570b4
5a08c: c70598cd040000000000           mov    DWORD PTR ds:0x4cd98,0x0
5a096: 8b4524                         mov    eax,DWORD PTR [ebp+0x24]
5a099: 66833eff                       cmp    WORD PTR [esi],0xffff
5a09d: 7529                           jne    0x5a0c8
5a09f: 833d98cd040000                 cmp    DWORD PTR ds:0x4cd98,0x0
5a0a6: 0f8586030000                   jne    0x5a432
5a0ac: 50                             push   eax
5a0ad: a1f6840600                     mov    eax,ds:0x684f6
5a0b2: 2dfe840600                     sub    eax,0x684fe
5a0b7: 99                             cdq
5a0b8: bb0e000000                     mov    ebx,0xe
5a0bd: f7fb                           idiv   ebx
5a0bf: 6bc040                         imul   eax,eax,0x40
5a0c2: a398cd0400                     mov    ds:0x4cd98,eax
5a0c7: 58                             pop    eax
5a0c8: 0fb71e                         movzx  ebx,WORD PTR [esi]
5a0cb: 81fb00100000                   cmp    ebx,0x1000
5a0d1: 0f8d53030000                   jge    0x5a42a
5a0d7: 6bdb24                         imul   ebx,ebx,0x24
5a0da: 81c3eebc0400                   add    ebx,0x4bcee
5a0e0: 0fb75302                       movzx  edx,WORD PTR [ebx+0x2]
5a0e4: 33d2                           xor    edx,edx
5a0e6: 035606                         add    edx,DWORD PTR [esi+0x6]
5a0e9: 031598cd0400                   add    edx,DWORD PTR ds:0x4cd98
5a0ef: 3bd0                           cmp    edx,eax
5a0f1: 0f8c33030000                   jl     0x5a42a
5a0f7: 83c014                         add    eax,0x14
5a0fa: 0fb75302                       movzx  edx,WORD PTR [ebx+0x2]
5a0fe: f7da                           neg    edx
5a100: 035606                         add    edx,DWORD PTR [esi+0x6]
5a103: 031598cd0400                   add    edx,DWORD PTR ds:0x4cd98
5a109: a3a0cd0400                     mov    ds:0x4cda0,eax
5a10e: 89159ccd0400                   mov    DWORD PTR ds:0x4cd9c,edx
5a114: 3bd0                           cmp    edx,eax
5a116: 0f8f0e030000                   jg     0x5a42a
5a11c: 0fb73b                         movzx  edi,WORD PTR [ebx]
5a11f: 66893d74ce0400                 mov    WORD PTR ds:0x4ce74,di
5a126: c1cf0c                         ror    edi,0xc
5a129: 83c304                         add    ebx,0x4
5a12c: b904000000                     mov    ecx,0x4
5a131: 833bff                         cmp    DWORD PTR [ebx],0xffffffff
5a134: 0f84f0020000                   je     0x5a42a
5a13a: 0fbf4602                       movsx  eax,WORD PTR [esi+0x2]
5a13e: 2d90010000                     sub    eax,0x190
5a143: 660303                         add    ax,WORD PTR [ebx]
5a146: 8b5544                         mov    edx,DWORD PTR [ebp+0x44]
5a149: 6683c229                       add    dx,0x29
5a14d: 663bc2                         cmp    ax,dx
5a150: 0f8fc8020000                   jg     0x5a41e
5a156: 6683ea52                       sub    dx,0x52
5a15a: 662b03                         sub    ax,WORD PTR [ebx]
5a15d: 66034304                       add    ax,WORD PTR [ebx+0x4]
5a161: 663bc2                         cmp    ax,dx
5a164: 0f8cb4020000                   jl     0x5a41e
5a16a: 51                             push   ecx
5a16b: 57                             push   edi
5a16c: 8b4606                         mov    eax,DWORD PTR [esi+0x6]
5a16f: 99                             cdq
5a170: b940000000                     mov    ecx,0x40
5a175: f7f9                           idiv   ecx
5a177: 8bca                           mov    ecx,edx
5a179: 6bc00e                         imul   eax,eax,0xe
5a17c: 05fe840600                     add    eax,0x684fe
5a181: 0fbf5002                       movsx  edx,WORD PTR [eax+0x2]
5a185: 83c00e                         add    eax,0xe
5a188: 3b05f6840600                   cmp    eax,DWORD PTR ds:0x684f6
5a18e: 7505                           jne    0x5a195
5a190: b8fe840600                     mov    eax,0x684fe
5a195: 0fbf4002                       movsx  eax,WORD PTR [eax+0x2]
5a199: c1e010                         shl    eax,0x10
5a19c: c1e210                         shl    edx,0x10
5a19f: 8bfa                           mov    edi,edx
5a1a1: 2bc2                           sub    eax,edx
5a1a3: f7e9                           imul   ecx
5a1a5: b940000000                     mov    ecx,0x40
5a1aa: f7f9                           idiv   ecx
5a1ac: 03f8                           add    edi,eax
5a1ae: c1ff10                         sar    edi,0x10
5a1b1: 8bd7                           mov    edx,edi
5a1b3: 5f                             pop    edi
5a1b4: 59                             pop    ecx
5a1b5: 0fbf4604                       movsx  eax,WORD PTR [esi+0x4]
5a1b9: 2bc2                           sub    eax,edx
5a1bb: 66034302                       add    ax,WORD PTR [ebx+0x2]
5a1bf: 8b5560                         mov    edx,DWORD PTR [ebp+0x60]
5a1c2: f7da                           neg    edx
5a1c4: 2b5578                         sub    edx,DWORD PTR [ebp+0x78]
5a1c7: 03557c                         add    edx,DWORD PTR [ebp+0x7c]
5a1ca: c1fa10                         sar    edx,0x10
5a1cd: 663bd0                         cmp    dx,ax
5a1d0: 0f8c48020000                   jl     0x5a41e
5a1d6: 662b4302                       sub    ax,WORD PTR [ebx+0x2]
5a1da: 66034306                       add    ax,WORD PTR [ebx+0x6]
5a1de: 83ea2e                         sub    edx,0x2e
5a1e1: 663bd0                         cmp    dx,ax
5a1e4: 0f8f34020000                   jg     0x5a41e
5a1ea: 0fbaa5cc00000001               bt     DWORD PTR [ebp+0xcc],0x1
5a1f2: 0f8396000000                   jae    0x5a28e
5a1f8: 6683ff02                       cmp    di,0x2
5a1fc: 0f848c000000                   je     0x5a28e
5a202: 6683ff03                       cmp    di,0x3
5a206: 0f8482000000                   je     0x5a28e
5a20c: 6683ff06                       cmp    di,0x6
5a210: 747c                           je     0x5a28e
5a212: 90                             nop
5a213: 90                             nop
5a214: 90                             nop
5a215: 90                             nop
5a216: 6683ff08                       cmp    di,0x8
5a21a: 7472                           je     0x5a28e
5a21c: 90                             nop
5a21d: 90                             nop
5a21e: 90                             nop
5a21f: 90                             nop
5a220: 6683ff09                       cmp    di,0x9
5a224: 7468                           je     0x5a28e
5a226: 90                             nop
5a227: 90                             nop
5a228: 90                             nop
5a229: 90                             nop
5a22a: 662bd0                         sub    dx,ax
5a22d: 66d1fa                         sar    dx,1
5a230: 6603c2                         add    ax,dx
5a233: 98                             cwde
5a234: 0305f80f0300                   add    eax,DWORD PTR ds:0x30ff8
5a23a: a31c480600                     mov    ds:0x6481c,eax
5a23f: 8b5544                         mov    edx,DWORD PTR [ebp+0x44]
5a242: 668b03                         mov    ax,WORD PTR [ebx]
5a245: 66034304                       add    ax,WORD PTR [ebx+0x4]
5a249: 66034602                       add    ax,WORD PTR [esi+0x2]
5a24d: 662d9001                       sub    ax,0x190
5a251: 6603c2                         add    ax,dx
5a254: 66d1f8                         sar    ax,1
5a257: 98                             cwde
5a258: 8bd0                           mov    edx,eax
5a25a: 83ea33                         sub    edx,0x33
5a25d: 3b5544                         cmp    edx,DWORD PTR [ebp+0x44]
5a260: 7c03                           jl     0x5a265
5a262: 8b4544                         mov    eax,DWORD PTR [ebp+0x44]
5a265: 83c266                         add    edx,0x66
5a268: 3b5544                         cmp    edx,DWORD PTR [ebp+0x44]
5a26b: 7f03                           jg     0x5a270
5a26d: 8b4544                         mov    eax,DWORD PTR [ebp+0x44]
5a270: 0305f40f0300                   add    eax,DWORD PTR ds:0x30ff4
5a276: a318480600                     mov    ds:0x64818,eax
5a27b: 833d14480600ff                 cmp    DWORD PTR ds:0x64814,0xffffffff
5a282: 750a                           jne    0x5a28e
5a284: c7051448060000000000           mov    DWORD PTR ds:0x64814,0x0
5a28e: 6683ff03                       cmp    di,0x3
5a292: 7506                           jne    0x5a29a
5a294: 837d2c00                       cmp    DWORD PTR [ebp+0x2c],0x0
5a298: 7417                           je     0x5a2b1
5a29a: 66c705eb3a02006801             mov    WORD PTR ds:0x23aeb,0x168
5a2a3: 66c705ed3a02000000             mov    WORD PTR ds:0x23aed,0x0
5a2ac: e8e375fdff                     call   0x31894
5a2b1: 6683ff04                       cmp    di,0x4
5a2b5: 7573                           jne    0x5a32a
5a2b7: 90                             nop
5a2b8: 90                             nop
5a2b9: 90                             nop
5a2ba: 90                             nop
5a2bb: 6683bd1c01000000               cmp    WORD PTR [ebp+0x11c],0x0
5a2c3: 7f13                           jg     0x5a2d8
5a2c5: 817d2c00800100                 cmp    DWORD PTR [ebp+0x2c],0x18000
5a2cc: 7c0a                           jl     0x5a2d8
5a2ce: 818dcc00000000000400           or     DWORD PTR [ebp+0xcc],0x40000
5a2d8: 0fbaa5cc00000001               bt     DWORD PTR [ebp+0xcc],0x1
5a2e0: 730a                           jae    0x5a2ec
5a2e2: c705d8840600ec840600           mov    DWORD PTR ds:0x684d8,0x684ec
5a2ec: 66c746140000                   mov    WORD PTR [esi+0x14],0x0
5a2f2: 66c746160000                   mov    WORD PTR [esi+0x16],0x0
5a2f8: 8b454c                         mov    eax,DWORD PTR [ebp+0x4c]
5a2fb: ba28000000                     mov    edx,0x28
5a300: 0fbaa5cc00000000               bt     DWORD PTR [ebp+0xcc],0x0
5a308: 7203                           jb     0x5a30d
5a30a: c1e204                         shl    edx,0x4
5a30d: 0fafc2                         imul   eax,edx
5a310: 89460c                         mov    DWORD PTR [esi+0xc],eax
5a313: 8b452c                         mov    eax,DWORD PTR [ebp+0x2c]
5a316: ba46000000                     mov    edx,0x46
5a31b: 0fafc2                         imul   eax,edx
5a31e: 894610                         mov    DWORD PTR [esi+0x10],eax
5a321: c6460a00                       mov    BYTE PTR [esi+0xa],0x0
5a325: e908010000                     jmp    0x5a432
5a32a: 6683ff05                       cmp    di,0x5
5a32e: 7542                           jne    0x5a372
5a330: 6683bd1c01000000               cmp    WORD PTR [ebp+0x11c],0x0
5a338: 7f0a                           jg     0x5a344
5a33a: 818dcc00000000000400           or     DWORD PTR [ebp+0xcc],0x40000
5a344: 0fbaa5cc00000001               bt     DWORD PTR [ebp+0xcc],0x1
5a34c: 730a                           jae    0x5a358
5a34e: c705d8840600e6840600           mov    DWORD PTR ds:0x684d8,0x684e6
5a358: 8b452c                         mov    eax,DWORD PTR [ebp+0x2c]
5a35b: 89460c                         mov    DWORD PTR [esi+0xc],eax
5a35e: c6460a01                       mov    BYTE PTR [esi+0xa],0x1
5a362: 8bc7                           mov    eax,edi
5a364: 6633c0                         xor    ax,ax
5a367: c1c004                         rol    eax,0x4
5a36a: 88460b                         mov    BYTE PTR [esi+0xb],al
5a36d: e9c0000000                     jmp    0x5a432
5a372: 6683ff07                       cmp    di,0x7
5a376: 0f85a2000000                   jne    0x5a41e
5a37c: 8bc7                           mov    eax,edi
5a37e: 6633c0                         xor    ax,ax
5a381: c1c004                         rol    eax,0x4
5a384: 25ff000000                     and    eax,0xff
5a389: 83f800                         cmp    eax,0x0
5a38c: 753d                           jne    0x5a3cb
5a38e: 8b452c                         mov    eax,DWORD PTR [ebp+0x2c]
5a391: d1e8                           shr    eax,1
5a393: 89460c                         mov    DWORD PTR [esi+0xc],eax
5a396: c6460a01                       mov    BYTE PTR [esi+0xa],0x1
5a39a: c6460b00                       mov    BYTE PTR [esi+0xb],0x0
5a39e: 6683bd1c01000000               cmp    WORD PTR [ebp+0x11c],0x0
5a3a6: 7f0a                           jg     0x5a3b2
5a3a8: 818dcc00000000008000           or     DWORD PTR [ebp+0xcc],0x800000
5a3b2: 0fbaa5cc00000001               bt     DWORD PTR [ebp+0xcc],0x1
5a3ba: 730a                           jae    0x5a3c6
5a3bc: c705d8840600e6840600           mov    DWORD PTR ds:0x684d8,0x684e6
5a3c6: eb6a                           jmp    0x5a432
5a3cb: 83f801                         cmp    eax,0x1
5a3ce: 751e                           jne    0x5a3ee
5a3d0: 8b460c                         mov    eax,DWORD PTR [esi+0xc]
5a3d3: d1f8                           sar    eax,1
5a3d5: 394618                         cmp    DWORD PTR [esi+0x18],eax
5a3d8: 7f14                           jg     0x5a3ee
5a3da: 6683bd1c01000000               cmp    WORD PTR [ebp+0x11c],0x0
5a3e2: 7f0a                           jg     0x5a3ee
5a3e4: 818dcc00000000008000           or     DWORD PTR [ebp+0xcc],0x800000
5a3ee: 83f803                         cmp    eax,0x3
5a3f1: 7529                           jne    0x5a41c
5a3f3: c6460b01                       mov    BYTE PTR [esi+0xb],0x1
5a3f7: 6683bd1c01000000               cmp    WORD PTR [ebp+0x11c],0x0
5a3ff: 7e10                           jle    0x5a411
5a401: 66c705eb3a0200aa00             mov    WORD PTR ds:0x23aeb,0xaa
5a40a: e8e074fdff                     call   0x318ef
5a40f: eb09                           jmp    0x5a41a
5a411: 66c7851a0100003b01             mov    WORD PTR [ebp+0x11a],0x13b
5a41a: eb16                           jmp    0x5a432
5a41c: eb14                           jmp    0x5a432
5a41e: 83c308                         add    ebx,0x8
5a421: e202                           loop   0x5a425
5a423: eb05                           jmp    0x5a42a
5a425: e907fdffff                     jmp    0x5a131
5a42a: 83c620                         add    esi,0x20
5a42d: e964fcffff                     jmp    0x5a096
5a432: c785ec000000ffffff7f           mov    DWORD PTR [ebp+0xec],0x7fffffff
5a43c: c7456800000000                 mov    DWORD PTR [ebp+0x68],0x0
5a443: c7057ece040000000000           mov    DWORD PTR ds:0x4ce7e,0x0
5a44d: c70582ce040000000000           mov    DWORD PTR ds:0x4ce82,0x0
5a457: c70586ce0400ffffff7f           mov    DWORD PTR ds:0x4ce86,0x7fffffff
5a461: c70592ce040000000000           mov    DWORD PTR ds:0x4ce92,0x0
5a46b: c70596ce040000000000           mov    DWORD PTR ds:0x4ce96,0x0
5a475: c7059ace040000000080           mov    DWORD PTR ds:0x4ce9a,0x80000000
5a47f: bf80000000                     mov    edi,0x80
5a484: b903000000                     mov    ecx,0x3
5a489: 51                             push   ecx
5a48a: 8b7524                         mov    esi,DWORD PTR [ebp+0x24]
5a48d: 83ee40                         sub    esi,0x40
5a490: 03f7                           add    esi,edi
5a492: c1fe06                         sar    esi,0x6
5a495: 6bf60e                         imul   esi,esi,0xe
5a498: 81c6fe840600                   add    esi,0x684fe
5a49e: 3b35f6840600                   cmp    esi,DWORD PTR ds:0x684f6
5a4a4: 7c0c                           jl     0x5a4b2
5a4a6: a1f6840600                     mov    eax,ds:0x684f6
5a4ab: 2dfe840600                     sub    eax,0x684fe
5a4b0: 2bf0                           sub    esi,eax
5a4b2: 81fefe840600                   cmp    esi,0x684fe
5a4b8: 7d0c                           jge    0x5a4c6
5a4ba: a1f6840600                     mov    eax,ds:0x684f6
5a4bf: 2dfe840600                     sub    eax,0x684fe
5a4c4: 03f0                           add    esi,eax
5a4c6: 0fbf4602                       movsx  eax,WORD PTR [esi+0x2]
5a4ca: a376ce0400                     mov    ds:0x4ce76,eax
5a4cf: 8bc6                           mov    eax,esi
5a4d1: 83c00e                         add    eax,0xe
5a4d4: 3b35f6840600                   cmp    esi,DWORD PTR ds:0x684f6
5a4da: 7c05                           jl     0x5a4e1
5a4dc: b8fe840600                     mov    eax,0x684fe
5a4e1: 0fbf4002                       movsx  eax,WORD PTR [eax+0x2]
5a4e5: a37ace0400                     mov    ds:0x4ce7a,eax
5a4ea: 0fb736                         movzx  esi,WORD PTR [esi]
5a4ed: c1e602                         shl    esi,0x2
5a4f0: 81c6a47a0600                   add    esi,0x67aa4
5a4f6: 8b36                           mov    esi,DWORD PTR [esi]
5a4f8: 66833eff                       cmp    WORD PTR [esi],0xffff
5a4fc: 0f84f6000000                   je     0x5a5f8
5a502: 0fb71e                         movzx  ebx,WORD PTR [esi]
5a505: 81fb00100000                   cmp    ebx,0x1000
5a50b: 0f8ddf000000                   jge    0x5a5f0
5a511: 6bdb24                         imul   ebx,ebx,0x24
5a514: 81c3eebc0400                   add    ebx,0x4bcee
5a51a: 668b03                         mov    ax,WORD PTR [ebx]
5a51d: 66c1e80c                       shr    ax,0xc
5a521: 663d0300                       cmp    ax,0x3
5a525: 0f85c5000000                   jne    0x5a5f0
5a52b: 0fb74606                       movzx  eax,WORD PTR [esi+0x6]
5a52f: 03c7                           add    eax,edi
5a531: 8b5524                         mov    edx,DWORD PTR [ebp+0x24]
5a534: 83e23f                         and    edx,0x3f
5a537: 83c240                         add    edx,0x40
5a53a: 3bc2                           cmp    eax,edx
5a53c: 7d52                           jge    0x5a590
5a53e: 3b059ace0400                   cmp    eax,DWORD PTR ds:0x4ce9a
5a544: 0f8ca6000000                   jl     0x5a5f0
5a54a: a39ace0400                     mov    ds:0x4ce9a,eax
5a54f: 0fb74602                       movzx  eax,WORD PTR [esi+0x2]
5a553: a392ce0400                     mov    ds:0x4ce92,eax
5a558: 0fb74604                       movzx  eax,WORD PTR [esi+0x4]
5a55c: f7d8                           neg    eax
5a55e: a396ce0400                     mov    ds:0x4ce96,eax
5a563: a17ace0400                     mov    eax,ds:0x4ce7a
5a568: 2b0576ce0400                   sub    eax,DWORD PTR ds:0x4ce76
5a56e: c1e010                         shl    eax,0x10
5a571: 0fb74e06                       movzx  ecx,WORD PTR [esi+0x6]
5a575: f7e9                           imul   ecx
5a577: 99                             cdq
5a578: b940000000                     mov    ecx,0x40
5a57d: f7f9                           idiv   ecx
5a57f: c1f810                         sar    eax,0x10
5a582: 030576ce0400                   add    eax,DWORD PTR ds:0x4ce76
5a588: 010596ce0400                   add    DWORD PTR ds:0x4ce96,eax
5a58e: eb60                           jmp    0x5a5f0
5a590: 3b0586ce0400                   cmp    eax,DWORD PTR ds:0x4ce86
5a596: 7d58                           jge    0x5a5f0
5a598: a386ce0400                     mov    ds:0x4ce86,eax
5a59d: 0fb74602                       movzx  eax,WORD PTR [esi+0x2]
5a5a1: a37ece0400                     mov    ds:0x4ce7e,eax
5a5a6: 0fb74604                       movzx  eax,WORD PTR [esi+0x4]
5a5aa: f7d8                           neg    eax
5a5ac: a382ce0400                     mov    ds:0x4ce82,eax
5a5b1: a17ace0400                     mov    eax,ds:0x4ce7a
5a5b6: 2b0576ce0400                   sub    eax,DWORD PTR ds:0x4ce76
5a5bc: c1e010                         shl    eax,0x10
5a5bf: 0fb74e06                       movzx  ecx,WORD PTR [esi+0x6]
5a5c3: f7e9                           imul   ecx
5a5c5: 99                             cdq
5a5c6: b940000000                     mov    ecx,0x40
5a5cb: f7f9                           idiv   ecx
5a5cd: c1f810                         sar    eax,0x10
5a5d0: 030576ce0400                   add    eax,DWORD PTR ds:0x4ce76
5a5d6: 010582ce0400                   add    DWORD PTR ds:0x4ce82,eax
5a5dc: 0fbf4304                       movsx  eax,WORD PTR [ebx+0x4]
5a5e0: a38ace0400                     mov    ds:0x4ce8a,eax
5a5e5: 0fbf4308                       movsx  eax,WORD PTR [ebx+0x8]
5a5e9: a38ece0400                     mov    ds:0x4ce8e,eax
5a5ee: eb00                           jmp    0x5a5f0
5a5f0: 83c608                         add    esi,0x8
5a5f3: e900ffffff                     jmp    0x5a4f8
5a5f8: 83ef40                         sub    edi,0x40
5a5fb: 59                             pop    ecx
5a5fc: e202                           loop   0x5a600
5a5fe: eb05                           jmp    0x5a605
5a600: e984feffff                     jmp    0x5a489
5a605: 8b0d86ce0400                   mov    ecx,DWORD PTR ds:0x4ce86
5a60b: 2b0d9ace0400                   sub    ecx,DWORD PTR ds:0x4ce9a
5a611: 813d86ce0400ffffff7f           cmp    DWORD PTR ds:0x4ce86,0x7fffffff
5a61b: 747c                           je     0x5a699
5a61d: 90                             nop
5a61e: 90                             nop
5a61f: 90                             nop
5a620: 90                             nop
5a621: 813d9ace040000000080           cmp    DWORD PTR ds:0x4ce9a,0x80000000
5a62b: 746c                           je     0x5a699
5a62d: 90                             nop
5a62e: 90                             nop
5a62f: 90                             nop
5a630: 90                             nop
5a631: 83f920                         cmp    ecx,0x20
5a634: 7d63                           jge    0x5a699
5a636: a17ece0400                     mov    eax,ds:0x4ce7e
5a63b: 2d90010000                     sub    eax,0x190
5a640: 03058ace0400                   add    eax,DWORD PTR ds:0x4ce8a
5a646: 8b5544                         mov    edx,DWORD PTR [ebp+0x44]
5a649: 83c229                         add    edx,0x29
5a64c: 3bc2                           cmp    eax,edx
5a64e: 7f49                           jg     0x5a699
5a650: 83ea52                         sub    edx,0x52
5a653: 2b058ace0400                   sub    eax,DWORD PTR ds:0x4ce8a
5a659: 03058ece0400                   add    eax,DWORD PTR ds:0x4ce8e
5a65f: 3bc2                           cmp    eax,edx
5a661: 7c36                           jl     0x5a699
5a663: a182ce0400                     mov    eax,ds:0x4ce82
5a668: 2b0596ce0400                   sub    eax,DWORD PTR ds:0x4ce96
5a66e: c1e010                         shl    eax,0x10
5a671: 99                             cdq
5a672: f7f9                           idiv   ecx
5a674: 894568                         mov    DWORD PTR [ebp+0x68],eax
5a677: 8b4d24                         mov    ecx,DWORD PTR [ebp+0x24]
5a67a: 83e13f                         and    ecx,0x3f
5a67d: 83c140                         add    ecx,0x40
5a680: 2b0d9ace0400                   sub    ecx,DWORD PTR ds:0x4ce9a
5a686: f7e9                           imul   ecx
5a688: 8b1d96ce0400                   mov    ebx,DWORD PTR ds:0x4ce96
5a68e: c1e310                         shl    ebx,0x10
5a691: 03c3                           add    eax,ebx
5a693: 8985ec000000                   mov    DWORD PTR [ebp+0xec],eax
5a699: 0fbaa5d000000017               bt     DWORD PTR [ebp+0xd0],0x17
5a6a1: 0f82e0040000                   jb     0x5ab87
5a6a7: c70598cd040000000000           mov    DWORD PTR ds:0x4cd98,0x0
5a6b1: 8b7524                         mov    esi,DWORD PTR [ebp+0x24]
5a6b4: 033598cd0400                   add    esi,DWORD PTR ds:0x4cd98
5a6ba: c1ee06                         shr    esi,0x6
5a6bd: 6bf60e                         imul   esi,esi,0xe
5a6c0: 81c6fe840600                   add    esi,0x684fe
5a6c6: 3b35f6840600                   cmp    esi,DWORD PTR ds:0x684f6
5a6cc: 7c0c                           jl     0x5a6da
5a6ce: a1f6840600                     mov    eax,ds:0x684f6
5a6d3: 2dfe840600                     sub    eax,0x684fe
5a6d8: 2bf0                           sub    esi,eax
5a6da: 0fbf4602                       movsx  eax,WORD PTR [esi+0x2]
5a6de: a376ce0400                     mov    ds:0x4ce76,eax
5a6e3: 8bc6                           mov    eax,esi
5a6e5: 83c00e                         add    eax,0xe
5a6e8: 3b35f6840600                   cmp    esi,DWORD PTR ds:0x684f6
5a6ee: 7c05                           jl     0x5a6f5
5a6f0: b8fe840600                     mov    eax,0x684fe
5a6f5: 0fbf4002                       movsx  eax,WORD PTR [eax+0x2]
5a6f9: a37ace0400                     mov    ds:0x4ce7a,eax
5a6fe: 0fb736                         movzx  esi,WORD PTR [esi]
5a701: c1e602                         shl    esi,0x2
5a704: 81c6a47a0600                   add    esi,0x67aa4
5a70a: 8b36                           mov    esi,DWORD PTR [esi]
5a70c: 66833eff                       cmp    WORD PTR [esi],0xffff
5a710: 0f8459040000                   je     0x5ab6f
5a716: 0fb71e                         movzx  ebx,WORD PTR [esi]
5a719: 81fb00100000                   cmp    ebx,0x1000
5a71f: 7c11                           jl     0x5a732
5a721: 81eb00100000                   sub    ebx,0x1000
5a727: 6bdb24                         imul   ebx,ebx,0x24
5a72a: 81c3be950200                   add    ebx,0x295be
5a730: eb09                           jmp    0x5a73b
5a732: 6bdb24                         imul   ebx,ebx,0x24
5a735: 81c3eebc0400                   add    ebx,0x4bcee
5a73b: 0fb74606                       movzx  eax,WORD PTR [esi+0x6]
5a73f: 8b5524                         mov    edx,DWORD PTR [ebp+0x24]
5a742: 83e2c0                         and    edx,0xffffffc0
5a745: 031598cd0400                   add    edx,DWORD PTR ds:0x4cd98
5a74b: 03c2                           add    eax,edx
5a74d: 0fb75302                       movzx  edx,WORD PTR [ebx+0x2]
5a751: d1ea                           shr    edx,1
5a753: 03c2                           add    eax,edx
5a755: 03d2                           add    edx,edx
5a757: 3b4524                         cmp    eax,DWORD PTR [ebp+0x24]
5a75a: 0f8c07040000                   jl     0x5ab67
5a760: 2bc2                           sub    eax,edx
5a762: 8b5524                         mov    edx,DWORD PTR [ebp+0x24]
5a765: 83c214                         add    edx,0x14
5a768: 3bc2                           cmp    eax,edx
5a76a: 0f8ff7030000                   jg     0x5ab67
5a770: a39ccd0400                     mov    ds:0x4cd9c,eax
5a775: 8915a0cd0400                   mov    DWORD PTR ds:0x4cda0,edx
5a77b: 83c304                         add    ebx,0x4
5a77e: b904000000                     mov    ecx,0x4
5a783: 668b7bfc                       mov    di,WORD PTR [ebx-0x4]
5a787: 66893d74ce0400                 mov    WORD PTR ds:0x4ce74,di
5a78e: 66c1ef0c                       shr    di,0xc
5a792: 813b00800080                   cmp    DWORD PTR [ebx],0x80008000
5a798: 0f84c9030000                   je     0x5ab67
5a79e: 0fbf4602                       movsx  eax,WORD PTR [esi+0x2]
5a7a2: 2d90010000                     sub    eax,0x190
5a7a7: 660303                         add    ax,WORD PTR [ebx]
5a7aa: 8b5544                         mov    edx,DWORD PTR [ebp+0x44]
5a7ad: 6683c229                       add    dx,0x29
5a7b1: 663bc2                         cmp    ax,dx
5a7b4: 0f8fa1030000                   jg     0x5ab5b
5a7ba: 6683ea52                       sub    dx,0x52
5a7be: 662b03                         sub    ax,WORD PTR [ebx]
5a7c1: 66034304                       add    ax,WORD PTR [ebx+0x4]
5a7c5: 663bc2                         cmp    ax,dx
5a7c8: 0f8c8d030000                   jl     0x5ab5b
5a7ce: 33d2                           xor    edx,edx
5a7d0: 51                             push   ecx
5a7d1: a17ace0400                     mov    eax,ds:0x4ce7a
5a7d6: 2b0576ce0400                   sub    eax,DWORD PTR ds:0x4ce76
5a7dc: c1e010                         shl    eax,0x10
5a7df: 0fb74e06                       movzx  ecx,WORD PTR [esi+0x6]
5a7e3: f7e9                           imul   ecx
5a7e5: 99                             cdq
5a7e6: b940000000                     mov    ecx,0x40
5a7eb: f7f9                           idiv   ecx
5a7ed: c1f810                         sar    eax,0x10
5a7f0: 030576ce0400                   add    eax,DWORD PTR ds:0x4ce76
5a7f6: a39ece0400                     mov    ds:0x4ce9e,eax
5a7fb: 8bd0                           mov    edx,eax
5a7fd: 59                             pop    ecx
5a7fe: 0fbf4604                       movsx  eax,WORD PTR [esi+0x4]
5a802: 66034302                       add    ax,WORD PTR [ebx+0x2]
5a806: 662bc2                         sub    ax,dx
5a809: 8b5560                         mov    edx,DWORD PTR [ebp+0x60]
5a80c: f7da                           neg    edx
5a80e: 2b5578                         sub    edx,DWORD PTR [ebp+0x78]
5a811: 03557c                         add    edx,DWORD PTR [ebp+0x7c]
5a814: c1fa10                         sar    edx,0x10
5a817: 663bd0                         cmp    dx,ax
5a81a: 0f8c3b030000                   jl     0x5ab5b
5a820: 662b4302                       sub    ax,WORD PTR [ebx+0x2]
5a824: 66034306                       add    ax,WORD PTR [ebx+0x6]
5a828: 83ea2e                         sub    edx,0x2e
5a82b: 663bd0                         cmp    dx,ax
5a82e: 0f8f27030000                   jg     0x5ab5b
5a834: 0fbaa5cc00000001               bt     DWORD PTR [ebp+0xcc],0x1
5a83c: 0f8396000000                   jae    0x5a8d8
5a842: 6683ff02                       cmp    di,0x2
5a846: 0f848c000000                   je     0x5a8d8
5a84c: 6683ff03                       cmp    di,0x3
5a850: 0f8482000000                   je     0x5a8d8
5a856: 6683ff06                       cmp    di,0x6
5a85a: 747c                           je     0x5a8d8
5a85c: 90                             nop
5a85d: 90                             nop
5a85e: 90                             nop
5a85f: 90                             nop
5a860: 6683ff08                       cmp    di,0x8
5a864: 7472                           je     0x5a8d8
5a866: 90                             nop
5a867: 90                             nop
5a868: 90                             nop
5a869: 90                             nop
5a86a: 6683ff09                       cmp    di,0x9
5a86e: 7468                           je     0x5a8d8
5a870: 90                             nop
5a871: 90                             nop
5a872: 90                             nop
5a873: 90                             nop
5a874: 662bd0                         sub    dx,ax
5a877: 66d1fa                         sar    dx,1
5a87a: 6603c2                         add    ax,dx
5a87d: 98                             cwde
5a87e: 0305f80f0300                   add    eax,DWORD PTR ds:0x30ff8
5a884: a31c480600                     mov    ds:0x6481c,eax
5a889: 8b5544                         mov    edx,DWORD PTR [ebp+0x44]
5a88c: 668b03                         mov    ax,WORD PTR [ebx]
5a88f: 66034304                       add    ax,WORD PTR [ebx+0x4]
5a893: 66034602                       add    ax,WORD PTR [esi+0x2]
5a897: 662d9001                       sub    ax,0x190
5a89b: 6603c2                         add    ax,dx
5a89e: 66d1f8                         sar    ax,1
5a8a1: 98                             cwde
5a8a2: 8bd0                           mov    edx,eax
5a8a4: 83ea33                         sub    edx,0x33
5a8a7: 3b5544                         cmp    edx,DWORD PTR [ebp+0x44]
5a8aa: 7c03                           jl     0x5a8af
5a8ac: 8b4544                         mov    eax,DWORD PTR [ebp+0x44]
5a8af: 83c266                         add    edx,0x66
5a8b2: 3b5544                         cmp    edx,DWORD PTR [ebp+0x44]
5a8b5: 7f03                           jg     0x5a8ba
5a8b7: 8b4544                         mov    eax,DWORD PTR [ebp+0x44]
5a8ba: 0305f40f0300                   add    eax,DWORD PTR ds:0x30ff4
5a8c0: a318480600                     mov    ds:0x64818,eax
5a8c5: 833d14480600ff                 cmp    DWORD PTR ds:0x64814,0xffffffff
5a8cc: 750a                           jne    0x5a8d8
5a8ce: c7051448060000000000           mov    DWORD PTR ds:0x64814,0x0
5a8d8: 66c705eb3a02006801             mov    WORD PTR ds:0x23aeb,0x168
5a8e1: 66c705ed3a02000000             mov    WORD PTR ds:0x23aed,0x0
5a8ea: 6683ff00                       cmp    di,0x0
5a8ee: 7572                           jne    0x5a962
5a8f0: 90                             nop
5a8f1: 90                             nop
5a8f2: 90                             nop
5a8f3: 90                             nop
5a8f4: 66c705ed3a0200200c             mov    WORD PTR ds:0x23aed,0xc20
5a8fd: 0fbf4602                       movsx  eax,WORD PTR [esi+0x2]
5a901: 2d90010000                     sub    eax,0x190
5a906: 668b3b                         mov    di,WORD PTR [ebx]
5a909: 6603c7                         add    ax,di
5a90c: 818dcc00000000000200           or     DWORD PTR [ebp+0xcc],0x20000
5a916: 8b5544                         mov    edx,DWORD PTR [ebp+0x44]
5a919: 663bd0                         cmp    dx,ax
5a91c: 7c4a                           jl     0x5a968
5a91e: 662bc7                         sub    ax,di
5a921: 668b7b04                       mov    di,WORD PTR [ebx+0x4]
5a925: 6603c7                         add    ax,di
5a928: 663bd0                         cmp    dx,ax
5a92b: 7f3b                           jg     0x5a968
5a92d: 8b452c                         mov    eax,DWORD PTR [ebp+0x2c]
5a930: d1e0                           shl    eax,1
5a932: 3b4534                         cmp    eax,DWORD PTR [ebp+0x34]
5a935: 7e31                           jle    0x5a968
5a937: 66c705ed3a02000000             mov    WORD PTR ds:0x23aed,0x0
5a940: 66c705eb3a02006801             mov    WORD PTR ds:0x23aeb,0x168
5a949: 81a5cc000000fffffdff           and    DWORD PTR [ebp+0xcc],0xfffdffff
5a953: 818dcc00000000008000           or     DWORD PTR [ebp+0xcc],0x800000
5a95d: e9f2010000                     jmp    0x5ab54
5a962: 6683ff01                       cmp    di,0x1
5a966: 7564                           jne    0x5a9cc
5a968: 66813e0010                     cmp    WORD PTR [esi],0x1000
5a96d: 7d18                           jge    0x5a987
5a96f: 83bd3c01000000                 cmp    DWORD PTR [ebp+0x13c],0x0
5a976: 7e0f                           jle    0x5a987
5a978: 81a5cc000000fffffdff           and    DWORD PTR [ebp+0xcc],0xfffdffff
5a982: e9d2010000                     jmp    0x5ab59
5a987: 6683bda600000010               cmp    WORD PTR [ebp+0xa6],0x10
5a98f: 7da6                           jge    0x5a937
5a991: 668b4304                       mov    ax,WORD PTR [ebx+0x4]
5a995: 662b03                         sub    ax,WORD PTR [ebx]
5a998: 66d1f8                         sar    ax,1
5a99b: 660303                         add    ax,WORD PTR [ebx]
5a99e: 66034602                       add    ax,WORD PTR [esi+0x2]
5a9a2: 662d9001                       sub    ax,0x190
5a9a6: 98                             cwde
5a9a7: 8b5544                         mov    edx,DWORD PTR [ebp+0x44]
5a9aa: 3bd0                           cmp    edx,eax
5a9ac: 7f0f                           jg     0x5a9bd
5a9ae: 818dcc00000000002000           or     DWORD PTR [ebp+0xcc],0x200000
5a9b8: e997010000                     jmp    0x5ab54
5a9bd: 818dcc00000000004000           or     DWORD PTR [ebp+0xcc],0x400000
5a9c7: e988010000                     jmp    0x5ab54
5a9cc: 6683ff02                       cmp    di,0x2
5a9d0: 753b                           jne    0x5aa0d
5a9d2: 83bd3c01000000                 cmp    DWORD PTR [ebp+0x13c],0x0
5a9d9: 0f8f7a010000                   jg     0x5ab59
5a9df: 817d2c00800200                 cmp    DWORD PTR [ebp+0x2c],0x28000
5a9e6: 7c16                           jl     0x5a9fe
5a9e8: f785cc00000000000006           test   DWORD PTR [ebp+0xcc],0x6000000
5a9f2: 750a                           jne    0x5a9fe
5a9f4: 818dcc00000000000800           or     DWORD PTR [ebp+0xcc],0x80000
5a9fe: 837d2c00                       cmp    DWORD PTR [ebp+0x2c],0x0
5aa02: 0f8451010000                   je     0x5ab59
5aa08: e947010000                     jmp    0x5ab54
5aa0d: 6683ff06                       cmp    di,0x6
5aa11: 755c                           jne    0x5aa6f
5aa13: 0fbaa5cc00000001               bt     DWORD PTR [ebp+0xcc],0x1
5aa1b: 0f8333010000                   jae    0x5ab54
5aa21: 66a18bbb0500                   mov    ax,ds:0x5bb8b
5aa27: 663b85a2000000                 cmp    ax,WORD PTR [ebp+0xa2]
5aa2e: 0f8520010000                   jne    0x5ab54
5aa34: 8b1dfbba0500                   mov    ebx,DWORD PTR ds:0x5bafb
5aa3a: 6bdb08                         imul   ebx,ebx,0x8
5aa3d: 81c303bb0500                   add    ebx,0x5bb03
5aa43: a1ffba0500                     mov    eax,ds:0x5baff
5aa48: 3bc3                           cmp    eax,ebx
5aa4a: 0f8d04010000                   jge    0x5ab54
5aa50: 8b5804                         mov    ebx,DWORD PTR [eax+0x4]
5aa53: 668143040040                   add    WORD PTR [ebx+0x4],0x4000
5aa59: 83c008                         add    eax,0x8
5aa5c: 8b5804                         mov    ebx,DWORD PTR [eax+0x4]
5aa5f: 66816b040040                   sub    WORD PTR [ebx+0x4],0x4000
5aa65: a3ffba0500                     mov    ds:0x5baff,eax
5aa6a: e9e5000000                     jmp    0x5ab54
5aa6f: 6683ff08                       cmp    di,0x8
5aa73: 0f85b0000000                   jne    0x5ab29
5aa79: 0fbaa5cc00000000               bt     DWORD PTR [ebp+0xcc],0x0
5aa81: 0f83d2000000                   jae    0x5ab59
5aa87: 39b510010000                   cmp    DWORD PTR [ebp+0x110],esi
5aa8d: 0f84c6000000                   je     0x5ab59
5aa93: 83bd14010000ff                 cmp    DWORD PTR [ebp+0x114],0xffffffff
5aa9a: 0f85b9000000                   jne    0x5ab59
5aaa0: c7850c01000000000000           mov    DWORD PTR [ebp+0x10c],0x0
5aaaa: 89b510010000                   mov    DWORD PTR [ebp+0x110],esi
5aab0: 53                             push   ebx
5aab1: 0fb70dca290500                 movzx  ecx,WORD PTR ds:0x529ca
5aab8: bbcc290500                     mov    ebx,0x529cc
5aabd: 3933                           cmp    DWORD PTR [ebx],esi
5aabf: 7423                           je     0x5aae4
5aac1: 83c308                         add    ebx,0x8
5aac4: e2f7                           loop   0x5aabd
5aac6: 6650                           push   ax
5aac8: 6652                           push   dx
5aaca: 66bac803                       mov    dx,0x3c8
5aace: b000                           mov    al,0x0
5aad0: ee                             out    dx,al
5aad1: 66bac903                       mov    dx,0x3c9
5aad5: b03f                           mov    al,0x3f
5aad7: ee                             out    dx,al
5aad8: b000                           mov    al,0x0
5aada: ee                             out    dx,al
5aadb: b000                           mov    al,0x0
5aadd: ee                             out    dx,al
5aade: 665a                           pop    dx
5aae0: 6658                           pop    ax
5aae2: eb00                           jmp    0x5aae4
5aae4: 5b                             pop    ebx
5aae5: a1a2ce0400                     mov    eax,ds:0x4cea2
5aaea: 83f8ff                         cmp    eax,0xffffffff
5aaed: 750a                           jne    0x5aaf9
5aaef: a15c800600                     mov    eax,ds:0x6805c
5aaf4: 25ff000000                     and    eax,0xff
5aaf9: 40                             inc    eax
5aafa: 3d00010000                     cmp    eax,0x100
5aaff: 7c05                           jl     0x5ab06
5ab01: b800000000                     mov    eax,0x0
5ab06: a3a2ce0400                     mov    ds:0x4cea2,eax
5ab0b: 0fb680a6ce0400                 movzx  eax,BYTE PTR [eax+0x4cea6]
5ab12: 898514010000                   mov    DWORD PTR [ebp+0x114],eax
5ab18: 66833d6c80060001               cmp    WORD PTR ds:0x6806c,0x1
5ab20: 7505                           jne    0x5ab27
5ab22: 83f802                         cmp    eax,0x2
5ab25: 74be                           je     0x5aae5
5ab27: eb2b                           jmp    0x5ab54
5ab29: 6683ff09                       cmp    di,0x9
5ab2d: 7525                           jne    0x5ab54
5ab2f: 817d2c00800200                 cmp    DWORD PTR [ebp+0x2c],0x28000
5ab36: 7c1a                           jl     0x5ab52
5ab38: f785cc00000000000006           test   DWORD PTR [ebp+0xcc],0x6000000
5ab42: 0f85b6feffff                   jne    0x5a9fe
5ab48: 818dcc00000000800000           or     DWORD PTR [ebp+0xcc],0x8000
5ab52: eb00                           jmp    0x5ab54
5ab54: e83b6dfdff                     call   0x31894
5ab59: eb2c                           jmp    0x5ab87
5ab5b: 83c308                         add    ebx,0x8
5ab5e: e202                           loop   0x5ab62
5ab60: eb05                           jmp    0x5ab67
5ab62: e92bfcffff                     jmp    0x5a792
5ab67: 83c608                         add    esi,0x8
5ab6a: e99dfbffff                     jmp    0x5a70c
5ab6f: 833d98cd040000                 cmp    DWORD PTR ds:0x4cd98,0x0
5ab76: 750f                           jne    0x5ab87
5ab78: c70598cd040040000000           mov    DWORD PTR ds:0x4cd98,0x40
5ab82: e92afbffff                     jmp    0x5a6b1
5ab87: 59                             pop    ecx
5ab88: 81c548010000                   add    ebp,0x148
5ab8e: e202                           loop   0x5ab92
5ab90: eb05                           jmp    0x5ab97
5ab92: e9e1f4ffff                     jmp    0x5a078
5ab97: c3                             ret

# Draw impact effect · LE object 1 0x64748, file 0x72548
72548: 833d14480600ff                 cmp    DWORD PTR ds:0x64814,0xffffffff
7254f: 0f84b8000000                   je     0x7260d
72555: 813d1848060060ffffff           cmp    DWORD PTR ds:0x64818,0xffffff60
7255f: 0f8ca8000000                   jl     0x7260d
72565: 813d18480600a0000000           cmp    DWORD PTR ds:0x64818,0xa0
7256f: 0f8f98000000                   jg     0x7260d
72575: 8b1d14480600                   mov    ebx,DWORD PTR ds:0x64814
7257b: c1e303                         shl    ebx,0x3
7257e: 031d72450600                   add    ebx,DWORD PTR ds:0x64572
72584: 8b33                           mov    esi,DWORD PTR [ebx]
72586: 83c620                         add    esi,0x20
72589: 8b5b04                         mov    ebx,DWORD PTR [ebx+0x4]
7258c: 83c320                         add    ebx,0x20
7258f: 033572450600                   add    esi,DWORD PTR ds:0x64572
72595: 031d72450600                   add    ebx,DWORD PTR ds:0x64572
7259b: 8b3d1c480600                   mov    edi,DWORD PTR ds:0x6481c
725a1: 83c763                         add    edi,0x63
725a4: 83ef0c                         sub    edi,0xc
725a7: 83ff02                         cmp    edi,0x2
725aa: 7c61                           jl     0x7260d
725ac: 81ffc7000000                   cmp    edi,0xc7
725b2: 7f59                           jg     0x7260d
725b4: 69ff40010000                   imul   edi,edi,0x140
725ba: 033d18480600                   add    edi,DWORD PTR ds:0x64818
725c0: 83ef0c                         sub    edi,0xc
725c3: 81c7a0000000                   add    edi,0xa0
725c9: 033d65060000                   add    edi,DWORD PTR ds:0x665
725cf: ba28010000                     mov    edx,0x128
725d4: ffd3                           call   ebx
725d6: a100420100                     mov    eax,ds:0x14200
725db: 010510480600                   add    DWORD PTR ds:0x64810,eax
725e1: 833d1048060004                 cmp    DWORD PTR ds:0x64810,0x4
725e8: 7c23                           jl     0x7260d
725ea: c7051048060000000000           mov    DWORD PTR ds:0x64810,0x0
725f4: ff0514480600                   inc    DWORD PTR ds:0x64814
725fa: 833d1448060004                 cmp    DWORD PTR ds:0x64814,0x4
72601: 7c0a                           jl     0x7260d
72603: c70514480600ffffffff           mov    DWORD PTR ds:0x64814,0xffffffff
7260d: c3                             ret

# Load the impact asset · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00075f4b <.data+0x75f4b>:
   75f4b:	ba 41 84 06 00                               	mov    edx,0x68441
   75f50:	e8 65 80 f9 ff                               	call   0xdfba
   75f55:	72 47                                        	jb     0x75f9e
   75f57:	8b 15 72 45 06 00                            	mov    edx,DWORD PTR ds:0x64572
   75f5d:	8b 0d 3a 45 06 00                            	mov    ecx,DWORD PTR ds:0x6453a
   75f63:	e8 2d 81 f9 ff                               	call   0xe095
   75f68:	72 34                                        	jb     0x75f9e
   75f6a:	e8 d3 80 f9 ff                               	call   0xe042
   75f6f:	c7 05 14 48 06 00 ff ff ff ff                	mov    DWORD PTR ds:0x64814,0xffffffff

# Filename at file 0x76241: data\impact1.cod

# Effects and lap helper boundaries · file offsets

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00031894 <.data+0x31894>:
   31894:	50                                           	push   eax
   31895:	53                                           	push   ebx
   31896:	51                                           	push   ecx
   31897:	52                                           	push   edx
   31898:	66 81 3e 00 10                               	cmp    WORD PTR [esi],0x1000
   3189d:	7c 07                                        	jl     0x318a6
   3189f:	b8 25 00 00 00                               	mov    eax,0x25
   318a4:	eb 14                                        	jmp    0x318ba
   318a6:	0f b7 05 74 ce 04 00                         	movzx  eax,WORD PTR ds:0x4ce74
   318ad:	c1 e8 04                                     	shr    eax,0x4
   318b0:	83 e0 0f                                     	and    eax,0xf
   318b3:	0b c0                                        	or     eax,eax
   318b5:	74 2f                                        	je     0x318e6
   318b7:	83 c0 2b                                     	add    eax,0x2b
   318ba:	66 89 85 34 01 00 00                         	mov    WORD PTR [ebp+0x134],ax
   318c1:	66 8b 1d eb 3a 02 00                         	mov    bx,WORD PTR ds:0x23aeb
   318c8:	66 89 9d 36 01 00 00                         	mov    WORD PTR [ebp+0x136],bx
   318cf:	66 8b 0d ed 3a 02 00                         	mov    cx,WORD PTR ds:0x23aed
   318d6:	66 89 8d 38 01 00 00                         	mov    WORD PTR [ebp+0x138],cx
   318dd:	66 c7 85 3a 01 00 00 20 00                   	mov    WORD PTR [ebp+0x13a],0x20
   318e6:	5a                                           	pop    edx
   318e7:	59                                           	pop    ecx
   318e8:	5b                                           	pop    ebx
   318e9:	58                                           	pop    eax
   318ea:	c3                                           	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

000318ef <.data+0x318ef>:
   318ef:	66 8b 1d eb 3a 02 00                         	mov    bx,WORD PTR ds:0x23aeb
   318f6:	66 89 9d 36 01 00 00                         	mov    WORD PTR [ebp+0x136],bx
   318fd:	c3                                           	ret
   318fe:	83 3d de 93 05 00 00                         	cmp    DWORD PTR ds:0x593de,0x0
   31905:	7f 4c                                        	jg     0x31953
   31907:	50                                           	push   eax
   31908:	53                                           	push   ebx
   31909:	52                                           	push   edx
   3190a:	b8 27 00 00 00                               	mov    eax,0x27
   3190f:	66 89 86 34 01 00 00                         	mov    WORD PTR [esi+0x134],ax
   31916:	b8 48 01 00 00                               	mov    eax,0x148
   3191b:	66 89 86 36 01 00 00                         	mov    WORD PTR [esi+0x136],ax
   31922:	8b 86 80 00 00 00                            	mov    eax,DWORD PTR [esi+0x80]
   31928:	6b c0 34                                     	imul   eax,eax,0x34
   3192b:	99                                           	cdq
   3192c:	8b 9e 84 00 00 00                            	mov    ebx,DWORD PTR [esi+0x84]
   31932:	f7 fb                                        	idiv   ebx
   31934:	83 f8 40                                     	cmp    eax,0x40
   31937:	7c 05                                        	jl     0x3193e
   31939:	b8 40 00 00 00                               	mov    eax,0x40
   3193e:	b4 0c                                        	mov    ah,0xc
   31940:	66 89 86 38 01 00 00                         	mov    WORD PTR [esi+0x138],ax
   31947:	66 c7 86 3a 01 00 00 24 00                   	mov    WORD PTR [esi+0x13a],0x24
   31950:	5a                                           	pop    edx
   31951:	5b                                           	pop    ebx
   31952:	58                                           	pop    eax
   31953:	c3                                           	ret
   31954:	50                                           	push   eax
   31955:	b8 24 00 00 00                               	mov    eax,0x24
   3195a:	66 89 86 34 01 00 00                         	mov    WORD PTR [esi+0x134],ax
   31961:	b8 ac 01 00 00                               	mov    eax,0x1ac
   31966:	66 89 86 36 01 00 00                         	mov    WORD PTR [esi+0x136],ax
   3196d:	b8 00 00 00 00                               	mov    eax,0x0
   31972:	66 89 86 38 01 00 00                         	mov    WORD PTR [esi+0x138],ax
   31979:	66 c7 86 3a 01 00 00 1c 00                   	mov    WORD PTR [esi+0x13a],0x1c
   31982:	58                                           	pop    eax
   31983:	c3                                           	ret
   31984:	50                                           	push   eax
   31985:	b8 26 00 00 00                               	mov    eax,0x26
   3198a:	66 89 86 34 01 00 00                         	mov    WORD PTR [esi+0x134],ax
   31991:	b8 ac 01 00 00                               	mov    eax,0x1ac
   31996:	66 89 86 36 01 00 00                         	mov    WORD PTR [esi+0x136],ax
   3199d:	b8 00 00 00 00                               	mov    eax,0x0
   319a2:	66 89 86 38 01 00 00                         	mov    WORD PTR [esi+0x138],ax
   319a9:	66 c7 86 3a 01 00 00 1c 00                   	mov    WORD PTR [esi+0x13a],0x1c
   319b2:	58                                           	pop    eax
   319b3:	c3                                           	ret
   319b4:	50                                           	push   eax
   319b5:	66 83 be a2 00 00 00 00                      	cmp    WORD PTR [esi+0xa2],0x0
   319bd:	74 3d                                        	je     0x319fc
   319bf:	0f b7 05 4e 95 05 00                         	movzx  eax,WORD PTR ds:0x5954e
   319c6:	66 39 86 a2 00 00 00                         	cmp    WORD PTR [esi+0xa2],ax
   319cd:	74 2d                                        	je     0x319fc
   319cf:	b8 23 00 00 00                               	mov    eax,0x23
   319d4:	66 89 86 34 01 00 00                         	mov    WORD PTR [esi+0x134],ax
   319db:	b8 ac 01 00 00                               	mov    eax,0x1ac
   319e0:	66 89 86 36 01 00 00                         	mov    WORD PTR [esi+0x136],ax
   319e7:	b8 00 00 00 00                               	mov    eax,0x0
   319ec:	66 89 86 38 01 00 00                         	mov    WORD PTR [esi+0x138],ax
   319f3:	66 c7 86 3a 01 00 00 1c 00                   	mov    WORD PTR [esi+0x13a],0x1c
   319fc:	58                                           	pop    eax
   319fd:	c3                                           	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00031a2a <.data+0x31a2a>:
   31a2a:	0f ba e5 01                                  	bt     ebp,0x1
   31a2e:	73 50                                        	jae    0x31a80
   31a30:	83 3d 81 a0 05 00 01                         	cmp    DWORD PTR ds:0x5a081,0x1
   31a37:	7c 0d                                        	jl     0x31a46
   31a39:	75 45                                        	jne    0x31a80
   31a3b:	66 c7 86 34 01 00 00 3c 00                   	mov    WORD PTR [esi+0x134],0x3c
   31a44:	eb 18                                        	jmp    0x31a5e
   31a46:	83 3d 7d a0 05 00 01                         	cmp    DWORD PTR ds:0x5a07d,0x1
   31a4d:	7c 0d                                        	jl     0x31a5c
   31a4f:	75 2f                                        	jne    0x31a80
   31a51:	66 c7 86 34 01 00 00 3d 00                   	mov    WORD PTR [esi+0x134],0x3d
   31a5a:	eb 02                                        	jmp    0x31a5e
   31a5c:	eb 22                                        	jmp    0x31a80
   31a5e:	53                                           	push   ebx
   31a5f:	66 bb 5e 01                                  	mov    bx,0x15e
   31a63:	66 89 9e 36 01 00 00                         	mov    WORD PTR [esi+0x136],bx
   31a6a:	bb 00 00 00 00                               	mov    ebx,0x0
   31a6f:	66 89 9e 38 01 00 00                         	mov    WORD PTR [esi+0x138],bx
   31a76:	66 c7 86 3a 01 00 00 01 00                   	mov    WORD PTR [esi+0x13a],0x1
   31a7f:	5b                                           	pop    ebx
   31a80:	c3                                           	ret
   31a81:	53                                           	push   ebx
   31a82:	66 bb ac 01                                  	mov    bx,0x1ac
   31a86:	66 89 9e 36 01 00 00                         	mov    WORD PTR [esi+0x136],bx
   31a8d:	bb 00 00 00 00                               	mov    ebx,0x0
   31a92:	66 89 9e 38 01 00 00                         	mov    WORD PTR [esi+0x138],bx
   31a99:	66 c7 86 34 01 00 00 2a 00                   	mov    WORD PTR [esi+0x134],0x2a
   31aa2:	66 c7 86 3a 01 00 00 20 00                   	mov    WORD PTR [esi+0x13a],0x20
   31aab:	5b                                           	pop    ebx
   31aac:	c3                                           	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00031ad9 <.data+0x31ad9>:
   31ad9:	0f ba e5 01                                  	bt     ebp,0x1
   31add:	0f 83 86 00 00 00                            	jae    0x31b69
   31ae3:	50                                           	push   eax
   31ae4:	2b c0                                        	sub    eax,eax
   31ae6:	80 3d 6a 3d 02 00 01                         	cmp    BYTE PTR ds:0x23d6a,0x1
   31aed:	75 0c                                        	jne    0x31afb
   31aef:	b8 3e 00 00 00                               	mov    eax,0x3e
   31af4:	c6 05 6a 3d 02 00 00                         	mov    BYTE PTR ds:0x23d6a,0x0
   31afb:	80 3d 6b 3d 02 00 01                         	cmp    BYTE PTR ds:0x23d6b,0x1
   31b02:	75 0c                                        	jne    0x31b10
   31b04:	b8 3e 00 00 00                               	mov    eax,0x3e
   31b09:	c6 05 6b 3d 02 00 00                         	mov    BYTE PTR ds:0x23d6b,0x0
   31b10:	80 3d 6c 3d 02 00 01                         	cmp    BYTE PTR ds:0x23d6c,0x1
   31b17:	75 0c                                        	jne    0x31b25
   31b19:	b8 3e 00 00 00                               	mov    eax,0x3e
   31b1e:	c6 05 6c 3d 02 00 00                         	mov    BYTE PTR ds:0x23d6c,0x0
   31b25:	80 3d 6d 3d 02 00 01                         	cmp    BYTE PTR ds:0x23d6d,0x1
   31b2c:	75 0c                                        	jne    0x31b3a
   31b2e:	b8 3f 00 00 00                               	mov    eax,0x3f
   31b33:	c6 05 6d 3d 02 00 00                         	mov    BYTE PTR ds:0x23d6d,0x0
   31b3a:	83 f8 00                                     	cmp    eax,0x0
   31b3d:	74 29                                        	je     0x31b68
   31b3f:	53                                           	push   ebx
   31b40:	66 bb ac 01                                  	mov    bx,0x1ac
   31b44:	66 89 9e 36 01 00 00                         	mov    WORD PTR [esi+0x136],bx
   31b4b:	bb 00 00 00 00                               	mov    ebx,0x0
   31b50:	66 89 9e 38 01 00 00                         	mov    WORD PTR [esi+0x138],bx
   31b57:	66 89 86 34 01 00 00                         	mov    WORD PTR [esi+0x134],ax
   31b5e:	66 c7 86 3a 01 00 00 20 00                   	mov    WORD PTR [esi+0x13a],0x20
   31b67:	5b                                           	pop    ebx
   31b68:	58                                           	pop    eax
   31b69:	c3                                           	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00031b6e <.data+0x31b6e>:
   31b6e:	0f ba e5 01                                  	bt     ebp,0x1
   31b72:	73 2d                                        	jae    0x31ba1
   31b74:	53                                           	push   ebx
   31b75:	66 bb 16 01                                  	mov    bx,0x116
   31b79:	66 89 9e 26 01 00 00                         	mov    WORD PTR [esi+0x126],bx
   31b80:	bb 00 00 00 00                               	mov    ebx,0x0
   31b85:	66 89 9e 28 01 00 00                         	mov    WORD PTR [esi+0x128],bx
   31b8c:	66 bb 33 00                                  	mov    bx,0x33
   31b90:	66 89 9e 24 01 00 00                         	mov    WORD PTR [esi+0x124],bx
   31b97:	66 c7 86 2a 01 00 00 37 00                   	mov    WORD PTR [esi+0x12a],0x37
   31ba0:	5b                                           	pop    ebx
   31ba1:	c3                                           	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

00031bd0 <.data+0x31bd0>:
   31bd0:	81 3d c0 0f 03 00 00 00 32 00                	cmp    DWORD PTR ds:0x30fc0,0x320000
   31bda:	7e 1c                                        	jle    0x31bf8
   31bdc:	83 3d 71 27 05 00 00                         	cmp    DWORD PTR ds:0x52771,0x0
   31be3:	75 12                                        	jne    0x31bf7
   31be5:	0f ba e5 01                                  	bt     ebp,0x1
   31be9:	73 0c                                        	jae    0x31bf7
   31beb:	c7 05 71 27 05 00 01 00 00 00                	mov    DWORD PTR ds:0x52771,0x1
   31bf5:	eb ad                                        	jmp    0x31ba4
   31bf7:	c3                                           	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006491c <.data+0x6491c>:
   6491c:	53                                           	push   ebx
   6491d:	56                                           	push   esi
   6491e:	57                                           	push   edi
   6491f:	6b c9 20                                     	imul   ecx,ecx,0x20
   64922:	bf 94 90 05 00                               	mov    edi,0x59094
   64927:	2b f9                                        	sub    edi,ecx
   64929:	3b f7                                        	cmp    esi,edi
   6492b:	7d 19                                        	jge    0x64946
   6492d:	8b de                                        	mov    ebx,esi
   6492f:	8b f7                                        	mov    esi,edi
   64931:	03 f9                                        	add    edi,ecx
   64933:	b9 08 00 00 00                               	mov    ecx,0x8
   64938:	f3 a5                                        	rep movs DWORD PTR es:[edi],DWORD PTR ds:[esi]
   6493a:	83 ee 40                                     	sub    esi,0x40
   6493d:	83 ef 40                                     	sub    edi,0x40
   64940:	3b fb                                        	cmp    edi,ebx
   64942:	75 ef                                        	jne    0x64933
   64944:	33 c9                                        	xor    ecx,ecx
   64946:	5f                                           	pop    edi
   64947:	5e                                           	pop    esi
   64948:	5b                                           	pop    ebx
   64949:	c3                                           	ret

build/boink/rebuild/verified-c/game/WorldRal/ROAD.EXE:     file format binary


Disassembly of section .data:

0006496f <.data+0x6496f>:
   6496f:	a1 f6 84 06 00                               	mov    eax,ds:0x684f6
   64974:	2d fe 84 06 00                               	sub    eax,0x684fe
   64979:	bb 0e 00 00 00                               	mov    ebx,0xe
   6497e:	99                                           	cdq
   6497f:	f7 fb                                        	idiv   ebx
   64981:	6b c0 40                                     	imul   eax,eax,0x40
   64984:	39 46 06                                     	cmp    DWORD PTR [esi+0x6],eax
   64987:	7c 03                                        	jl     0x6498c
   64989:	29 46 06                                     	sub    DWORD PTR [esi+0x6],eax
   6498c:	83 7e 06 00                                  	cmp    DWORD PTR [esi+0x6],0x0
   64990:	7d 03                                        	jge    0x64995
   64992:	01 46 06                                     	add    DWORD PTR [esi+0x6],eax
