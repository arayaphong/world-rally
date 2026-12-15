// rea decompile_all
// name: FUN_1000_4f86
// address: 0x14f86
// body: available
// range: 0x14f86-0x15089 inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


undefined2 __cdecl16far FUN_1000_4f86(void)

{
  uint uVar1;
  int in_AX;
  int iVar2;
  uint *puVar3;
  uint *puVar4;
  uint *puVar5;
  uint local_e;
  
  if ((DAT_24ef_05d4 != 0) && (DAT_24ef_0366 != (uint *)0xfffe)) {
    iVar2 = FUN_1000_508a();
    if (iVar2 == 0) {
      return 0;
    }
    puVar5 = (uint *)(in_AX + (int)DAT_24ef_0366);
    if (puVar5 < DAT_24ef_0366) {
      puVar5 = (uint *)0xfffe;
    }
    puVar3 = (uint *)FUN_1000_5174();
    if (puVar3 == (uint *)0xffff) {
      return 0;
    }
    if ((uint *)0xfff8 < puVar3) {
      return 0;
    }
    if (puVar5 <= puVar3) {
      return 0;
    }
    local_e = (int)puVar5 - (int)puVar3;
    uVar1 = local_e - 2;
    if (local_e < uVar1) {
      return 0;
    }
    for (puVar5 = DAT_24ef_05b6;
        ((puVar5 != (uint *)0x0 && (puVar5[2] != 0)) &&
        ((puVar3 < puVar5 || ((uint *)puVar5[2] <= puVar3)))); puVar5 = (uint *)puVar5[2]) {
    }
    if (puVar5 != (uint *)0x0) {
      puVar4 = (uint *)(*puVar5 + (int)puVar5);
      if (puVar3 + -1 == puVar4) {
        *puVar5 = *puVar5 + local_e;
        *(undefined2 *)((int)(puVar3 + -1) + local_e) = 0xffff;
        puVar3 = puVar5;
        goto LAB_1000_5062;
      }
    }
    if (0x1b < uVar1) {
      *puVar3 = uVar1;
      puVar4 = (uint *)FUN_1000_4ed5();
      local_e = *puVar4;
LAB_1000_5062:
      *puVar4 = local_e | 1;
      puVar3[5] = 0xffff;
      puVar3[6] = puVar3[6] + 1;
      FUN_1000_4abc();
      return 1;
    }
  }
  return 0;
}

