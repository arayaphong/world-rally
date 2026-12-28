#!/usr/bin/env node
// Play the web build with touch in an emulated phone: verify_web.js OUTPUT_DIR
// Needs build/web from scripts/build_web.sh. Writes report.json and checkpoint images.
'use strict';
const { chromium, devices } = require('playwright');
const { execFileSync, spawn } = require('node:child_process');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');

const out = path.resolve(process.argv[2] ?? 'build/verify-web');
const root = path.resolve(__dirname, '../..');
const SETUP = 0, ROAD = 10, START = 4, CUP = 6, DRIVER = 7, NAME = 8;
// Controls in the order of src/host/touch_layout.h.
const OK = 4, WEAPON = 5, PAUSE = 6, WHEEL = 7, GAS = 8, JUMP = 9, BRAKE = 10, THUMB = 20;
fs.mkdirSync(out, { recursive: true });

async function open(context, url, log) {
  const page = await context.newPage();
  await page.addInitScript(() => {
    window.shakes = []; // of the phone, in milliseconds
    navigator.vibrate = time => { if (time) shakes.push(time); return true; };
  });
  page.on('console', message => log.push(message.text()));
  page.on('pageerror', error => log.push('PAGEERROR ' + error.message));
  await page.goto(url);
  await page.locator('#play').waitFor({ timeout: 20000 });
  const cdp = await context.newCDPSession(page);
  const points = new Map();
  const send = type => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: [...points.values()] });
  const phone = {
    page,
    // Where the game drew a control last, in CSS pixels.
    part: control => page.evaluate(control => {
      const part = drawn.find(p => p.control === control);
      return part && { x: part.x / dp, y: part.y / dp, width: part.w / dp, height: part.h / dp, on: part.on };
    }, control),
    async at(id, x, y) {
      const type = points.has(id) ? 'touchMove' : 'touchStart';
      points.set(id, { x, y, id });
      await send(type);
    },
    async down(control) {
      const box = await phone.part(control);
      if (box) await phone.at(control, box.x + box.width / 2, box.y + box.height / 2);
    },
    // Put a finger on the steering strip. offset runs from -1 (left end) to 1 (right end).
    async steer(offset, y) {
      const box = await phone.part(WHEEL);
      await phone.at(WHEEL, box.x + box.width / 2 * (1 + offset), y ?? box.y + box.height / 2);
    },
    wheel: () => page.evaluate(() => Module.steering() / 65536),
    async up(id) {
      const lifted = points.get(id);
      if (!lifted) return;
      points.delete(id);
      await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [lifted] }); // lists the lifted finger
    },
    async tap(action, wait = 350) {
      await phone.down(action);
      await page.waitForTimeout(70);
      await phone.up(action);
      await page.waitForTimeout(wait);
    },
    scene: () => page.evaluate(() => Module.scene),
    stats: () => page.evaluate(() => ({ ...audio.stats, kind: audio.kind, state: audio.context?.state })),
    // The 320x200 game frame, read back from the enlarged canvas.
    async frame(name) {
      const data = await page.evaluate(() => {
        const from = document.getElementById('screen'), to = document.createElement('canvas');
        to.width = 320; to.height = 200;
        const c = to.getContext('2d');
        c.imageSmoothingEnabled = false;
        c.drawImage(from, 0, 0, 320, 200);
        return to.toDataURL();
      });
      const bytes = Buffer.from(data.split(',')[1], 'base64');
      if (name) fs.writeFileSync(path.join(out, name + '.png'), bytes);
      return data;
    },
    async reach(scene, action, limit = 40000) {
      const end = Date.now() + limit, passed = new Set();
      while (await phone.scene() !== scene) {
        passed.add(await phone.scene());
        assert(Date.now() < end, `scene ${scene} not reached, at ${await phone.scene()}`);
        await phone.tap(action);
      }
      return passed;
    },
  };
  return phone;
}

async function drive(browser, url) {
  const log = [], context = await browser.newContext(devices['Pixel 7 landscape']);
  const phone = await open(context, url, log), { page } = phone;
  const report = { isolated: await page.evaluate(() => crossOriginIsolated), saved: await page.evaluate(() => Module.saved) };
  await page.screenshot({ path: path.join(out, 'cover-landscape.png') });
  // Keep the files the page rebuilt from its sheets so that the caller can compare them.
  const rebuilt = await page.evaluate(() => {
    const all = {};
    (function walk(dir) {
      for (const name of Module.FS.readdir(dir)) {
        if (name === '.' || name === '..') continue;
        const at = `${dir}/${name}`;
        if (Module.FS.isDir(Module.FS.stat(at).mode)) walk(at);
        else if (!at.includes('/MUSIC/')) all[at] = btoa(Array.from(Module.FS.readFile(at), c => String.fromCharCode(c)).join(''));
      }
    })('/assets');
    return all;
  });
  for (const [name, data] of Object.entries(rebuilt)) {
    const file = path.join(out, 'files', name);
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, Buffer.from(data, 'base64'));
  }
  report.compared_files = Number(execFileSync('python3', ['-B', path.join(__dirname, 'compare_assets.py'), path.join(root, 'build/native-assets'), path.join(out, 'files')], { encoding: 'utf8' }));
  await page.locator('#play').tap();
  await phone.reach(START, 4);
  await page.waitForTimeout(800);
  await phone.frame('start');
  await phone.reach(ROAD, 4);
  const profile = await page.evaluate(() => Module.FS.readFile('/data/profile.ini', { encoding: 'utf8' }));
  assert.strictEqual(profile, '[player]\nname=aaa\nrookie=0 0 0 0\namateur=0 0 0 0\npro-am=0 0 0 0\npro=0 0 0 0\n', 'the name is not kept');
  await page.waitForTimeout(1000);
  await phone.frame('ready');
  const measure = page.evaluate(() => new Promise(resolve => {
    const gaps = []; let last = performance.now();
    const end = last + 15000;
    requestAnimationFrame(function step(now) {
      gaps.push(now - last); last = now;
      if (now < end) return requestAnimationFrame(step);
      gaps.sort((a, b) => a - b);
      resolve({ frames: gaps.length, median: gaps[gaps.length >> 1], p99: gaps[Math.floor(gaps.length * .99)] });
    });
  }));
  measure.catch(() => {}); // reported below unless the drive fails first
  const screen = page.viewportSize(), thumb = [screen.width * .8, screen.height * .6];
  const middle = async () => { const g = await phone.part(GAS); return g && [g.x + g.width / 2, g.y + g.height / 2]; };
  const near = (a, b) => a && Math.hypot(a[0] - b[0], a[1] - b[1]) < 2;
  assert(!await phone.part(GAS) && !await phone.part(OK) && await phone.part(BRAKE), 'the race shows the menu buttons');
  await phone.at(THUMB, ...thumb); // anywhere on the right accelerates
  await page.waitForTimeout(6000);
  await phone.frame('drive');
  assert(near(await middle(), thumb) && (await phone.part(GAS)).on, 'the pad is not under the thumb');
  const straight = await phone.frame();
  await phone.at(THUMB, thumb[0], thumb[1] - 60); // jump
  await page.waitForTimeout(1500);
  report.shakes = await page.evaluate(() => shakes);
  assert(report.shakes.includes(110), `landing does not shake the phone: ${report.shakes}`);
  await phone.at(THUMB, ...thumb);
  await phone.steer(0.5);
  await page.waitForTimeout(100);
  const half = await phone.wheel();
  assert(half > .4 && half < .7, `half a slide gives ${half}`);
  assert((await phone.part(GAS)).on, 'steering releases the throttle');
  await phone.steer(-1.5, 60); // past the end of the strip, which follows the finger up
  await page.waitForTimeout(100);
  assert.strictEqual(await phone.wheel(), -1);
  assert((await phone.part(WHEEL)).y < screen.height * .3, 'the strip does not follow the finger up');
  await page.waitForTimeout(1200);
  await phone.frame('steer-left');
  await phone.steer(0.5);
  await page.waitForTimeout(700);
  assert.notStrictEqual(await phone.frame(), straight, 'the car does not move');
  // A slow drift takes the pad along. A fast push to the left fires and leaves it, and a sweep up from there jumps.
  for (let i = 1; i <= 10; ++i) { await phone.at(THUMB, thumb[0] - 4 * i, thumb[1]); await page.waitForTimeout(60); }
  const from = [thumb[0] - 40, thumb[1]];
  await page.waitForTimeout(200);
  assert(near(await middle(), from), 'the pad does not follow a slow thumb');
  await phone.at(THUMB, from[0] - 45, from[1]);
  await page.waitForTimeout(100);
  assert(near(await middle(), from) && (await phone.part(WEAPON)).on, 'a fast push to the left does not fire');
  await page.screenshot({ path: path.join(out, 'phone-weapon.png') });
  await phone.at(THUMB, from[0], from[1] - 60);
  await page.waitForTimeout(100);
  assert((await phone.part(JUMP)).on && !(await phone.part(WEAPON)).on, 'a sweep does not jump');
  assert((await phone.part(GAS)).on, 'jumping releases the throttle');
  await page.screenshot({ path: path.join(out, 'phone-landscape.png') });
  await phone.at(THUMB, ...from);
  await phone.down(BRAKE);
  await page.waitForTimeout(100);
  assert((await phone.part(BRAKE)).on && !(await phone.part(GAS)).on, 'the brake does not win');
  await phone.up(BRAKE);
  await phone.up(WHEEL);
  await page.waitForTimeout(100);
  assert.strictEqual(await phone.wheel(), 0, 'the strip does not return to the centre');
  assert((await phone.part(GAS)).on, 'lifting the steering finger releases the throttle');
  await page.waitForTimeout(1000);
  // A pretend gamepad: the stick is proportional, the D-pad is all or nothing.
  const pad = (axis, pressed = []) => page.evaluate(async ([axis, pressed]) => {
    const button = i => ({ pressed: pressed.includes(i), touched: false, value: pressed.includes(i) ? 1 : 0 });
    navigator.getGamepads = () => [{ index: 0, id: 'test', mapping: 'standard', connected: true, timestamp: 1,
      axes: [axis, 0, 0, 0], buttons: Array.from({ length: 17 }, (_, i) => button(i)) }];
    await new Promise(r => setTimeout(r, 200));
    return Module.steering() / 65536;
  }, [axis, pressed]);
  report.stick = { rest: await pad(0.08), half: await pad(0.5), left: await pad(-1), dpad: await pad(0, [14]) };
  await page.evaluate(() => { navigator.getGamepads = () => []; });
  assert(report.stick.rest === 0 && Math.abs(report.stick.half - 0.458) < 0.01 && report.stick.left === -1 && report.stick.dpad === 0,
         `gamepad steering: ${JSON.stringify(report.stick)}`);
  report.audio = await phone.stats();
  await phone.up(THUMB);
  await page.waitForTimeout(100);
  assert(!await phone.part(GAS), 'the pad stays without a thumb');
  report.frame_ms = await measure;
  report.tracks = await page.evaluate(() => [...tracks.keys()]);
  await phone.tap(6, 500);
  await phone.frame('paused');
  const paused = await phone.frame();
  await page.waitForTimeout(500);
  assert.strictEqual(await phone.frame(), paused, 'pause does not hold the picture');
  assert(await phone.part(OK) && !await phone.part(BRAKE), 'the pause menu has no menu buttons');
  await page.screenshot({ path: path.join(out, 'phone-paused.png') });
  await page.setViewportSize({ width: screen.height, height: screen.width });
  await page.waitForTimeout(300);
  const below = (await page.locator('#screen').boundingBox()).height;
  await phone.tap(OK); // CONTINUE
  assert(await phone.part(WHEEL), 'the race does not go on');
  for (const control of [PAUSE, WHEEL, BRAKE]) {
    const box = await phone.part(control);
    assert(box.x >= 0 && box.x + box.width <= screen.height && box.y >= below && box.y + box.height <= screen.width,
           'controls leave the upright screen');
  }
  await phone.at(THUMB, screen.height * .75, screen.width * .75);
  await page.waitForTimeout(500);
  await page.screenshot({ path: path.join(out, 'phone-upright-driving.png') });
  await phone.up(THUMB);
  await context.close();
  report.errors = log.filter(line => /error|exception|abort|refused|violat/i.test(line));
  assert.deepStrictEqual(report.errors, []);
  assert.strictEqual(report.audio.kind, 'worklet');
  assert.strictEqual(report.audio.state, 'running');
  assert(report.audio.played > 200000 && report.audio.peak > 0.01, 'no sound');
  assert(report.audio.underruns <= 1, `audio underruns: ${report.audio.underruns}`);
  return report;
}

async function saves(browser, url) {
  const log = [], context = await browser.newContext(devices['iPhone 14']);
  let phone = await open(context, url, log), { page } = phone;
  await page.locator('#play').tap();
  await phone.reach(START, 4);
  await page.waitForTimeout(800);
  await page.screenshot({ path: path.join(out, 'phone-portrait.png') });
  // Change a byte of SETUP.CFG as the menu does, then reload the page.
  await page.evaluate(() => {
    const file = '/data/SETUP/SETUP.CFG';
    const bytes = Module.FS.analyzePath(file).exists ? Module.FS.readFile(file) : new Uint8Array(64);
    bytes[43] = 1;
    Module.FS.mkdirTree('/data/SETUP');
    Module.FS.writeFile(file, bytes);
    Module.FS.writeFile('/data/profile.ini', '[player]\nname=arm\n');
  });
  await page.waitForTimeout(800);
  await page.close();
  phone = await open(context, url, log);
  const kept = await phone.page.evaluate(() => Module.FS.readFile('/data/SETUP/SETUP.CFG')[43]);
  assert.strictEqual(kept, 1, 'settings lost after reload');
  await phone.page.locator('#play').tap();
  await phone.reach(START, 4);
  const passed = await phone.reach(ROAD, 4);
  assert(passed.has(DRIVER) && !passed.has(NAME), `asked for the name again: ${[...passed]}`);
  await phone.page.close();
  // A failed music download must not stop the game.
  await context.route('**/music/*', route => route.abort());
  phone = await open(context, url, []);
  await phone.page.locator('#play').tap();
  await phone.reach(START, 4);
  assert(await phone.page.locator('#notice').textContent(), 'no notice about missing music');
  await context.close();
  return { settings_kept: true, plays_without_music: true };
}

// The gamepad has the buttons of the Linux game, in menus, SETUP and the race.
async function gamepad(browser, url) {
  const log = [], context = await browser.newContext({ viewport: { width: 960, height: 640 } });
  await context.addInitScript(() => {
    const held = window.padHeld = new Set();
    const button = i => ({ pressed: held.has(i), touched: false, value: held.has(i) ? 1 : 0 });
    const effects = window.effects = [];
    const vibrationActuator = {
      async playEffect(type, effect) { effects.push({ type, at: performance.now(), ...effect }); return 'complete'; },
      async reset() { return 'complete'; },
    };
    navigator.getGamepads = () => [{ index: 0, id: 'test', mapping: 'standard', connected: true, timestamp: performance.now(),
      vibrationActuator, axes: [0, 0, 0, 0], buttons: Array.from({ length: 17 }, (_, i) => button(i)) }];
  });
  const game = await open(context, url, log), { page } = game;
  const A = 0, B = 1, X = 2, RT = 7, BACK = 8, BEGIN = 9, UP = 12, DOWN = 13;
  const hold = (i, on) => page.evaluate(([i, on]) => { on ? padHeld.add(i) : padHeld.delete(i); }, [i, on]);
  const tap = async (i, wait = 400) => {
    await hold(i, true);
    await page.waitForTimeout(80);
    await hold(i, false);
    await page.waitForTimeout(wait);
  };
  const reach = async (scene, i) => {
    for (const end = Date.now() + 40000; await game.scene() !== scene; await tap(i))
      assert(Date.now() < end, `scene ${scene} not reached with button ${i}, at ${await game.scene()}`);
  };
  const setup = () => page.evaluate(() => [...Module.FS.readFile('/data/SETUP/SETUP.CFG').slice(0x1d, 0x21)]);
  const RB_KEY = 140; // WRF_PAD_RB
  await page.locator('#play').click();
  await reach(START, A);
  await page.waitForTimeout(800);
  await tap(B, 800);
  assert.strictEqual(await game.scene(), START, 'B acts in a menu');
  await tap(DOWN);
  await reach(SETUP, A);
  await page.waitForTimeout(1200);
  for (const i of [DOWN, A, DOWN, A, DOWN, DOWN]) await tap(i); // CONTROLS, DEFINE JOYSTICK, jump
  await game.frame('joystick');
  await tap(A);
  await tap(5); // RB
  await game.frame('joystick-rb');
  for (const i of [DOWN, DOWN, DOWN, A]) await tap(i); // past the weapon and RUMBLE to ACCEPT
  for (const i of [DOWN, A]) await tap(i); // ACCEPT in CONTROLS
  for (const i of [UP, UP, UP, A]) await tap(i, 500); // SAVE, from CONTROLS
  await reach(START, 15);
  assert.strictEqual((await setup())[2], RB_KEY, `jump is not on RB: ${await setup()}`);
  await page.waitForTimeout(800);
  await reach(DRIVER, A);
  await tap(BACK, 1000);
  assert.strictEqual(await game.scene(), CUP, 'Back does not leave the driver page');
  await reach(ROAD, A);
  await hold(RT, true);
  await page.waitForTimeout(9000);
  await game.frame('gamepad-drive');
  await page.evaluate(() => { effects.length = shakes.length = 0; });
  await tap(5, 1500); // jump with the button chosen above
  const { effects, shakes } = await page.evaluate(() => ({ effects, shakes }));
  const landing = effects.findIndex(e => e.strongMagnitude === .55);
  const levels = effects.slice(landing, landing + 7).map(e => Math.round(e.strongMagnitude * 100 / .55));
  assert.deepStrictEqual(levels, [100, 72, 56, 50, 31, 19, 13], `landing does not shake the gamepad: ${levels}`);
  assert.strictEqual(effects[landing].weakMagnitude, .275);
  const took = effects[landing + 6].at - effects[landing].at;
  assert(took > 150 && took < 260, `the pulse takes ${took} ms`);
  assert.deepStrictEqual(shakes, [], 'the phone shakes along with the gamepad');
  await tap(BEGIN);
  const paused = await game.frame('gamepad-paused');
  await tap(B);
  assert.strictEqual(await game.frame(), paused, 'B acts in the pause menu');
  await tap(A); // CONTINUE
  const driving = await game.frame();
  assert.notStrictEqual(driving, paused, 'A does not confirm CONTINUE');
  await page.waitForTimeout(500);
  assert.notStrictEqual(await game.frame(), driving, 'the race does not go on');
  await tap(BEGIN);
  await tap(DOWN);
  await tap(A, 800); // LOSE
  await tap(X);
  assert.strictEqual(await game.scene(), ROAD, 'X leaves the result');
  await tap(A, 800);
  assert.notStrictEqual(await game.scene(), ROAD, 'A does not leave the result');
  await context.close();
  assert.deepStrictEqual(log.filter(line => /error|exception|abort/i.test(line)), []);
  return { menus: true, rebound: true, race: true, pulse_ms: Math.round(took) };
}

// The effect level row in SETUP must keep the engine sample running, not play it once.
async function soundMenu(browser, url) {
  const context = await browser.newContext(devices['Pixel 7 landscape']);
  const phone = await open(context, url, []), { page } = phone;
  await page.locator('#play').tap();
  await phone.reach(START, 4);
  await page.waitForTimeout(500);
  for (const action of [1, 4]) await phone.tap(action); // SETUP
  await page.waitForTimeout(1200);
  const idle = (await phone.stats()).peak;
  const click = async action => { // loudest level reported during the second after a tap
    await phone.tap(action, 0);
    let peak = 0;
    for (let i = 0; i < 5; ++i) {
      await page.waitForTimeout(200);
      peak = Math.max(peak, (await phone.stats()).peak);
    }
    return peak;
  };
  const move = await click(1), select = (await phone.tap(0, 1200), await click(4)); // SOUND
  assert(idle < 0.02 && move > 0.02 && select > 0.02, `SETUP menu sounds: ${idle} ${move} ${select}`);
  await phone.tap(1); // SFX level
  await page.waitForTimeout(1000);
  await phone.frame('sfx-level');
  const peaks = [];
  for (let i = 0; i < 16; ++i) { // eight seconds; the sample itself lasts about one
    await page.waitForTimeout(500);
    peaks.push((await phone.stats()).peak);
  }
  await phone.tap(0, 1200);
  await page.waitForTimeout(1000); // the move sound ends
  const silent = (await phone.stats()).peak;
  await context.close();
  assert(Math.min(...peaks) > 0.02, `the engine sample stops: ${peaks.map(p => p.toFixed(3))}`);
  assert(silent < 0.02, `sound continues after leaving the row: ${silent}`);
  return { menu_move: move, menu_select: select, lowest_peak: Math.min(...peaks), highest_peak: Math.max(...peaks), after_leaving: silent };
}

// The race drawn by the graphics card, and the DOS pictures in a browser that has no WebGL 2.
async function world(browser, url) {
  const report = {};
  await Promise.all([true, false].map(async card => {
    const log = [], context = await browser.newContext(devices['Pixel 7 landscape']);
    if (!card) await context.addInitScript(() => {
      const get = HTMLCanvasElement.prototype.getContext;
      HTMLCanvasElement.prototype.getContext = function (kind, ...rest) { return kind.startsWith('webgl') ? null : get.call(this, kind, ...rest); };
    });
    const phone = await open(context, url + '?view=3d/wireframe', log), { page } = phone;
    await page.locator('#play').tap();
    await phone.reach(ROAD, 4);
    // The canvas as the player sees it, without the controls. Counts pixels near the color of the edges of the road.
    const look = async name => {
      const { data, edges, colors, width } = await page.evaluate(() => {
        const screen = document.getElementById('screen'), all = screen.getContext('2d').getImageData(0, 0, screen.width, screen.height).data;
        const seen = new Set();
        let edges = 0;
        for (let i = 0; i < all.length; i += 4) {
          edges += Math.abs(all[i] - 255) + Math.abs(all[i + 1] - 224) + Math.abs(all[i + 2] - 96) < 12;
          seen.add(all[i] << 16 | all[i + 1] << 8 | all[i + 2]);
        }
        return { data: screen.toDataURL(), edges, colors: seen.size, width: screen.width };
      });
      fs.writeFileSync(path.join(out, name + '.png'), Buffer.from(data.split(',')[1], 'base64'));
      return { data, edges, colors, width };
    };
    const kind = card ? 'wireframe' : 'no-webgl';
    await page.waitForTimeout(1500);
    const ready = await look(kind + '-ready');
    const size = page.viewportSize();
    await phone.at(THUMB, size.width * .8, size.height * .6);
    await page.waitForTimeout(7000);
    const driving = await look(kind + '-drive');
    assert.notStrictEqual(driving.data, ready.data, `${kind}: the picture stands still`);
    if (card) assert(ready.edges > 300 && driving.edges > 300, `no edges of the road: ${ready.edges}, ${driving.edges}`);
    else assert(driving.edges < 300 && log.some(line => line.includes('WebGL 2')), `the page does not fall back: ${log}`);
    assert(!log.some(line => /PAGEERROR|GL_INVALID|INVALID_/.test(line)), log.join('\n'));
    report[kind] = { edges: [ready.edges, driving.edges], colors: driving.colors, width: driving.width };
    await context.close();
  }));
  return report;
}

async function main() {
  const server = spawn('python3', ['-B', path.join(root, 'run_web.py'), '--strict', '--port', '0'], { stdio: ['ignore', 'pipe', 'inherit'] });
  const browser = await chromium.launch({ args: ['--autoplay-policy=user-gesture-required'] });
  try {
    const url = await new Promise((resolve, reject) => {
      server.stdout.once('data', data => resolve(String(data).trim()));
      server.once('exit', code => reject(new Error(`server exited: ${code}`)));
    });
    const names = ['drive', 'saves', 'sound_menu', 'gamepad', 'world'];
    const results = await Promise.allSettled([drive(browser, url), saves(browser, url), soundMenu(browser, url), gamepad(browser, url), world(browser, url)]);
    const report = Object.fromEntries(results.map((r, i) => [names[i], r.status === 'fulfilled' ? r.value : { failed: r.reason.message }]));
    if (results.some(r => r.status === 'rejected')) process.exitCode = 1;
    fs.writeFileSync(path.join(out, 'report.json'), JSON.stringify(report, null, 2) + '\n');
    console.log(JSON.stringify(report, null, 2));
  } finally {
    await browser.close();
    server.kill();
  }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
