
reference.elf:     file format elf32-i386


Disassembly of section .text:

000338d7 <_binary_image_bin_start+0x238d7>:
   338d7:	60                   	pusha
   338d8:	be 00 00 0a 00       	mov    $0xa0000,%esi
   338dd:	2b 35 91 07 01 00    	sub    0x10791,%esi
   338e3:	81 c6 00 fa 00 00    	add    $0xfa00,%esi
   338e9:	bf fc 37 03 00       	mov    $0x337fc,%edi
   338ee:	b9 18 00 00 00       	mov    $0x18,%ecx
   338f3:	c1 e1 03             	shl    $0x3,%ecx
   338f6:	83 c1 1b             	add    $0x1b,%ecx
   338f9:	f3 a4                	rep movsb %ds:(%esi),%es:(%edi)
   338fb:	61                   	popa
   338fc:	c3                   	ret
   338fd:	60                   	pusha
   338fe:	be fc 37 03 00       	mov    $0x337fc,%esi
   33903:	bf 00 00 0a 00       	mov    $0xa0000,%edi
   33908:	2b 3d 91 07 01 00    	sub    0x10791,%edi
   3390e:	81 c7 00 fa 00 00    	add    $0xfa00,%edi
   33914:	b9 18 00 00 00       	mov    $0x18,%ecx
   33919:	c1 e1 03             	shl    $0x3,%ecx
   3391c:	83 c1 1b             	add    $0x1b,%ecx
   3391f:	f3 a4                	rep movsb %ds:(%esi),%es:(%edi)
   33921:	61                   	popa
   33922:	c3                   	ret

reference.elf:     file format elf32-i386


Disassembly of section .text:

0003b31a <_binary_image_bin_start+0x2b31a>:
   3b31a:	a1 cc b2 03 00       	mov    0x3b2cc,%eax
   3b31f:	f7 d0                	not    %eax
   3b321:	0f b6 dc             	movzbl %ah,%ebx
   3b324:	6b db 05             	imul   $0x5,%ebx,%ebx
   3b327:	02 d8                	add    %al,%bl
   3b329:	6b db 0f             	imul   $0xf,%ebx,%ebx
   3b32c:	81 c3 6a b4 03 00    	add    $0x3b46a,%ebx
   3b332:	8b d3                	mov    %ebx,%edx
   3b334:	e8 bd 54 fd ff       	call   107f6 <wrf_entry+0x1ba>

reference.elf:     file format elf32-i386


Disassembly of section .text:

0004dc94 <_binary_image_bin_start+0x3dc94>:
   4dc94:	e8 3e 5c fe ff       	call   338d7 <wrf_entry+0x2329b>
   4dc99:	be fc 37 03 00       	mov    $0x337fc,%esi
   4dc9e:	81 c6 c0 00 00 00    	add    $0xc0,%esi
   4dca4:	8b 46 07             	mov    0x7(%esi),%eax
   4dca7:	a3 cc b2 03 00       	mov    %eax,0x3b2cc
   4dcac:	c6 05 12 00 01 00 00 	movb   $0x0,0x10012

reference.elf:     file format elf32-i386


Disassembly of section .text:

0004dd98 <_binary_image_bin_start+0x3dd98>:
   4dd98:	e8 17 fe ff ff       	call   4dbb4 <wrf_entry+0x3d578>
   4dd9d:	e8 e1 5b fe ff       	call   33983 <wrf_entry+0x23347>
   4dda2:	e8 ef d7 fe ff       	call   3b596 <wrf_entry+0x2af5a>
   4dda7:	e8 ac 5b fe ff       	call   33958 <wrf_entry+0x2331c>
   4ddac:	81 3d 77 39 03 00 90 	cmpl   $0x190,0x33977
   4ddb3:	01 00 00
   4ddb6:	7c 02                	jl     4ddba <wrf_entry+0x3d77e>
   4ddb8:	eb 01                	jmp    4ddbb <wrf_entry+0x3d77f>
   4ddba:	c3                   	ret
   4ddbb:	e8 3d 5b fe ff       	call   338fd <wrf_entry+0x232c1>
   4ddc0:	c6 05 d0 23 03 00 01 	movb   $0x1,0x323d0
   4ddc7:	c6 05 ce 23 03 00 00 	movb   $0x0,0x323ce

reference.elf:     file format elf32-i386


Disassembly of section .text:

00068df6 <_binary_image_bin_start+0x58df6>:
   68df6:	60                   	pusha
   68df7:	66 8b 15 85 26 06 00 	mov    0x62685,%dx
   68dfe:	66 83 c2 0e          	add    $0xe,%dx
   68e02:	80 3d 83 26 06 00 22 	cmpb   $0x22,0x62683
   68e09:	75 02                	jne    68e0d <wrf_entry+0x587d1>
   68e0b:	66 42                	inc    %dx
   68e0d:	ec                   	in     (%dx),%al
   68e0e:	b0 20                	mov    $0x20,%al
   68e10:	80 3d 89 26 06 00 08 	cmpb   $0x8,0x62689
   68e17:	72 02                	jb     68e1b <wrf_entry+0x587df>
   68e19:	e6 a0                	out    %al,$0xa0
   68e1b:	e6 20                	out    %al,$0x20
   68e1d:	fb                   	sti
   68e1e:	e8 02 00 00 00       	call   68e25 <wrf_entry+0x587e9>
   68e23:	61                   	popa
   68e24:	cf                   	iret
