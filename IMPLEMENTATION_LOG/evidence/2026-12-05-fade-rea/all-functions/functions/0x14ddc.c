// rea decompile_all
// name: FUN_1000_4ddc
// address: 0x14ddc
// body: available
// range: 0x14ddc-0x14ed1 inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


undefined2 __cdecl16far FUN_1000_4ddc(void)

{
  uint *puVar1;
  int iVar2;
  code *pcVar3;
  undefined2 in_AX;
  uint *puVar4;
  int in_DX;
  uint uVar5;
  int extraout_DX;
  uint *puVar6;
  byte bVar7;
  
  if ((DAT_24ef_05d4 != 0) && (puVar1 = (uint *)*(uint *)0x0, puVar1 != (uint *)0x0)) {
    uVar5 = in_DX + 2;
    if (uVar5 < 2) {
      uVar5 = 0xffff;
    }
    if (uVar5 < DAT_24ef_05bc) {
      uVar5 = DAT_24ef_05bc;
    }
    uVar5 = uVar5 + 0xf >> 4;
    if (uVar5 == 0) {
      uVar5 = 0x1000;
    }
    bVar7 = uVar5 + ((uint)puVar1 >> 4) < 0x1000;
    pcVar3 = (code *)swi(0x21);
    (*pcVar3)();
    if (-1 < (int)-(uint)bVar7) {
      *(int *)0x0 = extraout_DX << 4;
      puVar4 = (uint *)*(int *)0x12;
      puVar6 = puVar1 + -2;
      if ((uint *)(*puVar4 + (int)puVar4) != puVar6) {
        puVar1[-1] = (uint)puVar4;
        *puVar1 = puVar4[2];
        puVar4[2] = (uint)puVar6;
        *(undefined2 *)0x12 = puVar6;
        *(int *)0xe = *(int *)0xe + 1;
        puVar4 = puVar6;
      }
      uVar5 = (*(int *)0x0 - (int)puVar4) - 4;
      *puVar4 = uVar5;
      if (*(uint *)0xa < uVar5) {
        *(uint *)0xa = uVar5;
      }
      iVar2 = *(int *)0x0;
      *(undefined2 *)(iVar2 + -4) = 0xffff;
      *(undefined2 *)(iVar2 + -2) = 0;
      return 1;
    }
  }
  return 0;
}

