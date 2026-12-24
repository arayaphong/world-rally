'use strict';
// The pulse that native_frontend.cpp plays on a gamepad, for a browser.
const ENVELOPE = [1, .72, .56, .5, .31, .19, .13], SLICE = 2000 / 70; // two game ticks each, 200 ms in all
let pulse = 0, shaking = null; // the timer of the next slice and the gamepad motor in use

function stopRumble() {
  clearTimeout(pulse);
  shaking?.reset?.()?.catch(() => {});
  shaking = null;
  navigator.vibrate?.(0);
}

// The game calls this with a strength from 1 to 100, or 0 to stop. pad is the gamepad being played with, or -1.
function rumble(percent, pad) {
  if (!percent) return stopRumble();
  if (pad < 0) {
    // A page cannot set the strength of the phone motor, so a weaker pulse is shorter. Very short ones cannot be felt.
    navigator.vibrate?.(Math.max(40, percent * 2));
    return;
  }
  clearTimeout(pulse);
  const motor = shaking = navigator.getGamepads()[pad]?.vibrationActuator;
  if (!motor?.playEffect) return;
  const play = slice => {
    const strongMagnitude = percent / 100 * ENVELOPE[slice];
    // A little longer than a slice, so it neither pauses in between nor goes on if the page stops.
    motor.playEffect('dual-rumble', { duration: 45, strongMagnitude, weakMagnitude: percent === 100 ? strongMagnitude : strongMagnitude / 2 })
      .catch(() => {});
    if (slice + 1 < ENVELOPE.length) pulse = setTimeout(play, SLICE, slice + 1);
  };
  play(0);
}
