// rea decompile_all
// name: FUN_1000_1484
// address: 0x11484
// body: available
// range: 0x11484-0x11569 inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


int __cdecl16far FUN_1000_1484(void)

{
  undefined2 uVar1;
  undefined2 *in_AX;
  int iVar2;
  int iVar3;
  undefined2 in_DX;
  int iVar4;
  int iVar5;
  int local_e;
  
  local_e = 0;
  if ((*(byte *)((int)in_AX + 0xb) & 0x10) == 0) {
    if (((in_AX[4] != 0) || (in_AX[3] != 0)) &&
       (*(byte *)(in_AX + 5) = *(byte *)(in_AX + 5) & 0xef,
       (*(byte *)((int)in_AX + 0xb) & 0x20) == 0)) {
      iVar4 = (int)in_AX[2] >> 0xf;
      iVar3 = 0;
      if (in_AX[2] != 0) {
        iVar4 = 1;
        iVar3 = FUN_1000_156a();
      }
      if ((iVar4 == -1) && (iVar3 == -1)) {
        local_e = -1;
        *(byte *)(in_AX + 5) = *(byte *)(in_AX + 5) | 0x20;
      }
    }
  }
  else {
    *(byte *)((int)in_AX + 0xb) = *(byte *)((int)in_AX + 0xb) & 0xef;
    if ((*(byte *)(in_AX + 5) & 2) != 0) {
      iVar4 = in_AX[4];
      iVar3 = in_AX[3];
      if ((iVar4 != 0) || (iVar3 != 0)) {
        iVar5 = in_AX[2];
        while ((iVar5 != 0 && (local_e == 0))) {
          iVar2 = FUN_1000_4902(iVar3,iVar4);
          if (iVar2 == -1) {
LAB_1000_14f6:
            local_e = -1;
            *(byte *)(in_AX + 5) = *(byte *)(in_AX + 5) | 0x20;
          }
          else if (iVar2 == 0) {
            FUN_1000_1029();
            goto LAB_1000_14f6;
          }
          iVar3 = iVar3 + iVar2;
          iVar5 = iVar5 - iVar2;
        }
      }
    }
  }
  in_AX[2] = 0;
  uVar1 = in_AX[4];
  *in_AX = in_AX[3];
  in_AX[1] = uVar1;
  return local_e;
}

