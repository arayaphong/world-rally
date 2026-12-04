
WorldRal/LOGO/FADE.EXE:     file format binary


Disassembly of section .data:

0000032c <.data+0x32c>:
     32c:       50                      push   ax
     32d:       b8 16 00                mov    ax,0x16
     330:       0e                      push   cs
     331:       e8 d1 01                call   0x505
     334:       90                      nop
     335:       58                      pop    ax
     336:       53                      push   bx
     337:       51                      push   cx
     338:       56                      push   si
     339:       57                      push   di
     33a:       55                      push   bp
     33b:       89 e5                   mov    bp,sp
     33d:       83 ec 06                sub    sp,0x6
     340:       89 c6                   mov    si,ax
     342:       89 56 fe                mov    WORD PTR [bp-0x2],dx
     345:       8e da                   mov    ds,dx
     347:       8a 9c 04 03             mov    bl,BYTE PTR [si+0x304]
     34b:       8b 04                   mov    ax,WORD PTR [si]
     34d:       89 46 fa                mov    WORD PTR [bp-0x6],ax
     350:       8b 44 02                mov    ax,WORD PTR [si+0x2]
     353:       89 46 fc                mov    WORD PTR [bp-0x4],ax
     356:       30 ff                   xor    bh,bh
     358:       b9 00 fa                mov    cx,0xfa00
     35b:       31 c0                   xor    ax,ax
     35d:       ba 00 a0                mov    dx,0xa000
     360:       0e                      push   cs
     361:       e8 e5 01                call   0x549
     364:       90                      nop
     365:       b8 c8 00                mov    ax,0xc8
     368:       2b 46 fc                sub    ax,WORD PTR [bp-0x4]
     36b:       99                      cwd
     36c:       2b c2                   sub    ax,dx
     36e:       d1 f8                   sar    ax,1
     370:       f7 6e fa                imul   WORD PTR [bp-0x6]
     373:       89 c7                   mov    di,ax
     375:       8b 46 fa                mov    ax,WORD PTR [bp-0x6]
     378:       f7 6e fc                imul   WORD PTR [bp-0x4]
     37b:       50                      push   ax
     37c:       8d 9c 04 03             lea    bx,[si+0x304]
     380:       8b 4e fe                mov    cx,WORD PTR [bp-0x2]
     383:       89 f8                   mov    ax,di
     385:       ba 00 a0                mov    dx,0xa000
     388:       0e                      push   cs
     389:       e8 d6 01                call   0x562
     38c:       90                      nop
     38d:       89 ec                   mov    sp,bp
     38f:       5d                      pop    bp
     390:       5f                      pop    di
     391:       5e                      pop    si
     392:       59                      pop    cx
     393:       5b                      pop    bx
     394:       cb                      retf
