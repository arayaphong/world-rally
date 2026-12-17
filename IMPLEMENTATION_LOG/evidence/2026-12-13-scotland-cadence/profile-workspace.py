from pathlib import Path
import subprocess,os,sys
repo=Path(__file__).resolve().parents[2]
out=Path(__file__).resolve().parent
e=repo/'IMPLEMENTATION_LOG/evidence/2026-12-12-road-driving-speed'
src=repo/'runner'
s=(src/'protected_mode.cpp').read_text()
s=s.replace('if (road.checkpoint == RoadCheckpoint::interactive && ctx.frontend && ctx.frontend->has_window()) {','if (road.checkpoint == RoadCheckpoint::interactive) {').replace('if (!ctx.frontend->tracing()) {\n                x86emu_set_memio_handler','if (!ctx.frontend || !ctx.frontend->tracing()) {\n                x86emu_set_memio_handler')
s=s.replace('ctx.audio_output = &output;\n    }\n    std::ofstream capture;\n    if (checkpoint == RoadCheckpoint::interactive || ctx.road->checks_audio())','ctx.audio_output = nullptr;\n    }\n    std::ofstream capture;\n    if (checkpoint == RoadCheckpoint::interactive || ctx.road->checks_audio())')
line='        if (offset == road_render::sample_loop_offset) {'
assert s.count(line)==1
s=s.replace(line,r'''        static unsigned frames = 0;
        static unsigned domain = 0;
        static unsigned count[2][0x200000 / 16]{};
        if (offset == 0x64701 || offset == 0x64717) domain = 1;
        if (offset == 0x64706 || offset == 0x6471c) domain = 0;
        if (offset < 0x200000 && (x.R_TSC % 127 == 0)) ++count[domain][offset/16];
        if (offset == 0x64683 && ++frames == 41) {
            std::ofstream out("profile.tsv");
            for(unsigned j=0;j<2;++j) for(unsigned i=0;i<0x200000/16;++i)
                if(count[j][i]) out << j << ' ' << std::hex << i*16 << ' ' << std::dec << count[j][i] << '\n';
            ctx.road->stop = true;
            return 1;
        }
''' +line)
(out/'protected_mode.cpp').write_text(s)
p=(e/'scotland_parent.cpp').read_text().replace('RoadCheckpoint::controls, nullptr','RoadCheckpoint::interactive, nullptr')
(out/'parent.cpp').write_text(p)
subprocess.run(['c++','-std=c++17','-O2','-pthread','-I',src,out/'parent.cpp',out/'protected_mode.cpp',*[src/(s+'.cpp') for s in ('real_mode','dos','mz','frontend','audio_output')],'-lx86emu','-lX11','-lasound','-o',out/'profile'],check=True)
with (out/'profile.log').open('w') as log:
    subprocess.run([out/'profile','--profile',repo/'build/detach-hiscore-13/final-candidate/WorldRal/ROAD.EXE',e/'scotland-handoff.bin'],cwd=out,stdout=log,stderr=subprocess.STDOUT,check=True)
