set pagination off
set confirm off
set debuginfod enabled off
starti
hbreak IllegalPageHandler::readb(unsigned int)
commands
 silent
 disable 1
 set $ram=*(unsigned char**)&MemBase
 set $r=(unsigned int*)&cpu_regs
 printf "First illegal read %08x\n", $esi
 dump binary memory REGS.BIN $r $r+10
 dump binary memory SEGS.BIN (char*)&Segs (char*)&Segs+48
 dump binary memory RAM.TMP $ram $ram+0x600000
 x/10wx $r
 x/12wx &Segs
 if $r[4]<0x5ffe00
   x/32wx $ram+$r[4]
 end
 continue
end
hbreak DOS_Terminate
commands
 silent
 set $ram=*(unsigned char**)&MemBase
 if *(unsigned long long*)($ram+0x30ad20)==0x2154534554323352
    if *(unsigned int*)($ram+0x30ad30)==1
        dump binary memory PROBE.BIN $ram+0x30ad20 $ram+0x30ad50
    end
 end
 continue
end
continue
