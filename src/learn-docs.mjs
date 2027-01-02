import { readFileSync } from 'node:fs';
import { marked, Renderer, TextRenderer } from 'marked';
import { highlight } from './example-code.mjs';

export const docsRoot = '/nelua/learn/';
const upstreamRoot = 'https://nelua.io/';
const compilerRoot = 'https://github.com/Spaceghost/nelua';
const snapshot = 'src/content/learn/';
export const documents = [
  { key: 'installing', title: 'Install Nelua', description: 'Download a development build or build from source on Linux, macOS, or Windows.' },
  { key: 'tutorial', title: 'First program', description: 'Run Hello World, read its generated C, and find your next example.' },
  { key: 'overview', title: 'Language overview', description: 'Syntax, types, memory, functions, metaprogramming, and the fork’s language additions.' },
  { key: 'libraries', title: 'Standard libraries', description: 'Find modules, types, functions, and examples for the built-in libraries.' },
  { key: 'clibraries', title: 'C library bindings', description: 'Look up the C APIs available through Nelua’s built-in C modules.' },
  { key: 'faq', title: 'FAQ', description: 'Design decisions, debugging, stability, and how to help Nelua.' },
  { key: 'runtime-free', title: 'C interop and freestanding', description: 'Generate a C header, embed a Nelua component, or build without a runtime.', upstream: 'overview/#c-interoperability' },
  { key: 'fork', title: 'What the fork adds', description: 'See the upstream baseline, fork features, and their runtime costs.', upstream: 'docs/' },
].map(doc => ({
  ...doc,
  path: docsRoot + doc.key + '/',
  upstream: new URL(doc.upstream ?? doc.key + '/', upstreamRoot).href,
}));

export const advancedGuides = [
  { title: 'Compile-time evaluation', path: '/nelua/compiler/comptime/', description: 'Build static values with ordinary Nelua functions and inspect the resulting C.' },
  { title: 'Bend2 in Nelua', path: '/nelua/compiler/bend2/', description: 'Compare two ways to call Bend, use BendHub libraries and run a parallel sum on CPU or CUDA.' },
  { title: 'Syntax extensions', path: '/nelua/compiler/syntax-extensions/', description: 'Load file-local syntax, compose a pack, or build an extension.' },
  { title: 'Example workshop', path: '/nelua/examples/workshop/', description: 'Run browser examples, inspect generated C, and call Nelua from a C host.' },
];

const docPaths = new Map(documents.map(doc => ['/' + doc.key + '/', doc.path]));
docPaths.set('/comptime/', '/nelua/compiler/comptime/');
docPaths.set('/syntax-extensions/', '/nelua/compiler/syntax-extensions/');
const plainRenderer = new TextRenderer();
const escape = value => value.replace(/[&<>"']/g, char =>
  ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char]);

function localLink(href) {
  const [pathname, fragment] = href.split('#');
  return docPaths.has(pathname) ? docPaths.get(pathname) + (fragment ? '#' + fragment : '') : href;
}

function headingID(title) {
  return title.toLowerCase().replace(/[^a-z0-9_ -]/g, '').trim().replace(/ +/g, '-');
}

function chapterText(html) {
  return html.replace(/<pre\b[^>]*>[\s\S]*?<\/pre>/gi, ' ')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&(?:amp|lt|gt|quot|#39|nbsp);/g, ' ')
    .replace(/\s+/g, ' ').trim();
}

function renderDocument(doc, revision) {
  const markdown = readFileSync(snapshot + doc.key + '.md', 'utf8')
    .replace(/^---\r?\n[\s\S]*?\r?\n---\r?\n/, '')
    .replace(/^\{%\s*(?:endraw|raw)\s*%\}\s*$/gm, '')
    .replace(/^\{:\s*\.[\w.-]+\}\s*$/gm, '')
    .replace(/(`+)\{:\s*\.[\w.-]+\}/g, '$1')
    .replace(/^<a href="(\/[^"]+)" class="btn[^"]*">([^<]+)<\/a>\s*$/gm,
      (_, href, label) => `[${label.replace(/\s+>>$/, '')}](${href})\n`);
  const renderer = new Renderer();
  const headings = [];
  const ids = new Set();
  renderer.heading = function({ tokens, depth }) {
    const title = this.parser.parseInline(tokens, plainRenderer);
    const base = headingID(title) || 'section';
    let id = base;
    for (let count = 1; ids.has(id); count++) id = base + '-' + count;
    ids.add(id);
    headings.push({ id, title, depth });
    return `<h${depth} class="section" id="${id}">${this.parser.parseInline(tokens)}</h${depth}>\n`;
  };
  renderer.link = function(token) {
    return Renderer.prototype.link.call(this, { ...token, href: localLink(token.href) });
  };
  renderer.table = function(token) {
    return `<div class="table-wrap">${Renderer.prototype.table.call(this, token)}</div>\n`;
  };
  renderer.code = function(token) {
    if (token.lang === 'nelua') return `<pre><code class="language-nelua">${highlight(token.text)}</code></pre>\n`;
    return Renderer.prototype.code.call(this, token);
  };
  const html = marked.parse(markdown, { renderer, gfm: true, async: false }).trim();
  const sections = html.split(/<h[2-6] class="section" id="[^"]+">[\s\S]*?<\/h[2-6]>/);
  const toc = headings.filter(heading => heading.depth === 2);
  const index = [
    { path: doc.key + '/', title: doc.title, text: doc.description + ' ' + chapterText(sections[0] ?? '') },
    ...headings.map((heading, offset) => ({
      path: doc.key + '/#' + heading.id,
      title: heading.title,
      chapter: doc.title,
      text: chapterText(sections[offset + 1] ?? '').slice(0, 480),
    })),
  ];

  return {
    ...doc,
    source: compilerRoot + '/blob/' + revision + '/docs/pages/' + doc.key + '.md',
    html,
    index,
    toc: toc.map(section => `<li><a href="#${section.id}">${escape(section.title)}</a></li>`).join('\n'),
  };
}

export function loadLearningDocs() {
  const revision = readFileSync(snapshot + 'REVISION', 'utf8').trim();
  return documents.map(doc => renderDocument(doc, revision));
}
