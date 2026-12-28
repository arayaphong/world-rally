// How fast the page draws the races of the 3D trial. The line stays after a race and then speaks of all of it.
'use strict';
const speed = (() => {
  const ROAD = 10;
  let racing = false, last = 0, since = 0, frames = [], works = [], cards = [], shown = 0;
  let gl = null, timer = null, open = null, waiting = []; // the clock of the graphics card, which few browsers have

  const mean = list => list.reduce((sum, value) => sum + value, 0) / list.length;

  // What the race was like from one picture on. Times are in milliseconds.
  function summary(from = 0) {
    const gaps = frames.slice(from), card = cards.slice(from ? -60 : 0);
    if (!gaps.length) return null;
    return { rate: 1000 / mean(gaps), worst: Math.max(...gaps), late: gaps.filter(gap => gap > 25).length,
      frames: gaps.length, work: mean(works.slice(from)), card: card.length ? mean(card) : null };
  }

  function show(name, s) {
    const card = s.card === null ? '' : ` · การ์ดจอ ${s.card.toFixed(1)} ms`;
    document.getElementById('speed').textContent =
      `${name}${s.rate.toFixed(0)} ภาพ/วินาที · ช้าสุด ${s.worst.toFixed(0)} ms · ภาพช้า ${s.late}/${s.frames} · คำนวณ ${s.work.toFixed(1)} ms${card}`;
  }

  function collect() {
    while (waiting.length && gl.getQueryParameter(waiting[0], gl.QUERY_RESULT_AVAILABLE)) {
      const query = waiting.shift();
      if (!gl.getParameter(timer.GPU_DISJOINT_EXT)) cards.push(gl.getQueryParameter(query, gl.QUERY_RESULT) / 1e6);
      gl.deleteQuery(query);
    }
  }

  return {
    summary,
    sceneChanged(scene) {
      if (racing && frames.length) show('ทั้งการแข่ง: ', summary());
      racing = scene === ROAD;
      if (racing) [last, since, frames, works, cards, shown] = [0, 0, [], [], [], 0];
    },
    // After each picture, with the time that the program took for it.
    frameDone(work) {
      const now = performance.now(), gap = now - last;
      const first = !last;
      last = now;
      // A hidden page stands still, which is not slow.
      if (!racing || first || gap > 1000) return;
      frames.push(gap);
      works.push(work);
      if (now - since < 1000) return;
      since = now;
      document.getElementById('speed').hidden = false;
      show('', summary(shown));
      shown = frames.length;
    },
    // Around the drawing of the world.
    timeCard(on) {
      if (!gl) {
        gl = document.getElementById('world').getContext('webgl2');
        timer = gl?.getExtension('EXT_disjoint_timer_query_webgl2');
      }
      if (!timer || gl.isContextLost()) return void (open = null, waiting = []);
      if (on) {
        collect();
        if (waiting.length > 8) return;
        gl.beginQuery(timer.TIME_ELAPSED_EXT, open = gl.createQuery());
      } else if (open) {
        gl.endQuery(timer.TIME_ELAPSED_EXT);
        waiting.push(open);
        open = null;
      }
    },
  };
})();
