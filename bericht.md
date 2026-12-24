# KI-Prüfstand: ministral-3:14b

Stand 2026-12-24T08:36 UTC

## Teil 1: Den richtigen Eintrag finden

60 umgangssprachliche Fragen, auf die die Suche nicht abgestimmt wurde.

- Vorauswahl: Modell allein 47/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 59/60, 29.6 s je Frage
  - Die Zelle zieht nicht mehr runter → pfad:eis
  - Beim Metzger ist das Fleisch warm → 0
  - Scroll dreht nicht → 0
  - Schütz klebt → ursache:laut:e_schuetz
  - Schnee auf dem Luftkühler → pfad:wpeis
  - Bei 35 Grad draußen fällt die Klima aus → pfad:heissgas
  - HP-Störung am Split → pfad:heissgas
  - Saugdruck fällt ab bis ins Vakuum → rechner:vakuum
  - Ventilator am Verflüssiger steht → ursache:hd:e_flaeche
  - Spule vom Magnetventil durchgebrannt → ursache:start:e_schuetz
  - Stickstoff drauf und über Nacht stehen lassen → thema:loeten
  - Unfallverhütung Kälteanlagen → recht:betrsichv
  - Heizstab geht dauernd an bei der Wärmepumpe → ursache:schutz:e_heiz
- alle Überschriften: Modell allein 46/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 56/60, 5.9 s je Frage
  - Beim Metzger ist das Fleisch warm → 0
  - Schütz klebt → pfad:schutz
  - Schnee auf dem Luftkühler → pfad:wpeis
  - Bei 35 Grad draußen fällt die Klima aus → pfad:wpeis
  - HP-Störung am Split → pfad:start
  - Verflüssiger voller Pollen → pfad:eis
  - Ventilator am Verflüssiger steht → pfad:leistung
  - Heizkreispumpe kaputt → rechner:wasser
  - Einspritzventil regelt nicht → bauteil:magnetventil
  - Spule vom Magnetventil durchgebrannt → pfad:schutz
  - Stickstoff drauf und über Nacht stehen lassen → thema:loeten
  - Splitgerät mit 2,5 kg Füllung, welches GWP ist noch erlaubt? → recht:fgas
  - Heizstab geht dauernd an bei der Wärmepumpe → pfad:takt
  - Welche Rohrgröße für die Saugleitung bei 5 kW? → rechner:luft

## Teil 2: Die geprüfte Antwort erklären

### Meine Wärmepumpe schaltet ständig mit Hochdruckstörung ab.

164 s.

**Geprüft:** **Hochdruckstörung** / Mögliche Ursachen: Druckschalter, Druckgeber oder Verdrahtung; Verflüssigerlüfter; Verflüssiger verschmutzt oder Luftkurzschluss; Umgebung zu warm oder Verflüssiger zu klein; Zu wenig Luft durch den Verflüssiger; Fremdgas im Kreislauf und weitere. / **Ist der Hochdruck beim Abschalten wirklich hoch?** / Monteurhilfe anschließen oder Verlauf im Regler ansehen. Mit dem Abschaltwert am Druckschalter oder Typenschild vergleichen.

> **Erstmal Druck messen!**
> - **Hochdruckseite prüfen:** Schau mit dem Manometer, ob der Druck beim Abschalten wirklich über dem **Abschaltwert** (Typenschild oder Regler) liegt. Falls nicht, liegt’s am **Druckschalter oder der Verdrahtung** – dann weiter mit Multimeter testen [1].
> - **Verflüssiger checken:** Ist er **verschmutzt** (Blätter, Staub) oder **vereist**? Luftkurzschluss? Dann Lüfter reinigen oder Gerät abtauen lassen [1,2].
> - **Umgebung?** Steht die WP in der prallen Sonne oder zu nah an Heizkörpern? Dann Schatten spenden oder Lüftung verbessern [1].
> 
> **Wasserseite nicht vergessen!**
> - **Schmutzfänger** (Magnetitabscheider) reinigen – oft der Übeltäter [4,5].
> - **Volumenstrom prüfen:** Zu wenig Wasser? Dann Pumpe oder Heizkurve anpassen [4].
> 
> **Nächster Schritt:**
> - Falls Druck **tatsächlich hoch** ist: **Abtauung beobachten** – taut das Gerät überhaupt? [2].
> - **Heizkurve runterdrehen**, bis es bei offenen Raumreglern gerade so warm wird [4].
> 
> *Ohne Messwerte nur Spekulation – also erstmal Druck und Wasserseite checken!*

### Warum vereist mein Verdampfer nur auf einer Seite?

111 s.

**Geprüft:** **Verdampfer vereist** / Mögliche Ursachen: Tauwasserablauf; Abtauung arbeitet nicht; Zu viel Feuchteeintrag; Luftmangel am Verdampfer; Verdampfungstemperatur zu niedrig oder zu selten abgetaut; Ungleiche Kältemittelverteilung und weitere. / **Wie sieht das Eis aus?**

> **Einseitiges Vereisen?** Das spricht für **ungleichmäßigen Luftstrom** oder **Kältemittelmangel** auf der betroffenen Seite.
> 
> - **Luftstrom prüfen:** Lüfterdrehrichtung (richtig?), Flügel verbogen? Filter einseitig verstopft? Messung: **Lüfterstrom mit Anemometer** (vor/nach Verdampfer) vergleichen – zu wenig Luft senkt lokal die Verdampfungstemperatur, Eis wächst schneller [3].
> - **Kältemittelverteilung:** Fühlersitz des Expansionsventils (z. B. Kapillarrohr) auf dieser Seite **abgefrostet oder warm?** Sieb verstopft? Ventil reinigen oder einstellen [4].
> 
> **Sofortmaßnahme:** Filter wechseln, Lüfter reinigen. Falls Eis unten *und* einseitig: **Tauwasserablauf** prüfen – Siphon verstopft? Begleitheizung defekt? Warmwasser durchspülen [5].
> 
> *Tipp:* Foto vom Eis (oben/unten) macht’s klarer – aber erst nach Abtauung!

### Was sagen meine Messwerte, und was soll ich als Nächstes tun?

149 s. Ausgeblendet: 20 bar.

**Geprüft:** **Gemessen** / - R449A: Saugdruck 1,35 bar, Hochdruck 15,20 bar (Überdruck) / - Überhitzung 22,3 K, Richtwert 5 bis 12 K: zu hoch / - Unterkühlung 0,5 K, Richtwert 2 bis 8 K: zu niedrig / - Schauglas: Blasen / - Temperatursprung am Filtertrockner: nein / **Vermutung** / Kältemittelmangel (passt sehr gut). Gesichert ist das erst nach dem Test. / Der Verflüssiger wird leer, die Unterkühlung verschwindet, das Expansionsventil bekommt Gasblasen und der Verdampfer wird unterversorgt. / **Nächster Schritt** / Leck suchen: Lecksuchgerät, Schaumspray, bei leerer Anlage Druckprobe mit trockenem Stickstoff. Ölspuren an Verbindungen beachten.

> Deine Messwerte zeigen **klaren Kältemittelmangel** – die Überhitzung ist extrem hoch (22,3 K statt 5–12 K), die Unterkühlung fast null (0,5 K statt 2–8 K), und im Schauglas blubbern Blasen durchs Ventil. Das passt perfekt zu deiner Vermutung [2].
> 
> **Nächster Schritt:**
> 1. **Lecksuche mit Stickstoff-Druckprobe** (trocken, max. 20 bar, **Sicherheitsbrille!**). Ölspuren an Verbindungen sind ein Hotspot – da lohnt sich besonders der Schaumtest.
> 2. **Kein Kältemittel ablassen!** Erst reparieren, dann evakuieren (Vakuumpumpe bis < 5 mbar) und **nach Gewicht** auffüllen (Datenblatt prüfen).
> 3. **Nach 24h Betrieb** nochmal messen – besonders Saugdruck und Überhitzung. Bei kontrollpflichtigen Anlagen dokumentieren!
> 
> *Tipp:* Falls der Kunde drängt, frag nach, ob die Anlage **nachts oder bei niedriger Last** stabil läuft – dann könnte auch die Regelung zu eng sein (Hysterese prüfen [8]). Aber erstmal: **Leck stopfen!**

### Welche Temperatur hat R32 bei 8 bar?

83 s. Ausgeblendet: 9 bar, 12,5 °C, 3–5 °C, 15–17 °C, 1–3 °C, 9–11 °C.

**Geprüft:** R32 bei 8 bar Überdruck: Taupunkt 3,3 °C (für Überhitzung), Siedepunkt 3,3 °C (für Unterkühlung).

> Bei **8 bar Überdruck** (absolut: **9 bar**) liegt der **Siedepunkt von R32** bei **~12,5 °C** – das ist die Temperatur, bei der es bei diesem Druck verdampft [2].
> 
> - **Taupunkt (Überhitzung)**: Misst du nach dem Verdichter, sollte die Temperatur **mind. 3–5 °C über dem Siedepunkt** liegen (also ~15–17 °C). Zu niedrig? Drosselung prüfen oder Kältemittel nachfüllen.
> - **Unterkühlung (vor dem Expansionsventil)**: Sollte **1–3 °C unter dem Siedepunkt** sein (also ~9–11 °C). Zu hoch? Verdampferleistung oder Kältemittelmenge checken.
> 
> **Sicherheit**: Bei Arbeiten mit R32 (A2L) **Gaswarngerät** einschalten und **Lüftung** sicherstellen [3]. Vor dem Löten **Gasfreiheit** messen!

### Muss eine Anlage mit 5 kg R454C geprüft werden?

147 s.

**Geprüft:** 5 kg R454C: 0,73 t CO₂-Äquivalent, davon 3,93 kg HFO. Dichtheitskontrolle alle 12 Monate (lösbare Verbindungen, ohne Leckage-Erkennungssystem).

> **Kurz zur Dichtheitskontrolle bei deinem R454C-System:**
> 
> - **Ja, aber mit Einschränkung:** Die Anlage hat **0,73 t CO₂-Äquivalent** (R454C) und **3,93 kg HFO** – das liegt **unter den Prüfgrenzen** der F-Gase-Verordnung [2].
>   - **Ausnahme:** Nur wenn die Anlage **lösbare Verbindungen** hat (z. B. Flansche, Schraubverbindungen), **muss** sie alle **12 Monate** geprüft werden – **unabhängig von der Menge** [5].
>   - **Hermetisch geschlossene Systeme** (keine lösbaren Stellen) sind **ausgenommen** – dann reicht die Inbetriebnahme-Dokumentation.
> 
> **Nächster Schritt:**
> - **Prüfe die Anlage auf lösbare Verbindungen** (z. B. Serviceanschlüsse, Filter, Rohrverbindungen).
> - Falls vorhanden: **Dichtheitskontrolle durchführen** (z. B. mit Lecksuchgerät oder Seifenwasser).
> - **Dokumentation aktualisieren** (Aufzeichnungen 5 Jahre aufbewahren [2]).
> 
> Falls unsicher: **Herstellerunterlagen checken**, ob spezifische Vorgaben gelten.

### Was ist Überhitzung?

100 s. Ausgeblendet: 0°C, 5°C, 5 K.

**Geprüft:** **Überhitzung** / Im Verdampfer kocht das Kältemittel. Wenn der letzte Tropfen verdampft ist, wird das Gas noch etwas wärmer. Diese Erwärmung nennt man Überhitzung. Sie ist dein Sicherheitsabstand: Solange das Gas überhitzt ist, kommt keine Flüssigkeit im Verdichter an. Du misst die Rohrtemperatur am Verdampferausgang und ziehst den Taupunkt zum Saugdruck ab.

> **Überhitzung** ist die Temperatur, um die das Kältemittel-Gas *nach dem Verdampfen* noch wärmer wird – wie ein Dampf, der nach dem Kochen im Topf noch heißer wird, bevor er entweicht.
> 
> **Warum ist das wichtig?**
> - **Sicherheit:** Ohne Überhitzung könnte Flüssigkeit in den Verdichter gelangen – das zerstört ihn!
> - **Messung:** Du nimmst die Temperatur am Verdampferausgang und ziehst den **Taupunkt** (Siedetemperatur beim Saugdruck) ab. Beispiel: Taupunkt = 0°C, Rohrtemperatur = 5°C → **Überhitzung = 5 K**.
> 
> **Merksatz:**
> *„Überhitzung ist dein Schutzschild – sie verhindert Flüssigkeit im Verdichter!“*
> 
> [2]

### Was ist Unterkühlung?

101 s.

**Geprüft:** **Unterkühlung** / Am Ende des Verflüssigers ist das Kältemittel flüssig. Kühlt es danach noch weiter ab, heißt das Unterkühlung. Sie sorgt dafür, dass in der Leitung zum Expansionsventil keine Gasblasen entstehen. Du ziehst die gemessene Rohrtemperatur vom Siedepunkt zum Hochdruck ab.

> Unterkühlung ist wie ein **Kühlschrank fürs Kältemittel** nach dem Verflüssiger. Normalerweise wird das Kältemittel im Verflüssiger flüssig – aber wenn es *noch kälter* wird als sein Siedepunkt (bei dem Druck), dann ist es unterkühlt. Das ist gut, weil so keine Gasblasen ins Expansionsventil kommen und es verstopfen.
> 
> **Warum?** Stell dir vor, du hast eine Flasche mit Sprudelwasser. Wenn du sie zu schnell öffnest, spritzt alles raus – wie Gasblasen im Kältemittel. Unterkühlung verhindert das.
> 
> **Bei CO₂ über 31 °C** (transkritisch) gibt’s *keine* echte Verflüssigung mehr – da kühlt der Verflüssiger nur noch Gas ab (Gaskühler). Dann hilft nur noch ein Sammler, um die Flüssigkeit zu trennen und richtig unterzukühlen.
> 
> **Merksatz:** *„Unterkühlung = Flüssigkeit ohne Blasen – wie ein klares Glas Wasser ohne Perlen!“*
> 
> [2], [3]

### Wie viel Strom spart 1 K weniger Verflüssigungstemperatur?

64 s.

**Geprüft:** **Rechner Was bringt 1 K?** / Stromersparnis durch andere Drücke. / Formel: Ersparnis = 1 − COP alt / COP neu

> - **Faustregel:** Bei den meisten Anlagen spart **1 K weniger Verflüssigungstemperatur** etwa **2–3 % Strom** – je nach Kältemittel und Lastprofil [2].
> - **Genauer Wert?** Gib mir die **aktuelle Verflüssigungstemperatur** (Druckmessung am Verflüssigerausgang) und den **COP der Anlage** (z. B. aus Datenblatt oder Messung mit Strom- und Kälteleistungsmessgerät). Dann rechne ich dir die Ersparnis mit der Formel aus der GEPRÜFTEN ANTWORT vor.
> - **Messung:** Druck am Verflüssigerausgang (hochdruckseitig) mit Manometer prüfen – bei Ammoniak oder CO₂ **Sicherheitsbrille und Handschuhe** tragen!

### Verdichter brummt und geht wieder aus. Einphasig.

150 s. Ausgeblendet: 230V, 10%, 50%, 0,5 bar, 80°C, 4–50 µF.

**Geprüft:** **Verdichter läuft nicht an** / Mögliche Ursachen: Keine Anforderung; Motorschutz hat ausgelöst; Strömungswächter oder Öldruckschalter; Schütz oder Steuerspannung; Phasenausfall; Wicklung offen oder innerer Schutz noch heiß und weitere. / **Was passiert bei Anforderung?**

> **Brummen + Ausgehen?** Typisch für **Anlaufprobleme** – hier die schnelle Abfolge:
> 
> - **Spannung prüfen** (230V ±10%?): Messgerät an **L1/L2** (Phasenausfall?) und **N** (Steuerspannung?). Bei Abweichung: **Sicherung/Relais** checken [1].
> - **Anlaufstrom** (Typenschild vs. Messung): Liegt er unter 50%? → **Wicklung offen** oder **Startrelais defekt** (PTC/Startkondensator prüfen) [3].
> - **Öldruckschalter?** Bei Scroll/Rollkolben: **Ölstand** (Sichtglas) und **Öltemperatur** (Saugrohr) messen – zu kalt = kein Start [1].
> - **Drehrichtung** (Scroll): Läuft er rückwärts? Dann **Phasen tauschen** (L1↔L2) – aber **nur mit Spannungstest** (kein Kältemittel!) [4].
> 
> **Nächster Schritt:**
> - **Saugdruck** (manometer) bei Brummen: **> 0,5 bar Überhitzung**? Sonst **Flüssigkeitsschlag-Risiko** [4].
> - **Lager heiß?** Fingerprobe (Vorsicht!): **Metalltemperatur > 80°C** → **Verdichter tauschen** [5].
> 
> *Tipp:* Bei einphasigen Scrolls oft **Startkondensator** (4–50 µF) – prüfen mit LCR-Meter!

### Darf ich R404A noch nachfüllen?

122 s.

**Geprüft:** R404A (GWP 3.922) in Kälteanlagen: Nachfüllen mit Neuware verboten seit 1. Januar 2025. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2030. / R404A in Klimaanlagen und Wärmepumpen: Nachfüllen mit Neuware verboten seit 1. Januar 2026. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2032.

> - **Kälteanlage?** Seit **1.1.2025** ist **Neuware** verboten – nur noch **aufgearbeitetes oder recyceltes R404A** (bis **1.1.2030**), **geprüft und gekennzeichnet** [3].
> - **Klimaanlage/Wärmepumpe?** Seit **1.1.2026** gilt das Gleiche – **Neuware tabu**, aufgearbeitetes/recyceltes bis **1.1.2032** [3].
> 
> **Vor dem Nachfüllen:**
> - **Drucke prüfen** (Saug-/Druckseite) und in **Temperaturen umrechnen** [4].
> - **Leckage?** Absaugen, reparieren, **Vakuum ziehen** (unter 5 mbar) – dann erst füllen [2].
> - **Sicherheit:** R404A ist **A1** (ungiftig, nicht brennbar), aber **Dichtheitskontrolle** bei >1,27 kg Pflicht [5].
> 
> **Frage:** Hast du die **tatsächlichen Drücke** gemessen? Ohne die kann ich keine Füllmenge sagen.

### Wie prüfe ich ein 4-Wege-Ventil?

99 s.

**Geprüft:** **4-Wege-Umschaltventil** / Vertauscht die Rollen von Verdampfer und Verflüssiger zum Heizen, Kühlen und Abtauen. Ein kleines Pilotventil verschiebt den Kolben mit Hilfe der Druckdifferenz. / **Typische Fehler** / - Hängt in Mittelstellung: innerer Kurzschluss / - Spule defekt / - Zu wenig Druckdifferenz zum Umschalten / **Prüfen** / - Saugrohr vor und hinter dem Ventil: mehrere Kelvin Erwärmung sprechen für Undichtheit / - Spulenspannung in beiden Betriebsarten

> **Sofort prüfen:**
> - **Spannung an der Spule** während Abtauung messen – *keine Spannung* = Ventil schaltet nicht [2].
> - **Temperaturen an allen vier Anschlüssen** vergleichen:
>   - *Kältebetrieb:* Saugrohr vor Ventil kalt, hinter warm.
>   - *Heizbetrieb:* Saugrohr vor Ventil warm, hinter kalt.
>   - *Fehler:* Gleichbleibende Temperaturen = Ventil hängt in Mittelstellung (Kurzschluss) [2].
> 
> **Weiter prüfen:**
> - **Druckdifferenz** (manometer) zwischen Hoch- und Niederdruckseite – zu klein? Dann schaltet das Ventil nicht [2].
> - **Saugrohr vor/hinter Ventil** auf Erwärmung (mehrere Kelvin) abtasten – Undichtheit? [2].
> 
> **Sicherheit:** Bei CO₂ oder Ammoniak *Druckausgleich* und *Ventilation* beachten!

### Wie lange muss ich Vakuum ziehen?

83 s. Ausgeblendet: 30 Minuten, 5 mbar, 5–10 mbar, 20°C, 23 mbar.

**Geprüft:** **Rechner Vakuum und Restfeuchte** / Siedet das Wasser schon? Standprobe auswerten. / Formel: Siedetemperatur aus dem Sättigungsdruck des Wassers

> **Wie lange du Vakuum ziehst**, hängt von der Anlage und der Restfeuchte ab – aber **mindestens 30 Minuten** bei Raumtemperatur, bis das Wasser sichtbar siedet (Blasen im Vakuumschlauch oder Druck bleibt stabil bei ~5 mbar) [3].
> 
> **Wichtig:**
> - **Druckprobe machen:** Schau, ob der Druck nach dem Abschalten der Pumpe **steht** (z. B. bei 5–10 mbar). Steigt er schnell, ist noch Luft/Wasser drin – weiterpumpen!
> - **Temperatur checken:** Misst du die Raumtemperatur (z. B. 20°C) und den Druck (z. B. 23 mbar), passt das zur Formel [2]. Ist der Druck zu hoch für die Temperatur, ist noch Feuchte drin.
> 
> **Merksatz:**
> *„Vakuum ziehen, bis das Wasser kocht – dann hält der Druck. Steigt er, war’s zu kurz!“*
> 
> *(Hinweis: Bei großen Anlagen oder viel Restfeuchte kann’s länger dauern. Immer Herstellerangaben prüfen!)*

ministral-3:14b: 12 von 12 Erklärungen ohne Widerspruch, bei 5 wurden Sätze ohne Beleg ausgeblendet, 114 s je Erklärung