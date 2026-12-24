/* Messgeräte: Messwerte aus testo Smart und der Magnetsensor des Telefons. Ohne Oberfläche, für iOS und Android gleich. */
(function (G) {
'use strict';
const K = G.Kern || (typeof require === 'function' ? require('./diagnose.js') : null), F = K.F, ok = K.ok, X = {};

/* ---------- testo Smart, offenes Austauschformat TJF (github.com/testo/tjf, Apache 2.0) ----------
   Ältere Apps und Geräte benennen die Kanäle verschieden: „LP“ oder Nummer mit Zusatz „ND“, „toh“ oder „T1“. */
const klar = s => String(s ?? '').replace(/<[^>]*>/g, '').replace(/[∆Δ]/g, 'd').replace(/\s+/g, ' ').trim();
const ROLLEN = [
  ['p0u', /^(lp|nd|p0|po|pe|low|low[- ]?(side )?pressure|niederdruck|saugdruck|verdampfungsdruck)$/i], ['pcu', /^(hp|hd|pc|high|high[- ]?(side )?pressure|hochdruck|verflüssigungsdruck|kondensationsdruck)$/i],
  ['dtoh', /^(dtoh|sh|superheat|überhitzung)$/i], ['dtcu', /^(dtcu|sc|subcooling|unterkühlung)$/i],
  ['tS', /^(toh|t1|suction( line)? temperature|sauggas(temperatur)?|saugleitung(stemperatur)?)$/i], ['tF', /^(tcu|t2|liquid( line)? temperature|flüssigkeit(s(leitungs)?temperatur)?|flüssigkeitsleitung)$/i],
  ['to', /^(to|t0|ev|evaporat(ion|ing) temperature|verdampfungstemperatur)$/i], ['tc', /^(tc|co|condens(ation|ing) temperature|kondensationstemperatur|verflüssigungstemperatur)$/i],
  ['tH', /^(t3|discharge( line)? temperature|heißgas(temperatur)?|druckgas(temperatur)?)$/i], ['I', /^(i|strom|stromaufnahme|current)$/i]];
const DRUCK = { bar: 1, mbar: 1e-3, hpa: 1e-3, kpa: 1e-2, mpa: 10, psi: 0.0689476, psig: 0.0689476, psia: 0.0689476 };
/* Letzter gültiger Wert. Striche, Fehlerkennungen und die Leerwerte der Geräte (4294967295, 1e-44) zählen nicht. */
const letzter = w => { for (let i = (w || []).length - 1; i >= 0; i--) { const v = w[i], z = typeof v.value === 'string' ? parseFloat(v.value) : v.value; if (/invalid|overrange|underrange|empty/i.test(v.status || '') || /^\s*[-–—]+\s*$/.test(v.description || '') || !ok(z) || Math.abs(z) > 1e6 || (z !== 0 && Math.abs(z) < 1e-30)) continue; return z; } return null; };
const namenVon = k => [k.type?.name, k.type?.description, ...[...(k.additionalData || []), ...((k.values || [])[0]?.additionalData || [])].flatMap(a => [a?.description, a?.value, a?.name])].filter(x => typeof x === 'string').map(klar);
const eigenschaft = (d, re) => { for (const p of [...(d.properties || []), ...(d.additionalMeasurementInformation || [])]) if (re.test(p.name || '')) { const v = (p.values || [])[0]; return klar(v?.value ?? v?.description ?? p.value ?? p.description); } return ''; };
const knapp = s => s.toUpperCase().replace(/\([EZ]\)$/, '').replace(/[^A-Z0-9]/g, '');
X.mittelAus = s => { const q = knapp(String(s).replace(/\((?![EZ]\))[^)]*\)/gi, '')).replace(/^(CO2|KOHLENDIOXID)$/, 'R744').replace(/^(NH3|AMMONIAK)$/, 'R717').replace(/^PROPAN$/, 'R290'); return K.namen().find(n => n.toUpperCase() === String(s).trim().toUpperCase()) || (q === 'R1336MZZ' ? 'R1336mzz(Z)' : null) || K.namen().find(n => knapp(n) === q) || null; };

/** Liest einen TJF-Export und liefert Messwerte in den Feldern der App: Drücke als Überdruck in bar, Temperaturen in °C */
X.testo = (roh, L = 1.01325) => {
  let d; try { d = typeof roh === 'string' ? JSON.parse(roh.replace(/^\uFEFF/, '')) : roh; } catch { return { fehler: 'Die Daten von testo Smart sind nicht lesbar. Exportiere die Messung im Format JSON.' }; }
  if (!Array.isArray(d?.channels)) return { fehler: 'In den Daten steckt keine Messung von testo Smart.' };
  const w = {}, weitere = [], g = [].concat(d.device || [])[0], art = eigenschaft(d, /^pressure ?type/i), mName = eigenschaft(d, /^refrigerant$/i).replace(/^refrigerant$/i, '');
  for (const k of d.channels) {
    const v = letzter(k.values); if (v === null) continue;
    const e = klar(k.unit?.name), n = namenVon(k), r = ROLLEN.find(([, re]) => n.some(x => re.test(x)))?.[0], f = DRUCK[e.toLowerCase()];
    if ((r === 'p0u' || r === 'pcu') && f) { if (w[r] === undefined) w[r] = { v: v * f, abs: /abs/i.test(n.join(' ')) || /psia/i.test(e) || (/abs/i.test(art) && !/rel/i.test(art)) }; continue; }
    if (r && r !== 'I' && /^°?[CF]$|^K$/i.test(e)) { const F0 = /F$/i.test(e); if (w[r] === undefined) w[r] = { v: !F0 ? v : r[0] === 'd' ? v / 1.8 : (v - 32) / 1.8 }; continue; }
    weitere.push({ l: r === 'I' ? 'Strom' : n.filter(x => x && !/^\d+$/.test(x))[0] || 'Messwert', t: `${F(v, Math.abs(v) < 10 ? 2 : 1)} ${e}`.trim() });
  }
  const n = mName ? X.mittelAus(mName) : null, warnungen = [];
  /* Überdruck oder absolut? Steht es nicht dabei, entscheidet die Sättigungstemperatur, die das Gerät selbst nennt. */
  if (n) {
    const paare = [['p0u', 'to', 'td', 'Verdampfung'], ['pcu', 'tc', 'tb', 'Verflüssigung']].filter(([p, t]) => w[p] && w[t]), ab = (p, t, abs) => { const x = K.satT(n, w[p].v + (abs ? 0 : L)), l = [x.tb, x.td].filter(ok); return l.length ? Math.min(...l.map(y => Math.abs(y - w[t].v))) : 99; };
    const summe = abs => paare.reduce((a, [p, t]) => a + ab(p, t, abs), 0) / (paare.length || 1);
    if (paare.length && !paare.some(([p]) => w[p].abs) && summe(true) < 0.8 && summe(false) > 2) for (const p of ['p0u', 'pcu']) if (w[p]) w[p].abs = true;
    for (const [p, t, s, was] of paare) if (ab(p, t, w[p].abs) > 1.5) { const r = K.satT(n, w[p].v + (w[p].abs ? 0 : L))[s]; warnungen.push(`${was}: Das testo zeigt ${F(w[t].v)} °C, KälteFuchs rechnet ${ok(r) ? F(r) + ' °C' : 'keinen Wert'}. Prüfe Kältemittel und Druckart am Gerät.`); }
  }
  for (const p of ['p0u', 'pcu']) if (w[p]?.abs) w[p].v -= L;
  const werte = {}; for (const [id, st] of [['p0u', 2], ['pcu', 2], ['tS', 1], ['tF', 1], ['tH', 1]]) if (w[id]) werte[id] = Number(w[id].v.toFixed(st));
  if (mName && !n) warnungen.push(`Das Kältemittel ${mName} kennt KälteFuchs nicht. Die Drücke sind übernommen, wähle das Kältemittel selbst.`);
  if (!Object.keys(werte).length) return { fehler: 'In der Messung stehen keine Drücke und Rohrtemperaturen. Miss in testo Smart im Programm Kälteanlage.' };
  const ts = d.timeStamp, zeit = typeof ts === 'number' || /^\d+$/.test(ts || '') ? Number(ts) * (Number(ts) > 1e11 ? 1 : 1000) : Date.parse(ts || '');
  return { geraet: klar(g?.name) || 'testo', n, mittelName: mName || null, werte, weitere, warnungen, zeit: ok(zeit) ? zeit : null };
};
/** Antwortadresse von testo Smart: JSON steckt als Base64 mit eigenem Alphabet im Link */
X.entpacke = s => String(s).replace(/ /g, '+').replace(/-/g, '+').replace(/_/g, '/').replace(/,/g, '=');

/* ---------- Magnetfeld: Spulen von Magnetventilen, Motoren ----------
   Proben [Zeit s, x, y, z in µT]. Das Erdfeld (in Deutschland rund 50 µT) dreht sich beim Bewegen langsam mit und fällt durch den Hochpass heraus.
   Netzfrequenz 50 Hz liegt bei 100 Werten je Sekunde genau an der Grenze: Die Höhe ist ein Anhalt, keine Messung. */
X.magnet = (p, o = {}) => {
  const n = p.length; if (n < 20) return { art: 'wartet', wechsel: null, gleich: o.gesamt ?? null, rate: null };
  const dt = (p[n - 1][0] - p[0][0]) / (n - 1), g = Math.abs(1 - Math.cos(2 * Math.PI * (o.f || 50) * dt)), e = [];
  for (let i = 1; i < n - 1; i++) { let s = 0; for (let a = 1; a < 4; a++) { const d = p[i][a] - (p[i - 1][a] + p[i + 1][a]) / 2; s += d * d; } e.push(s); }
  const bl = []; for (let i = 0; i + 8 <= e.length; i += 8) bl.push(Math.sqrt(e.slice(i, i + 8).reduce((a, b) => a + b, 0) / 8)); bl.sort((a, b) => a - b);
  const taugt = dt > 0 && g > 0.25, w = taugt ? bl[Math.floor(bl.length * 0.6)] * Math.SQRT2 / g : null, B = o.gesamt ?? null, sw = o.schwelle || 8;
  const art = w !== null && w >= sw ? 'wechsel' : B !== null && B >= 90 ? 'gleich' : 'nichts';
  return { art, wechsel: w, gleich: B, rate: dt > 0 ? 1 / dt : null, taugt };
};
G.Messgeraet = X; if (typeof module === 'object' && module.exports) module.exports = X;
})(typeof globalThis === 'object' ? globalThis : this);
