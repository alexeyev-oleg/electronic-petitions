// Deterministic full-page screenshots of the staff portal (login, dashboard modules, detail pages).
//   node scripts/portal-shots.mjs <siteDir> <outDir> [port]
// <siteDir> is a folder with the portal in staff/ (e.g. the output of build-site.mjs).
// Why it is built this way (before this, the same tree gave different PNGs from run to run):
//   - the pointer is parked where nothing is hoverable (the click on "Sign in" left it over a link);
//   - scroll is reset and animations are disabled (sticky sidebar, transitions);
//   - the capture width is clipped to the viewport, because a page wider than the viewport
//     made the full-page width jitter by a few pixels.
import { chromium } from '@playwright/test';
import { spawn } from 'node:child_process';
import { mkdirSync } from 'node:fs';

const [site, out, port = '4470'] = process.argv.slice(2);
if (!site || !out) {
  console.error('usage: node scripts/portal-shots.mjs <siteDir> <outDir> [port]');
  process.exit(2);
}
mkdirSync(out, { recursive: true });
const srv = spawn('python3', ['-m', 'http.server', port, '--bind', '127.0.0.1', '--directory', site], { stdio: 'ignore' });
await new Promise((r) => setTimeout(r, 1000));
const base = `http://127.0.0.1:${port}/staff`;
const browser = await chromium.launch();
try {
  for (const w of [1440, 390]) {
    const ctx = await browser.newContext({ viewport: { width: w, height: 900 }, reducedMotion: 'reduce', locale: 'ru-RU', timezoneId: 'Asia/Jerusalem' });
    const p = await ctx.newPage();
    const shot = async (name) => {
      await p.evaluate(() => document.fonts.ready);
      await p.waitForLoadState('networkidle');
      await p.evaluate(() => window.scrollTo(0, 0));
      await p.mouse.move(w - 1, 899);
      await p.evaluate(() => document.activeElement instanceof HTMLElement && document.activeElement.blur());
      await p.waitForTimeout(150);
      await p.evaluate(() => new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r))));
      const height = await p.evaluate(() => document.documentElement.scrollHeight);
      await p.screenshot({ path: `${out}/adm-${w}-${name}.png`, fullPage: true, animations: 'disabled', clip: { x: 0, y: 0, width: w, height } });
    };
    await p.goto(`${base}/index.html`, { waitUntil: 'networkidle' });
    await shot('login');
    await p.fill('#email', 'admin@gesher.mock');
    await p.fill('#password', 'staff123');
    await Promise.all([p.waitForURL(/dashboard/), p.click('button[type=submit]')]);
    await shot('dashboard');
    for (const id of ['complaints', 'enforcement', 'admin']) {
      await p.click(`[data-module="${id}"]`);
      await shot(`dash-${id}`);
    }
    for (const page of ['petition.html?id=p1', 'complaint.html?id=c1', 'enforcement.html?id=e1']) {
      await p.goto(`${base}/${page}`, { waitUntil: 'networkidle' });
      await shot(page.split('.')[0]);
    }
    await ctx.close();
  }
} finally {
  await browser.close();
  srv.kill();
}
console.log(`portal-shots: ${out}`);
