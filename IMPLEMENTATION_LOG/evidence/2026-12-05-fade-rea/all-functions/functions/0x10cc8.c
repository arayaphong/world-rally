// rea decompile_all
// name: entry
// address: 0x10cc8
// body: available
// range: 0x10cc8-0x10cca inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


/* WARNING: Stack frame is not setup normally: Input value of stackpointer is not used */
/* WARNING: This function may have set the stack pointer */

undefined2 entry(void)

{
  uint *puVar1;
  char *pcVar2;
  char *pcVar3;
  undefined1 *puVar4;
  int *piVar5;
  code *pcVar6;
  undefined2 uVar7;
  uint uVar8;
  int iVar9;
  undefined1 *puVar10;
  undefined2 *puVar11;
  undefined2 *puVar12;
  undefined2 *puVar13;
  undefined2 *puVar14;
  int unaff_BP;
  uint *puVar15;
  uint *puVar16;
  char *pcVar17;
  char *pcVar18;
  undefined1 *puVar19;
  int *piVar20;
  int unaff_DS;
  undefined1 uVar21;
  
  DAT_24ef_036e = (char *)0x620;
  puVar10 = (undefined1 *)0xe20;
  DAT_24ef_0370 = 0xe20;
  iVar9 = 0xe2;
  uVar21 = 0;
  DAT_24ef_0368 = unaff_DS;
  if (DAT_24ef_036c == '\0') {
    if (*(int *)0x2 + 0xdb11U < 0xe3) {
      iVar9 = 0x1000;
      uRam00025d0e = 0x1000;
      uRam00025d0c = 0xdc5;
      FUN_1000_0f55();
    }
    puVar10 = (undefined1 *)0xe20;
    DAT_24ef_0366 = iVar9 << 4;
    if (DAT_24ef_0366 == 0) {
      DAT_24ef_0366 = -2;
    }
    uVar21 = iVar9 + 0x24ef == DAT_24ef_0368;
    pcVar6 = (code *)swi(0x21);
    (*pcVar6)();
  }
  pcVar17 = (char *)0x81;
  uVar8 = (uint)*(byte *)0x80;
  do {
    if (uVar8 == 0) break;
    uVar8 = uVar8 - 1;
    pcVar2 = pcVar17;
    pcVar17 = pcVar17 + 1;
    uVar21 = *pcVar2 == ' ';
  } while ((bool)uVar21);
  pcVar17 = pcVar17 + -1;
  DAT_24ef_0388 = DAT_24ef_036e;
  DAT_24ef_038a = 0x24ef;
  pcVar18 = DAT_24ef_036e;
  if (!(bool)uVar21) {
    for (iVar9 = uVar8 + 1; iVar9 != 0; iVar9 = iVar9 + -1) {
      pcVar3 = pcVar18;
      pcVar18 = pcVar18 + 1;
      pcVar2 = pcVar17;
      pcVar17 = pcVar17 + 1;
      *pcVar3 = *pcVar2;
    }
  }
  *pcVar18 = '\0';
  pcVar18[1] = '\0';
  pcVar18 = pcVar18 + 1;
  pcVar6 = (code *)swi(0x21);
  uVar7 = (*pcVar6)();
  DAT_24ef_036a = (byte)uVar7;
  DAT_24ef_036b = (undefined1)((uint)uVar7 >> 8);
  DAT_24ef_036e = pcVar18;
  if (2 < DAT_24ef_036a) {
    uVar7 = *(undefined2 *)0x2c;
    puVar15 = (uint *)0x0;
    unaff_BP = 0;
    do {
      if (((*puVar15 | 0x2020) == 0x6f6e) && (puVar15[1] == 0x3738)) {
        unaff_BP = unaff_BP + 1;
      }
      do {
        puVar16 = puVar15;
        puVar15 = (uint *)((int)puVar16 + 1);
      } while ((char)*puVar16 != '\0');
    } while ((char)*puVar15 != '\0');
    puVar16 = puVar16 + 2;
    do {
      uVar8 = *puVar16;
      pcVar2 = DAT_24ef_036e;
      DAT_24ef_036e = DAT_24ef_036e + 1;
      puVar1 = puVar16;
      puVar16 = (uint *)((int)puVar16 + 1);
      *pcVar2 = (char)*puVar1;
    } while ((char)uVar8 != '\0');
  }
  DAT_24ef_038e = 0x24ef;
  puVar19 = (undefined1 *)0x606;
  DAT_24ef_0376 = unaff_BP;
  DAT_24ef_038c = pcVar18;
  for (iVar9 = 0x1a; iVar9 != 0; iVar9 = iVar9 + -1) {
    puVar4 = puVar19;
    puVar19 = puVar19 + 1;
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
  uVar21 = 1;
  *(undefined2 *)(puVar10 + -2) = 0;
  DAT_24ef_0384 = 0xf48;
  DAT_24ef_0386 = 0x1000;
  *(undefined2 *)(puVar10 + -4) = 0x1000;
  *(undefined2 *)(puVar10 + -6) = 0xec8;
  FUN_1000_4364();
  *(undefined2 *)(puVar10 + -4) = 0x1000;
  *(undefined2 *)(puVar10 + -6) = 0xecd;
  uVar7 = FUN_1000_42e1();
  puVar11 = (undefined2 *)(puVar10 + -2);
  *(undefined2 *)(puVar10 + -4) = uVar7;
  piVar20 = (int *)0x0;
  iVar9 = 0x10;
  do {
    if (iVar9 == 0) break;
    iVar9 = iVar9 + -1;
    piVar5 = piVar20;
    piVar20 = piVar20 + 1;
    uVar21 = *piVar5 == 0x101;
  } while ((bool)uVar21);
  uVar7 = *(undefined2 *)(puVar10 + -4);
  if (!(bool)uVar21) {
    DAT_24ef_069c = 0xd36;
    puVar12 = (undefined2 *)0x69a;
    DAT_24ef_069a = 0x1000;
    pcVar6 = (code *)swi(0x21);
    DAT_24ef_069e = uVar7;
    (*pcVar6)();
    pcVar17 = (char *)puVar12[1];
    puVar13 = puVar12 + 2;
    do {
      pcVar2 = pcVar17;
      pcVar17 = pcVar17 + 1;
    } while (*pcVar2 != '\0');
    pcVar6 = (code *)swi(0x21);
    (*pcVar6)();
    uVar7 = *puVar13;
    puVar11 = puVar13 + 1;
  }
  if (DAT_24ef_035e != '\0') {
    puVar14 = (undefined2 *)((int)puVar11 + -2);
    *(undefined2 *)((int)puVar11 + -2) = uVar7;
    pcVar6 = (code *)swi(0x21);
    (*pcVar6)();
    uVar7 = *puVar14;
    puVar11 = puVar14 + 1;
  }
  *(undefined2 *)((int)puVar11 + -2) = uVar7;
  *(undefined2 *)((int)puVar11 + -4) = 0x1000;
  *(undefined2 *)((int)puVar11 + -6) = 0xf3b;
  FUN_1000_4382();
  pcVar6 = (code *)swi(0x21);
  uVar7 = (*pcVar6)();
  *(undefined2 *)((int)puVar11 + -2) = uVar7;
  return *(undefined2 *)((int)puVar11 + -2);
}

