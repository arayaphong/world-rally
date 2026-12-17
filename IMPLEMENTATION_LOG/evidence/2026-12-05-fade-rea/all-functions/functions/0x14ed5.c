// rea decompile_all
// name: FUN_1000_4ed5
// address: 0x14ed5
// body: available
// range: 0x14ed5-0x14f59 inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


int * __cdecl16near FUN_1000_4ed5(void)

{
  int iVar1;
  int *piVar2;
  int *in_AX;
  int *piVar3;
  int *piVar4;
  
  piVar2 = DAT_24ef_05b6;
  piVar4 = (int *)0x0;
  while ((piVar3 = piVar2, piVar3 != (int *)0x0 && (piVar3 <= in_AX))) {
    piVar4 = piVar3;
    piVar2 = (int *)piVar3[2];
  }
  in_AX[1] = (int)piVar4;
  in_AX[2] = (int)piVar3;
  if (piVar4 == (int *)0x0) {
    DAT_24ef_05b6 = in_AX;
  }
  else {
    piVar4[2] = (int)in_AX;
  }
  if (piVar3 != (int *)0x0) {
    piVar3[1] = (int)in_AX;
  }
  piVar2 = in_AX + 8;
  iVar1 = *in_AX;
  piVar4 = in_AX + 0xb;
  in_AX[8] = 0;
  in_AX[4] = 0;
  in_AX[6] = 0;
  in_AX[7] = 0;
  in_AX[9] = (int)piVar2;
  in_AX[10] = (int)piVar2;
  in_AX[3] = (int)piVar2;
  *piVar4 = iVar1 + -0x16;
  *(undefined2 *)(iVar1 + -0x16 + (int)piVar4) = 0xffff;
  return piVar4;
}

