// Baixa os ícones Material Symbols Rounded (Google, licença Apache 2.0) e gera
// PNGs brancos em images/icons/. No app eles são coloridos com blendColor.
// Uso: npm install && npm run icones
import { Resvg } from '@resvg/resvg-js';
import { mkdir, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const VERSION = '0.47.6';
const SIZE = 96;

// [nome no app, arquivo do Material Symbols]
const ICONS = [
  // seções
  ['live_tv', 'live_tv'], ['movie', 'movie'], ['video_library', 'video_library'], ['settings', 'settings'],
  // botões do controle
  ['arrow_back', 'arrow_back'], ['asterisk', 'asterisk'], ['swap_vert', 'swap_vert'], ['swap_horiz', 'swap_horiz'],
  // favoritos e estados
  ['star', 'star'], ['star_fill', 'star-fill'], ['error', 'error'], ['link', 'link'], ['playlist_play', 'playlist_play'],
  ['smartphone', 'mobile'],
  // login, conta e configurações
  ['home', 'home'], ['dns', 'dns'], ['person', 'person'], ['password', 'password'], ['pin', 'pin'],
  ['login', 'login'], ['event', 'event'], ['check_circle', 'check_circle'], ['devices', 'devices'],
  ['format_list_bulleted', 'format_list_bulleted'], ['refresh', 'refresh'], ['keyboard', 'keyboard'],
  ['folder', 'folder'], ['schedule', 'schedule'], ['visibility', 'visibility'], ['wifi', 'wifi'],
  // categorias
  ['newspaper', 'newspaper'], ['sports_soccer', 'sports_soccer'], ['music_note', 'music_note'],
  ['child_care', 'child_care'], ['church', 'church'], ['school', 'school'], ['account_balance', 'account_balance'],
  ['category', 'category'], ['bolt', 'bolt'], ['sentiment_very_satisfied', 'sentiment_very_satisfied'],
  ['skull', 'skull'], ['theater_comedy', 'theater_comedy'], ['favorite', 'favorite'],
  ['rocket_launch', 'rocket_launch'], ['animation', 'animation'], ['public', 'public'],
  ['new_releases', 'fiber_new'], ['restaurant', 'restaurant'], ['pets', 'pets'],
];

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const out = join(root, 'images', 'icons');
await mkdir(out, { recursive: true });

for (const [name, file] of ICONS) {
  const url = `https://cdn.jsdelivr.net/npm/@material-symbols/svg-400@${VERSION}/rounded/${file}.svg`;
  const res = await fetch(url);
  if (!res.ok) throw new Error(`Ícone não encontrado: ${file} (${res.status})`);
  const svg = (await res.text()).replace('<svg ', '<svg fill="#FFFFFF" ');
  const png = new Resvg(svg, { fitTo: { mode: 'width', value: SIZE } }).render().asPng();
  await writeFile(join(out, `${name}.png`), png);
  console.log(`ok  ${name}.png`);
}
console.log(`${ICONS.length} ícones em ${out}`);
