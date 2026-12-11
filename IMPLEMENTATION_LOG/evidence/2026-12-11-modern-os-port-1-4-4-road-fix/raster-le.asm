
build/phase-1-4-4-road-fix/reference.le:     file format binary


Disassembly of section .data:

000537ab <.data+0x537ab>:
   537ab:	8b 0d 10 43 06 00    	mov    ecx,DWORD PTR ds:0x64310
   537b1:	b8 40 01 00 00       	mov    eax,0x140
   537b6:	2b c5                	sub    eax,ebp
   537b8:	8b e8                	mov    ebp,eax
   537ba:	c1 e0 03             	shl    eax,0x3
   537bd:	03 c5                	add    eax,ebp
   537bf:	05 c6 37 06 00       	add    eax,0x637c6
   537c4:	ff e0                	jmp    eax
   537c6:	8a 06                	mov    al,BYTE PTR [esi]
   537c8:	03 c1                	add    eax,ecx
   537ca:	13 f3                	adc    esi,ebx
   537cc:	88 07                	mov    BYTE PTR [edi],al
   537ce:	47                   	inc    edi
   537cf:	8a 06                	mov    al,BYTE PTR [esi]
   537d1:	03 c1                	add    eax,ecx
   537d3:	13 f3                	adc    esi,ebx
   537d5:	88 07                	mov    BYTE PTR [edi],al
   537d7:	47                   	inc    edi
   537d8:	8a 06                	mov    al,BYTE PTR [esi]
   537da:	03 c1                	add    eax,ecx
   537dc:	13 f3                	adc    esi,ebx
   537de:	88 07                	mov    BYTE PTR [edi],al
   537e0:	47                   	inc    edi
   537e1:	8a 06                	mov    al,BYTE PTR [esi]
   537e3:	03 c1                	add    eax,ecx
   537e5:	13 f3                	adc    esi,ebx
   537e7:	88 07                	mov    BYTE PTR [edi],al
   537e9:	47                   	inc    edi
   537ea:	8a 06                	mov    al,BYTE PTR [esi]
   537ec:	03 c1                	add    eax,ecx
   537ee:	13 f3                	adc    esi,ebx
   537f0:	88 07                	mov    BYTE PTR [edi],al
   537f2:	47                   	inc    edi
   537f3:	8a 06                	mov    al,BYTE PTR [esi]
   537f5:	03 c1                	add    eax,ecx
   537f7:	13 f3                	adc    esi,ebx
   537f9:	88 07                	mov    BYTE PTR [edi],al
   537fb:	47                   	inc    edi
   537fc:	8a 06                	mov    al,BYTE PTR [esi]
   537fe:	03 c1                	add    eax,ecx
