    /* Sensitivity check only. Reconstruct a possible buffer from the original
       log. The game still computes every loop count, jump address and status. */
    lea esi,[ebp+0x81d40+74]
    mov dword ptr [esi],0x03ff03ff
    mov dword ptr [esi+4],0x4348434d-0x3f183f18
    mov dword ptr [esi+8],0x434b4350-0x3f183f18
    mov dword ptr [esi+16],0x4366436f-0x3f183f18
