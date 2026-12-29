// Paints the launcher icons: node tools/icon.js [folder for previews]
// A floating peak with golden roots (Cloudroot), the sect's pagoda on it, the moon behind, and a flying sword around it.
// Needs Playwright with Chromium. Everything is drawn here, nothing is loaded.
// Android shows the middle 288 of 432 points and may cut a circle out of that: what matters stays within 130 of (216, 216).
const { chromium } = require('playwright');
const path = require('path');
const N = v => v.toFixed(1);
let seed = 7;
const rnd = (a = 0, b = 1) => { seed = (seed * 16807) % 2147483647; return a + (b - a) * (seed / 2147483647); };

const defs = `<defs>
<radialGradient id="sky" cx="216" cy="196" r="290" gradientUnits="userSpaceOnUse">
 <stop offset="0" stop-color="#ffb65c"/><stop offset=".34" stop-color="#d9603f"/><stop offset=".52" stop-color="#7c2f55"/><stop offset=".74" stop-color="#2b1d4e"/><stop offset="1" stop-color="#0e1030"/></radialGradient>
<radialGradient id="moon" cx="190" cy="160" r="150" gradientUnits="userSpaceOnUse">
 <stop offset="0" stop-color="#fffdf0"/><stop offset=".45" stop-color="#ffeeb0"/><stop offset=".8" stop-color="#ffd070"/><stop offset="1" stop-color="#f7a94a"/></radialGradient>
<linearGradient id="roof" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff6a45"/><stop offset=".45" stop-color="#d0302f"/><stop offset="1" stop-color="#7a1226"/></linearGradient>
<linearGradient id="gold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff6c4"/><stop offset=".45" stop-color="#ffcf55"/><stop offset="1" stop-color="#b8701c"/></linearGradient>
<linearGradient id="wall" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4a1220"/><stop offset="1" stop-color="#8e2430"/></linearGradient>
<linearGradient id="lamp" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffb93a"/><stop offset="1" stop-color="#fff3b5"/></linearGradient>
<linearGradient id="rock" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#6fb7a4"/><stop offset=".4" stop-color="#2f6f78"/><stop offset="1" stop-color="#15274a"/></linearGradient>
<linearGradient id="moss" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#c3ec7c"/><stop offset="1" stop-color="#3f9460"/></linearGradient>
<linearGradient id="cloud" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset=".5" stop-color="#ffe3cf"/><stop offset="1" stop-color="#e79aa0"/></linearGradient>
<linearGradient id="cloud2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffd9c0"/><stop offset="1" stop-color="#8c4a78"/></linearGradient>
<linearGradient id="trail" x1="72" y1="0" x2="345" y2="0" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#7ff5e6" stop-opacity="0"/><stop offset=".35" stop-color="#7ff5e6" stop-opacity=".75"/><stop offset="1" stop-color="#f4fffb"/></linearGradient>
<filter id="glow" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="6"/></filter>
<filter id="glow2" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="2.4"/></filter>
<filter id="soft" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="14"/></filter>
</defs>`;

// A bank of clouds: round heads over a flat foot, each with a curl in it.
function cloud(x, y, s, heads, fill, line, curls = true) {
  let d = '', c = '';
  for (const [hx, hy, r] of heads) {
    d += `M${N(x + (hx - r) * s)} ${N(y + hy * s)}a${N(r * s)} ${N(r * s)} 0 1 1 ${N(2 * r * s)} 0a${N(r * s)} ${N(r * s)} 0 1 1 ${N(-2 * r * s)} 0Z`;
    if (curls && r > 11) { const q = r * s * .56, a = x + hx * s, b = y + hy * s;
      c += `M${N(a - q)} ${N(b + q * .5)}a${N(q)} ${N(q)} 0 1 1 ${N(q * 1.7)} ${N(q * .1)}a${N(q * .55)} ${N(q * .55)} 0 1 1 ${N(-q * .95)} ${N(-q * .35)}`; }
  }
  return `<g><path d="${d}" fill="none" stroke="${line}" stroke-width="${N(4.4 * s)}"/><path d="${d}" fill="${fill}"/><path d="${c}" fill="none" stroke="${line}" stroke-opacity=".55" stroke-width="${N(1.9 * s)}" stroke-linecap="round"/></g>`;
}

const ridge = (pts, fill, o = 1) => `<path d="M0 432L0 ${pts[0][1]} ${pts.map(p => `L${p[0]} ${p[1]}`).join('')}L432 432Z" fill="${fill}" opacity="${o}"/>`;

function back() {
  let s = `<rect width="432" height="432" fill="url(#sky)"/>`;
  for (let i = 0; i < 70; i++) { const x = rnd(0, 432), y = rnd(0, 230); if (Math.hypot(x - 216, y - 196) > 142) s += `<circle cx="${N(x)}" cy="${N(y)}" r="${N(rnd(.5, 1.7))}" fill="#fff2cf" opacity="${N(rnd(.3, 1))}"/>`; }
  s += `<circle cx="216" cy="190" r="128" fill="#ffd27a" opacity=".55" filter="url(#soft)"/><circle cx="216" cy="190" r="112" fill="url(#moon)"/>`;
  s += `<g fill="#f0a850" opacity=".22"><circle cx="150" cy="160" r="17"/><circle cx="172" cy="136" r="10"/><circle cx="280" cy="150" r="14"/><circle cx="290" cy="215" r="20"/><circle cx="140" cy="215" r="12"/></g>`;
  s += `<circle cx="216" cy="190" r="119" fill="none" stroke="#ffe7a6" stroke-opacity=".6" stroke-width="1.6"/>`;
  s += ridge([[0, 262], [34, 232], [58, 250], [92, 208], [118, 246], [150, 262], [200, 285], [262, 262], [300, 236], [330, 254], [362, 214], [398, 246], [432, 226]], '#a3476a', .75);
  s += ridge([[0, 300], [40, 268], [80, 292], [120, 270], [170, 312], [250, 312], [306, 276], [346, 298], [388, 262], [432, 290]], '#5a2c62', .95);
  s += ridge([[0, 336], [60, 312], [120, 338], [216, 348], [300, 334], [370, 312], [432, 334]], '#2f1f52');
  s += cloud(60, 330, 1.1, [[-40, 8, 24], [-8, 0, 26], [26, 10, 20], [54, 18, 15]], 'url(#cloud2)', '#5a2c62');
  s += cloud(372, 326, 1.1, [[40, 8, 24], [8, 0, 26], [-26, 10, 20], [-54, 18, 15]], 'url(#cloud2)', '#5a2c62');
  s += `<rect y="336" width="432" height="96" fill="#8c4a78"/>`;
  return s;
}

const INK = '#2a0d1d';
// One roof, seen from the front, corners turned up. y: where the eave hangs, w: half its width, h: height, t: half the ridge.
function roof(y, w, h, t) {
  const x = 216, tip = h * .42;
  const d = `M${x - w} ${y - tip}C${x - w * .74} ${y - 1} ${x - t - w * .16} ${y - h * .5} ${x - t} ${y - h}L${x + t} ${y - h}C${x + t + w * .16} ${y - h * .5} ${x + w * .74} ${y - 1} ${x + w} ${y - tip}C${x + w * .82} ${y + 5} ${x + w * .5} ${y + 5} ${x} ${y + 5}C${x - w * .5} ${y + 5} ${x - w * .82} ${y + 5} ${x - w} ${y - tip}Z`;
  const eave = `M${x - w} ${y - tip}C${x - w * .82} ${y + 5} ${x - w * .5} ${y + 5} ${x} ${y + 5}C${x + w * .5} ${y + 5} ${x + w * .82} ${y + 5} ${x + w} ${y - tip}`;
  const hips = `M${x - w} ${y - tip}C${x - w * .74} ${y - 1} ${x - t - w * .16} ${y - h * .5} ${x - t} ${y - h}L${x + t} ${y - h}C${x + t + w * .16} ${y - h * .5} ${x + w * .74} ${y - 1} ${x + w} ${y - tip}`;
  let ribs = '';
  const n = Math.round(w / 6.5);
  for (let i = -n; i <= n; i++) { const a = i / n; ribs += `M${N(x + a * t * .9)} ${N(y - h)}Q${N(x + a * (t + w * .22))} ${N(y - h * .4)} ${N(x + a * w * .86)} ${N(y + 4)}`; }
  const id = 'r' + y;
  return `<clipPath id="${id}"><path d="${d}"/></clipPath><path d="${d}" fill="${INK}" stroke="${INK}" stroke-width="7" stroke-linejoin="round"/><path d="${d}" fill="url(#roof)"/>
  <g clip-path="url(#${id})"><path d="${ribs}" stroke="#5d0c20" stroke-width="1.7" fill="none" opacity=".75"/><path d="${ribs}" transform="translate(-1.5 0)" stroke="#ff9a68" stroke-width=".9" fill="none" opacity=".8"/><rect x="${x + 4}" y="${y - h}" width="${w}" height="${h + 9}" fill="#4a0a2a" opacity=".26"/></g>
  <path d="${eave}" fill="none" stroke="url(#gold)" stroke-width="3.6" stroke-linecap="round"/><path d="${hips}" fill="none" stroke="#ffcf55" stroke-width="2.6" stroke-linejoin="round" stroke-linecap="round"/>
  <circle cx="${x - w}" cy="${y - tip}" r="3" fill="#fff0a8"/><circle cx="${x + w}" cy="${y - tip}" r="3" fill="#fff0a8"/>`;
}
// The storey under a roof: red posts, lit paper windows.
function storey(top, bottom, w, bays, door) {
  const x = 216, h = bottom - top;
  let s = `<rect x="${x - w - 2.5}" y="${top}" width="${2 * w + 5}" height="${h + 2}" fill="${INK}"/><rect x="${x - w}" y="${top}" width="${2 * w}" height="${h}" fill="url(#wall)"/>`;
  const b = 2 * w / bays;
  for (let i = 0; i < bays; i++) {
    const a = x - w + i * b + 3, ww = b - 6, mid = door && i === (bays - 1) / 2;
    s += `<rect x="${N(a)}" y="${top + 7}" width="${N(ww)}" height="${h - 7 - (mid ? 0 : 4)}" fill="url(#lamp)"/>`;
    if (!mid) s += `<path d="M${N(a + ww / 2)} ${top + 7}v${h - 11}M${N(a)} ${top + 7 + (h - 11) / 2}h${N(ww)}" stroke="#8e2430" stroke-width="1.5"/>`;
  }
  for (let i = 0; i <= bays; i++) s += `<rect x="${N(x - w + i * b - 2.2)}" y="${top}" width="4.4" height="${h}" fill="#d8413a"/><rect x="${N(x - w + i * b - 2.2)}" y="${top}" width="1.4" height="${h}" fill="#ff8f6a"/>`;
  return s + `<rect x="${x - w - 2}" y="${top}" width="${2 * w + 4}" height="6" fill="${INK}" opacity=".6"/>`;
}

function pagoda() {
  let s = `<path d="M120 251h192l8 10h-208Z" fill="#fff0cf" stroke="${INK}" stroke-width="3" stroke-linejoin="round"/><path d="M116 256h200" stroke="#c79a72" stroke-width="2"/>`;
  s += storey(214, 251, 60, 5, true) + `<path d="M203 251h26l5 11h-36Z" fill="#ffe9bd" stroke="${INK}" stroke-width="1.6"/>`;
  s += roof(217, 97, 34, 44);
  s += storey(162, 184, 40, 3, false) + roof(165, 74, 30, 32);
  s += storey(119, 136, 26, 3, false) + roof(122, 56, 34, 7);
  s += `<path d="M216 60C221 68 222 71 219 75C224 78 223 84 220 87L222 91H210L212 87C209 84 208 78 213 75C210 71 211 68 216 60Z" fill="url(#gold)" stroke="${INK}" stroke-width="2.4" stroke-linejoin="round"/>`;
  return s;
}

function peak() {
  const rock = 'M96 262L336 262C338 276 322 282 316 296C308 300 300 312 292 316C284 332 268 336 262 350C250 354 246 372 232 380C226 388 220 396 214 404C208 392 198 386 194 374C182 370 180 352 168 348C160 334 146 332 140 316C130 312 126 300 116 294C110 282 94 276 96 262Z';
  let s = '';
  // The roots, gold with the light that runs in them.
  const roots = ['M176 330C168 352 176 366 160 384C154 392 156 402 148 412', 'M200 356C194 376 200 392 190 412', 'M216 372C218 392 212 404 216 428', 'M236 356C246 376 236 392 248 414', 'M262 332C272 350 262 366 278 384C284 392 280 402 288 410', 'M146 306C140 322 146 336 134 350', 'M290 306C298 322 290 336 302 350'];
  s += `<g fill="none" stroke-linecap="round"><path d="${roots.join('')}" stroke="#ffb63d" stroke-width="10" opacity=".7" filter="url(#glow)"/><path d="${roots.join('')}" stroke="${INK}" stroke-width="7"/><path d="${roots.join('')}" stroke="url(#gold)" stroke-width="4"/></g>`;
  s += `<path d="${rock}" fill="url(#rock)" stroke="${INK}" stroke-width="5" stroke-linejoin="round"/><clipPath id="rk"><path d="${rock}"/></clipPath><g clip-path="url(#rk)">`;
  s += `<path d="M132 262L150 292L138 330L176 352L190 300L176 262Z" fill="#a8e0c4" opacity=".5"/><path d="M196 262L212 310L200 380L226 400L236 320L224 262Z" fill="#8fd6c4" opacity=".38"/><path d="M262 262L276 298L254 352L300 330L340 262Z" fill="#0f1a3c" opacity=".45"/>`;
  s += `<path d="M176 262L190 300L178 346M224 262L236 320L226 396M262 262L276 298L256 350M132 262L150 292L140 318" fill="none" stroke="#12203f" stroke-width="2.6" stroke-linejoin="round" opacity=".8"/>`;
  const veins = 'M216 404C210 370 222 352 212 326C206 310 216 296 208 282M212 326C196 318 190 304 176 300M214 356C232 344 232 322 250 314C258 308 258 296 270 290M206 380C190 366 184 346 166 336C158 330 158 316 146 308';
  s += `<path d="${veins}" fill="none" stroke="#ffc34a" stroke-width="8" opacity=".75" filter="url(#glow2)"/><path d="${veins}" fill="none" stroke="#fff0ae" stroke-width="2.8" stroke-linecap="round"/></g>`;
  s += `<path d="M90 264C94 254 110 256 118 257H314C322 256 338 254 342 264C340 273 330 268 324 274C318 280 310 270 302 273C292 278 286 268 274 271C262 276 254 267 240 271C226 276 218 267 204 271C192 276 182 268 170 272C158 277 150 268 138 273C130 278 122 270 112 273C104 274 92 272 90 264Z" fill="url(#moss)" stroke="${INK}" stroke-width="3.4" stroke-linejoin="round"/>`;
  return s;
}

// A pine that leans out over the edge.
function pine(x, y, k) {
  const pad = (a, b, w) => `<ellipse cx="${a}" cy="${b}" rx="${w}" ry="${w * .42}" fill="#123b3c" stroke="${INK}" stroke-width="2.6"/><ellipse cx="${a - w * .1}" cy="${b - w * .1}" rx="${w * .84}" ry="${w * .27}" fill="#2f8a62"/><ellipse cx="${a - w * .24}" cy="${b - w * .17}" rx="${w * .48}" ry="${w * .13}" fill="#8fd77a"/>`;
  return `<g transform="translate(${x} ${y}) scale(${k} ${Math.abs(k)})"><path d="M0 0C-3 -14 -14 -18 -10 -34C-8 -42 -16 -48 -18 -56" fill="none" stroke="${INK}" stroke-width="8" stroke-linecap="round"/><path d="M0 0C-3 -14 -14 -18 -10 -34C-8 -42 -16 -48 -18 -56" fill="none" stroke="#8a4f34" stroke-width="4" stroke-linecap="round"/>${pad(-26, -22, 16)}${pad(2, -36, 15)}${pad(-24, -46, 17)}${pad(-16, -62, 13)}</g>`;
}

// The sword and the light it leaves behind.
function sword() {
  return `<path d="M88 262C112 336 236 352 296 268" fill="none" stroke="#5ff0de" stroke-width="18" opacity=".55" filter="url(#glow)"/><path d="M86 256C108 350 246 358 300 270L291 264C240 332 122 326 86 256Z" fill="url(#trail)"/>
  <g transform="translate(297 266) rotate(-63)"><path d="M-6 0H88" stroke="#aefff2" stroke-width="15" opacity=".85" filter="url(#glow)" stroke-linecap="round"/>
  <path d="M0 -5.4L78 -4L94 0L78 4L0 5.4Z" fill="#f6fffd" stroke="${INK}" stroke-width="3.2" stroke-linejoin="round"/><path d="M0 0H92L78 4L0 5.4Z" fill="#74cfd8"/><path d="M4 0H80" stroke="#fff" stroke-width="1.4"/>
  <path d="M-28 0C-40 6 -44 -4 -54 4M-28 0C-38 10 -46 6 -52 14" fill="none" stroke="#e23b36" stroke-width="3" stroke-linecap="round"/>
  <path d="M-6 -13C2 -11 5 -6 5 0C5 6 2 11 -6 13C-3 6 -3 -6 -6 -13Z" fill="url(#gold)" stroke="${INK}" stroke-width="2.6" stroke-linejoin="round"/><rect x="-24" y="-3.8" width="20" height="7.6" rx="2" fill="#c5312f" stroke="${INK}" stroke-width="2.4"/><circle cx="-27" cy="0" r="4.8" fill="#ffd45e" stroke="${INK}" stroke-width="2.2"/></g>`;
}

function front() {
  let s = `<g transform="translate(38.9 34) scale(.82)"><g transform="translate(0 72) scale(1 .725)">${peak()}</g>${pine(112, 262, .95)}${pagoda()}</g>`;
  s += cloud(120, 330, .82, [[-46, 14, 20], [-20, 0, 25], [10, 4, 20], [34, 16, 14]], 'url(#cloud)', '#8b3b5c');
  s += cloud(316, 334, .82, [[46, 14, 20], [20, 0, 25], [-10, 4, 20], [-34, 16, 14]], 'url(#cloud)', '#8b3b5c');
  s += sword();
  for (const [x, y, r] of [[124, 134, 2.6], [300, 112, 2.4], [100, 190, 1.8], [146, 104, 1.8], [324, 152, 1.8]]) s += `<path d="M${x} ${y - r * 3}L${x + r * .7} ${y - r * .7}L${x + r * 3} ${y}L${x + r * .7} ${y + r * .7}L${x} ${y + r * 3}L${x - r * .7} ${y + r * .7}L${x - r * 3} ${y}L${x - r * .7} ${y - r * .7}Z" fill="#fff8d8"/>`;
  return s;
}

const svg = (body, box = '0 0 432 432', px = 432) => `<svg xmlns="http://www.w3.org/2000/svg" width="${px}" height="${px}" viewBox="${box}">${defs}${body}</svg>`;

(async () => {
  const b = await chromium.launch();
  const shoot = async (file, html, px, scale = 1) => {
    const p = await b.newPage({ viewport: { width: px, height: px }, deviceScaleFactor: scale });
    await p.setContent(`<body style="margin:0;background:transparent">${html}</body>`);
    await p.screenshot({ path: file, omitBackground: true });
    await p.close();
  };
  const art = path.join(__dirname, '..', 'art');
  const bk = back(), fr = front();
  await shoot(path.join(art, 'icon_back.png'), svg(bk), 432);
  await shoot(path.join(art, 'icon_front.png'), svg(fr), 432);
  await shoot(path.join(art, 'icon.png'), `<div style="border-radius:22%;overflow:hidden;width:192px;height:192px">${svg(bk + fr, '72 72 288 288', 192)}</div>`, 192);
  if (process.argv[2]) {
    await shoot(path.join(process.argv[2], 'icon-large.png'), svg(bk + fr, '72 72 288 288', 512), 512, 2);
    const one = (px, r) => `<div style="border-radius:${r};overflow:hidden;width:${px}px;height:${px}px;display:inline-block;margin:14px">${svg(bk + fr, '72 72 288 288', px)}</div>`;
    await shoot(path.join(process.argv[2], 'icon-sizes.png'), `<div style="background:#dfe3ea;width:640px;height:640px">${one(360, '50%')}${one(192, '24%')}<br>${one(96, '50%')}${one(64, '50%')}${one(48, '50%')}</div>`, 640);
  }
  await b.close();
})();
