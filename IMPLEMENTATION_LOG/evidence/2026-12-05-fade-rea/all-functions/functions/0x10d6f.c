// rea decompile_all
// name: FUN_1000_0d6f
// address: 0x10d6f
// body: available
// range: 0x10d6f-0x10f3f inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


/* WARNING: This function may have set the stack pointer */

undefined2 FUN_1000_0d6f(void)

{
  uint *puVar1;
  char *pcVar2;
  char *pcVar3;
  undefined1 *puVar4;
  int *piVar5;
  code *pcVar6;
  undefined2 uVar7;
  int iVar8;
  uint uVar9;
  int unaff_BP;
  uint *puVar10;
  uint *puVar11;
  char *pcVar12;
  char *pcVar13;
  undefined1 *puVar14;
  int *piVar15;
  int unaff_DS;
  undefined1 uVar16;
  undefined2 in_stack_0000061c;
  char *in_stack_0000061e;
  undefined1 auStack_7ffe [32766];
  
  DAT_24ef_036e = (char *)0x620;
  DAT_24ef_0370 = (int)register0x00000010 + 0x620;
  uVar9 = (int)register0x00000010 + 0x62fU >> 4;
  uVar16 = 0;
  DAT_24ef_0368 = unaff_DS;
  if (DAT_24ef_036c == '\0') {
    if (*(int *)0x2 + 0xdb11U <= uVar9) {
      uVar9 = 0x1000;
      in_stack_0000061e = (char *)0x1000;
      in_stack_0000061c = 0xdc5;
      FUN_1000_0f55();
    }
    DAT_24ef_0366 = uVar9 << 4;
    if (DAT_24ef_0366 == 0) {
      DAT_24ef_0366 = -2;
    }
    uVar16 = uVar9 + 0x24ef == DAT_24ef_0368;
    pcVar6 = (code *)swi(0x21);
    (*pcVar6)();
  }
  pcVar12 = (char *)0x81;
  uVar9 = (uint)*(byte *)0x80;
  do {
    if (uVar9 == 0) break;
    uVar9 = uVar9 - 1;
    pcVar2 = pcVar12;
    pcVar12 = pcVar12 + 1;
    uVar16 = *pcVar2 == ' ';
  } while ((bool)uVar16);
  pcVar12 = pcVar12 + -1;
  DAT_24ef_0388 = DAT_24ef_036e;
  DAT_24ef_038a = 0x24ef;
  pcVar13 = DAT_24ef_036e;
  if (!(bool)uVar16) {
    for (iVar8 = uVar9 + 1; iVar8 != 0; iVar8 = iVar8 + -1) {
      pcVar3 = pcVar13;
      pcVar13 = pcVar13 + 1;
      pcVar2 = pcVar12;
      pcVar12 = pcVar12 + 1;
      *pcVar3 = *pcVar2;
    }
  }
  *pcVar13 = '\0';
  pcVar13[1] = '\0';
  pcVar13 = pcVar13 + 1;
  pcVar6 = (code *)swi(0x21);
  uVar7 = (*pcVar6)();
  DAT_24ef_036a = (byte)uVar7;
  DAT_24ef_036b = (undefined1)((uint)uVar7 >> 8);
  DAT_24ef_036e = pcVar13;
  if (2 < DAT_24ef_036a) {
    uVar7 = *(undefined2 *)0x2c;
    puVar10 = (uint *)0x0;
    unaff_BP = 0;
    do {
      if (((*puVar10 | 0x2020) == 0x6f6e) && (puVar10[1] == 0x3738)) {
        unaff_BP = unaff_BP + 1;
      }
      do {
        puVar11 = puVar10;
        puVar10 = (uint *)((int)puVar11 + 1);
      } while ((char)*puVar11 != '\0');
    } while ((char)*puVar10 != '\0');
    puVar11 = puVar11 + 2;
    do {
      uVar9 = *puVar11;
      pcVar2 = DAT_24ef_036e;
      DAT_24ef_036e = DAT_24ef_036e + 1;
      puVar1 = puVar11;
      puVar11 = (uint *)((int)puVar11 + 1);
      *pcVar2 = (char)*puVar1;
    } while ((char)uVar9 != '\0');
  }
  DAT_24ef_038e = 0x24ef;
  puVar14 = (undefined1 *)0x606;
  DAT_24ef_0376 = unaff_BP;
  DAT_24ef_038c = pcVar13;
  for (iVar8 = 0x1a; iVar8 != 0; iVar8 = iVar8 + -1) {
    puVar4 = puVar14;
    puVar14 = puVar14 + 1;
    *puVar4 = 0;
  }
  if (DAT_24ef_0378 == 0) {
    DAT_24ef_0378 = 0xf49;
    DAT_24ef_037a = 0x1000;
    DAT_24ef_037c = 0xf49;
    DAT_24ef_037e = 0x1000;
    DAT_24ef_0380 = 0xf49;
    DAT_24ef_0382 = 0x1000;
  }
  uVar16 = 1;
  DAT_24ef_0384 = 0xf48;
  DAT_24ef_0386 = 0x1000;
  FUN_1000_4364();
  uVar7 = FUN_1000_42e1();
  piVar15 = (int *)0x0;
  iVar8 = 0x10;
  do {
    if (iVar8 == 0) break;
    iVar8 = iVar8 + -1;
    piVar5 = piVar15;
    piVar15 = piVar15 + 1;
    uVar16 = *piVar5 == 0x101;
  } while ((bool)uVar16);
  if (!(bool)uVar16) {
    DAT_24ef_069c = 0xd36;
    DAT_24ef_069a = 0x1000;
    pcVar6 = (code *)swi(0x21);
    DAT_24ef_069e = uVar7;
    (*pcVar6)();
    do {
      pcVar2 = in_stack_0000061e;
      in_stack_0000061e = in_stack_0000061e + 1;
    } while (*pcVar2 != '\0');
    pcVar6 = (code *)swi(0x21);
    (*pcVar6)();
  }
  if (DAT_24ef_035e != '\0') {
    pcVar6 = (code *)swi(0x21);
    (*pcVar6)();
  }
  FUN_1000_4382();
  pcVar6 = (code *)swi(0x21);
  uVar7 = (*pcVar6)();
  return uVar7;
}

