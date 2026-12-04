/* DOS regression program. Two six-second fixture tracks have identical PCM.
   Most tracks trim 2 s; track 19 ends at the WAV's final frame. */
extern void wav_start(unsigned, unsigned, unsigned, unsigned);
extern void wav_stop(void), wav_poll(void), wav_pause(void), wav_resume(void);
extern void wav_volume(unsigned);
extern void wav_mix8(unsigned char *, unsigned, unsigned);

static unsigned char block[500];

static int check(unsigned count, unsigned expected)
{
    for (unsigned i = 0; i < count; ++i) block[i] = 128;
    wav_mix8(block, count, 22050);
    for (unsigned i = 0; i < count; ++i) if (block[i] != expected) return 0;
    return 1;
}

int reader_test(void)
{
    wav_start(2, 0x21, 22050, 255);
    if (!check(500, 159)) return 1;
    wav_pause();
    if (!check(500, 128)) return 2;
    wav_resume();
    wav_volume(128);
    if (!check(500, 144)) return 3;
    wav_volume(255);
    unsigned left = 4*22050 - 1000;
    while (left) {
        wav_poll();
        unsigned count = left < 500 ? left : 500;
        if (!check(count, 159)) return 4;
        left -= count;
    }
    if (!check(500, 128)) return 5;
    wav_start(19, 0x21, 22050, 255);
    for (unsigned pos = 0; pos < 6*22050; pos += 450) {
        wav_poll();
        if (!check(450, 159)) return 6;
    }
    if (!check(500, 128)) return 7;
    wav_stop();
    wav_start(7, 0x21, 22050, 255);
    if (!check(500, 128)) return 8;
    wav_stop();
    return 0;
}
