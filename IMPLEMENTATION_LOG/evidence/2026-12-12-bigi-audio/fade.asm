
build/bigi/audio-rebuild/bigi-audio.elf:     file format elf32-i386


Disassembly of section .text:

00032d83 <bigi_music_fade>:
   32d83:	0f b6 0d b2 23 03 00 	movzx  ecx,BYTE PTR ds:0x323b2
   32d8a:	51                   	push   ecx
   32d8b:	51                   	push   ecx
   32d8c:	e8 01 d9 fd ff       	call   10692 <bigi_wait_status>
   32d91:	88 0d b2 23 03 00    	mov    BYTE PTR ds:0x323b2,cl
   32d97:	e8 59 f5 ff ff       	call   322f5 <bigi_wait_status+0x21c63>
   32d9c:	59                   	pop    ecx
   32d9d:	83 e9 03             	sub    ecx,0x3
   32da0:	83 f9 00             	cmp    ecx,0x0
   32da3:	7d e6                	jge    32d8b <bigi_music_fade+0x8>
   32da5:	59                   	pop    ecx
   32da6:	88 0d b2 23 03 00    	mov    BYTE PTR ds:0x323b2,cl
   32dac:	c3                   	ret
