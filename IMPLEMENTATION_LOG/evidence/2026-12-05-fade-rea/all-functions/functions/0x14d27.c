// rea decompile_all
// name: FUN_1000_4d27
// address: 0x14d27
// body: available
// range: 0x14d27-0x14d3c inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


/* WARNING: This function may have set the stack pointer */

undefined2 FUN_1000_4d27(void)

{
  char *pcVar1;
  int *piVar2;
  code *pcVar3;
  undefined2 uVar4;
  int iVar5;
  undefined2 extraout_DX;
  int *piVar6;
  undefined2 unaff_SS;
  undefined1 in_ZF;
  undefined2 uStackY_e;
  char *pcStackY_c;
  undefined2 uVar7;
  
  (*DAT_24ef_05c2)(0x1000);
  uVar7 = 0x4d38;
  (*DAT_24ef_05c6)(0x1000);
  piVar6 = (int *)0x0;
  iVar5 = 0x10;
  do {
    if (iVar5 == 0) break;
    iVar5 = iVar5 + -1;
    piVar2 = piVar6;
    piVar6 = piVar6 + 1;
    in_ZF = *piVar2 == 0x101;
  } while ((bool)in_ZF);
  uVar4 = extraout_DX;
  if (!(bool)in_ZF) {
    *(undefined2 *)0x69e = extraout_DX;
    *(undefined2 *)0x69c = 0xd36;
    *(undefined2 *)0x69a = 0x1000;
    pcVar3 = (code *)swi(0x21);
    (*pcVar3)();
    do {
      pcVar1 = pcStackY_c;
      pcStackY_c = pcStackY_c + 1;
    } while (*pcVar1 != '\0');
    pcVar3 = (code *)swi(0x21);
    (*pcVar3)(uVar7);
  }
  if (DAT_24ef_035e != '\0') {
    pcVar3 = (code *)swi(0x21);
    (*pcVar3)();
  }
  FUN_1000_4382(uVar4);
  pcVar3 = (code *)swi(0x21);
  uVar7 = (*pcVar3)();
  return uVar7;
}

