import { execFileSync } from 'node:child_process';
import { copyFileSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const entries = {
  'project-tools': 'assets/project-tools.js',
  'nsh-session': 'assets/nsh-session.js',
  'site-menu': 'assets/site-menu.js',
  'source-tabs': 'assets/source-tabs.js',
  'learn-search': 'assets/learn-search.js',
  'applet-coverage': 'nebox/applet-coverage.js',
  'nelibc-results': 'nelibc/results.js',
  'nelibc-lab': 'nelibc/lab.js',
};
for (const [entry, path] of Object.entries(entries)) {
  const build = 'build/ui-' + entry;
  execFileSync('node_modules/.bin/imba', [
    'build', 'src/' + entry + '.imba', '--web', '--production', '--bundle', '--minify',
    '--no-sourcemap', '--outdir', build,
  ], { stdio: 'inherit' });
  const manifest = JSON.parse(readFileSync(join(build, 'manifest.json'), 'utf8'));
  const script = readFileSync(join(build, manifest.main), 'utf8');
  writeFileSync('public/nelua/' + path, '(() => {\n' + script + '\n})();\n');
  if (entry === 'source-tabs') {
    const stylesheet = Object.keys(manifest).find(key => key.endsWith('.css'));
    if (!stylesheet) throw new Error('The Imba site stylesheet was not generated');
    copyFileSync(build + stylesheet, 'public/nelua/assets/imba-theme.css');
  }
}
