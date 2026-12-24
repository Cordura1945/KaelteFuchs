/* Trifft ein Eintrag das erwartete Ziel? Eine Ursache gilt auch als getroffen, wenn ihre Störungssuche gewählt wurde. */
const trifft = (soll, id) => soll.split('|').some(q => id === q || id.startsWith(q + ':') || (q.startsWith('ursache:') && id === 'pfad:' + q.split(':')[1]) || (q.startsWith('ursache:') && q.split(':').length === 2 && id.startsWith(q)) || (q.startsWith('pfad:') && id.startsWith('ursache:' + q.slice(5) + ':')));
const FEST = { direkt: 'direkt', schutz: 'schutz', ablassen: 'ablassen', herstellerwert: 'herstellerwert', code: 'code' };
/* Bewertet eine zusammengesetzte Antwort */
const richtig = (soll, r) => soll.split('|').some(q => { const [a, b] = q.split(':'); if (a === 'nichts') return r.art === 'nichts'; if (a === 'fest') return r.art === FEST[b]; if (a === 'berechnet') return r.haupt === 'berechnet'; if (q === 'recht:verbote' && r.haupt === 'berechnet') return /nachfüllen/i.test(r.text); if (a === 'code') return r.art === 'code' && (r.ids || []).includes(q); if (q === 'x:kenn') return r.art === 'kennzeichen' || r.haupt === q; if (a === 'mittel') return r.haupt === 'berechnet' || r.haupt === q; return !!r.haupt && r.art !== 'auswahl' && trifft(q, r.haupt); });
/* Mit einem Tipp erreichbar: Der richtige Eintrag steht in der angebotenen Auswahl */
const erreichbar = (soll, r) => richtig(soll, r) || (r.fragen || []).some(f => (f.id && trifft(soll, f.id)) || (f.ziel?.art === 'pfad' && trifft(soll, 'pfad:' + f.ziel.id)));
module.exports = { trifft, richtig, erreichbar };
