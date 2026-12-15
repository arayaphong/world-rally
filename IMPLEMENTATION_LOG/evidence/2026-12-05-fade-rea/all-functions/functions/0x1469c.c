// rea decompile_all
// name: FUN_1000_469c
// address: 0x1469c
// body: available
// range: 0x1469c-0x147a9 inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


uint __cdecl16far FUN_1000_469c(void)

{
  uint in_AX;
  uint uVar1;
  uint uVar2;
  int iVar3;
  uint uVar4;
  uint uVar5;
  uint local_14;
  long local_12;
  
  if ((in_AX == 0) || (0xffe6 < in_AX)) {
    return 0;
  }
  uVar1 = in_AX + 3 & 0xfffe;
LAB_1000_46c2:
  uVar5 = uVar1;
  if (uVar1 < 6) {
    uVar5 = 6;
  }
  if (DAT_24ef_05b4 < uVar5) {
    uVar4 = DAT_24ef_05b2;
  }
  else {
    DAT_24ef_05b4 = 0;
    uVar4 = DAT_24ef_05b0;
  }
  do {
    uVar2 = uVar4;
    if (uVar4 == 0) {
      uVar2 = FUN_1000_4d45();
      if (uVar2 == 0) break;
      if (DAT_24ef_05b0 == 0) {
        DAT_24ef_05b0 = uVar2;
      }
      else {
        *(uint *)((int)local_12 + 4) = uVar2;
        *(uint *)0x2 = local_14;
      }
    }
    do {
      DAT_24ef_05b2 = uVar2;
      uVar5 = FUN_1000_4b40();
      if (uVar5 != 0) {
        DAT_24ef_0619 = 0;
        return uVar5;
      }
      iVar3 = FUN_1000_4ddc();
    } while (iVar3 != 0);
    local_12 = (ulong)uVar2 << 0x10;
    if (DAT_24ef_05b4 < *(uint *)0xa) {
      DAT_24ef_05b4 = *(uint *)0xa;
    }
    uVar4 = *(uint *)0x4;
    local_14 = uVar2;
  } while( true );
  iVar3 = FUN_1000_4ed2();
  if (iVar3 == 0) {
    if (uVar2 == 0) {
      uVar5 = FUN_1000_49f1();
    }
    DAT_24ef_0619 = 0;
    return uVar5;
  }
  goto LAB_1000_46c2;
}

