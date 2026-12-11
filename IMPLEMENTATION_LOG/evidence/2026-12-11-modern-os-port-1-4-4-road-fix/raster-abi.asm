
build/phase-1-4-4-road-fix/assembly/build/first/road/present/conditional/sprites/ground/ground-abi.o:     file format elf32-i386


Disassembly of section .text:

00000000 <road_prepare_rows_abi>:
   0:	60                   	pusha
   1:	fc                   	cld
   2:	89 e1                	mov    ecx,esp
   4:	e8 00 00 00 00       	call   9 <road_prepare_rows_abi+0x9>
   9:	58                   	pop    eax
   a:	2d 09 00 00 00       	sub    eax,0x9
   f:	51                   	push   ecx
  10:	50                   	push   eax
  11:	e8 fc ff ff ff       	call   12 <road_prepare_rows_abi+0x12>
  16:	83 c4 08             	add    esp,0x8
  19:	61                   	popa
  1a:	c3                   	ret

0000001b <road_draw_sky_abi>:
  1b:	60                   	pusha
  1c:	fc                   	cld
  1d:	89 e1                	mov    ecx,esp
  1f:	e8 00 00 00 00       	call   24 <road_draw_sky_abi+0x9>
  24:	58                   	pop    eax
  25:	2d 24 00 00 00       	sub    eax,0x24
  2a:	51                   	push   ecx
  2b:	50                   	push   eax
  2c:	e8 fc ff ff ff       	call   2d <road_draw_sky_abi+0x12>
  31:	83 c4 08             	add    esp,0x8
  34:	61                   	popa
  35:	c3                   	ret

00000036 <road_draw_surface_abi>:
  36:	60                   	pusha
  37:	fc                   	cld
  38:	89 e1                	mov    ecx,esp
  3a:	e8 00 00 00 00       	call   3f <road_draw_surface_abi+0x9>
  3f:	58                   	pop    eax
  40:	2d 3f 00 00 00       	sub    eax,0x3f
  45:	51                   	push   ecx
  46:	50                   	push   eax
  47:	e8 fc ff ff ff       	call   48 <road_draw_surface_abi+0x12>
  4c:	83 c4 08             	add    esp,0x8
  4f:	61                   	popa
  50:	c3                   	ret

00000051 <road_raster_textured_span>:
  51:	56                   	push   esi
  52:	57                   	push   edi
  53:	53                   	push   ebx
  54:	8b 44 24 10          	mov    eax,DWORD PTR [esp+0x10]
  58:	8b 7c 24 14          	mov    edi,DWORD PTR [esp+0x14]
  5c:	8b 74 24 18          	mov    esi,DWORD PTR [esp+0x18]
  60:	8b 5c 24 1c          	mov    ebx,DWORD PTR [esp+0x1c]
  64:	8b 4c 24 20          	mov    ecx,DWORD PTR [esp+0x20]
  68:	e8 04 00 00 00       	call   71 <road_raster_textured_span+0x20>
  6d:	5b                   	pop    ebx
  6e:	5f                   	pop    edi
  6f:	5e                   	pop    esi
  70:	c3                   	ret
  71:	53                   	push   ebx
  72:	57                   	push   edi
  73:	ff e0                	jmp    eax
