import { execFileSync } from 'node:child_process';
import { copyFileSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

for (const [name, target] of [['client', 'studio.js'], ['worker', 'worker.js']]) {
  const entry = 'studio-' + name;
  const build = 'build/' + entry;
  execFileSync('node_modules/.bin/imba', [
    'build', 'src/' + entry + '.imba', '--web', '--production', '--bundle', '--minify',
    '--no-sourcemap', '--outdir', build,
  ], { stdio: 'inherit' });
  const manifest = JSON.parse(readFileSync(join(build, 'manifest.json'), 'utf8'));
  copyFileSync(join(build, manifest.main), 'public/nelua/studio/' + target);
  if (name === 'client') {
    const stylesheet = Object.keys(manifest).find(path => path.endsWith('.css'));
    if (!stylesheet) throw new Error('The Studio stylesheet was not generated');
    copyFileSync(build + stylesheet, 'public/nelua/studio/studio.css');
  }
}
