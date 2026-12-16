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
 set $p=*(unsigned char**)&MemBase+0x30b2b4
 if *(unsigned long long*)$p==0x4441455250415257
   set $n=*(unsigned int*)($p+8)
   if $n<=128
     dump binary memory WRAP.BIN $p $p+32+80*$n
   end
 end
 continue
end
continue
