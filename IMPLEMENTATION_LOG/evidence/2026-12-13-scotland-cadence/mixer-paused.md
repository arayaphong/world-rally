# ROAD IRQ7 sample-mixing loop investigation · paused 13 December 2026

The earlier full-window trace attributed 7.602 s of a 41 s drive to IRQ7. This follow-up asked where the rebuilt Scotland guest spends its mixing instructions. The operating mode was the headless `--profile` control fixture. It exits at the 15th visit to the frame-presenter call after the ready marker, observing the IRQ-active instruction pointers for object offsets `0x80000..0x91fff` over the preceding interval. No changes were made to production runner sources. The original display, sound output and frame rate were not measured by this fixture.

**Inputs.** Candidate ROAD.EXE SHA-256 `3944f6fdcbd8cd46d61cd93e9a4113f40f8ab273e4142be0fae4dd5da4c977c7`, saved BOINK handoff `1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a`, instrumented executable `b6e576e1c76b85a930a440205b84734f46c3b2af7bdb1e534a402a955a1ba79b`. Inputs came from `build/detach-hiscore-13/final-candidate` and the existing direct ROAD fixture. The already mapped object image `build/road-sprite-kernels/road.bin` has SHA-256 `5f0753dbd303cf4c0797aa1125552b28b340376db4a9ff0f45384a37fa1ebdde`. Code addresses below are offsets from the runtime LE object base, observed as `0x101000`.

**Observed.** The first unrolled sample sequence at `0x89cfc..0x8cebf` accounted for 1,784,076 of 2,009,554 counted instructions. The second at `0x8cf80..0x90143` accounted for 16,614. Both consist of 910 repetitions of these 14 bytes, decoded using GNU objdump in 32-bit Intel mode. The first four observed indirect jumps at `0x89cf3` selected a tail of 317 repetitions. The six instructions use an accumulator carry to advance ESI, look up one table byte and add BX to the 16-bit destination before advancing EDI two bytes. Counts cover only the given IRQ address range. They do not establish time saved by any replacement. [Guest PC frequencies and boot trace](mixer-pc-counts.log.gz) · [Live dispatch registers](mixer-registers.log)

```text
8a 06       mov al,[esi]
03 ca       add ecx,edx
13 f5       adc esi,ebp
8a 18       mov bl,[eax]
66 01 1f    add [edi],bx
83 c7 02    add edi,2
```

The raw REA Ghidra profile did not have a listed instruction at the first sample offset. The recorded bytes and decoding above come from the independent objdump of the mapped object. An initial REA call specifying Capstone returned unsupported-provider. [Ghidra evidence ev_92aa1a3a2b04e874c8c0229181e6f979664f468446cda2aa40240ef72b39d715](mixer.rea.json)

**Reproduction.** The diagnostic adds an IRQ-gated counter, prints dispatch registers, and exits before further guest execution at the 15th presenter. One initial run collected PC counts, then the register print was added for the archived run. Use a writable private candidate game root with its adjacent `wrf` resources. These commands run against the copied runner tree and scan the two relevant slices offline.

```bash
d=build/dec13-mix-replay
e=IMPLEMENTATION_LOG/evidence/2026-12-12-road-driving-speed
mkdir -p "$d"
cp -a runner "$d/"
cp -a --reflink=auto build/detach-hiscore-13/final-candidate "$d/game"
patch -p1 -d "$d" < IMPLEMENTATION_LOG/evidence/2026-12-13-scotland-cadence/mixer-counts.patch
c++ -std=c++17 -O2 -pthread -I "$d/runner" "$e/scotland_parent.cpp" \
    "$d"/runner/{dos,real_mode,mz,protected_mode,frontend,audio_output}.cpp \
    -lx86emu -lX11 -lasound -o "$d/profile"
env -u DISPLAY "$d/profile" --profile "$d/game/WorldRal/ROAD.EXE" "$e/scotland-handoff.bin" \
    > "$d/pcs.log" 2> "$d/registers.log"
objdump -b binary -m i386 -M intel -D --start-address=0x89cf3 --stop-address=0x89d0a \
    build/road-sprite-kernels/road.bin
```

**Open question.** A host implementation of the unrolled sample sequence would need a guest-vs-host comparison covering carries, flags, exact mixed samples, active sprite-buffer ownership and partial input blocks. No replacement or parity trial was run before the FPS investigation was paused.
