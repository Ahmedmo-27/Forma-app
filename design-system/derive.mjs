// Scoreboard token derivation: gym seed (primary) + gym background -> every role, light + dark.
// Same algorithm the Flutter TenantTheme will port. Prints CSS blocks + a contrast report.
const lin = c => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
const delin = c => (c <= 0.0031308 ? 12.92 * c : 1.055 * c ** (1 / 2.4) - 0.055);
const hexToRgb = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255);
const rgbToHex = rgb => '#' + rgb.map(c => Math.round(Math.min(1, Math.max(0, c)) * 255).toString(16).padStart(2, '0')).join('').toUpperCase();
function toOklch(hex) {
  const [r, g, b] = hexToRgb(hex).map(lin);
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  const L = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s;
  const A = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s;
  const B = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s;
  return [L, Math.hypot(A, B), (Math.atan2(B, A) * 180) / Math.PI];
}
function inGamut([L, C, H]) {
  const a = C * Math.cos((H * Math.PI) / 180), b = C * Math.sin((H * Math.PI) / 180);
  const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3;
  return [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s];
}
// reduce chroma until in sRGB gamut
function oklch(L, C, H) {
  let c = C;
  for (let i = 0; i < 60; i++) {
    const rgb = inGamut([L, c, H]);
    if (rgb.every(v => v >= -0.0005 && v <= 1.0005)) return rgbToHex(rgb.map(delin));
    c *= 0.95;
  }
  return rgbToHex(inGamut([L, 0, H]).map(delin));
}
const lum = hex => { const [r, g, b] = hexToRgb(hex).map(lin); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
export const contrast = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };
// move lightness of a colour (keeping hue/chroma) until it reaches `min` contrast against `against`
function fit(hex, against, min, dir) {
  let [L, C, H] = toOklch(hex);
  let out = hex;
  for (let i = 0; i < 100 && contrast(out, against) < min; i++) { L += dir * 0.01; out = oklch(L, C, H); }
  return out;
}

const STATUS = { success: 145, warning: 70, error: 27, info: 250 };

export function derive(seed, background, mode) {
  const [, sc, sh] = toOklch(seed);
  const h = sh, tint = Math.min(sc, 0.03); // neutrals carry a faint seed tint
  const t = {};
  if (mode === 'light') {
    const bgIsDark = toOklch(background)[0] < 0.55;
    t.bg = bgIsDark ? oklch(0.985, tint * 0.4, h) : background; // a dark gym bg only drives dark mode
    // a mid-tone gym bg (e.g. saturated red) is lightened until body text on it reaches 7:1
    const ink0 = oklch(0.2, tint, h);
    if (contrast(ink0, t.bg) < 7) t.bg = fit(t.bg, ink0, 7, 1);
    t.surface = '#FFFFFF'; // on a white gym ground, cards separate by hairline border only
    // ground-led neutrals: a tinted gym background (cream) sets the neutral hue, else the seed does
    const [, bc, bh] = toOklch(t.bg); const nh = bc > 0.01 ? bh : h, nt = bc > 0.01 ? Math.min(bc, 0.03) : tint;
    t['surface-sunken'] = oklch(Math.min(toOklch(t.bg)[0], 0.975) - 0.035, nt * 0.8, nh);
    t.ink = oklch(0.2, tint, h);           // on-bg / on-surface / nav bar fill
    t['on-ink'] = oklch(0.97, tint * 0.3, h);
    t.muted = fit(oklch(0.48, tint * 0.8, h), t.bg, 4.5, -1);
    t.subtle = fit(oklch(0.62, tint * 0.6, h), t.surface, 3, -1);
    t.border = oklch(0.88, nt * 0.7, nh);
    t['border-strong'] = fit(oklch(0.7, nt * 0.6, nh), t.surface, 3, -1);
    // primary fill = the gym's seed as-is (brand blocks, buttons), as long as a label on it holds 4.5:1.
    // Lone indicators (progress, focus, selected outline) use primary-ink, which holds 4.5:1 on bg + surface.
    t.primary = seed;
    t['on-primary'] = contrast('#FFFFFF', t.primary) >= contrast(t.ink, t.primary) ? '#FFFFFF' : t.ink;
    if (contrast(t['on-primary'], t.primary) < 4.5) t.primary = fit(t.primary, t['on-primary'], 4.5, t['on-primary'] === '#FFFFFF' ? -1 : 1);
    t['primary-ink'] = fit(fit(seed, t.surface, 4.5, -1), t.bg, 4.5, -1);
    t['primary-container'] = oklch(0.93, Math.min(sc, 0.07), h);
    t['on-primary-container'] = fit(oklch(0.32, Math.min(sc, 0.12), h), t['primary-container'], 7, -1);
    t['primary-on-ink'] = fit(oklch(Math.max(toOklch(seed)[0], 0.72), sc, h), t.ink, 4.5, 1); // nav indicator / selected on ink bar
    for (const [k, hue] of Object.entries(STATUS)) {
      t[k] = fit(oklch(0.55, 0.15, hue), t.surface, 4.5, -1);
      t[`on-${k}`] = '#FFFFFF';
      t[`${k}-container`] = oklch(0.95, 0.04, hue);
      t[`on-${k}-container`] = fit(oklch(0.38, 0.1, hue), t[`${k}-container`], 6, -1);
    }
  } else {
    const bgL = toOklch(background)[0];
    t.bg = bgL < 0.3 ? background : oklch(0.17, tint * 0.8, h);
    t.surface = oklch(toOklch(t.bg)[0] + 0.05, tint * 0.8, h);
    t['surface-sunken'] = oklch(toOklch(t.bg)[0] - 0.03, tint * 0.8, h);
    t.ink = oklch(0.95, tint * 0.3, h);
    t['on-ink'] = oklch(0.2, tint, h);
    t.muted = fit(oklch(0.72, tint * 0.6, h), t.surface, 4.5, 1);
    t.subtle = fit(oklch(0.58, tint * 0.6, h), t.surface, 3, 1);
    t.border = oklch(toOklch(t.surface)[0] + 0.08, tint * 0.6, h);
    t['border-strong'] = fit(oklch(0.5, tint * 0.6, h), t.surface, 3, 1);
    t.primary = fit(oklch(Math.max(toOklch(seed)[0], 0.74), Math.min(sc, 0.16), h), t.bg, 3, 1);
    t['on-primary'] = contrast(oklch(0.18, tint, h), t.primary) >= 4.5 ? oklch(0.18, tint, h) : '#FFFFFF';
    if (contrast(t['on-primary'], t.primary) < 4.5) t.primary = fit(t.primary, t['on-primary'], 4.5, 1);
    t['primary-ink'] = fit(t.primary, t.surface, 4.5, 1);
    t['primary-container'] = oklch(0.3, Math.min(sc, 0.08), h);
    t['on-primary-container'] = fit(oklch(0.88, Math.min(sc, 0.08), h), t['primary-container'], 7, 1);
    t['primary-on-ink'] = fit(oklch(0.45, sc, h), t.ink, 4.5, -1);
    for (const [k, hue] of Object.entries(STATUS)) {
      t[k] = fit(oklch(0.75, 0.14, hue), t.surface, 4.5, 1);
      t[`on-${k}`] = oklch(0.18, 0.03, hue);
      t[`${k}-container`] = oklch(0.3, 0.06, hue);
      t[`on-${k}-container`] = fit(oklch(0.88, 0.07, hue), t[`${k}-container`], 6, 1);
    }
  }
  // bars (app nav): always a dark ink band, in both modes; selected = the seed, lifted until it reads on the bar
  t.bar = mode === 'light' ? t.ink : oklch(0.12, tint * 0.8, h);
  t['on-bar'] = oklch(0.97, tint * 0.3, h);
  t['bar-sel'] = fit(oklch(Math.max(toOklch(seed)[0], 0.72), sc, h), t.bar, 4.5, 1);
  t['on-bar-sel'] = contrast('#FFFFFF', t['bar-sel']) >= contrast(t.bar, t['bar-sel']) ? '#FFFFFF' : t.bar;
  delete t['primary-on-ink'];
  return t;
}

const GYMS = {
  forma: { seed: '#142843', bg: '#FCF3E2' },
  ember: { seed: '#E4572E', bg: '#FFFFFF' },
  volt: { seed: '#FFC300', bg: '#F4F4F1' },
};
const PAIRS = [['on-primary', 'primary', 4.5], ['ink', 'bg', 4.5], ['ink', 'surface', 4.5], ['on-ink', 'ink', 4.5], ['muted', 'bg', 4.5], ['muted', 'surface', 4.5],
  ['primary-ink', 'surface', 4.5], ['primary-ink', 'bg', 4.5], ['on-primary-container', 'primary-container', 4.5], ['on-bar', 'bar', 4.5], ['bar-sel', 'bar', 4.5], ['on-bar-sel', 'bar-sel', 4.5],
  ['border-strong', 'surface', 3], ['subtle', 'surface', 3],
  ...Object.keys(STATUS).flatMap(k => [[`on-${k}`, k, 4.5], [k, 'surface', 4.5], [`on-${k}-container`, `${k}-container`, 4.5]])];
let css = '', report = '', fails = 0;
for (const [gym, g] of Object.entries(GYMS)) for (const mode of ['light', 'dark']) {
  const t = derive(g.seed, g.bg, mode);
  const sel = `:root${gym === 'forma' ? ':not([data-gym])' : ''}${gym !== 'forma' ? `[data-gym="${gym}"]` : ''}${mode === 'dark' ? '[data-theme="dark"]' : ':not([data-theme="dark"])'}`;
  css += `${sel}{\n  /* gym "${gym}" · seed ${g.seed} · bg ${g.bg} · ${mode} */\n` + Object.entries(t).map(([k, v]) => `  --${k}:${v};`).join('\n') + '\n}\n';
  for (const [a, b, min] of PAIRS) {
    const r = contrast(t[a], t[b]);
    if (r < min) fails++;
    report += `${gym}/${mode} ${a} on ${b}: ${r.toFixed(2)} ${r < min ? 'FAIL' : 'ok'}\n`;
  }
}
import { writeFileSync } from 'node:fs';
writeFileSync(process.argv[2], css);
writeFileSync(process.argv[3], report);
console.log('fails', fails);
console.log(report.split('\n').filter(l => /forma/.test(l)).join('\n'));
