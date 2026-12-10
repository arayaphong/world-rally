1873-  150caf:	e6 a1                	out    0xa1,al
1874-  150cb1:	80 7e 22 00          	cmp    BYTE PTR [esi+0x22],0x0
1875-  150cb5:	74 05                	je     150cbc <hiscore_run_scene+0x74>
1876:  150cb7:	e8 42 27 ed ff       	call   233fe <hiscore_le_measure_display>
1877-  150cbc:	83 be 03 21 02 00 00 	cmp    DWORD PTR [esi+0x22103],0x0
1878-  150cc3:	74 35                	je     150cfa <hiscore_run_scene+0xb2>
1879-  150cc5:	83 be 75 2b 02 00 13 	cmp    DWORD PTR [esi+0x22b75],0x13
--
1906-  150d2a:	58                   	pop    eax
1907-  150d2b:	80 7e 22 00          	cmp    BYTE PTR [esi+0x22],0x0
1908-  150d2f:	74 05                	je     150d36 <hiscore_run_scene+0xee>
1909:  150d31:	e8 90 2a ed ff       	call   237c6 <hiscore_le_configure_split>
1910-  150d36:	56                   	push   esi
1911-  150d37:	e8 6e f9 ff ff       	call   1506aa <hiscore_timer_prime>
1912-  150d3c:	31 c0                	xor    eax,eax
1993-  150e12:	83 c8 10             	or     eax,0x10
1994-  150e15:	e6 a1                	out    0xa1,al
1995-  150e17:	56                   	push   esi
1996:  150e18:	e8 93 f7 ff ff       	call   1505b0 <hiscore_measure_display>
1997-  150e1d:	58                   	pop    eax
1998-  150e1e:	83 be 03 21 02 00 00 	cmp    DWORD PTR [esi+0x22103],0x0
1999-  150e25:	74 35                	je     150e5c <hiscore_run_scene+0xae>
--
2026-  150e87:	e8 89 07 ed ff       	call   21615 <hiscore_le_calibrate_joystick>
2027-  150e8c:	59                   	pop    ecx
2028-  150e8d:	56                   	push   esi
2029:  150e8e:	e8 22 f8 ff ff       	call   1506b5 <hiscore_configure_split>
2030-  150e93:	56                   	push   esi
2031-  150e94:	e8 77 f9 ff ff       	call   150810 <hiscore_timer_prime>
2032-  150e99:	31 c0                	xor    eax,eax
