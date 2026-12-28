#!/usr/bin/env node
// Run world_flight in Chromium and keep its pictures: run_world_flight.js SITE_DIR OUTPUT_DIR COURSE PART. See scripts/verify_3d_gpu.py.
'use strict';
const { chromium } = require('playwright');
const fs = require('node:fs');
const http = require('node:http');
const path = require('node:path');
const [site, out] = process.argv.slice(2, 4).map(p => path.resolve(p));
const [course, part] = process.argv.slice(4);
const types = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm' };

async function main() {
  const server = http.createServer((request, response) => {
    const file = path.join(site, path.basename(request.url.split('?')[0]));
    if (!fs.existsSync(file)) return response.writeHead(404).end();
    response.writeHead(200, { 'Content-Type': types[path.extname(file)] ?? 'application/octet-stream' });
    fs.createReadStream(file).pipe(response);
  });
  await new Promise(ready => server.listen(0, '127.0.0.1', ready));
  const browser = await chromium.launch();
  let good = false;
  try {
    const page = await browser.newPage();
    page.on('console', message => { console.log(message.text()); good ||= message.text() === 'PASS'; });
    page.on('pageerror', error => console.log('PAGEERROR ' + error.message));
    await page.goto(`http://127.0.0.1:${server.address().port}/flight.html?${course}&${part}`);
    await page.waitForFunction(() => window.Module?.finished, null, { timeout: 500000 });
    for (const name of await page.evaluate(() => Module.FS.readdir('/out').filter(n => n.endsWith('.ppm')))) {
      const data = await page.evaluate(async name => {
        const reader = new FileReader();
        const done = new Promise(resolve => { reader.onload = resolve; });
        reader.readAsDataURL(new Blob([Module.FS.readFile('/out/' + name)]));
        await done;
        return reader.result.split(',')[1];
      }, name);
      fs.writeFileSync(path.join(out, name), Buffer.from(data, 'base64'));
    }
  } finally {
    await browser.close();
    server.close();
  }
  process.exitCode = good ? 0 : 1;
}
main();
