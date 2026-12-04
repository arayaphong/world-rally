
WorldRal/LOGO/FADE.EXE:     file format binary


Disassembly of section .data:

00000549 <.data+0x549>:
     549:       57                      push   di
     54a:       06                      push   es
     54b:       89 c7                   mov    di,ax
     54d:       88 d8                   mov    al,bl
     54f:       8e c2                   mov    es,dx
     551:       57                      push   di
     552:       8a e0                   mov    ah,al
     554:       d1 e9                   shr    cx,1
     556:       f3 ab                   rep stos WORD PTR es:[di],ax
     558:       13 c9                   adc    cx,cx
     55a:       f3 aa                   rep stos BYTE PTR es:[di],al
     55c:       5f                      pop    di
     55d:       89 f8                   mov    ax,di
     55f:       07                      pop    es
     560:       5f                      pop    di
     561:       cb                      retf
     562:       56                      push   si
     563:       57                      push   di
     564:       1e                      push   ds
     565:       06                      push   es
     566:       55                      push   bp
     567:       89 e5                   mov    bp,sp
     569:       89 cf                   mov    di,cx
     56b:       8b 4e 0e                mov    cx,WORD PTR [bp+0xe]
     56e:       89 de                   mov    si,bx
     570:       8e df                   mov    ds,di
     572:       8e c2                   mov    es,dx
     574:       89 c7                   mov    di,ax
     576:       57                      push   di
     577:       d1 e9                   shr    cx,1
     579:       f3 a5                   rep movs WORD PTR es:[di],WORD PTR ds:[si]
     57b:       13 c9                   adc    cx,cx
     57d:       f3 a4                   rep movs BYTE PTR es:[di],BYTE PTR ds:[si]
     57f:       5f                      pop    di
     580:       5d                      pop    bp
     581:       07                      pop    es
     582:       1f                      pop    ds
     583:       5f                      pop    di
     584:       5e                      pop    si
     585:       ca 02 00                retf   0x2
