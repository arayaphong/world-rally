package io.github.arayaphong.worldrally;

import android.os.Build;
import android.os.CombinedVibration;
import android.os.VibrationEffect;
import android.view.InputDevice;

/** The pulse that native_frontend.cpp plays on a gamepad, for the motors of a gamepad or the phone. */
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

    /** Like Linux: the light motor runs at half strength, except for a crash that stops the car. */
    static void shake(InputDevice gamepad, int percent) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            final var vibrator = gamepad.getVibrator();
            if (percent == 0) vibrator.cancel();
            else vibrator.vibrate(pulse(percent));
            return;
        }
        final var vibrators = gamepad.getVibratorManager();
        final int[] motors = vibrators.getVibratorIds(); // the heavy motor first
        if (percent == 0) {
            vibrators.cancel();
        } else if (motors.length > 0) {
            final var both = CombinedVibration.startParallel();
            for (int i = 0; i < motors.length; ++i)
                both.addVibrator(motors[i], pulse(i == 0 || percent == 100 ? percent : percent / 2));
            vibrators.vibrate(both.combine());
        }
    }
}
