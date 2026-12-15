// rea decompile_all
// name: FUN_1000_129a
// address: 0x1129a
// body: available
// range: 0x1129a-0x1139f inclusive
// non_contiguous: false
// provider: Ghidra 12.2 (ghidra)
// analysis_profile: 18ed0d6eb71f13870f076f847b4a9895f8d1973b18a9b78a481fb7b2001bf7f9
// limitations: The session serves operations only after Ghidra reports default auto-analysis complete; incomplete analysis does not expose partial results.; Ghidra Program checkpoint mode is disabled: closing discards metadata edits; original executable bytes are unchanged. For stock ELF/PE/Mach-O on Linux/macOS, set REA_GHIDRA_CHECKPOINT_DIR to a private absolute directory before starting REA (restart MCP after changing its startup environment).; Cancelling an active Ghidra request terminates its ephemeral database and discards session annotations. The selected target remains open; the next provider query imports the original artifact again.; Default-space addresses use lowercase 0x-prefixed hexadecimal; other address spaces use <percent-encoded-space>:0x<hex>.; DOS MZ uses 16-bit x86 real mode with the Ghidra load segment 0x1000. Returned addresses are linear byte coordinates; they do not identify a unique segment:offset alias.; Static DOS analysis does not emulate BIOS, DOS interrupts, device ports, or self-modifying unpacking code. Packed targets require a separately identified unpacked artifact for original-program analysis; appended overlays are not the initialized load module.; Known provider defect ghidra-9996 (jump-table-flow-references-omitted): Ghidra 12.2 can omit jump-table flow references and emit incorrect decompiler output for clang -O0 x86-64 switches whose case labels start above zero. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/9996 is closed by c93917a622211349998f641de54cfdbe0e0e5bee, milestone 12.2.1, which is not yet released. This limitation is recorded for parsed 12.2 releases whose patch is below 12.2.1, including a zero patch and a suffix, and clears on 12.2.1. REA's verified switch lane compiles with -O2 and does not cover this shape.; Known provider defect ghidra-10154 (jump-table-unrecovered-function-truncated): Ghidra 12.2 leaves an aarch64 switch unrecovered when it is a byte-offset bounded by and-0xff. The function body stops at the indirect branch. Upstream issue https://github.com/NationalSecurityAgency/ghidra/issues/10154 is open and names a Swift -O swift-enum switch; it has no fix commit and no milestone. REA reproduced the unrecovered jump table on the exact 12.2 build with an AArch64 ELF object of that instruction shape. A compare-bounded byte table still recovers. This record stays on every admitted build until a release is known to clear it.; Pseudocode is Ghidra decompiler output, not original source and not text-equivalent to Hopper output.; External functions and functions without an analyzable body return null; other decompiler failures remain explicit.
// pseudocode: provider-specific; not original source


undefined2 * __cdecl16far FUN_1000_129a(void)

{
  int *piVar1;
  undefined2 *puVar2;
  undefined2 *puVar3;
  int iVar4;
  int in_DX;
  undefined2 *puVar5;
  undefined2 *puVar6;
  int iVar7;
  undefined2 local_12;
  int local_10;
  
  iVar7 = 0x24ef;
  local_10 = DAT_24ef_060c;
  if ((DAT_24ef_060c == 0) && (DAT_24ef_060a == (undefined2 *)0x0)) {
    for (puVar5 = (undefined2 *)0x390; puVar5 < (undefined2 *)0x4f8; puVar5 = puVar5 + 9) {
      if ((*(byte *)(puVar5 + 5) & 3) == 0) {
        puVar3 = (undefined2 *)FUN_1000_469c();
        if ((in_DX == 0) && (puVar3 == (undefined2 *)0x0)) goto LAB_1000_138a;
        local_12 = 3;
        local_10 = in_DX;
        goto LAB_1000_1335;
      }
    }
    local_12 = 0x4003;
    puVar3 = (undefined2 *)FUN_1000_469c();
    if ((in_DX == 0) && (puVar3 == (undefined2 *)0x0)) {
LAB_1000_138a:
      FUN_1000_1029();
      return (undefined2 *)0x0;
    }
    puVar5 = puVar3 + 4;
    iVar7 = in_DX;
    local_10 = in_DX;
  }
  else {
    piVar1 = DAT_24ef_060a + 1;
    iVar7 = (int)((ulong)*(undefined2 **)(DAT_24ef_060a + 2) >> 0x10);
    puVar5 = (undefined2 *)*(undefined2 **)(DAT_24ef_060a + 2);
    local_12 = CONCAT11((byte)((uint)puVar5[5] >> 8) & 0x40,3);
    puVar3 = DAT_24ef_060a;
    DAT_24ef_060a = (undefined2 *)*DAT_24ef_060a;
    DAT_24ef_060c = *piVar1;
  }
LAB_1000_1335:
  puVar6 = puVar5;
  for (iVar4 = 9; iVar4 != 0; iVar4 = iVar4 + -1) {
    puVar2 = puVar6;
    puVar6 = puVar6 + 1;
    *puVar2 = 0;
  }
  for (iVar4 = 0; iVar4 != 0; iVar4 = iVar4 + -1) {
    puVar2 = puVar6;
    puVar6 = (undefined2 *)((int)puVar6 + 1);
    *(undefined1 *)puVar2 = 0;
  }
  puVar5[5] = local_12;
  puVar3[2] = puVar5;
  puVar3[3] = iVar7;
  *puVar3 = DAT_24ef_060e;
  puVar3[1] = DAT_24ef_0610;
  DAT_24ef_0610 = local_10;
  DAT_24ef_060e = puVar3;
  return puVar5;
}

