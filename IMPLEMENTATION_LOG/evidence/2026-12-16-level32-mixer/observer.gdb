set pagination off
set confirm off
set debuginfod enabled off
starti
set $one=0
set $two=0
set $other=0
hbreak IllegalPageHandler::readb(unsigned int)
commands
 silent
 set $ram=*(unsigned char**)&MemBase
 set $r=(unsigned int*)&cpu_regs
 if $r[8]>=0x2000000
    dump binary memory JUMP.BIN $r $r+10
    dump binary memory JUMP.TMP $ram $ram+0x300000
    disable 1
 else
    if $r[8]>=0x1fcd6a && $r[8]<0x1fdec0 && !$one
       set $one=1
       dump binary memory FULL.BIN $r $r+10
       dump binary memory FULL.TMP $ram $ram+0x300000
    end
    if $r[8]>=0x1fdf00 && $r[8]<0x201144 && !$two
       set $two=1
       dump binary memory TAIL.BIN $r $r+10
       dump binary memory TAIL.TMP $ram $ram+0x300000
    end
    if $r[8]>=0x201144 && !$other
       set $other=1
       dump binary memory OTHER.BIN $r $r+10
       dump binary memory OTHER.TMP $ram $ram+0x300000
    end
 end
 continue
end
hbreak DOS_Terminate
commands
 silent
 set $p=*(unsigned char**)&MemBase+PROBE_BASE
 if *(unsigned long long*)$p==0x215453455435314c
    dump binary memory PROBE.BIN $p $p+128
 end
 continue
end
continue
