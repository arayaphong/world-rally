// rea decompile_all
// name: FUN_1000_42ac
// address: 0x142ac
// body: available
// range: 0x14282-0x142a4 inclusive
// range: 0x142a7-0x142e0 inclusive
// non_contiguous: true
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


uint __cdecl16near FUN_1000_42ac(void)

{
  code *pcVar1;
  uint in_AX;
  uint uVar2;
  int in_CX;
  byte bVar4;
  int iVar3;
  char cVar5;
  undefined2 in_BX;
  undefined1 **unaff_BP;
  int unaff_DI;
  undefined2 unaff_SS;
  char cVar6;
  undefined1 uVar7;
  char cVar8;
  char cVar9;
  undefined4 uVar10;
  undefined1 *puStack_2;
  
  while( true ) {
    pcVar1 = (code *)swi(0x37);
    puStack_2 = (undefined1 *)unaff_BP;
    uVar10 = (*pcVar1)(in_AX);
    if (in_CX == 0) break;
    cVar6 = (char)((uint)in_BX >> 8) == (char)in_CX;
    pcVar1 = (code *)swi(0x35);
    (*pcVar1)();
    bVar4 = (byte)((uint)in_CX >> 8);
    iVar3 = CONCAT11(bVar4 >> 5 | bVar4 << 3,(char)in_CX) + -1;
    if (iVar3 != 0 && cVar6 == '\0') goto LAB_1000_4291;
    cVar6 = (char)iVar3;
    cVar5 = (char)in_BX;
    cVar9 = SBORROW1(cVar5,cVar6);
    cVar8 = (char)(cVar5 - cVar6) < '\0';
    uVar7 = cVar5 == cVar6;
    do {
      pcVar1 = (code *)swi(0x39);
      (*pcVar1)();
    } while ((bool)uVar7 || cVar9 != cVar8);
    pcVar1 = (code *)swi(0x3d);
    (*pcVar1)();
    cVar6 = (in_AX & 0x100) != 0;
    pcVar1 = (code *)swi(0x37);
    uVar2 = (*pcVar1)();
    if (iVar3 != 0) {
      return uVar2 ^ 0xfe6e;
    }
    in_AX = (uint)*(undefined4 *)((int)&puStack_2 + unaff_DI);
    in_BX = CONCAT11((char)((uint)in_BX >> 8),
                     (char)in_BX + (char)*(undefined4 *)((int)&puStack_2 + unaff_DI) + cVar6);
    in_CX = 0;
    unaff_BP = &puStack_2;
  }
  FUN_1000_2e13(in_BX,(int)((ulong)uVar10 >> 0x10),(int)uVar10);
LAB_1000_4291:
  FUN_1000_422a();
  uVar2 = FUN_1000_2e13();
  return uVar2;
}

