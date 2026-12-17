// rea decompile_all
// name: FUN_1000_28e9
// address: 0x128e9
// body: available
// range: 0x128e9-0x12a83 inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


undefined4 __cdecl16near FUN_1000_28e9(void)

{
  uint uVar1;
  undefined1 uVar2;
  uint in_AX;
  uint uVar3;
  uint uVar4;
  byte bVar6;
  uint uVar5;
  uint uVar7;
  uint uVar8;
  uint in_DX;
  uint uVar9;
  uint uVar10;
  uint uVar11;
  uint uVar12;
  uint uVar13;
  uint *unaff_SI;
  uint *puVar14;
  uint *unaff_DI;
  undefined2 unaff_DS;
  bool bVar15;
  bool bVar16;
  
  if ((unaff_SI[3] == 0) && ((unaff_SI[2] == 0 && unaff_SI[1] == 0) && *unaff_SI == 0)) {
    if (in_AX * 2 == 0) {
      return CONCAT22(*unaff_DI,unaff_DI[3]);
    }
    in_AX = (uint)(CONCAT12(CARRY2(in_AX,in_AX),in_AX * 2) >> 1);
  }
  if (((unaff_DI[3] == 0) && ((unaff_DI[2] == 0 && unaff_DI[1] == 0) && *unaff_DI == 0)) &&
     ((in_DX & 0x7fff) == 0)) {
    return CONCAT22(*unaff_SI,unaff_SI[3]);
  }
  uVar3 = in_AX & 0x7fff;
  bVar15 = CARRY2(in_DX,in_DX);
  uVar7 = (uint)bVar15 * -0x8000 + (uint)CARRY2(in_AX,in_AX) * -0x8000;
  uVar9 = (in_DX & 0x7fff) - uVar3;
  puVar14 = unaff_SI;
  if (uVar9 != 0) {
    if ((in_DX & 0x7fff) < uVar3) {
      uVar9 = -uVar9;
      in_DX = uVar3;
      puVar14 = unaff_DI;
      unaff_DI = unaff_SI;
    }
    if ((0x40 < uVar9) && (uVar9 = CONCAT11((char)(uVar9 >> 8),0x40), bVar15 == 0)) {
      return CONCAT22(*unaff_DI,unaff_DI[3]);
    }
  }
  uVar4 = 0;
  uVar5 = puVar14[1];
  uVar12 = *puVar14;
  uVar11 = puVar14[2];
  uVar3 = puVar14[3];
  while( true ) {
    uVar10 = uVar5;
    bVar6 = (byte)(uVar4 >> 8);
    if (uVar9 < 0x10) break;
    uVar4 = (byte)((byte)uVar4 | bVar6) | uVar12;
    uVar9 = uVar9 - 0x10;
    uVar5 = uVar11;
    uVar12 = uVar10;
    uVar11 = uVar3;
    uVar3 = 0;
  }
  uVar5 = uVar10;
  if (7 < uVar9) {
    uVar4 = CONCAT11((char)uVar12,(byte)uVar4 | bVar6);
    uVar2 = (undefined1)uVar3;
    uVar3 = uVar3 >> 8;
    uVar9 = uVar9 - 8;
    uVar5 = CONCAT11((char)uVar11,(char)(uVar10 >> 8));
    uVar12 = CONCAT11((char)uVar10,(char)(uVar12 >> 8));
    uVar11 = CONCAT11(uVar2,(char)(uVar11 >> 8));
  }
  for (; uVar9 != 0; uVar9 = uVar9 - 1) {
    bVar6 = (byte)(uVar4 >> 8);
    uVar10 = uVar3 & 1;
    uVar3 = uVar3 >> 1;
    uVar8 = uVar5 & 1;
    uVar4 = CONCAT11((char)(CONCAT11((uVar12 & 1) != 0,bVar6) >> 1),(byte)uVar4 | bVar6);
    uVar5 = (uint)(CONCAT12((uVar11 & 1) != 0,uVar5) >> 1);
    uVar12 = (uint)(CONCAT12(uVar8 != 0,uVar12) >> 1);
    uVar11 = (uint)(CONCAT12(uVar10 != 0,uVar11) >> 1);
  }
  if (CARRY2(uVar7,uVar7)) {
    uVar10 = uVar12 - *unaff_DI;
    uVar9 = (uint)(uVar12 < *unaff_DI);
    uVar12 = uVar5 - unaff_DI[1];
    uVar8 = uVar12 - uVar9;
    uVar9 = (uint)(uVar5 < unaff_DI[1] || uVar12 < uVar9);
    uVar5 = uVar11 - unaff_DI[2];
    uVar12 = uVar5 - uVar9;
    uVar9 = (uint)(uVar11 < unaff_DI[2] || uVar5 < uVar9);
    uVar11 = uVar3 - unaff_DI[3];
    uVar5 = uVar11 - uVar9;
    if (uVar3 < unaff_DI[3] || uVar11 < uVar9) {
      uVar13 = ~uVar12;
      uVar12 = ~uVar8;
      uVar11 = ~uVar10;
      bVar15 = (int)uVar4 < 0;
      uVar4 = uVar4 & 0x7fff | (uint)bVar15 << 0xf;
      uVar3 = (uint)bVar15;
      uVar9 = uVar11 + 1;
      uVar10 = uVar9 - uVar3;
      uVar3 = (uint)(uVar11 != 0xffff || uVar9 < uVar3);
      uVar9 = uVar12 + 1;
      uVar8 = uVar9 - uVar3;
      uVar3 = (uint)(uVar12 != 0xffff || uVar9 < uVar3);
      uVar9 = uVar13 + 1;
      uVar12 = uVar9 - uVar3;
      uVar5 = (~uVar5 + 1) - (uint)(uVar13 != 0xffff || uVar9 < uVar3);
    }
    bVar15 = false;
    if (((uVar5 == 0 && uVar12 == 0) && uVar8 == 0) && uVar10 == 0) {
      return CONCAT22(uVar10,uVar5);
    }
  }
  else {
    uVar10 = uVar12 + *unaff_DI;
    uVar9 = (uint)CARRY2(uVar12,*unaff_DI);
    uVar12 = uVar5 + unaff_DI[1];
    uVar8 = uVar12 + uVar9;
    uVar9 = (uint)(CARRY2(uVar5,unaff_DI[1]) || CARRY2(uVar12,uVar9));
    uVar5 = uVar11 + unaff_DI[2];
    uVar12 = uVar5 + uVar9;
    uVar9 = (uint)(CARRY2(uVar11,unaff_DI[2]) || CARRY2(uVar5,uVar9));
    uVar5 = uVar3 + unaff_DI[3];
    bVar15 = CARRY2(uVar3,unaff_DI[3]) || CARRY2(uVar5,uVar9);
    uVar5 = uVar5 + uVar9;
  }
  uVar11 = in_DX * 2 + (uint)bVar15;
  uVar13 = uVar11 >> 1;
  uVar3 = uVar5;
  uVar9 = uVar10;
  if ((uVar11 & 1) == 0) {
    if (uVar13 == 0) goto LAB_1000_2a7c;
    bVar15 = (int)uVar4 < 0;
    uVar4 = uVar4 & 0x7fff | (uint)bVar15 << 0xf;
    do {
      uVar13 = uVar13 - 1;
      if (uVar13 == 0) goto LAB_1000_2a7c;
      uVar9 = uVar10 * 2 + (uint)bVar15;
      uVar3 = (uint)(CARRY2(uVar10,uVar10) || CARRY2(uVar10 * 2,(uint)bVar15));
      bVar15 = CARRY2(uVar8,uVar8);
      uVar11 = uVar8 * 2;
      uVar8 = uVar11 + uVar3;
      uVar3 = (uint)(bVar15 || CARRY2(uVar11,uVar3));
      bVar15 = CARRY2(uVar12,uVar12);
      uVar11 = uVar12 * 2;
      uVar12 = uVar11 + uVar3;
      uVar11 = (uint)(bVar15 || CARRY2(uVar11,uVar3));
      bVar16 = CARRY2(uVar5,uVar5);
      uVar1 = uVar5 * 2;
      bVar15 = bVar16 || CARRY2(uVar1,uVar11);
      uVar3 = uVar1 + uVar11;
      uVar5 = uVar3;
      uVar10 = uVar9;
    } while (!bVar16 && !CARRY2(uVar1,uVar11));
  }
  uVar5 = (uint)(((ulong)uVar3 | 0x10000) >> 1);
  uVar10 = (uint)(CONCAT12((uVar8 & 1) != 0,uVar9) >> 1);
  if (((uVar9 & 1) != 0) && (uVar7 == 0)) {
    bVar15 = CARRY2(uVar4,uVar4);
    if ((uVar4 & 0x7fff) == 0) {
      bVar15 = (uVar9 & 2) != 0;
      uVar10 = uVar10 & 0xfffe | (uint)bVar15;
    }
    bVar16 = CARRY2(uVar10,(uint)bVar15);
    uVar10 = uVar10 + bVar15;
    uVar3 = (uint)CARRY2((uint)(CONCAT12((uVar3 & 1) != 0,uVar12) >> 1),
                         (uint)CARRY2((uint)(CONCAT12((uVar12 & 1) != 0,uVar8) >> 1),(uint)bVar16));
    bVar15 = CARRY2(uVar5,uVar3);
    uVar5 = uVar5 + uVar3;
    if (bVar15) {
      uVar5 = CONCAT11(0x80,(char)uVar5);
    }
  }
LAB_1000_2a7c:
  return CONCAT22(uVar10,uVar5);
}

