/* BOINK's four-channel M.K. tune player. */
#include "boink_tracker.h"
#include "dos_le.h"
#include <stdbool.h>

enum {
    MOD_HEADER = 1084,
    MOD_PATTERNS = 952,
    MOD_PATTERN_BYTES = 1024,
    MOD_ROWS = 64,
    MOD_CLOCK = 0x372c00,
    SOURCE_CAPACITY = 1 << 18,
    MIN_PERIOD = 28,
    MAX_PERIOD = 856
};

static uint8_t source[SOURCE_CAPACITY];
static struct instrument {
    unsigned offset, length, loop_start, loop_end;
    uint8_t volume;
} instruments[BOINK_TUNE_INSTRUMENTS + 1];
static struct voice {
    unsigned instrument, period, playing_period, step, position, volume, base_volume, revision;
    unsigned portamento_period, portamento_speed;
    unsigned vibrato_phase, vibrato_speed, vibrato_depth;
    unsigned tremolo_phase, tremolo_speed, tremolo_depth;
    unsigned arpeggio_phase, arpeggio_periods[3];
    unsigned loop_row, loop_repeats, counter;
    uint8_t effect, parameter, effect_memory;
    bool counter_armed, loop_active;
} voices[BOINK_TUNE_CHANNELS];
static struct {
    unsigned rate, clock, tick_samples, row, order, orders, speed, tick;
    unsigned volume, master_percent, next_order, next_row;
    bool position_jump;
    int countdown;
} tune;

static unsigned be16(const uint8_t *value)
{
    return (unsigned)value[0] << 8 | value[1];
}

enum boink_tune_status boink_tracker_open(void)
{
    int file = dos_call(0x3d00, 0, 0, "..\\spl\\coffee2.mod");
    if (file < 0)
        return BOINK_TUNE_MISSING;
    unsigned size = 0;
    while (size < sizeof(source)) {
        unsigned remaining = sizeof(source) - size;
        unsigned wanted = remaining > 0x4000 ? 0x4000 : remaining;
        int block = dos_call(0x3f00, file, wanted, source + size);
        if (block < 0) {
            size = 0;
            break;
        }
        size += block;
        if ((unsigned)block < wanted)
            break;
    }
    dos_call(0x3e00, file, 0, 0);

    if (size < MOD_HEADER || source[1080] != 'M' || source[1081] != '.' ||
        source[1082] != 'K' || source[1083] != '.')
        return BOINK_TUNE_INVALID;
    tune.orders = source[950];
    if (!tune.orders || tune.orders > 128)
        return BOINK_TUNE_INVALID;
    unsigned patterns = 1;
    for (unsigned i = 0; i < 128; ++i) {
        unsigned pattern = source[MOD_PATTERNS + i] + 1;
        if (patterns < pattern)
            patterns = pattern;
    }
    unsigned offset = MOD_HEADER + patterns * MOD_PATTERN_BYTES;
    if (offset > size)
        return BOINK_TUNE_INVALID;

    for (unsigned i = MOD_HEADER; i < offset; i += 4) {
        unsigned instrument = (source[i] & 0xf0) | (source[i + 2] >> 4);
        if (instrument > BOINK_TUNE_INSTRUMENTS)
            return BOINK_TUNE_INVALID;
    }

    for (unsigned i = 1; i <= BOINK_TUNE_INSTRUMENTS; ++i) {
        const uint8_t *entry = source + 20 + 30 * (i - 1);
        unsigned length = 2 * be16(entry + 22);
        unsigned loop_start = 2 * be16(entry + 26);
        unsigned loop_length = 2 * be16(entry + 28);
        if (entry[25] > 64 || length > size - offset ||
            (loop_length > 2 && (loop_start > length || loop_length > length - loop_start)))
            return BOINK_TUNE_INVALID;
        instruments[i] = (struct instrument){
            offset, length, loop_length > 2 ? loop_start : 0,
            loop_length > 2 ? loop_start + loop_length : 0, entry[25]
        };
        offset += length;
    }
    return BOINK_TUNE_OK;
}

static void play_period(struct voice *voice, unsigned period)
{
    voice->playing_period = period;
    voice->step = period ? tune.clock / period : 0;
}

static void slide_pitch(struct voice *voice, int delta)
{
    if (!voice->period)
        return;
    int period = (int)voice->period + delta;
    if (delta < 0 && period < MIN_PERIOD)
        period = MIN_PERIOD;
    if (delta > 0 && period > MAX_PERIOD)
        period = MAX_PERIOD;
    voice->period = period;
    play_period(voice, period);
}

static void set_volume(struct voice *voice, int volume)
{
    voice->volume = volume < 0 ? 0 : volume > 64 ? 64 : volume;
}

static void slide_volume(struct voice *voice)
{
    int change = voice->effect_memory >> 4;
    if (!change)
        change = -(voice->effect_memory & 15);
    set_volume(voice, (int)voice->volume + change);
}

static void set_arpeggio(struct voice *voice)
{
    /* Five octaves of integer MOD periods, ordered by semitone. */
    static const uint16_t periods[] = {
        856, 808, 762, 720, 678, 640, 604, 570, 538, 508, 480, 453,
        428, 404, 381, 360, 339, 320, 302, 285, 269, 254, 240, 226,
        214, 202, 190, 180, 170, 160, 151, 143, 135, 127, 120, 113,
        107, 101, 95, 90, 85, 80, 75, 71, 67, 63, 60, 56,
        54, 51, 48, 45, 42, 40, 38, 36, 34, 32, 30, 28
    };
    const unsigned count = sizeof(periods) / sizeof(periods[0]);
    unsigned i = 0;
    while (i < count && periods[i] != voice->period)
        ++i;
    const unsigned high = i + (voice->parameter >> 4);
    const unsigned low = i + (voice->parameter & 15);
    voice->arpeggio_periods[0] = voice->period;
    voice->arpeggio_periods[1] = high < count ? periods[high] : voice->period;
    voice->arpeggio_periods[2] = low < count ? periods[low] : voice->period;
}

static int modulation(unsigned *phase, unsigned speed, unsigned depth)
{
    static const uint8_t quadrant[] = {
        0, 25, 50, 74, 98, 120, 142, 162, 180, 197, 212, 225, 236, 244, 250, 254, 255
    };
    *phase = (*phase + speed) & 63;
    unsigned index = *phase & 31;
    int value = quadrant[index <= 16 ? index : 32 - index] * depth;
    return (*phase < 32 ? value : -value) >> 8;
}

static void slide_to_note(struct voice *voice)
{
    unsigned current = voice->portamento_period;
    if (current == voice->period)
        return;
    unsigned speed = voice->portamento_speed;
    if (current < voice->period)
        current += voice->period - current < speed ? voice->period - current : speed;
    else
        current -= current - voice->period < speed ? current - voice->period : speed;
    voice->portamento_period = current;
    play_period(voice, current);
}

static void extended_first_tick(struct voice *voice)
{
    const unsigned value = voice->effect_memory & 15;
    switch (voice->effect_memory >> 4) {
    case 1:
        slide_pitch(voice, -(int)value);
        break;
    case 2:
        slide_pitch(voice, value);
        break;
    case 6:
        if (!value) {
            if (!voice->loop_active)
                voice->loop_row = tune.row;
        } else {
            if (!voice->loop_active) {
                voice->loop_repeats = value;
                voice->loop_active = true;
            }
            if (voice->loop_repeats) {
                --voice->loop_repeats;
                tune.next_order = tune.order;
                tune.next_row = voice->loop_row;
            } else {
                voice->loop_active = false;
                voice->loop_row = 0;
            }
        }
        break;
    case 0xa:
        set_volume(voice, (int)voice->volume + value);
        break;
    case 0xb:
        set_volume(voice, (int)voice->volume - (int)value);
        break;
    }
}

static void first_tick(struct voice *voice)
{
    const unsigned parameter = voice->parameter;
    switch (voice->effect) {
    case 0:
        if (parameter)
            set_arpeggio(voice);
        break;
    case 3:
        if (parameter)
            voice->portamento_speed = parameter;
        break;
    case 4:
        if (parameter >> 4)
            voice->vibrato_speed = parameter >> 4;
        if (parameter & 15)
            voice->vibrato_depth = parameter & 15;
        break;
    case 7:
        if (parameter >> 4)
            voice->tremolo_speed = parameter >> 4;
        if (parameter & 15)
            voice->tremolo_depth = parameter & 15;
        break;
    case 9:
        voice->position = voice->effect_memory * 256;
        ++voice->revision;
        break;
    case 0xb:
        tune.next_order = parameter < tune.orders ? parameter : 0;
        tune.next_row = 0;
        tune.position_jump = true;
        break;
    case 0xc:
        set_volume(voice, parameter);
        break;
    case 0xd:
        if (!tune.position_jump)
            tune.next_order = tune.order + 1;
        tune.next_row = (parameter >> 4) * 10 + (parameter & 15);
        if (tune.next_row >= MOD_ROWS)
            tune.next_row = 0;
        break;
    case 0xe:
        extended_first_tick(voice);
        break;
    case 0xf:
        if (parameter && parameter < 32)
            tune.speed = parameter;
        else if (parameter >= 32)
            tune.tick_samples = tune.rate * 5 / (2 * parameter);
        break;
    }
}

static void read_row(void)
{
    unsigned pattern = source[MOD_PATTERNS + tune.order];
    const uint8_t *note = source + MOD_HEADER + MOD_PATTERN_BYTES * pattern + 16 * tune.row;
    tune.next_order = tune.order;
    tune.next_row = tune.row + 1;
    tune.position_jump = false;
    if (tune.next_row == MOD_ROWS) {
        ++tune.next_order;
        tune.next_row = 0;
    }
    for (unsigned channel = 0; channel < BOINK_TUNE_CHANNELS; ++channel, note += 4) {
        struct voice *voice = &voices[channel];
        unsigned instrument = (note[0] & 0xf0) | (note[2] >> 4);
        unsigned period = be16(note) & 0xfff;
        voice->effect = note[2] & 15;
        voice->parameter = note[3];
        if (voice->parameter)
            voice->effect_memory = voice->parameter;
        if (instrument) {
            voice->instrument = instrument;
            voice->volume = instruments[instrument].volume;
            voice->base_volume = voice->volume;
            voice->counter_armed = false;
        }
        if (period) {
            voice->portamento_period = voice->period;
            voice->period = period;
            play_period(voice, period);
            if (voice->effect != 3) {
                voice->position = 0;
                ++voice->revision;
            }
        }
        first_tick(voice);
        voice->arpeggio_phase = (voice->arpeggio_phase + 1) % 3;
    }
    if (tune.next_order >= tune.orders)
        tune.next_order = 0;
}

static void tracker_tick(void)
{
    if (++tune.tick >= tune.speed) {
        tune.tick = 0;
        tune.order = tune.next_order;
        tune.row = tune.next_row;
        read_row();
        return;
    }
    for (unsigned i = 0; i < BOINK_TUNE_CHANNELS; ++i) {
        struct voice *voice = &voices[i];
        switch (voice->effect) {
        case 0:
            if (voice->parameter)
                play_period(voice, voice->arpeggio_periods[voice->arpeggio_phase]);
            break;
        case 1:
            slide_pitch(voice, -(int)voice->effect_memory);
            break;
        case 2:
            slide_pitch(voice, voice->effect_memory);
            break;
        case 5:
            slide_volume(voice);
            /* fall through */
        case 3:
            slide_to_note(voice);
            break;
        case 6:
            slide_volume(voice);
            /* fall through */
        case 4:
            if (voice->period) {
                int offset = modulation(&voice->vibrato_phase, voice->vibrato_speed, voice->vibrato_depth);
                play_period(voice, (int)voice->period + offset);
            }
            break;
        case 7:
            set_volume(voice, (int)voice->base_volume +
                             modulation(&voice->tremolo_phase, voice->tremolo_speed, voice->tremolo_depth));
            break;
        case 0xa:
            slide_volume(voice);
            break;
        case 0xe: {
            const unsigned command = voice->effect_memory >> 4;
            if (command != 9 && command != 0xc)
                break;
            if (!voice->counter_armed) {
                voice->counter = voice->effect_memory & 15;
                voice->counter_armed = true;
            } else if (voice->counter) {
                --voice->counter;
            } else if (command == 9) {
                voice->position = 0;
                voice->counter_armed = false;
            } else {
                voice->volume = 0;
            }
            break;
        }
        }
        voice->arpeggio_phase = (voice->arpeggio_phase + 1) % 3;
    }
}

void boink_tracker_start(unsigned rate, unsigned volume, unsigned master_percent)
{
    tune.rate = rate;
    tune.volume = volume > 64 ? 64 : volume;
    tune.master_percent = master_percent > 100 ? 100 : master_percent;
    tune.clock = (MOD_CLOCK / rate) << 16;
    tune.clock += ((MOD_CLOCK % rate) << 16) / rate;
    tune.tick_samples = rate / 50;
    tune.speed = 6;
    tune.tick = tune.order = tune.row = 0;
    for (unsigned i = 0; i < BOINK_TUNE_CHANNELS; ++i)
        voices[i] = (struct voice){0};
    read_row();
    tune.countdown = tune.tick_samples;
}

void boink_tracker_advance(unsigned frames)
{
    tune.countdown -= (int)frames;
    if (tune.countdown <= 0) {
        tracker_tick();
        tune.countdown += tune.tick_samples;
    }
}

struct boink_tune_sample boink_tracker_sample(unsigned instrument)
{
    const struct instrument *sample = &instruments[instrument];
    return (struct boink_tune_sample){
        source + sample->offset, sample->length, sample->loop_start, sample->loop_end
    };
}

static unsigned effective_volume(const struct voice *voice)
{
    /* The CFG's shared gain follows the instrument/channel multiplication. */
    unsigned volume = voice->volume * tune.volume >> 6;
    return volume * tune.master_percent / 100;
}

struct boink_tune_voice boink_tracker_voice(unsigned channel)
{
    const struct voice *voice = &voices[channel];
    return (struct boink_tune_voice){
        voice->instrument, voice->playing_period, voice->position, effective_volume(voice),
        voice->revision
    };
}

void boink_tracker_mix(uint16_t *buffer, unsigned frames, const uint32_t *sine)
{
    boink_tracker_advance(frames);
    for (unsigned i = 0; i < BOINK_TUNE_CHANNELS; ++i) {
        struct voice *voice = &voices[i];
        if (!voice->step)
            continue;
        const struct instrument *instrument = &instruments[voice->instrument];
        unsigned end = instrument->loop_end ? instrument->loop_end : instrument->length;
        unsigned volume = effective_volume(voice);
        if (volume > 63)
            volume = 63;
        uint8_t gain[256];
        for (unsigned sample = 0; sample < 128; ++sample) {
            unsigned scaled = (2 * volume * sine[sample] + (1 << 16)) >> 17;
            gain[sample] = 128 + scaled;
            gain[255 - sample] = 128 - ((2 * volume * sine[sample + 1] + (1 << 16)) >> 17);
        }
        unsigned phase = 0;
        unsigned position = voice->position;
        for (unsigned frame = 0; frame < frames; ++frame) {
            if (position >= end && instrument->loop_end)
                position = instrument->loop_start + (position - end) % (end - instrument->loop_start);
            unsigned sample = 128;
            if (position < end) {
                sample = gain[source[instrument->offset + position]];
                phase += voice->step;
                position += phase >> 16;
                phase &= 0xffff;
            }
            buffer[frame] += sample;
        }
        voice->position = position;
    }
}
