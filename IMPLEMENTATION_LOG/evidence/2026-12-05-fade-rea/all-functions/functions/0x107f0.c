// rea decompile_all
// name: FUN_1000_07f0
// address: 0x107f0
// body: available
// range: 0x107f0-0x109c8 inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


uint __stdcall16far FUN_1000_07f0(int *param_1)

{
  char *pcVar1;
  char *pcVar2;
  char cVar3;
  char *in_AX;
  uint uVar4;
  int iVar5;
  int in_CX;
  uint uVar6;
  undefined2 in_DX;
  uint in_BX;
  int *piVar7;
  char *pcVar8;
  char *pcVar9;
  undefined2 uVar10;
  char *local_12;
  uint local_e;
  uint local_c;
  
  uVar10 = (undefined2)((ulong)param_1 >> 0x10);
  piVar7 = (int *)param_1;
  if ((*(byte *)(piVar7 + 5) & 1) == 0) {
    FUN_1000_1029();
    *(byte *)(piVar7 + 5) = *(byte *)(piVar7 + 5) | 0x20;
    return 0;
  }
  local_c = in_CX * in_BX;
  if (local_c == 0) {
    return 0;
  }
  if ((piVar7[4] == 0) && (piVar7[3] == 0)) {
    FUN_1000_15b9();
  }
  local_e = 0;
  if ((*(byte *)(piVar7 + 5) & 0x40) == 0) {
    do {
      if ((piVar7[2] == 0) && (iVar5 = FUN_1000_16e7(), iVar5 == 0)) break;
      piVar7[2] = piVar7[2] + -1;
      pcVar8 = (char *)*param_1;
      iVar5 = piVar7[1];
      piVar7[1] = iVar5;
      *param_1 = (int)(pcVar8 + 1);
      cVar3 = *pcVar8;
      if (cVar3 == '\r') {
        if ((piVar7[2] == 0) && (iVar5 = FUN_1000_16e7(), iVar5 == 0)) break;
        piVar7[2] = piVar7[2] + -1;
        pcVar8 = (char *)*param_1;
        iVar5 = piVar7[1];
        piVar7[1] = iVar5;
        *param_1 = (int)(pcVar8 + 1);
        cVar3 = *pcVar8;
      }
      if (cVar3 == '\x1a') goto LAB_1000_08fc;
      local_e = local_e + 1;
      *in_AX = cVar3;
      in_AX = in_AX + 1;
    } while (local_c != local_e);
  }
  else {
    local_12 = in_AX;
    do {
      while( true ) {
        if (piVar7[2] != 0) {
          uVar4 = piVar7[2];
          if (local_c < (uint)piVar7[2]) {
            uVar4 = local_c;
          }
          pcVar8 = (char *)*param_1;
          iVar5 = piVar7[1];
          local_c = local_c - uVar4;
          pcVar9 = local_12;
          for (uVar6 = uVar4 >> 1; uVar6 != 0; uVar6 = uVar6 - 1) {
            pcVar2 = pcVar9;
            pcVar9 = pcVar9 + 2;
            pcVar1 = pcVar8;
            pcVar8 = pcVar8 + 2;
            *(undefined2 *)pcVar2 = *(undefined2 *)pcVar1;
          }
          for (uVar6 = (uint)((uVar4 & 1) != 0); uVar6 != 0; uVar6 = uVar6 - 1) {
            pcVar2 = pcVar9;
            pcVar9 = pcVar9 + 1;
            pcVar1 = pcVar8;
            pcVar8 = pcVar8 + 1;
            *pcVar2 = *pcVar1;
          }
          local_e = local_e + uVar4;
          *param_1 = *param_1 + uVar4;
          local_12 = local_12 + uVar4;
          piVar7[2] = piVar7[2] - uVar4;
        }
        if (local_c == 0) goto LAB_1000_09b7;
        if ((local_c < (uint)piVar7[7]) && ((*(byte *)((int)piVar7 + 0xb) & 4) == 0)) break;
        *param_1 = piVar7[3];
        iVar5 = piVar7[4];
        piVar7[2] = 0;
        piVar7[1] = iVar5;
        iVar5 = FUN_1000_1634();
        if (iVar5 == -1) {
          *(byte *)(piVar7 + 5) = *(byte *)(piVar7 + 5) | 0x20;
          goto LAB_1000_09b7;
        }
        if (iVar5 == 0) goto LAB_1000_08fc;
        local_12 = local_12 + iVar5;
        local_c = local_c - iVar5;
        local_e = local_e + iVar5;
      }
      iVar5 = FUN_1000_16e7();
    } while (iVar5 != 0);
  }
LAB_1000_09b7:
  return local_e / in_BX;
LAB_1000_08fc:
  *(byte *)(piVar7 + 5) = *(byte *)(piVar7 + 5) | 0x10;
  goto LAB_1000_09b7;
}

