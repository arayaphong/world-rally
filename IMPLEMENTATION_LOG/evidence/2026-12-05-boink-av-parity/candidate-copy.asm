
BOINK.elf:     file format elf32-i386


Disassembly of section .text:

000338d7 <_binary_image_bin_start+0x238d7>:
   338d7:	60                   	pusha
   338d8:	be 00 00 0a 00       	mov    $0xa0000,%esi
   338dd:	2b 35 91 07 01 00    	sub    0x10791,%esi
   338e3:	81 c6 00 fa 00 00    	add    $0xfa00,%esi
   338e9:	bf fc 37 03 00       	mov    $0x337fc,%edi
   338ee:	b9 db 00 00 00       	mov    $0xdb,%ecx
   338f3:	c1 e1 00             	shl    $0x0,%ecx
   338f6:	83 c1 00             	add    $0x0,%ecx
   338f9:	f3 a4                	rep movsb %ds:(%esi),%es:(%edi)
   338fb:	61                   	popa
   338fc:	c3                   	ret
   338fd:	60                   	pusha
   338fe:	be fc 37 03 00       	mov    $0x337fc,%esi
   33903:	bf 00 00 0a 00       	mov    $0xa0000,%edi
   33908:	2b 3d 91 07 01 00    	sub    0x10791,%edi
   3390e:	81 c7 00 fa 00 00    	add    $0xfa00,%edi
   33914:	b9 db 00 00 00       	mov    $0xdb,%ecx
   33919:	c1 e1 00             	shl    $0x0,%ecx
   3391c:	83 c1 00             	add    $0x0,%ecx
   3391f:	f3 a4                	rep movsb %ds:(%esi),%es:(%edi)
   33921:	61                   	popa
   33922:	c3                   	ret
