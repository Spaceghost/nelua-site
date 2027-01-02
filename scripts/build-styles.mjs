import { readFileSync, writeFileSync } from 'node:fs';
import { compile } from 'imba/compiler';

const styles = {
  projects: 'assets/projects.css',
  navigation: 'assets/navigation.css',
  site: 'assets/site.css',
  language: 'assets/language.css',
  learn: 'assets/learn.css',
  performance: 'assets/performance.css',
  shootouts: 'assets/shootouts.css',
  'boot-lab': 'assets/boot-lab.css',
  community: 'community/styles.css',
  nebox: 'nebox/guide.css',
  'applet-coverage': 'nebox/applet-coverage.css',
  'nelibc-results': 'nelibc/results.css',
  'nelibc-lab': 'nelibc/lab.css',
  'theseus-demo': 'init/vm/demo.css',
  'life-lab': 'examples/life/lab.css',
  workshop: 'examples/workshop/workshop.css',
};

for (const [name, path] of Object.entries(styles)) {
  const sourcePath = 'src/styles/' + name + '.imba';
  const { css, errors } = compile(readFileSync(sourcePath, 'utf8'), { sourcePath, target: 'browser' });
  if (errors.length) throw new Error(sourcePath + ': ' + errors.map(error => error.message).join('\n'));
  // Retain the original cascade when the shared Imba rules meet vendor CSS.
  let output = css.replace(/:not\((?:\._0|#_)\)/g, '')
    .replace(/:is\((:[\w-]+),\s*\.\\@[\w-]+\)/g, '$1');
  if (name === 'theseus-demo') {
    output = readFileSync('node_modules/@xterm/xterm/css/xterm.css', 'utf8') + '\n' + output;
  }
  if (name === 'nelibc-results') {
    output += '\n' + readFileSync('src/styles/nelibc.css', 'utf8').trimEnd();
  }
  writeFileSync('public/nelua/' + path, output + '\n');
}
