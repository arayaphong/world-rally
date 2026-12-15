// rea decompile_all
// name: FUN_1000_02c5
// address: 0x102c5
// body: available
// range: 0x102c5-0x10303 inclusive
// range: 0x10360-0x10410 inclusive
// non_contiguous: true
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


/* WARNING: Instruction at (ram,0x00010362) overlaps instruction at (ram,0x00010361)
    */

undefined2 * __cdecl16far FUN_1000_02c5(void)

{
  uint *puVar1;
  char *pcVar2;
  undefined2 *puVar3;
  char cVar4;
  undefined2 *puVar5;
  code *pcVar6;
  byte bVar7;
  undefined1 uVar8;
  undefined1 *in_AX;
  undefined2 *puVar9;
  undefined2 *puVar10;
  uint uVar11;
  uint in_CX;
  uint uVar12;
  int iVar13;
  uint unaff_BP;
  undefined2 *unaff_SI;
  uint uVar14;
  int unaff_DI;
  char *pcVar15;
  undefined2 *puVar16;
  undefined2 unaff_ES;
  undefined2 *unaff_SS;
  undefined2 unaff_DS;
  bool bVar17;
  bool bVar18;
  undefined1 uStack0000;
  uint in_stack_00000002;
  
  bVar18 = in_AX == &uStack0000;
  bVar17 = false;
  if (in_AX < &uStack0000) {
    unaff_DS = 0x24ef;
    puVar9 = (undefined2 *)-((int)in_AX - (int)&uStack0000);
    if (DAT_24ef_036e <= puVar9 && -(int)DAT_24ef_036e != (int)in_AX - (int)&uStack0000) {
      return puVar9;
    }
    bVar17 = unaff_SS < DAT_24ef_0334;
    bVar18 = unaff_SS == DAT_24ef_0334;
    if (!bVar18) {
      return unaff_SS;
    }
  }
  uVar11 = 0x1000;
  puVar9 = (undefined2 *)0x1;
  puVar10 = (undefined2 *)FUN_1000_0f55();
  if (bVar18) {
    bVar7 = FUN_1000_1018(puVar9);
    *(byte *)(unaff_BP - 2) = bVar7;
    uVar12 = (uint)bVar7;
    uVar11 = 0;
    bVar17 = uVar12 == 0x72;
  }
  else {
    puVar1 = (uint *)(unaff_BP + unaff_DI + 0x20);
    iVar13 = (unaff_BP & 3) - (*puVar1 & 3);
    *puVar1 = *puVar1 + (uint)(0 < iVar13) * iVar13;
    pcVar15 = (char *)(unaff_DI + -1);
    bVar18 = pcVar15 == (char *)0x0;
    if (bVar17 || bVar18) {
      pcVar2 = (char *)((int)puVar9 + (int)unaff_SI + 1);
      *pcVar2 = *pcVar2 + '\x01';
      bVar18 = *pcVar2 == '\0';
    }
    else if (!bVar17) {
      cVar4 = in(uVar11);
      *pcVar15 = cVar4;
      out(*unaff_SI,uVar11);
      if (!bVar18) {
        puVar16 = puVar10;
        for (uVar12 = in_stack_00000002 >> 1; uVar12 != 0; uVar12 = uVar12 - 1) {
          puVar5 = puVar16;
          puVar16 = puVar16 + 1;
          puVar3 = puVar9;
          puVar9 = puVar9 + 1;
          *puVar5 = *puVar3;
        }
        for (uVar12 = (uint)((in_stack_00000002 & 1) != 0); uVar12 != 0; uVar12 = uVar12 - 1) {
          puVar5 = puVar16;
          puVar16 = (undefined2 *)((int)puVar16 + 1);
          puVar3 = puVar9;
          puVar9 = (undefined2 *)((int)puVar9 + 1);
          *(undefined1 *)puVar5 = *(undefined1 *)puVar3;
        }
        return puVar10;
      }
      if (((uint)puVar10 | 10) != 0) {
        iVar13 = 0;
        uVar11 = FUN_1000_4480(unaff_DS);
        iVar13 = iVar13 + (uint)(0xfe0b < uVar11);
        uVar11 = FUN_1000_44a0();
        if (iVar13 == 0 && uVar11 == 0) {
          bVar17 = 0xfffe < uVar11;
          uVar11 = uVar11 + 1;
          iVar13 = iVar13 + (uint)bVar17;
        }
        do {
          pcVar6 = (code *)swi(0x21);
          (*pcVar6)();
          bVar17 = uVar11 != 0;
          uVar11 = uVar11 - 1;
          iVar13 = iVar13 + -1 + (uint)bVar17;
        } while (uVar11 != 0 || iVar13 != 0);
      }
      return (undefined2 *)0x0;
    }
    uVar8 = in(0x31);
    uVar12 = CONCAT11((char)((uint)puVar10 >> 8),uVar8);
    pcVar2 = pcVar15;
    *pcVar2 = *pcVar2 >> ((byte)in_CX & 0x1f);
    bVar17 = (in_CX & 0x1f) != 0;
    bVar17 = (bool)(!bVar17 & bVar18 | (bVar17 && *pcVar2 == '\0'));
  }
  if (((!bVar17) && (uVar12 != 0x77)) && (uVar12 != 0x61)) {
    FUN_1000_1029();
    return (undefined2 *)0x0;
  }
  cVar4 = *(char *)((int)puVar9 + 1);
  uVar12 = uVar11 | 3;
  if (cVar4 == '+') {
    uVar14 = uVar11 | 0x43;
    if (*(char *)(puVar9 + 1) != 'b') {
      if (*(char *)(puVar9 + 1) == 't') goto LAB_1000_03eb;
      bVar17 = DAT_24ef_04f9 == 0x200;
      uVar11 = uVar12;
LAB_1000_03ae:
      uVar12 = uVar11;
      if (!bVar17) goto LAB_1000_03eb;
    }
    uVar12 = uVar14;
  }
  else {
    uVar14 = uVar11 | 0x40;
    if (cVar4 == 'b') {
      uVar12 = uVar14;
      if (*(char *)(puVar9 + 1) != '+') goto LAB_1000_03eb;
      uVar14 = CONCAT11((char)(uVar11 >> 8),(char)uVar14) | 3;
    }
    else {
      if (cVar4 == 't') {
        bVar17 = *(char *)(puVar9 + 1) == '+';
        uVar14 = uVar12;
        goto LAB_1000_03ae;
      }
      uVar12 = uVar11;
      if (DAT_24ef_04f9 != 0x200) goto LAB_1000_03eb;
    }
    uVar12 = uVar14;
  }
LAB_1000_03eb:
  if (*(char *)(unaff_BP - 2) == 'w') {
    puVar9 = (undefined2 *)(uVar12 | 2);
  }
  else if (*(char *)(unaff_BP - 2) == 'a') {
    puVar9 = (undefined2 *)(uVar12 | 0x82);
  }
  else {
    puVar9 = (undefined2 *)(uVar12 | 1);
  }
  return puVar9;
}

