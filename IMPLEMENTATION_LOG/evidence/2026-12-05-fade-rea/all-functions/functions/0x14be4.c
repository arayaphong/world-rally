// rea decompile_all
// name: FUN_1000_4be4
// address: 0x14be4
// body: available
// range: 0x14be1-0x14cec inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


void __cdecl16far FUN_1000_4be4(void)

{
  uint *puVar1;
  undefined2 *in_AX;
  uint uVar2;
  int iVar3;
  uint uVar4;
  undefined2 in_DX;
  int in_BX;
  uint *puVar5;
  uint *puVar6;
  
  if (in_AX == (undefined2 *)0x0) {
    return;
  }
  puVar5 = in_AX + -1;
  if ((*puVar5 & 1) == 0) {
    return;
  }
  uVar4 = *puVar5 & 0xfffe;
  puVar6 = (uint *)((int)puVar5 + uVar4);
  if ((*puVar6 & 1) == 0) {
    if (puVar6 == (uint *)*(undefined2 *)(in_BX + 6)) {
      *(undefined2 *)(in_BX + 6) = puVar5;
    }
    *puVar5 = uVar4 + *puVar6;
    uVar4 = puVar6[1];
    puVar6 = (uint *)puVar6[2];
    *(undefined2 *)(uVar4 + 4) = puVar6;
    puVar6[1] = uVar4;
    *(int *)(in_BX + 0xe) = *(int *)(in_BX + 0xe) + -1;
  }
  else {
    *puVar5 = uVar4;
    puVar6 = (uint *)*(undefined2 *)(in_BX + 6);
    if (puVar5 < puVar6) {
      if (((uint *)puVar6[1] < puVar5) ||
         (puVar6 = (uint *)*(undefined2 *)(in_BX + 0x14), puVar5 < puVar6)) goto LAB_1000_4ca0;
    }
    else {
      puVar6 = (uint *)puVar6[2];
      if ((puVar5 < puVar6) ||
         (puVar6 = (uint *)(in_BX + 0x10), (uint *)*(undefined2 *)(in_BX + 0x12) < puVar5))
      goto LAB_1000_4ca0;
    }
    uVar4 = *(uint *)(in_BX + 0xe);
    uVar2 = *(uint *)(in_BX + 0xc) / (uVar4 + 1);
    if (uVar2 < uVar4) {
      iVar3 = uVar2 * 2;
      if (*(int *)(in_BX + 0xc) - uVar4 <= uVar4) {
        iVar3 = 0;
      }
      puVar6 = (uint *)((int)puVar5 + *puVar5);
      do {
        uVar4 = *puVar6;
        if ((uVar4 & 1) == 0) goto LAB_1000_4ca0;
        if (uVar4 == 0xffff) break;
        puVar6 = (uint *)((int)puVar6 + (uVar4 & 0xfffe));
        iVar3 = iVar3 + -1;
      } while (iVar3 != 0);
    }
    puVar6 = (uint *)*(undefined2 *)(in_BX + 6);
    if (puVar5 < puVar6) {
      puVar6 = (uint *)*(undefined2 *)(in_BX + 0x14);
    }
    while (((puVar6 <= puVar5 && (puVar6 = (uint *)puVar6[2], puVar6 <= puVar5)) &&
           (puVar6 = (uint *)puVar6[2], puVar6 <= puVar5))) {
      puVar6 = (uint *)puVar6[2];
    }
  }
LAB_1000_4ca0:
  puVar1 = (uint *)puVar6[1];
  uVar4 = *puVar5;
  if ((uint *)((int)puVar1 + *puVar1) == puVar5) {
    uVar4 = uVar4 + *puVar1;
    *puVar1 = uVar4;
    if (puVar5 == (uint *)*(undefined2 *)(in_BX + 6)) {
      *(undefined2 *)(in_BX + 6) = puVar1;
    }
    puVar5 = puVar1;
  }
  else {
    *(int *)(in_BX + 0xe) = *(int *)(in_BX + 0xe) + 1;
    in_AX[1] = puVar6;
    *in_AX = puVar1;
    puVar1[2] = (uint)puVar5;
    puVar6[1] = (uint)puVar5;
  }
  *(int *)(in_BX + 0xc) = *(int *)(in_BX + 0xc) + -1;
  if ((puVar5 < (uint *)*(undefined2 *)(in_BX + 6)) && (*(uint *)(in_BX + 8) < uVar4)) {
    *(uint *)(in_BX + 8) = uVar4;
  }
  if (*(uint *)(in_BX + 10) < uVar4) {
    *(uint *)(in_BX + 10) = uVar4;
  }
  return;
}

