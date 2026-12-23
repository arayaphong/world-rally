package io.github.arayaphong.worldrally;

import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Typeface;

import java.nio.ByteBuffer;

/** Draws the on-screen controls in the colours of the web version. */
final class ControlArt {
    // The order of controller_action, then the extra controls of touch_layout.h.
    private static final int UP = 0, DOWN = 1, LEFT = 2, RIGHT = 3, CONFIRM = 4, WEAPON = 5, PAUSE = 6, WHEEL = 7, KNOB = 8;
    private static final int PANEL = 0xff2a1d16, INK = 0xfffff4e3, RED = 0xffd8231c, YELLOW = 0xffffd84a,
            BLUE = 0xff2438c8, DARK = 0xff1a1208, LINE = 0x38ffffff, FAINT = 0x80ffffff;

    private final Canvas canvas;
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final float width, height, dp;

    private ControlArt(Canvas canvas, float width, float height, float dp) {
        this.canvas = canvas;
        this.width = width;
        this.height = height;
        this.dp = dp;
    }

    /** RGBA pixels of the idle and the pressed control side by side. */
    static ByteBuffer draw(int control, int width, int height, float dp) {
        final var bitmap = Bitmap.createBitmap(width * 2, height, Bitmap.Config.ARGB_8888);
        final var canvas = new Canvas(bitmap);
        final var art = new ControlArt(canvas, width, height, dp);
        art.draw(control, false);
        canvas.translate(width, 0);
        art.draw(control, true);
        final var pixels = ByteBuffer.allocateDirect(bitmap.getByteCount());
        bitmap.copyPixelsToBuffer(pixels);
        bitmap.recycle();
        return pixels;
    }

    private void draw(int control, boolean pressed) {
        if (control == KNOB) {
            paint.setColor(pressed ? YELLOW : INK);
            canvas.drawCircle(width / 2, height / 2, width / 2 - dp, paint);
            return;
        }
        if (control == WHEEL) {
            box(PANEL, pressed ? YELLOW : LINE);
            paint.setColor(LINE);
            canvas.drawRect(width / 2 - dp, height * .14f, width / 2 + dp, height * .86f, paint);
            final float size = 11 * dp;
            arrow(18 * dp, height / 2, size, LEFT, FAINT);
            arrow(width - 18 * dp, height / 2, size, RIGHT, FAINT);
            return;
        }
        final int back = control == UP ? RED : control == WEAPON ? BLUE : PANEL;
        box(pressed ? YELLOW : back, pressed ? YELLOW : LINE);
        final int ink = pressed ? DARK : INK;
        switch (control) {
            case UP -> labelled(UP, "เร่ง", ink);
            case DOWN -> labelled(DOWN, "เบรก", ink);
            case LEFT, RIGHT -> arrow(width / 2, height / 2, 17 * dp, control, ink);
            case CONFIRM -> {
                text("ตกลง", height / 2 - 4 * dp, 17, true, ink);
                text("กระโดด", height / 2 + 17 * dp, 13, false, ink);
            }
            case WEAPON -> text("อาวุธ", height / 2 + 6 * dp, 17, true, ink);
            case PAUSE -> text("พัก / กลับ", height / 2 + 5 * dp, 15, true, ink);
            default -> throw new IllegalArgumentException("control " + control);
        }
    }

    private void box(int fill, int border) {
        final float edge = dp, corner = 16 * dp;
        paint.setColor(fill);
        canvas.drawRoundRect(0, 0, width, height, corner, corner, paint);
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeWidth(2 * dp);
        paint.setColor(border);
        canvas.drawRoundRect(edge, edge, width - edge, height - edge, corner - edge, corner - edge, paint);
        paint.setStyle(Paint.Style.FILL);
    }

    private void labelled(int direction, String label, int color) {
        arrow(width / 2, height / 2 - 9 * dp, 15 * dp, direction, color);
        text(label, height / 2 + 24 * dp, 13, false, color);
    }

    private void text(String text, float baseline, float size, boolean bold, int color) {
        paint.setColor(color);
        paint.setTypeface(bold ? Typeface.DEFAULT_BOLD : Typeface.DEFAULT);
        paint.setTextAlign(Paint.Align.CENTER);
        paint.setTextSize(size * dp);
        final float room = width - 10 * dp, wanted = paint.measureText(text);
        if (wanted > room) paint.setTextSize(size * dp * room / wanted);
        canvas.drawText(text, width / 2, baseline, paint);
    }

    /** A triangle that fits a square of twice the size. */
    private void arrow(float x, float y, float size, int direction, int color) {
        final float dx = direction == LEFT ? -1 : direction == RIGHT ? 1 : 0, dy = direction == UP ? -1 : direction == DOWN ? 1 : 0;
        final var path = new Path();
        path.moveTo(x + dx * size * .8f, y + dy * size * .8f);
        path.lineTo(x - dx * size * .8f + dy * size, y - dy * size * .8f + dx * size);
        path.lineTo(x - dx * size * .8f - dy * size, y - dy * size * .8f - dx * size);
        path.close();
        paint.setColor(color);
        canvas.drawPath(path, paint);
    }
}
