// Gera os gráficos vetoriais do LivreTV em images/: anel de carregamento,
// fundos dos blocos da tela inicial e a sombra usada sobre as capas.
// Uso: npm install && npm run graficos
import { Resvg } from '@resvg/resvg-js';
import { writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const out = join(root, 'images');

async function save(name, svg) {
  const png = new Resvg(svg).render().asPng();
  await writeFile(join(out, name), png);
  console.log(`ok  ${name}`);
}

// Anel de carregamento: arco branco com cauda que some aos poucos.
// No app ele é colorido com blendColor e gira com uma Animation.
function loaderArc(size, stroke) {
  const c = size / 2;
  const r = c - stroke;
  const steps = 48;
  const sweep = 300; // graus
  let paths = '';
  for (let i = 0; i < steps; i++) {
    const a0 = (-90 + (sweep * i) / steps) * (Math.PI / 180);
    const a1 = (-90 + (sweep * (i + 1.4)) / steps) * (Math.PI / 180);
    const x0 = c + r * Math.cos(a0), y0 = c + r * Math.sin(a0);
    const x1 = c + r * Math.cos(a1), y1 = c + r * Math.sin(a1);
    const op = Math.pow((i + 1) / steps, 1.6).toFixed(3);
    paths += `<path d="M${x0.toFixed(2)} ${y0.toFixed(2)} A${r} ${r} 0 0 1 ${x1.toFixed(2)} ${y1.toFixed(2)}" stroke="#fff" stroke-opacity="${op}" stroke-width="${stroke}" fill="none"/>`;
  }
  // Cabeça arredondada
  const ah = (-90 + sweep) * (Math.PI / 180);
  paths += `<circle cx="${(c + r * Math.cos(ah)).toFixed(2)}" cy="${(c + r * Math.sin(ah)).toFixed(2)}" r="${stroke / 2}" fill="#fff"/>`;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}">${paths}</svg>`;
}

function loaderTrack(size, stroke) {
  const c = size / 2;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}">
    <circle cx="${c}" cy="${c}" r="${c - stroke}" stroke="#fff" stroke-width="${stroke}" fill="none"/></svg>`;
}

// Fundo dos blocos grandes da tela inicial: degradê diagonal com um brilho
function tile(w, h, from, to) {
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}">
    <defs>
      <linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0" stop-color="${from}"/><stop offset="1" stop-color="${to}"/>
      </linearGradient>
      <radialGradient id="l" cx="0.85" cy="0.1" r="0.7">
        <stop offset="0" stop-color="#fff" stop-opacity="0.22"/><stop offset="1" stop-color="#fff" stop-opacity="0"/>
      </radialGradient>
      <clipPath id="c"><rect width="${w}" height="${h}" rx="26"/></clipPath>
    </defs>
    <g clip-path="url(#c)">
      <rect width="${w}" height="${h}" fill="url(#g)"/>
      <rect width="${w}" height="${h}" fill="url(#l)"/>
      <circle cx="${w * 0.92}" cy="${h * 1.05}" r="${h * 0.62}" fill="#fff" fill-opacity="0.06"/>
    </g></svg>`;
}

// Sombra sobre a capa de fundo (estilo central de mídia): escurece a
// esquerda e a parte de baixo para o texto continuar legível.
function shade(w, h, bg) {
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}">
    <defs>
      <linearGradient id="x" x1="0" y1="0" x2="1" y2="0">
        <stop offset="0" stop-color="${bg}" stop-opacity="1"/>
        <stop offset="0.45" stop-color="${bg}" stop-opacity="0.82"/>
        <stop offset="1" stop-color="${bg}" stop-opacity="0.45"/>
      </linearGradient>
      <linearGradient id="y" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0.35" stop-color="${bg}" stop-opacity="0"/>
        <stop offset="1" stop-color="${bg}" stop-opacity="1"/>
      </linearGradient>
    </defs>
    <rect width="${w}" height="${h}" fill="url(#x)"/>
    <rect width="${w}" height="${h}" fill="url(#y)"/></svg>`;
}

// Faixa que esmaece para a direita, atrás do menu lateral aberto
function railFade(w, h, bg) {
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}">
    <defs><linearGradient id="x" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="${bg}" stop-opacity="0.9"/><stop offset="1" stop-color="${bg}" stop-opacity="0"/>
    </linearGradient></defs>
    <rect width="${w}" height="${h}" fill="url(#x)"/></svg>`;
}

const BG = '#0A0E13';
await save('loader_arc.png', loaderArc(192, 14));
await save('loader_track.png', loaderTrack(192, 14));
await save('tile_live.png', tile(520, 300, '#19B5E8', '#1246B8'));
await save('tile_movies.png', tile(520, 300, '#9B3DF0', '#4A12C4'));
await save('tile_series.png', tile(520, 300, '#FF8A3D', '#D42A62'));
await save('shade.png', shade(480, 270, BG));
await save('rail_fade.png', railFade(64, 16, BG));
