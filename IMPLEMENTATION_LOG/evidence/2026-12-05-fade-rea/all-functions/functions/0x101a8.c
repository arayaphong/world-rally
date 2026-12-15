// rea decompile_all
// name: FUN_1000_01a8
// address: 0x101a8
// body: available
// range: 0x101a8-0x10258 inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


void __stdcall16far FUN_1000_01a8(void)

{
  code *pcVar1;
  int in_AX;
  undefined1 extraout_AH;
  undefined2 *puVar2;
  int iVar3;
  int unaff_SS;
  int in_stack_0000fce6;
  undefined2 auStack_106 [128];
  
  FUN_1000_02c5();
  puVar2 = auStack_106 + 0x80;
  while ((int)puVar2[-5] < (int)puVar2[5]) {
    iVar3 = 0;
    do {
      puVar2[-2] = (uint)*(byte *)(puVar2[-4] + iVar3);
      pcVar1 = (code *)swi(0x3b);
      (*pcVar1)();
      puVar2[-2] = CONCAT11(extraout_AH,*(undefined1 *)(in_AX + iVar3 + 1));
      pcVar1 = (code *)swi(0x3b);
      (*pcVar1)();
      pcVar1 = (code *)swi(0x35);
      (*pcVar1)();
      pcVar1 = (code *)swi(0x34);
      (*pcVar1)();
      pcVar1 = (code *)swi(0x3b);
      (*pcVar1)();
      pcVar1 = (code *)swi(0x3b);
      (*pcVar1)();
      puVar2 = (undefined2 *)*puVar2;
      pcVar1 = (code *)swi(0x34);
      (*pcVar1)();
      FUN_1000_0ca0();
      pcVar1 = (code *)swi(0x3b);
      (*pcVar1)();
      pcVar1 = (code *)swi(0x3d);
      (*pcVar1)();
      *(undefined1 *)((int)puVar2 + in_stack_0000fce6 + -0x30e) = *(undefined1 *)(puVar2 + -2);
      iVar3 = in_stack_0000fce6 + 1;
    } while (iVar3 < 0x300);
    FUN_1000_02a0();
    FUN_1000_026d(puVar2 + -0x187);
    puVar2[-5] = puVar2[-5] + 1;
    in_stack_0000fce6 = unaff_SS;
  }
  return;
}

