#!/usr/bin/env node
// Open a fresh Chromium profile and build/run the same source in matched Studio UIs.
const { chromium } = require('playwright-core');
const { readFileSync, mkdtempSync, rmSync, mkdirSync, writeFileSync } = require('node:fs');
const { join, basename } = require('node:path');
const { tmpdir } = require('node:os');

async function main() {
  const mode = basename(process.argv[1]);
  if (!['studio', 'upstream'].includes(mode) || process.argv.length !== 3) {
    throw new Error('invoke as studio or upstream with one Nelua source path');
  }
  const source = readFileSync(process.argv[2], 'utf8');
  const scratch = process.env.SHOOTOUT_BROWSER_SCRATCH || tmpdir();
  const profile = mkdtempSync(join(scratch, `browser-${mode}-`));
  const logs = process.env.SHOOTOUT_BROWSER_LOG_DIR;
  const events = [];
  let context;
  try {
    context = await chromium.launchPersistentContext(profile, {
      executablePath: process.env.SHOOTOUT_CHROMIUM || '/usr/bin/chromium',
      headless: true,
      args: ['--no-sandbox', '--disable-dev-shm-usage', '--disable-background-networking', '--no-first-run'],
      viewport: { width: 1280, height: 900 },
    });
    const page = context.pages()[0] || await context.newPage();
    page.on('console', msg => events.push(`console ${msg.type()}: ${msg.text()}`));
    page.on('pageerror', error => events.push(`pageerror: ${error.message}`));
    const route = mode === 'studio' ? 'studio' : 'reference-studio';
    await page.goto(`http://127.0.0.1:8765/nelua/${route}/`, { waitUntil: 'load', timeout: 30000 });
    await page.locator('#studio-source').fill(source);
    await page.locator('#studio-run').click();
    await page.waitForFunction(() => {
      const text = document.querySelector('#studio-status')?.textContent || '';
      return text === 'Program finished.' || text === 'Build or execution stopped. See the console.';
    }, null, { timeout: 170000 });
    const status = await page.locator('#studio-status').textContent();
    const result = await page.locator('#studio-result').textContent();
    events.push(`status: ${status}\nresult: ${result}`);
    if (status !== 'Program finished.' || !/(?:^|\n)7760\r?\n/.test(result) || !result.includes('Process exit: 0')) {
      throw new Error(`browser build/run failed: ${status}: ${result.slice(-2000)}`);
    }
    console.log('7760');
  } finally {
    if (logs) {
      mkdirSync(logs, { recursive: true });
      writeFileSync(join(logs, `${mode}-${Date.now()}-${process.pid}.log`), events.join('\n') + '\n');
    }
    if (context) await context.close();
    rmSync(profile, { recursive: true, force: true });
  }
}
main().catch(error => { console.error(error.stack || error); process.exitCode = 1; });
