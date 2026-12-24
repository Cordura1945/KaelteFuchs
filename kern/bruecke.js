/* Brücke für native Oberflächen: Aufrufe und Ergebnisse als JSON-Text. Ohne DOM. */
(function (G) {
'use strict';
const K = G.Kern;
const FN = {
  laden: l => { K.laden(l); return K.namen().length; },
  satT: K.satT, satP: K.satP
};
G.Bruecke = { FN, ruf: (name, args) => { try { return JSON.stringify({ ok: FN[name](...JSON.parse(args)) }); } catch (e) { return JSON.stringify({ fehler: String(e && e.message || e) }); } } };
if (typeof module === 'object' && module.exports) module.exports = G.Bruecke;
})(typeof globalThis === 'object' ? globalThis : this);
