; RALLY.EXE SHA256 e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b base file offset 0x200
     aa7:	66 60                	pushad
     aa9:	8b 16 f5 08          	mov    dx,WORD PTR ds:0x8f5
     aad:	e8 c4 fe             	call   0x974
     ab0:	e8 6c fe             	call   0x91f
     ab3:	ba 13 05             	mov    dx,0x513
     ab6:	e8 32 ff             	call   0x9eb
     ab9:	e8 41 fe             	call   0x8fd
     abc:	c6 06 f1 04 01       	mov    BYTE PTR ds:0x4f1,0x1
     ac1:	be 10 06             	mov    si,0x610
     ac4:	81 c6 c0 00          	add    si,0xc0
     ac8:	66 83 7c 0b 00       	cmp    DWORD PTR [si+0xb],0x0
     acd:	75 0d                	jne    0xadc
     acf:	90                   	nop
     ad0:	90                   	nop
     ad1:	66 c7 44 0b 00 00 00 	mov    DWORD PTR [si+0xb],0x0
     ad8:	00
     ad9:	eb 1a                	jmp    0xaf5
     adb:	90                   	nop
     adc:	66 83 7c 0b 01       	cmp    DWORD PTR [si+0xb],0x1
     ae1:	75 0d                	jne    0xaf0
     ae3:	90                   	nop
     ae4:	90                   	nop
     ae5:	66 c7 44 0b 01 00 00 	mov    DWORD PTR [si+0xb],0x1
     aec:	00
     aed:	eb 06                	jmp    0xaf5
     aef:	90                   	nop
     af0:	c6 06 f1 04 ff       	mov    BYTE PTR ds:0x4f1,0xff
     af5:	66 61                	popad
     af7:	c3                   	ret
; START/START.EXE SHA256 3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a base file offset 0x6e00
   4fe62:	9c                   	pushf
   4fe63:	60                   	pusha
   4fe64:	06                   	push   es
   4fe65:	1e                   	push   ds
   4fe66:	07                   	pop    es
   4fe67:	fc                   	cld
   4fe68:	e8 6a 06 00 00       	call   0x504d7
   4fe6d:	07                   	pop    es
   4fe6e:	61                   	popa
   4fe6f:	9d                   	popf
   4fe70:	e9 c3 4d fd ff       	jmp    0x24c38
; BIGI/BIGI.EXE SHA256 6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb base file offset 0x8400
   6baa0:	0f b6 05 14 45 02 00 	movzx  eax,BYTE PTR ds:0x24514
   6baa7:	0f ba e0 07          	bt     eax,0x7
   6baab:	73 22                	jae    0x6bacf
   6baad:	83 3d c8 1c 03 00 01 	cmp    DWORD PTR ds:0x31cc8,0x1
   6bab4:	75 0c                	jne    0x6bac2
   6bab6:	f7 05 d0 1c 03 00 ff 	test   DWORD PTR ds:0x31cd0,0xfff
   6babd:	0f 00 00
   6bac0:	75 0d                	jne    0x6bacf
   6bac2:	66 f7 05 79 13 03 00 	test   WORD PTR ds:0x31379,0xff
   6bac9:	ff 00
   6bacb:	75 02                	jne    0x6bacf
   6bacd:	eb 42                	jmp    0x6bb11
   6bacf:	be 6c b7 07 00       	mov    esi,0x7b76c
   6bad4:	81 c6 c0 00 00 00    	add    esi,0xc0
   6bada:	c7 46 0b 01 00 00 00 	mov    DWORD PTR [esi+0xb],0x1
   6bae1:	b8 00 00 00 00       	mov    eax,0x0
   6bae6:	b9 80 3e 00 00       	mov    ecx,0x3e80
   6baeb:	bf 00 00 0a 00       	mov    edi,0xa0000
   6baf0:	2b 3d 98 04 01 00    	sub    edi,DWORD PTR ds:0x10498
   6baf6:	f3 ab                	rep stos DWORD PTR es:[edi],eax
   6baf8:	b8 00 00 00 00       	mov    eax,0x0
   6bafd:	b9 00 01 00 00       	mov    ecx,0x100
   6bb02:	be 43 00 01 00       	mov    esi,0x10043
   6bb07:	e8 a8 4b f9 ff       	call   0x6b4
   6bb0c:	e9 f2 0a 00 00       	jmp    0x6c603
   6bb11:	e8 02 b6 fb ff       	call   0x27118
   6bb16:	e8 1f b7 fb ff       	call   0x2723a
   6bb1b:	e8 34 b8 fb ff       	call   0x27354
   6bb20:	e8 77 b9 fb ff       	call   0x2749c
   6bb25:	e8 6a fd ff ff       	call   0x6b894
   6bb2a:	83 3d 00 00 01 00 00 	cmp    DWORD PTR ds:0x10000,0x0
   6bb31:	74 4b                	je     0x6bb7e
   6bb33:	83 3d 00 00 01 00 01 	cmp    DWORD PTR ds:0x10000,0x1
   6bb3a:	74 61                	je     0x6bb9d
   6bb3c:	83 3d 00 00 01 00 02 	cmp    DWORD PTR ds:0x10000,0x2
   6bb43:	74 77                	je     0x6bbbc
   6bb45:	83 3d 00 00 01 00 03 	cmp    DWORD PTR ds:0x10000,0x3
   6bb4c:	0f 84 86 00 00 00    	je     0x6bbd8
   6bb52:	83 3d 00 00 01 00 04 	cmp    DWORD PTR ds:0x10000,0x4
   6bb59:	0f 84 91 00 00 00    	je     0x6bbf0
   6bb5f:	83 3d 00 00 01 00 05 	cmp    DWORD PTR ds:0x10000,0x5
   6bb66:	0f 84 9c 00 00 00    	je     0x6bc08
   6bb6c:	83 3d 00 00 01 00 06 	cmp    DWORD PTR ds:0x10000,0x6
   6bb73:	0f 84 a7 00 00 00    	je     0x6bc20
   6bb79:	e9 73 0a 00 00       	jmp    0x6c5f1
   6bb7e:	e8 7f de ff ff       	call   0x69a02
   6bb83:	0f 83 a3 00 00 00    	jae    0x6bc2c
   6bb89:	c7 05 00 00 01 00 01 	mov    DWORD PTR ds:0x10000,0x1
   6bb90:	00 00 00
   6bb93:	e8 dd df ff ff       	call   0x69b75
   6bb98:	e9 8f 00 00 00       	jmp    0x6bc2c
   6bb9d:	e8 ee e3 ff ff       	call   0x69f90
   6bba2:	0f 83 84 00 00 00    	jae    0x6bc2c
   6bba8:	c7 05 00 00 01 00 02 	mov    DWORD PTR ds:0x10000,0x2
   6bbaf:	00 00 00
   6bbb2:	e8 1a e5 ff ff       	call   0x6a0d1
   6bbb7:	eb 73                	jmp    0x6bc2c
   6bbb9:	90                   	nop
   6bbba:	90                   	nop
   6bbbb:	90                   	nop
   6bbbc:	e8 ab e5 ff ff       	call   0x6a16c
   6bbc1:	73 69                	jae    0x6bc2c
   6bbc3:	90                   	nop
   6bbc4:	90                   	nop
   6bbc5:	90                   	nop
   6bbc6:	90                   	nop
   6bbc7:	c7 05 00 00 01 00 03 	mov    DWORD PTR ds:0x10000,0x3
   6bbce:	00 00 00
   6bbd1:	e8 56 e8 ff ff       	call   0x6a42c
   6bbd6:	eb 54                	jmp    0x6bc2c
   6bbd8:	e8 f0 e8 ff ff       	call   0x6a4cd
   6bbdd:	73 4d                	jae    0x6bc2c
   6bbdf:	c7 05 00 00 01 00 04 	mov    DWORD PTR ds:0x10000,0x4
   6bbe6:	00 00 00
   6bbe9:	e8 8c ea ff ff       	call   0x6a67a
   6bbee:	eb 3c                	jmp    0x6bc2c
   6bbf0:	e8 44 eb ff ff       	call   0x6a739
   6bbf5:	73 35                	jae    0x6bc2c
   6bbf7:	c7 05 00 00 01 00 05 	mov    DWORD PTR ds:0x10000,0x5
   6bbfe:	00 00 00
   6bc01:	e8 fc ec ff ff       	call   0x6a902
   6bc06:	eb 24                	jmp    0x6bc2c
   6bc08:	e8 a0 ed ff ff       	call   0x6a9ad
   6bc0d:	73 1d                	jae    0x6bc2c
   6bc0f:	c7 05 00 00 01 00 06 	mov    DWORD PTR ds:0x10000,0x6
   6bc16:	00 00 00
   6bc19:	e8 5d ef ff ff       	call   0x6ab7b
   6bc1e:	eb 0c                	jmp    0x6bc2c
   6bc20:	e8 0e f0 ff ff       	call   0x6ac33
   6bc25:	73 05                	jae    0x6bc2c
   6bc27:	e9 c5 09 00 00       	jmp    0x6c5f1
   6bc2c:	e9 bf 09 00 00       	jmp    0x6c5f0
   6c5f1:	be 6c b7 07 00       	mov    esi,0x7b76c
   6c5f6:	81 c6 c0 00 00 00    	add    esi,0xc0
   6c5fc:	c7 46 0b 00 00 00 00 	mov    DWORD PTR [esi+0xb],0x0
   6c603:	e8 65 f2 ff ff       	call   0x6b86d
   6c608:	c6 05 ed 2c 03 00 01 	mov    BYTE PTR ds:0x32ced,0x1
   6c60f:	c6 05 eb 2c 03 00 00 	mov    BYTE PTR ds:0x32ceb,0x0
   6c616:	c3                   	ret
   6c684:	e9 17 f4 ff ff       	jmp    0x6baa0
; wrf/BIGI/ASIZ1.PAR bytes 20936 SHA256 8825b8826b76c7c008cc28937817cf3fb561aced3c688a80dd943dae41dd0273
; wrf/BIGI/ASIZ2.PAR bytes 20788 SHA256 c32884b4f2e734ca5d2ec3fe4c4de5aa82b7361bc4090d64304f64b17cbe6082
; wrf/BIGI/ASIZ3.PAR bytes 18568 SHA256 357f92121d3bef0532b6ed38fd77d6927cb1b483eb090d9ad41133784dfa39d8
; wrf/BIGI/ASIZ4.PAR bytes 17452 SHA256 888c5149b61e4b8ad868f58be2e938ac9775e86b228a4f3eee3c8ae7bac6268e
; wrf/BIGI/ASIZ5.PAR bytes 18952 SHA256 f97f909eb6e0bec010fee85eb1d4d212354b48f83552c30cb2b7508f8260a142
; wrf/BIGI/ASIZ6.PAR bytes 21236 SHA256 48f4cfa34686e8e355a7960db553e114eda92a2d24a46c3fc7df061a62d12184
; wrf/BIGI/ASIZ7.PAR bytes 19692 SHA256 a46cf9db92df12c8ea9d5892ad3b57d2a31afbb3c94d329373383947ce4cdf9a
; wrf/BIGI/ASIZ8.PAR bytes 18940 SHA256 14262431e2a24f2108cb94d900c7eec242d81811c451cbf243d86d6e82af113d
; wrf/BIGI/ASIZ9.RAW bytes 110000 SHA256 38e38281f27c95bfd55df77afa43795fa22c8698498a8e7f43f2be9102cb4a19
; wrf/BIGI/BIZLOGO.RAW bytes 35468 SHA256 e045cc407c6f54e0041ae53349b9809705ff9450c295ffa353d994ec7fca8e0f
; wrf/BIGI/BI_BG0.RAW bytes 64800 SHA256 d82554d156191f3e619912453a3cd5cbb9438b52bd32b44e6d6bf7248df1ddb9
; wrf/BIGI/BI_BG1.RAW bytes 64800 SHA256 4fd7e44d6b29c4a5d4950f752f6ba6fb48d5faacc63a01f492fcf8d766f4fbd2
; wrf/BIGI/GIRL600.RAW bytes 192800 SHA256 cfdfb9f6a8bb3d5f0112f43554a2a397d17e34932282ac40c287adb3a164e6fb
; wrf/BIGI/INTROBCK.RAW bytes 128800 SHA256 bc11135c6fb619f2ac7a8e9ccc3eb62b0496721ba0cbf23af4400279494664f2
; wrf/BIGI/INTROP1.PAR bytes 69136 SHA256 518046fd5969ec57cafef252a6d861277e6850b37ee3dd549e593b90c9d88e3b
; wrf/BIGI/INTROP2.PAR bytes 41776 SHA256 dbae035887840ab6567f1e190763d63f558e738f5f622b4dcd7c7b638ac8e860
; wrf/BIGI/INTROP3.RAW bytes 148000 SHA256 9cce36eddd566dd69b3185d6de5bd341a8ecb283723f5ddb81583e51289809b9
; wrf/BIGI/KOSHF.PAR bytes 26276 SHA256 74fd54d584751315ac6322cbdda946157cb2caebb70529c27c39c3bfa6fa933c
; wrf/BIGI/MATF.PAR bytes 22156 SHA256 c6d6ad186ae1e102c631333157c134a1c6eb70502bac910c37b2b45cdc867a60
; wrf/BIGI/SMILSZ1.PAR bytes 78016 SHA256 e5c87144842d0c831e755422d0021bf13a1a3b54966d30cca7f2511320cc547e
; wrf/BIGI/SMILSZ2.PAR bytes 78024 SHA256 614c5f064bc4116e57247c91d913b7e9daa4e748161cdc4b839f67918e5587ae
; wrf/BIGI/TITLE.RAW bytes 34400 SHA256 e6a04d3cc870b4ea0d8c59d782393e0109a810b9cc74503604d3f98a598496c2
; wrf/MUSIC/TRACK19.WAV bytes 4965116 SHA256 b150fe04900e26e62fae90550e060bdfe2d2c38b1c14af4db8920a87b618761a
