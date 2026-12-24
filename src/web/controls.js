'use strict';
// The on-screen controls of the Android app. src/host/touch_layout.cpp places them and reads the fingers.
// This file passes the touches on and draws the parts it names, like ControlArt.java.
const UP = 0, DOWN = 1, LEFT = 2, RIGHT = 3, CONFIRM = 4, WEAPON = 5, PAUSE = 6, WHEEL = 7, GAS = 8, JUMP = 9, BRAKE = 10, KNOB = 11;
const PANEL = '#2a1d16', INK = '#fff4e3', RED = '#d8231c', YELLOW = '#ffd84a', BLUE = '#2438c8', DARK = '#1a1208', LINE = '#ffffff38';
const overlay = document.getElementById('controls'), view = overlay.getContext('2d');
const art = new Map(); // one picture for each control, idle or pressed
let dp = 1, drawn = [], shown = false;

// The game may still be loading.
const call = (name, ...values) => window.Module?.[name]?.(...values);

// Draw one control in CSS pixels.
function paint(c, control, w, h, on) {
  const ink = on ? DARK : INK, faint = color => color + '80';
  const circle = (x, y, r) => { c.beginPath(); c.arc(x, y, r, 0, 2 * Math.PI); };
  const box = (fill, border) => {
    c.fillStyle = fill; c.strokeStyle = border; c.lineWidth = 2;
    c.beginPath(); c.roundRect(0, 0, w, h, 16); c.fill();
    c.beginPath(); c.roundRect(1, 1, w - 2, h - 2, 15); c.stroke();
  };
  // A round button with a dark ring around it, see middle_ring in touch_layout.cpp.
  const disc = (ring, fill, border) => {
    const r = w / 2 - 5;
    c.lineWidth = 5; c.strokeStyle = ring; circle(w / 2, w / 2, r + 2.5); c.stroke();
    c.fillStyle = fill; circle(w / 2, w / 2, r); c.fill();
    c.lineWidth = 2; c.strokeStyle = border; circle(w / 2, w / 2, r - 1); c.stroke();
  };
  const text = (words, y, size, x = w / 2, space = w) => {
    const font = px => { c.font = `700 ${px}px system-ui, "Noto Sans Thai", Thonburi, sans-serif`; };
    font(size);
    const wide = c.measureText(words).width;
    if (wide > space - 10) font(size * (space - 10) / wide);
    c.textAlign = 'center'; c.fillStyle = ink; c.fillText(words, x, y);
  };
  const arrow = (x, y, size, way, color = ink) => {
    const s = size * .8, dx = way === LEFT ? -s : way === RIGHT ? s : 0, dy = way === UP ? -s : way === DOWN ? s : 0;
    c.fillStyle = color;
    c.beginPath();
    c.moveTo(x + dx, y + dy); c.lineTo(x - dx + dy / .8, y - dy + dx / .8); c.lineTo(x - dx - dy / .8, y - dy - dx / .8);
    c.fill();
  };
  if (control === KNOB) {
    c.fillStyle = on ? YELLOW : INK; circle(w / 2, h / 2, w / 2 - 1); c.fill();
  } else if (control === WHEEL) {
    box(PANEL, on ? YELLOW : LINE);
    c.fillStyle = LINE; c.fillRect(w / 2 - 1, h * .14, 2, h * .72);
    arrow(18, h / 2, 11, LEFT, '#ffffff80');
    arrow(w - 18, h / 2, 11, RIGHT, '#ffffff80');
  } else if (control === CONFIRM) {
    disc('#000000', on ? YELLOW : PANEL, on ? YELLOW : LINE);
    text('ตกลง', h / 2 + 7, 22);
  } else if (control === GAS) {
    disc('#00000080', faint(on ? YELLOW : RED), faint(on ? YELLOW : INK));
    text('เร่ง', h / 2 + 7, 22);
  } else if (control === JUMP || control === WEAPON) {
    box(faint(on ? YELLOW : control === WEAPON ? BLUE : PANEL), on ? faint(YELLOW) : LINE);
    c.globalCompositeOperation = 'destination-out'; // the round button goes here
    c.fillStyle = '#000';
    if (control === JUMP) circle(w / 2, 125, 61); else circle(114, h / 2, 61);
    c.fill();
    c.globalCompositeOperation = 'source-over';
    if (control === JUMP) text('กระโดด', 38, 17); else text('อาวุธ', h / 2 + 6, 17, 27, 54);
  } else {
    box(on ? YELLOW : PANEL, on ? YELLOW : LINE);
    // The round button covers the inner end of up and down.
    if (control === UP) arrow(w / 2, h * .39, 16, UP);
    else if (control === DOWN) arrow(w / 2, h * .61, 16, DOWN);
    else if (control === BRAKE) text('เบรก', h / 2 + 6, 16);
    else if (control === PAUSE) text('พัก / กลับ', h / 2 + 5, 15);
    else arrow(w / 2, h / 2, 17, control);
  }
}

function picture(control, w, h, on) {
  const key = control * 2 + on;
  if (!art.has(key)) {
    const canvas = document.createElement('canvas');
    canvas.width = w; canvas.height = h;
    const c = canvas.getContext('2d');
    c.scale(dp, dp);
    paint(c, control, w / dp, h / dp, on);
    art.set(key, canvas);
  }
  return art.get(key);
}

// The game calls this whenever a control changes, with seven numbers for each part.
function drawControls(parts) {
  if (!shown) return; // the style sheet hides them on a computer
  for (const { x, y, w, h } of drawn) view.clearRect(x, y, w, h);
  drawn = [];
  for (let i = 0; i < parts.length; i += 7) {
    const [control, x, y, w, h, on, seeThrough] = parts.slice(i, i + 7);
    view.globalAlpha = seeThrough ? .6 : 1;
    view.drawImage(picture(control, w, h, on), x, y);
    drawn.push({ control, x, y, w, h, on: !!on });
  }
  document.getElementById('game').classList.toggle('driving', drawn.some(part => part.control === WHEEL));
}

// Tell the layout where the picture is. Phones turn, and fullscreen changes the size too.
function placeControls() {
  const all = overlay.getBoundingClientRect(), game = document.getElementById('screen').getBoundingClientRect();
  shown = !!window.Module?.setScreen && all.width > 0;
  if (!shown) return;
  dp = devicePixelRatio || 1;
  const px = length => Math.round(length * dp);
  overlay.width = px(all.width); overlay.height = px(all.height); // this also clears it
  drawn = [];
  art.clear();
  Module.setScreen(overlay.width, overlay.height, dp, px(game.left - all.left), px(game.top - all.top),
                   px(game.width), px(game.height));
}
new ResizeObserver(placeControls).observe(overlay);

const at = event => {
  const box = overlay.getBoundingClientRect();
  return [event.pointerId, (event.clientX - box.left) * dp, (event.clientY - box.top) * dp, event.timeStamp];
};
overlay.addEventListener('pointerdown', event => {
  event.preventDefault();
  if (event.isPrimary) call('releaseTouches'); // the first finger down, so none can be left over
  overlay.setPointerCapture(event.pointerId);
  call('touchDown', ...at(event));
});
overlay.addEventListener('pointermove', event => call('touchMove', ...at(event)));
for (const type of ['pointerup', 'pointercancel', 'lostpointercapture'])
  overlay.addEventListener(type, event => call('touchUp', event.pointerId));
