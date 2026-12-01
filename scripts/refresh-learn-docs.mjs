import { execFileSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import { documents } from '../src/learn-docs.mjs';

const [checkout, ref = 'HEAD'] = process.argv.slice(2);
if (!checkout) throw new Error('Usage: npm run learn:refresh -- /path/to/Spaceghost/nelua [revision]');
const revision = execFileSync('git', ['-C', checkout, 'rev-parse', '--verify', '--end-of-options', ref + '^{commit}'],
  { encoding: 'utf8' }).trim();
const read = path => execFileSync('git', ['-C', checkout, 'show', revision + ':' + path]);
const docs = documents.map(doc => [doc.key + '.md', read('docs/pages/' + doc.key + '.md')]);
const license = read('LICENSE');
const target = new URL('../src/content/learn/', import.meta.url);
for (const [name, data] of docs) writeFileSync(new URL(name, target), data);
writeFileSync(new URL('REVISION', target), revision + '\n');
writeFileSync(new URL('LICENSE', target), license);
console.log(`Refreshed ${docs.length} documentation pages from ${revision}`);
