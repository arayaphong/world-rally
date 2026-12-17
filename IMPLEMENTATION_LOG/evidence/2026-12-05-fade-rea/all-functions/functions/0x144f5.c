// rea decompile_all
// name: FUN_1000_44f5
// address: 0x144f5
// body: available
// range: 0x144f5-0x14582 inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


uint __cdecl16far FUN_1000_44f5(void)

{
  uint uVar1;
  uint in_AX;
  uint in_CX;
  uint uVar2;
  uint in_DX;
  uint in_BX;
  int iVar3;
  uint uVar4;
  uint uVar5;
  bool bVar6;
  bool bVar7;
  bool bVar8;
  
  if (in_CX == 0) {
    if (in_BX != 1) {
      if (in_BX == 0) {
        return 0;
      }
      if (in_BX <= in_DX) {
        in_DX = in_DX % in_BX;
      }
      in_AX = (uint)(CONCAT22(in_DX,in_AX) / (ulong)in_BX);
    }
    return in_AX;
  }
  if (in_CX < in_DX) {
    uVar4 = 0;
    uVar5 = 0;
    iVar3 = 0;
    do {
      bVar6 = CARRY2(in_BX,in_BX);
      in_BX = in_BX * 2;
      bVar7 = CARRY2(in_CX,in_CX);
      uVar1 = in_CX * 2;
      in_CX = uVar1 + bVar6;
      bVar8 = true;
      uVar2 = in_CX;
      if (bVar7 || CARRY2(uVar1,(uint)bVar6)) goto LAB_1000_4555;
      iVar3 = iVar3 + 1;
    } while ((in_CX < in_DX) || ((in_CX <= in_DX && (in_BX <= in_AX))));
    bVar8 = false;
    do {
      do {
        bVar6 = CARRY2(uVar4,uVar4);
        uVar1 = uVar4 * 2;
        uVar4 = uVar1 + bVar8;
        uVar1 = (uint)(bVar6 || CARRY2(uVar1,(uint)bVar8));
        bVar8 = CARRY2(uVar5,uVar5) || CARRY2(uVar5 * 2,uVar1);
        uVar5 = uVar5 * 2 + uVar1;
        iVar3 = iVar3 + -1;
        uVar2 = in_CX;
        if (iVar3 < 0) {
          return uVar4;
        }
LAB_1000_4555:
        in_CX = (uint)(CONCAT12(bVar8,uVar2) >> 1);
        in_BX = (uint)(CONCAT12((uVar2 & 1) != 0,in_BX) >> 1);
        bVar6 = in_AX < in_BX;
        in_AX = in_AX - in_BX;
        bVar7 = in_CX <= in_DX;
        uVar1 = in_DX - in_CX;
        in_DX = uVar1 - bVar6;
        bVar8 = true;
      } while (bVar7 && bVar6 <= uVar1);
      do {
        bVar8 = CARRY2(uVar4,uVar4);
        uVar4 = uVar4 * 2;
        uVar5 = uVar5 * 2 + (uint)bVar8;
        iVar3 = iVar3 + -1;
        if (iVar3 < 0) {
          return uVar4;
        }
        uVar1 = in_CX & 1;
        in_CX = in_CX >> 1;
        in_BX = (uint)(CONCAT12(uVar1 != 0,in_BX) >> 1);
        bVar8 = CARRY2(in_AX,in_BX);
        in_AX = in_AX + in_BX;
        uVar1 = (uint)bVar8;
        bVar6 = CARRY2(in_DX,in_CX);
        uVar2 = in_DX + in_CX;
        bVar8 = bVar6 || CARRY2(uVar2,uVar1);
        in_DX = uVar2 + uVar1;
      } while (!bVar6 && !CARRY2(uVar2,uVar1));
    } while( true );
  }
  if ((in_CX == in_DX) && (in_BX <= in_AX)) {
    return 1;
  }
  return 0;
}

