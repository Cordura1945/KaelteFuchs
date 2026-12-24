# Erzeugung der Stoffdaten

Die App rechnet mit fertigen Tabellen (`kern/stoffdaten.json`). Hier steht, wie sie entstehen.

1. [CoolProp](https://github.com/CoolProp/CoolProp) als gemeinsame Bibliothek bauen, dazu `paar.cpp` gegen dieselbe Bibliothek: `g++ -shared -fPIC paar.cpp -o libpaar.so -L. -lCoolProp`
2. Pfade setzen: `COOLPROP` (Quellbaum), `COOLPROP_LIB`, `PAAR_LIB`, `KERN`
3. `gen.py` erzeugt die 27 häufigen Kältemittel, `selten.py` die 86 seltenen und alten, `zusammenbau.py` führt beide zusammen und zieht neue Prüfpunkte.

| Datei | Aufgabe |
|---|---|
| `zusammensetzung.py` | Zusammensetzungen nach ASHRAE 34 aus dem CoolProp-Quellbaum |
| `paare.py` | Ergänzte Zweistoffpaare: R125/R22 ist an die Drucktabelle von Arkema (R402A, R402B, R408A) angepasst, Pentan-Spuren rechnen wie Butan |
| `anpassen.py` | Anpassung und Vergleich mit der Arkema-Tabelle |
| `val.py` | Prüfpunkte der häufigen Kältemittel |
| `aux.py` | Luft, Wasser, Glykol und Schriftmaße |

Kein Beleg für den praktischen Grenzwert heißt: Das Feld bleibt leer und die App zeigt keinen.
