// rea decompile_all
// name: FUN_1000_2ece
// address: 0x12ece
// body: available
// range: 0x12e67-0x1304d inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


undefined4 __cdecl16near FUN_1000_2ece(void)

{
  ulong uVar1;
  long lVar2;
  uint uVar3;
  uint uVar4;
  uint uVar5;
  uint uVar6;
  int iVar7;
  int iVar8;
  uint uVar9;
  uint *unaff_SI;
  uint *puVar10;
  uint *puVar11;
  uint *unaff_DI;
  uint uVar12;
  undefined2 unaff_DS;
  bool bVar13;
  bool bVar14;
  undefined1 auStack_26 [8];
  undefined1 local_1e [8];
  uint local_16;
  uint local_14;
  uint local_12;
  uint local_10;
  uint local_e;
  
  uVar3 = unaff_SI[4];
  uVar12 = unaff_DI[4];
  iVar8 = 0;
  puVar10 = unaff_SI;
  if (*unaff_SI != 0) goto LAB_1000_2f03;
  iVar8 = 1;
  if (unaff_SI[1] != 0) goto LAB_1000_2f03;
  iVar8 = 2;
  if (unaff_SI[2] != 0) goto LAB_1000_2f03;
  iVar7 = 3;
  uVar4 = unaff_SI[3];
  bVar14 = uVar4 == 0x8000;
  do {
    if (bVar14) {
      if ((uVar3 & 0x7fff) == 0x7fff) {
        return 0x8000;
      }
      if ((uVar12 & 0x7fff) == 0x7fff) {
        return 0x8000;
      }
      uVar3 = (uVar3 & 0x7fff) + (uVar12 & 0x7fff);
      uVar12 = uVar3 + 0xc001;
      if ((0x3ffe < uVar3) && (0x7ffe < uVar12)) {
        return 0x8000;
      }
      if ((int)uVar12 < -0x40) {
        return 0;
      }
      uVar3 = unaff_DI[3];
      uVar4 = *unaff_DI;
      uVar9 = unaff_DI[1];
      uVar6 = unaff_DI[2];
      if ((int)uVar12 < 0) {
        do {
          uVar5 = uVar3 & 1;
          uVar3 = uVar3 >> 1;
          uVar4 = (uint)(CONCAT12((uVar9 & 1) != 0,uVar4) >> 1);
          uVar12 = uVar12 + 1;
          uVar9 = (uint)(CONCAT12((uVar6 & 1) != 0,uVar9) >> 1);
          uVar6 = (uint)(CONCAT12(uVar5 != 0,uVar6) >> 1);
        } while (uVar12 != 0);
      }
      return CONCAT22(uVar4,uVar3);
    }
    iVar8 = iVar7;
    puVar10 = unaff_SI;
    if (uVar4 == 0) {
      if ((uVar3 & 0x7fff) == 0) {
        return 0;
      }
      uVar3 = uVar3 & 0x7fff;
    }
LAB_1000_2f03:
    unaff_SI = unaff_DI;
    iVar7 = iVar8;
    if (((*unaff_SI != 0) || (iVar7 = iVar8 + -1, unaff_SI[1] != 0)) ||
       (iVar7 = iVar8 + -2, unaff_SI[2] != 0)) goto LAB_1000_2f36;
    iVar7 = iVar8 + -3;
    uVar4 = unaff_SI[3];
    bVar14 = true;
    unaff_DI = puVar10;
  } while (uVar4 == 0x8000);
  if ((uVar4 == 0) && ((uVar12 & 0x7fff) == 0)) {
    return 0;
  }
LAB_1000_2f36:
  puVar11 = puVar10;
  if (iVar7 < 0) {
    puVar11 = unaff_SI;
    unaff_SI = puVar10;
  }
  uVar3 = (uVar3 & 0x7fff) + (uVar12 & 0x7fff) + 0xc002;
  if ((-1 < (int)uVar3) && (0x7ffe < uVar3)) {
    return 0x8000;
  }
  if ((int)uVar3 < -0x40) {
    return 0;
  }
  local_e = 0;
  local_10 = 0;
  local_12 = 0;
  local_14 = 0;
  local_16 = 0;
  uVar3 = *puVar11;
  do {
    uVar12 = local_16;
    if (uVar3 != 0) {
      uVar4 = (uint)((ulong)*unaff_SI * (ulong)uVar3);
      uVar1 = (ulong)unaff_SI[1] * (ulong)uVar3 + ((ulong)*unaff_SI * (ulong)uVar3 >> 0x10);
      uVar9 = (uint)uVar1;
      lVar2 = (ulong)unaff_SI[2] * (ulong)uVar3 + (uVar1 >> 0x10);
      uVar6 = (uint)lVar2;
      lVar2 = (ulong)unaff_SI[3] * (ulong)uVar3 + CONCAT22(local_e,(int)((ulong)lVar2 >> 0x10));
      uVar5 = (uint)lVar2;
      uVar12 = uVar4 + local_16;
      uVar4 = (uint)CARRY2(uVar4,local_16);
      bVar14 = CARRY2(local_14,uVar9);
      uVar9 = local_14 + uVar9;
      local_14 = uVar9 + uVar4;
      uVar4 = (uint)(bVar14 || CARRY2(uVar9,uVar4));
      bVar14 = CARRY2(local_12,uVar6);
      uVar6 = local_12 + uVar6;
      local_12 = uVar6 + uVar4;
      uVar4 = (uint)(bVar14 || CARRY2(uVar6,uVar4));
      bVar14 = CARRY2(local_10,uVar5);
      uVar5 = local_10 + uVar5;
      local_10 = uVar5 + uVar4;
      local_e = (int)((ulong)lVar2 >> 0x10) + (uint)(bVar14 || CARRY2(uVar5,uVar4));
    }
    local_16 = local_16 | uVar12;
  } while (auStack_26 != local_1e);
  uVar3 = 0;
  uVar12 = 0;
  uVar4 = 0;
  iVar8 = 0;
  do {
    iVar7 = iVar8;
    bVar14 = CARRY2(local_10,local_10);
    local_10 = local_10 * 2;
    bVar13 = CARRY2(local_e,local_e);
    uVar9 = local_e * 2;
    local_e = uVar9 + bVar14;
    uVar9 = (uint)(bVar13 || CARRY2(uVar9,(uint)bVar14));
    bVar14 = CARRY2(uVar3,uVar3);
    uVar6 = uVar3 * 2;
    uVar3 = uVar6 + uVar9;
    uVar9 = (uint)(bVar14 || CARRY2(uVar6,uVar9));
    bVar14 = CARRY2(uVar12,uVar12);
    uVar6 = uVar12 * 2;
    uVar12 = uVar6 + uVar9;
    uVar9 = (uint)(bVar14 || CARRY2(uVar6,uVar9));
    bVar14 = CARRY2(uVar4,uVar4);
    uVar6 = uVar4 * 2;
    bVar13 = bVar14 || CARRY2(uVar6,uVar9);
    uVar4 = uVar6 + uVar9;
    if (iVar7 + -1 < 0) break;
    iVar8 = iVar7 + -1;
  } while (!bVar14 && !CARRY2(uVar6,uVar9));
  if (iVar7 == 0) {
    iVar7 = 0;
    uVar9 = uVar3;
    uVar6 = local_e;
    uVar5 = uVar12;
    do {
      uVar3 = uVar4 & 1;
      uVar4 = uVar4 >> 1;
      uVar12 = (uint)(CONCAT12(uVar3 != 0,uVar5) >> 1);
      uVar3 = (uint)(CONCAT12((uVar5 & 1) != 0,uVar9) >> 1);
      local_e = (uint)(CONCAT12((uVar9 & 1) != 0,uVar6) >> 1);
      local_16 = local_16 + ((uVar6 & 1) != 0);
      iVar7 = iVar7 + 1;
      uVar9 = uVar3;
      uVar6 = local_e;
      uVar5 = uVar12;
    } while (iVar7 < 0);
    bVar13 = false;
  }
  uVar9 = (uint)(CONCAT12(bVar13,uVar4) >> 1);
  uVar6 = (uint)(CONCAT12((uVar3 & 1) != 0,local_e) >> 1);
  if ((local_e & 1) != 0) {
    bVar14 = false;
    if ((local_16 == 0) && (bVar14 = false, iVar7 != 0)) {
      bVar14 = (local_e & 2) == 0;
    }
    bVar13 = CARRY2(uVar6,(uint)!bVar14);
    uVar6 = uVar6 + !bVar14;
    uVar3 = (uint)CARRY2((uint)(CONCAT12((uVar4 & 1) != 0,uVar12) >> 1),
                         (uint)CARRY2((uint)(CONCAT12((uVar12 & 1) != 0,uVar3) >> 1),(uint)bVar13));
    bVar14 = CARRY2(uVar9,uVar3);
    uVar9 = uVar9 + uVar3;
    if (bVar14) {
      uVar9 = CONCAT11(0x80,(char)uVar9);
    }
  }
  return CONCAT22(uVar6,uVar9);
}

