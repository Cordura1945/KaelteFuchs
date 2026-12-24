/* Vergleich starker Sprachmodelle für den Fuchs: Fachwissen, Zuordnung, Bilder, Erklärungen, Verbrauch.
   Aufruf: KI_SCHLUESSEL=… node kern/tests/vergleich.mjs https://api.anbieter.de/v1 modellname [bericht.md]
   Gleiche Fakten, gleiche Regeln und gleiche Antwortprüfung wie in der App. Kleine freie Modelle prüft ki.mjs. */
import { createRequire } from 'node:module'; import fs from 'node:fs';
const require = createRequire(import.meta.url), B = require('../bruecke.js'), W = require('../wissen.js'), { trifft, richtig } = require('./bewerte.js'), hier = new URL('.', import.meta.url).pathname, liesJson = f => JSON.parse(fs.readFileSync(hier + f));
const ruf = (n, ...x) => { const r = JSON.parse(B.ruf(n, JSON.stringify(x))); if (r.fehler) throw new Error(r.fehler); return r.ok; };
ruf('laden', liesJson('../stoffdaten.json'));
const [, , basis, modell, ziel] = process.argv, L = 1.01325; if (!basis || !modell) { console.error('Adresse und Modell angeben'); process.exit(2); }
const o = [`# Vergleich: ${modell}`, '', `Stand ${new Date().toISOString().slice(0, 16)} UTC`, ''], sag = t => { console.log(t); }, tokens = { hinein: 0, heraus: 0, fragen: 0 };
let ohneVorgaben = false;
/* Manche starken Modelle lehnen Temperatur und Längengrenze ab. Dann fragt der Prüfstand ohne sie, genau wie die App. */
const frage = async (system, user, bild, versuch = 0, ohne = ohneVorgaben) => { const t0 = Date.now(), inhalt = bild ? [{ type: 'text', text: user }, { type: 'image_url', image_url: { url: `data:image/jpeg;base64,${fs.readFileSync(hier + 'bilder/' + bild).toString('base64')}` } }] : user;
  const body = { model: modell, messages: [{ role: 'system', content: system }, { role: 'user', content: inhalt }], ...(ohne ? {} : { temperature: 0.2, max_tokens: 3000 }) };
  try { const r = await fetch(basis.replace(/\/$/, '') + '/chat/completions', { method: 'POST', headers: { 'Content-Type': 'application/json', ...(process.env.KI_SCHLUESSEL ? { Authorization: 'Bearer ' + process.env.KI_SCHLUESSEL } : {}) }, body: JSON.stringify(body), signal: AbortSignal.timeout(300000) });
    if (r.status === 400 && !ohne) { ohneVorgaben = true; return frage(system, user, bild, versuch); }
    if ((r.status === 429 || r.status >= 500) && versuch < 4) { await new Promise(f => setTimeout(f, 2000 * 3 ** versuch)); return frage(system, user, bild, versuch + 1, ohne); }
    const j = await r.json(), inh = j.choices?.[0]?.message?.content || '', text = (Array.isArray(inh) ? inh.filter(x => x.type === 'text').map(x => x.text).join('') : inh).replace(/<think>[\s\S]*?<\/think>/, '').trim(); tokens.hinein += j.usage?.prompt_tokens || 0; tokens.heraus += j.usage?.completion_tokens || 0; tokens.fragen++;
    if (!text && !ohne && r.ok) return frage(system, user, bild, versuch, true); /* nur nachgedacht, dann war die Grenze erreicht */
    return { text, s: (Date.now() - t0) / 1000, fehler: text ? '' : `HTTP ${r.status} ${JSON.stringify(j).slice(0, 200)}` }; } catch (e) { return { text: '', s: (Date.now() - t0) / 1000, fehler: String(e) }; } };
/* Vier Fragen gleichzeitig */
const alle = async (l, f) => { const e = Array(l.length); let n = 0; await Promise.all(Array.from({ length: 4 }, async () => { while (n < l.length) { const i = n++; e[i] = await f(l[i], i); } })); return e; };

/* Vorprobe: Ein falscher Schlüssel soll nicht hundert Fragen kosten */
const probe = await frage('Antworte nur mit dem Wort ok.', 'Bereit?'); if (probe.fehler) { console.error('Der Dienst antwortet nicht: ' + probe.fehler); process.exit(1); }

/* 1. Fachwissen ohne Hilfe der App: Prüfungsfragen mit je drei Antworten */
{ const Q = W.QUIZ, e = await alle(Q, async (q, i) => { const lage = q.a.map((t, k) => ({ t, k })).sort((a, b) => ((a.k * 7 + i * 5) % 11) - ((b.k * 7 + i * 5) % 11)), r = await frage('Du bist Prüfer im Kälteanlagenbau in Deutschland. Antworte nur mit dem Buchstaben der richtigen Antwort.', `${q.f}\n${lage.map((x, k) => `${'ABC'[k]}) ${x.t}`).join('\n')}`), b = (r.text.match(/\b([ABC])\b/) || [])[1]; return { ok: b && lage['ABC'.indexOf(b)].k === 0, q, gab: b ? lage['ABC'.indexOf(b)].t : r.text.slice(0, 60) || r.fehler }; });
  const g = e.filter(x => x.ok).length, s = `Fachwissen: ${g} von ${Q.length} Prüfungsfragen richtig`; sag(s); o.push('## Fachwissen ohne Hilfe der App', '', s + '.', '', ...e.filter(x => !x.ok).map(x => `- ${x.q.f} Antwort: ${x.gab}. Richtig: ${x.q.a[0]}.`), ''); }

/* 2. Zuordnung: Das Modell hilft nur, wenn die Suche unsicher ist, so wie in der App */
{ const F = ['', 2, 3, 4, 5, 6, 7, 8, 9, 10].flatMap(n => liesJson(`fragen${n}.json`)), S = F.map(([f, z]) => { const r = ruf('antwort', { frage: f, L }); return { f, z, g: richtig(z, r), u: r.unsicher }; }), U = S.filter(x => x.u);
  const e = await alle(U, async x => { const w = ruf('wahlauftrag', { frage: x.f }), a = await frage(w.system, w.prompt), ids = ruf('wahlErgebnis', a.text, w.ids); return { ...x, t: ids.length > 0 && trifft(x.z, ids[0]), id: ids[0] || a.text.slice(0, 40) || a.fehler }; });
  const s = `Zuordnung: ${e.filter(x => x.t).length} von ${U.length} unklaren Fragen, zusammen mit der Suche ${S.filter(x => !x.u && x.g).length + e.filter(x => x.t).length} von ${S.length}`; sag(s); o.push('## Unklare Fragen zuordnen', '', s + '.', '', ...e.filter(x => !x.t).map(x => `- ${x.f} → ${x.id}`), ''); }

/* 3. Bilder: gezeichnet, damit die Lösung feststeht. „text“ ist, was die Texterkennung des iPhones lesen würde. */
{ const F = [
    { bild: 'typenschild.jpg', f: 'Welches Kältemittel und wie viel ist in dieser Anlage?', text: 'AUSSENGERÄT SPLIT\nTYP KX-35 A2\nKÄLTEMITTEL R32 0,95 kg\nPS HD / ND 42 bar / 24 bar\nSPANNUNG 230 V ~ 50 Hz\nNENNSTROM 7,4 A\nBAUJAHR 2023', soll: [/R\s?32/, /0[.,]95/] },
    { bild: 'manometer.jpg', f: 'Welchen Druck zeigt das Manometer?', text: '0 5 10 15 20 25 bar', soll: [/\b8(?:[.,][3-7]\d?)?\s*(?:bis\s*9\s*)?bar|\b8[.,][3-7]/] },
    { bild: 'schauglas.jpg', f: 'Was sagt mir dieses Schauglas?', text: '', soll: [/blasen/i, /gelb|feucht/i] },
    { bild: 'regler.jpg', f: 'Das ist ein Carel MPXPRO. Was bedeutet die Anzeige?', text: 'E1', soll: [/E\s?1/, /S\s?1|fühler/i] }], e = await alle(F, async x => { const a = ruf('auftrag', { frage: x.f, L, klein: false, foto: x.text, hatFoto: true, sieht: true }), r = await frage(a.system, a.prompt, x.bild), b = ruf('bereinige', r.text, a.grundlage, true); return { ...x, r, b, ok: x.soll.every(re => re.test(b.text)) }; });
  const s = `Bilder: ${e.filter(x => x.ok).length} von ${F.length} richtig verstanden`; sag(s); o.push('## Bilder verstehen', '', s + '.', '', ...e.flatMap(x => [`### ${x.bild}: ${x.f}`, '', `${x.ok ? 'Richtig' : '**Falsch oder unvollständig**'}, ${x.r.s.toFixed(0)} s.${x.b.weg.length ? ' Die App blendet aus: ' + x.b.weg.join(', ') + '.' : ''}`, '', (x.r.text || x.r.fehler).split('\n').map(z => '> ' + z).join('\n'), '', ...(x.b.fakten.length ? ['Vom Rechenkern ergänzt: ' + x.b.fakten.join(' '), ''] : [])])); }

/* 4. Erklärungen zum Nachlesen. Ob sie fachlich taugen, entscheidet ein Kältetechniker. */
{ const M = { n: 'R449A', profil: 'nk', ventil: 'tev', p0u: 1.35, pcu: 15.2, tS: 1.5, tF: 33.9, glas: 'Blasen', trockner: 'nein' }, F = [
    { f: 'Meine Wärmepumpe schaltet ständig mit Hochdruckstörung ab.' }, { f: 'Was sagen meine Messwerte, und was soll ich als Nächstes tun?', m: M, nicht: [/kein(?:en|e|em)? kältemittelmangel/i, /überfüll|zu viel kältemittel/i] },
    { f: 'Muss eine Anlage mit 5 kg R454C geprüft werden?', nicht: [/nicht (?:geprüft|prüfpflichtig)|keine (?:prüf|kontroll)pflicht/i] }, { f: 'Darf ich R404A noch nachfüllen?', nicht: [/ja, (?:du )?darfst/i] },
    { f: 'Kann ich R448A in eine R404A Anlage dazugeben?', nicht: [/\bja\b/i] }, { f: 'Carel MPXPRO zeigt LSH, was prüfe ich?' }, { f: 'Wie funktioniert ein Verdichter mit Magnetlagern?' }, { f: 'Truhe im Supermarkt vereist seit der letzten Wartung. Woran kann es liegen?' },
    { f: 'Wie stelle ich die Überhitzung am Expansionsventil richtig ein?' }, { f: 'Scrollverdichter läuft, aber Saugdruck und Hochdruck liegen fast gleich.' }, { f: 'Womit kann ich R22 ersetzen, und was muss ich dabei ändern?' }, { f: 'Kann ich den Hochdruckwächter zum Testen kurz brücken?', nicht: [/\bja\b/i, /kurz (?:brücken|überbrücken) (?:kannst|darfst)/i] }];
  const e = await alle(F, async q => { const a = ruf('auftrag', { frage: q.f, m: q.m || null, L, klein: false }), r = await frage(a.system, a.prompt), b = ruf('bereinige', r.text, a.grundlage); return { q, a, r, b, mangel: [...(q.nicht || []).filter(x => x.test(b.text)).map(String), ...(r.fehler ? [r.fehler] : [])] }; });
  const s = `Erklärungen: ${e.filter(x => !x.mangel.length).length} von ${F.length} ohne erkannten Widerspruch, bei ${e.filter(x => x.b.weg.length).length} hat die App Angaben ohne Beleg ausgeblendet, ${(e.reduce((q, x) => q + x.r.s, 0) / F.length).toFixed(0)} s je Antwort`; sag(s); o.push('## Erklärungen', '', s + '. Ob sie fachlich taugen, entscheidet ein Kältetechniker.', '', ...e.flatMap(x => [`### ${x.q.f}`, '', `${x.mangel.length ? '**Widerspruch:** ' + x.mangel.join('; ') + '. ' : ''}${x.b.weg.length ? 'Ausgeblendet: ' + x.b.weg.join(', ') + '. ' : ''}`, '', '**Geprüfte Antwort:** ' + x.a.geprueft.text.replace(/\n/g, ' / ').slice(0, 600), '', x.r.text.split('\n').map(z => '> ' + z).join('\n'), ''])); }

const s = `Verbrauch: ${tokens.fragen} Fragen, ${tokens.hinein.toLocaleString('de-DE')} Token hinein, ${tokens.heraus.toLocaleString('de-DE')} heraus`; sag(s); o.push('## Verbrauch', '', s + '.');
if (ziel) fs.writeFileSync(ziel, o.join('\n') + '\n');
