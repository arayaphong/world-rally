// rea decompile_all
// name: FUN_1000_49f1
// address: 0x149f1
// body: available
// range: 0x149f1-0x14abb inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


int __cdecl16far FUN_1000_49f1(void)

{
  bool bVar1;
  uint in_AX;
  uint uVar2;
  int iVar3;
  int iVar4;
  uint uVar5;
  
  if ((in_AX == 0) || (0xffea < in_AX)) {
    return 0;
  }
  bVar1 = false;
  iVar4 = 0;
  uVar5 = in_AX + 1 & 0xfffe;
  do {
    uVar2 = uVar5;
    if (uVar5 < 6) {
      uVar2 = 6;
    }
    if (DAT_24ef_05ba < uVar2) {
      uVar2 = DAT_24ef_05b8;
      if (DAT_24ef_05b8 == 0) {
        DAT_24ef_05ba = DAT_24ef_05b8;
        goto LAB_1000_4a3b;
      }
    }
    else {
      DAT_24ef_05ba = 0;
LAB_1000_4a3b:
      uVar2 = DAT_24ef_05b6;
    }
    for (; uVar2 != 0; uVar2 = *(uint *)(uVar2 + 4)) {
      DAT_24ef_05b8 = uVar2;
      iVar4 = FUN_1000_4b40();
      if (iVar4 != 0) {
        DAT_24ef_0618 = 0;
        return iVar4;
      }
      if (DAT_24ef_05ba < *(uint *)(uVar2 + 10)) {
        DAT_24ef_05ba = *(uint *)(uVar2 + 10);
      }
      iVar4 = 0;
    }
    if ((bVar1) || (iVar3 = FUN_1000_4f86(), iVar3 == 0)) {
      iVar3 = FUN_1000_50d1();
      if (iVar3 == 0) {
        DAT_24ef_0618 = 0;
        return iVar4;
      }
      bVar1 = false;
    }
    else {
      bVar1 = true;
    }
  } while( true );
}

