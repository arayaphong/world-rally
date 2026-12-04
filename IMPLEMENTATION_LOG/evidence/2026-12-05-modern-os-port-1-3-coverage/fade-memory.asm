
WorldRal/LOGO/FADE.EXE:     file format binary


Disassembly of section .data:

00000549 <.data+0x549>:
     549:	57                   	push   %di
     54a:	06                   	push   %es
     54b:	89 c7                	mov    %ax,%di
     54d:	88 d8                	mov    %bl,%al
     54f:	8e c2                	mov    %dx,%es
     551:	57                   	push   %di
     552:	8a e0                	mov    %al,%ah
     554:	d1 e9                	shr    $1,%cx
     556:	f3 ab                	rep stos %ax,%es:(%di)
     558:	13 c9                	adc    %cx,%cx
     55a:	f3 aa                	rep stos %al,%es:(%di)
     55c:	5f                   	pop    %di
     55d:	89 f8                	mov    %di,%ax
     55f:	07                   	pop    %es
     560:	5f                   	pop    %di
     561:	cb                   	lret
     562:	56                   	push   %si
     563:	57                   	push   %di
     564:	1e                   	push   %ds
     565:	06                   	push   %es
     566:	55                   	push   %bp
     567:	89 e5                	mov    %sp,%bp
     569:	89 cf                	mov    %cx,%di
     56b:	8b 4e 0e             	mov    0xe(%bp),%cx
     56e:	89 de                	mov    %bx,%si
     570:	8e df                	mov    %di,%ds
     572:	8e c2                	mov    %dx,%es
     574:	89 c7                	mov    %ax,%di
     576:	57                   	push   %di
     577:	d1 e9                	shr    $1,%cx
     579:	f3 a5                	rep movsw %ds:(%si),%es:(%di)
     57b:	13 c9                	adc    %cx,%cx
     57d:	f3 a4                	rep movsb %ds:(%si),%es:(%di)
     57f:	5f                   	pop    %di
     580:	5d                   	pop    %bp
     581:	07                   	pop    %es
     582:	1f                   	pop    %ds
     583:	5f                   	pop    %di
     584:	5e                   	pop    %si
     585:	ca 02 00             	lret   $0x2
