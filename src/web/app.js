'use strict';
const $ = id => document.getElementById(id);
const SAVE = '/data', DEFAULTS = '/defaults';
const audio = { context: null, port: null, stats: null, kind: 'none' };
let noticeTimer = 0;

function notice(text) {
  $('notice').textContent = text;
  $('notice').hidden = false;
  clearTimeout(noticeTimer);
  noticeTimer = setTimeout(() => { $('notice').hidden = true; }, 6000);
}
function fail(text) {
  $('cover').hidden = false;
  $('bar').hidden = $('play').hidden = $('hint').hidden = true;
  $('status').textContent = text;
}

// ---- audio
async function addWorklet(context) {
  try {
    await context.audioWorklet.addModule('audio_worklet.js');
  } catch {
    // Some sandboxed frames refuse module files but accept a blob.
    const code = await (await fetch('audio_worklet.js')).text();
    const url = URL.createObjectURL(new Blob([code], { type: 'text/javascript' }));
    await context.audioWorklet.addModule(url);
    URL.revokeObjectURL(url);
  }
  const node = new AudioWorkletNode(context, 'rally-audio', { numberOfInputs: 0, outputChannelCount: [2] });
  node.connect(context.destination);
  return node.port;
}
// Runs the same processor on the page thread where AudioWorklet is unavailable, such as plain HTTP.
async function addScriptNode(context) {
  const channel = new MessageChannel();
  let Processor;
  const code = await (await fetch('audio_worklet.js')).text();
  const script = document.createElement('script');
  window.AudioWorkletProcessor = class { constructor() { this.port = channel.port2; } };
  window.registerProcessor = (name, type) => { Processor = type; };
  window.sampleRate = context.sampleRate;
  Object.defineProperty(window, 'currentTime', { get: () => context.currentTime });
  script.textContent = code;
  document.head.append(script);
  if (!Processor) throw new Error('audio script blocked');
  const processor = new Processor();
  const node = context.createScriptProcessor(1024, 0, 2);
  node.onaudioprocess = ({ outputBuffer: b }) =>
    processor.process([], [[b.getChannelData(0), b.getChannelData(1)]]);
  node.connect(context.destination);
  audio.node = node; // keep it alive
  return channel.port1;
}
async function openAudio() {
  try {
    if (navigator.audioSession) navigator.audioSession.type = 'playback';
    const context = audio.context = new (window.AudioContext || window.webkitAudioContext)({ latencyHint: 'interactive' });
    context.resume();
    try {
      audio.port = await addWorklet(context);
      audio.kind = 'worklet';
    } catch (error) {
      console.warn('AudioWorklet unavailable:', error);
      audio.port = await addScriptNode(context);
      audio.kind = 'script';
    }
    audio.port.onmessage = ({ data }) => { audio.stats = data; };
  } catch (error) {
    console.warn(error);
    notice('เบราว์เซอร์นี้เปิดเสียงไม่ได้ เล่นต่อได้แบบไม่มีเสียง');
  }
}
function wake() {
  if (audio.context && audio.context.state !== 'running' && !document.hidden) audio.context.resume().catch(() => {});
}

// ---- music, one file per track
const tracks = new Map();
function loadTrack(number) {
  if (tracks.has(number)) return tracks.get(number);
  const file = `TRACK${String(number).padStart(2, '0')}.ogg`;
  const job = (async () => {
    const bytes = new Uint8Array(await (await get(`music/${file}`)).arrayBuffer());
    Module.FS.mkdirTree('/assets/MUSIC');
    Module.FS.writeFile(`/assets/MUSIC/${file}`, bytes);
    Module.trackReady(number);
  })().catch(error => {
    console.warn(error);
    tracks.delete(number); // the next request tries again
    notice('โหลดเพลงไม่สำเร็จ เล่นต่อได้แบบไม่มีเพลง');
  });
  tracks.set(number, job);
  return job;
}

// ---- images and effects, split into the files the game reads
async function get(path) {
  const response = await fetch(path);
  if (!response.ok) throw new Error(`${path}: ${response.status}`);
  return response;
}
function wavFile(data, rate, { channels, bytes }) {
  const file = new Uint8Array(44 + data.length), view = new DataView(file.buffer);
  const text = (at, value) => [...value].forEach((c, i) => { file[at + i] = c.charCodeAt(0); });
  text(0, 'RIFF'); view.setUint32(4, 36 + data.length, true); text(8, 'WAVEfmt ');
  view.setUint32(16, 16, true); view.setUint16(20, 1, true); view.setUint16(22, channels, true);
  view.setUint32(24, rate, true); view.setUint32(28, rate * channels * bytes, true);
  view.setUint16(32, channels * bytes, true); view.setUint16(34, bytes * 8, true);
  text(36, 'data'); view.setUint32(40, data.length, true);
  file.set(data, 44);
  return file;
}
async function loadAssets() {
  const { FS } = Module;
  const layout = await (await get('assets.json')).json();
  let done = 0;
  const makeFolder = path => FS.mkdirTree(path.slice(0, path.lastIndexOf('/')));
  const step = () => { $('bar').value = ++done / (layout.sheets.length + 1); };
  await Promise.all([
    ...layout.sheets.map(async ({ file, tiles }) => {
      Module.openSheet(await (await get(file)).arrayBuffer());
      for (const [x, y, w, h, [first, ...copies]] of tiles) {
        makeFolder(`/${first}`);
        Module.saveTile(x, y, w, h, `/${first}`);
        for (const copy of copies) {
          makeFolder(`/${copy}`);
          FS.writeFile(`/${copy}`, FS.readFile(`/${first}`));
        }
      }
      step();
    }),
    (async () => {
      const sound = new Uint8Array(await (await get('sfx.wav')).arrayBuffer(), 44);
      FS.mkdirTree('/assets/SFX');
      for (const [path, at, size, rate] of layout.effects) FS.writeFile(`/${path}`, wavFile(sound.subarray(at, at + size), rate, layout));
      step();
    })(),
  ]);
}

// ---- saved settings and scores
function openSaves() {
  const { FS } = Module;
  const seed = () => {
    for (const path of ['SETUP/SETUP.CFG', 'HISCORE/HISCORE.DAT']) {
      const from = `${DEFAULTS}/${path}`, to = `${SAVE}/${path}`;
      if (FS.analyzePath(from).exists && !FS.analyzePath(to).exists) {
        FS.mkdirTree(to.slice(0, to.lastIndexOf('/')));
        FS.writeFile(to, FS.readFile(from));
      }
    }
  };
  return new Promise(resolve => {
    FS.mkdirTree(SAVE);
    try {
      FS.mount(Module.IDBFS, { autoPersist: true }, SAVE);
      FS.syncfs(true, error => {
        if (error) {
          console.warn(error);
          FS.unmount(SAVE); // play from memory
        }
        seed();
        resolve(!error);
      });
    } catch (error) {
      console.warn(error);
      seed();
      resolve(false);
    }
  });
}

// ---- touch buttons: a finger may slide from one button to another
const fingers = new Map();
function press(id, button) {
  const old = fingers.get(id);
  if (old === button) return;
  fingers.set(id, button);
  for (const target of [old, button]) {
    if (!target) continue;
    const on = [...fingers.values()].includes(target);
    target.classList.toggle('on', on);
    Module.setAction?.(Number(target.dataset.action), on);
  }
}
function buttonAt(event) {
  return document.elementFromPoint(event.clientX, event.clientY)?.closest('[data-action]') ?? null;
}
$('game').addEventListener('pointerdown', event => {
  wake();
  const button = event.target.closest('[data-action]');
  if (!button) return;
  event.preventDefault();
  if (event.target.hasPointerCapture?.(event.pointerId)) event.target.releasePointerCapture(event.pointerId);
  press(event.pointerId, button);
});
addEventListener('pointermove', event => { if (fingers.has(event.pointerId)) press(event.pointerId, buttonAt(event)); });
for (const type of ['pointerup', 'pointercancel']) {
  addEventListener(type, event => {
    if (!fingers.has(event.pointerId)) return;
    press(event.pointerId, null);
    fingers.delete(event.pointerId);
  });
}
function releaseAll() {
  for (const id of [...fingers.keys()]) press(id, null);
  fingers.clear();
  Module.releaseKeys?.();
}
addEventListener('contextmenu', event => event.preventDefault());
addEventListener('touchmove', event => event.preventDefault(), { passive: false });
addEventListener('keydown', wake, true);
document.addEventListener('visibilitychange', () => {
  if (document.hidden) {
    releaseAll();
    audio.context?.suspend();
  } else {
    audio.port?.postMessage('clear');
    wake();
  }
});

if (document.fullscreenEnabled) {
  $('full').hidden = false;
  $('full').addEventListener('click', async () => {
    try {
      if (document.fullscreenElement) return void await document.exitFullscreen();
      await $('game').requestFullscreen();
      await screen.orientation?.lock?.('landscape').catch(() => {});
      await navigator.keyboard?.lock?.(['Escape']).catch(() => {});
    } catch {
      notice('เปิดเต็มจอไม่ได้ในหน้านี้');
    }
  });
}

// ---- Emscripten module
const files = { 'rally.data': 'assets.bin' };
var Module = {
  locateFile: path => files[path] ?? path,
  onAbort: () => fail('เกมหยุดทำงาน โหลดหน้านี้ใหม่เพื่อเล่นต่อ'),
  audioPush(rate, view) {
    if (!audio.port || audio.context.state !== 'running') return;
    const samples = new Uint8Array(view).buffer;
    audio.port.postMessage({ rate, samples }, [samples]);
  },
  loadTrack,
  sceneChanged(scene) { Module.scene = scene; },
  gameFailed(message) {
    console.error(message);
    fail('เกมหยุดทำงาน: ' + message);
  },
  async onRuntimeInitialized() {
    try {
      await loadAssets();
    } catch (error) {
      console.error(error);
      return fail('โหลดเกมไม่สำเร็จ ตรวจอินเทอร์เน็ตแล้วโหลดหน้านี้ใหม่');
    }
    Module.saved = await openSaves();
    $('bar').hidden = true;
    $('status').textContent = 'พร้อมเล่น มีเสียง';
    $('play').hidden = false;
    $('play').focus();
    for (const track of [19, 12, 15]) loadTrack(track);
    $('play').addEventListener('click', () => {
      openAudio();
      $('cover').hidden = true;
      $('play').blur();
      Module.start();
    }, { once: true });
  },
};
addEventListener('error', event => {
  if (!Module.start) fail('โหลดเกมไม่สำเร็จ ตรวจอินเทอร์เน็ตแล้วโหลดหน้านี้ใหม่');
});
addEventListener('unhandledrejection', () => {
  if (!Module.start) fail('โหลดเกมไม่สำเร็จ ตรวจอินเทอร์เน็ตแล้วโหลดหน้านี้ใหม่');
});
