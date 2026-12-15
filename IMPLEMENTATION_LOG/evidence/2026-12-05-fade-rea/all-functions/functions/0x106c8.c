// rea decompile_all
// name: FUN_1000_06c8
// address: 0x106c8
// body: available
// range: 0x106c8-0x107ef inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


/* WARNING: Removing unreachable block (ram,0x0001074b) */

undefined2 __stdcall16far FUN_1000_06c8(uint param_1)

{
  undefined2 *in_AX;
  int iVar1;
  undefined2 uVar2;
  int in_CX;
  undefined2 in_DX;
  
  if ((*(byte *)(in_AX + 5) & 6) == 0) {
    if (param_1 == 0) {
      uVar2 = FUN_1000_15a8();
      iVar1 = FUN_1000_067d(uVar2);
      if (iVar1 != 0) goto LAB_1000_077b;
    }
    else {
      if (param_1 < 2) {
        iVar1 = FUN_1000_067d();
        if (iVar1 == 0) goto LAB_1000_07c9;
      }
      else {
        if (param_1 != 2) goto LAB_1000_06f9;
        in_AX[2] = 0;
        uVar2 = in_AX[4];
        *in_AX = in_AX[3];
        in_AX[1] = uVar2;
        *(byte *)(in_AX + 5) = *(byte *)(in_AX + 5) & 0xef;
      }
LAB_1000_077b:
      iVar1 = FUN_1000_156a();
      if ((param_1 == 0xffff) && (iVar1 == -1)) goto LAB_1000_078a;
    }
LAB_1000_07c9:
    uVar2 = 0;
  }
  else {
    if ((*(byte *)((int)in_AX + 0xb) & 0x10) == 0) {
      in_AX[2] = 0;
      uVar2 = in_AX[4];
      *in_AX = in_AX[3];
      in_AX[1] = uVar2;
LAB_1000_0723:
      *(byte *)(in_AX + 5) = *(byte *)(in_AX + 5) & 0xeb;
      goto LAB_1000_077b;
    }
    iVar1 = FUN_1000_1484();
    if (iVar1 == 0) goto LAB_1000_0723;
    if ((param_1 == 0) && (in_CX < 0)) {
LAB_1000_06f9:
      FUN_1000_1029();
    }
LAB_1000_078a:
    uVar2 = 0xffff;
  }
  return uVar2;
}

