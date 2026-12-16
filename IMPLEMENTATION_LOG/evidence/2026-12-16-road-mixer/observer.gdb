set pagination off
set confirm off
set debuginfod enabled off
starti
hbreak IllegalPageHandler::readb(unsigned int)
commands
 silent
 set $ram=*(unsigned char**)&MemBase
 set $r=(unsigned int*)&cpu_regs
 if $r[8] >= 0x4000000
    dump binary memory JUMP.BIN $r $r+10
    dump binary memory JUMP.TMP $ram $ram+0x600000
    disable 1
 else
    dump binary memory READ.BIN $r $r+10
    dump binary memory READ.TMP $ram $ram+0x600000
    set $audio=*(unsigned int*)($ram+0x1f39d4)
    if $audio<0x3ff0000
      dump binary memory AUDIO.TMP $ram+$audio $ram+$audio+12394
    end
    disable 1
 end
 continue
end
hbreak DOS_Terminate
commands
 silent
 set $p=*(unsigned char**)&MemBase+PROBE_BASE
 if *(unsigned long long*)$p==0x4441455250415257
    set $n=*(unsigned int*)($p+8)
    if $n<=128
        dump binary memory WRAP.BIN $p $p+32+80*$n
    end
 end
 if *(unsigned long long*)$p==0x2154534554323352
    dump binary memory PROBE.BIN $p $p+48
 end
 continue
end
continue
