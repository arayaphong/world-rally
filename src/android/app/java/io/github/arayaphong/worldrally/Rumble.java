package io.github.arayaphong.worldrally;

import android.os.VibrationEffect;

/** The pulse that native_frontend.cpp plays on a gamepad, for the motor of the phone. */
final class Rumble {
    private static final int[] ENVELOPE = {100, 72, 56, 50, 31, 19, 13}; // percent
    private static final long[] TIMINGS = {29, 28, 29, 28, 29, 28, 29};  // two game ticks each, 200 ms in all

    private Rumble() {}

    /** Strength from 1 to 100. A motor without amplitude control runs at full strength for the same time. */
    static VibrationEffect pulse(int percent) {
        final var amplitudes = new int[ENVELOPE.length];
        for (int i = 0; i < amplitudes.length; ++i) amplitudes[i] = Math.max(1, percent * ENVELOPE[i] * 255 / 10000);
        return VibrationEffect.createWaveform(TIMINGS, amplitudes, -1);
    }
}
