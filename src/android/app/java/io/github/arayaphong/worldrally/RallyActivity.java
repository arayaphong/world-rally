package io.github.arayaphong.worldrally;

import android.app.AlertDialog;
import android.content.pm.PackageManager;
import android.graphics.Rect;
import android.hardware.input.InputManager;
import android.media.AudioAttributes;
import android.media.AudioManager;
import android.os.Build;
import android.os.Bundle;
import android.os.VibrationAttributes;
import android.os.Vibrator;
import android.view.InputDevice;
import android.view.WindowManager;
import android.widget.TextView;

import androidx.activity.OnBackPressedCallback;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;

import com.google.androidgamesdk.GameActivity;

import java.nio.ByteBuffer;
import java.util.List;

/** Opens the game full screen. Everything else runs in librally.so. */
public final class RallyActivity extends GameActivity {
    static {
        System.loadLibrary("rally");
    }

    private final InputManager.InputDeviceListener devices = new InputManager.InputDeviceListener() {
        @Override
        public void onInputDeviceAdded(int device) {}

        @Override
        public void onInputDeviceChanged(int device) {}

        @Override
        public void onInputDeviceRemoved(int device) {
            deviceRemoved();
        }
    };

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        final var window = getWindow();
        final var attributes = window.getAttributes();
        attributes.layoutInDisplayCutoutMode = Build.VERSION.SDK_INT >= Build.VERSION_CODES.R
                ? WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
                : WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
        window.setAttributes(attributes);
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        WindowCompat.setDecorFitsSystemWindows(window, false);
        hideSystemBars();
        setVolumeControlStream(AudioManager.STREAM_MUSIC);
        // The steering strip is where a swipe from the edge would mean Back.
        final var view = window.getDecorView();
        view.addOnLayoutChangeListener((v, left, top, right, bottom, oldLeft, oldTop, oldRight, oldBottom) ->
                v.setSystemGestureExclusionRects(List.of(new Rect(0, 0, right - left, bottom - top))));
        getOnBackPressedDispatcher().addCallback(this, new OnBackPressedCallback(true) {
            @Override
            public void handleOnBackPressed() {
                pressBack();
            }
        });
    }

    @Override
    protected void onStart() {
        super.onStart();
        getSystemService(InputManager.class).registerInputDeviceListener(devices, null);
        deviceRemoved(); // perhaps while the game was away
    }

    @Override
    protected void onStop() {
        getSystemService(InputManager.class).unregisterInputDeviceListener(devices);
        super.onStop();
    }

    private static native void deviceRemoved();

    /** The game reads Back as its pause button. */
    private static native void pressBack();

    /** Called by android_main.cpp from the game thread, which must not wait for the vibration service. */
    @SuppressWarnings("unused")
    private void rumble(int percent, int device) {
        runOnUiThread(() -> {
            // The device -1 of AndroidGamepad::none is a virtual keyboard of Android, which cannot shake.
            final var gamepad = device < 0 ? null : InputDevice.getDevice(device);
            if (gamepad != null) {
                Rumble.shake(gamepad, percent);
                return;
            }
            final var vibrator = getSystemService(Vibrator.class);
            if (percent == 0) {
                vibrator.cancel();
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                vibrator.vibrate(Rumble.pulse(percent), VibrationAttributes.createForUsage(VibrationAttributes.USAGE_MEDIA));
            } else {
                vibrator.vibrate(Rumble.pulse(percent), new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).build());
            }
        });
    }

    /** Called by android_main.cpp from the game thread. */
    @SuppressWarnings("unused")
    private boolean connected(int device) {
        return InputDevice.getDevice(device) != null;
    }

    /** Called by android_main.cpp from the game thread. */
    @SuppressWarnings("unused")
    private ByteBuffer drawControl(int control, int width, int height, float dp) {
        return ControlArt.draw(control, width, height, dp);
    }

    @Override
    public void onWindowFocusChanged(boolean focused) {
        super.onWindowFocusChanged(focused);
        if (focused) hideSystemBars();
    }

    /** Called by android_main.cpp from the game thread. */
    @SuppressWarnings("unused")
    private void showError(String message) {
        runOnUiThread(() -> new AlertDialog.Builder(this)
                .setTitle(R.string.app_name)
                .setMessage(message)
                .setCancelable(false)
                .setPositiveButton(android.R.string.ok, (dialog, button) -> finish())
                .show());
    }

    /** Called by android_main.cpp from the game thread, which goes on behind the dialog. */
    @SuppressWarnings("unused")
    private void showReport(String report) {
        runOnUiThread(() -> {
            final var dialog = new AlertDialog.Builder(this)
                    .setTitle(Build.MODEL + " · Android " + Build.VERSION.RELEASE + " · " + version())
                    .setMessage(report.trim())
                    .setPositiveButton(android.R.string.ok, null)
                    .show();
            // Small enough for one screenshot to hold it all.
            dialog.<TextView>findViewById(android.R.id.message).setTextSize(12);
        });
    }

    private String version() {
        try {
            return getPackageManager().getPackageInfo(getPackageName(), 0).versionName;
        } catch (PackageManager.NameNotFoundException impossible) {
            throw new AssertionError(impossible);
        }
    }

    private void hideSystemBars() {
        final var bars = WindowCompat.getInsetsController(getWindow(), getWindow().getDecorView());
        bars.setSystemBarsBehavior(WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
        bars.hide(WindowInsetsCompat.Type.systemBars());
    }
}
