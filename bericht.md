# KI-Prüfstand: ministral-3:3b

Stand 2026-12-24T08:36 UTC

## Teil 1: Den richtigen Eintrag finden

60 umgangssprachliche Fragen, auf die die Suche nicht abgestimmt wurde.

- Vorauswahl: Modell allein 36/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 59/60, 7.6 s je Frage
  - Beim Metzger ist das Fleisch warm → 0
  - Scroll dreht nicht → 0
  - RCD löst nachts aus → 0
  - Schnee auf dem Luftkühler → 0
  - Wärmepumpe im Garten sieht aus wie ein Iglu → 0
  - Kondensationsdruck steigt immer weiter → 0
  - Bei 35 Grad draußen fällt die Klima aus → 0
  - HP-Störung am Split → pfad:start
  - LP Alarm → 0
  - Einspritzventil regelt nicht → 0
  - Spule vom Magnetventil durchgebrannt → 0
  - Wozu ist die Heizung unten am Kompressor? → 0
  - Kondensator 40 µF messen → 0
  - Vakuumpumpe wie lange laufen lassen → 0
  - Flare Verbindung richtig machen → 0
  - Kupfer löten ohne Zunder → 0
  - Kältemittel zurückgewinnen → 0
  - Kunde fragt, ob seine Anlage überwacht werden muss → 0
  - Wartungsverbot R507 → 0
  - Schein verlängern Kältemittel Kategorie 1 → 0
  - Stern-Dreieck-Anlauf → 0
  - Heizstab geht dauernd an bei der Wärmepumpe → ursache:schutz:e_heiz
  - Welche Rohrgröße für die Saugleitung bei 5 kW? → 0
  - Wie viel Energie spare ich, wenn ich den Verflüssigungsdruck absenke? → 0
- alle Überschriften: Modell allein 22/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 58/60, 1.8 s je Frage
  - Die Zelle zieht nicht mehr runter → rechner:tau
  - Beim Metzger ist das Fleisch warm → 0
  - Anlage rennt durch und schafft es nicht → rechner:motor
  - Es kommt nur lauwarme Luft aus dem Gerät → rechner:tau
  - Klima pustet nur warm → pfad:hd
  - Heizung bleibt kalt, Wärmepumpe läuft aber → rechner:tau
  - Scroll dreht nicht → bauteil:oeldruck
  - Schütz klebt → 0
  - Von der Decke tropft es unterm Kassettengerät → bauteil:kapillar
  - Schnee auf dem Luftkühler → rechner:tau
  - Lamellen dicht mit Eis → rechner:tau
  - Wärmepumpe im Garten sieht aus wie ein Iglu → 0
  - Druckleitung hat 120 °C → rechner:tau
  - Bei 35 Grad draußen fällt die Klima aus → pfad:leistung
  - LP Alarm → bauteil:druckgeber
  - Saugdruck fällt ab bis ins Vakuum → rechner:geber
  - Verflüssiger voller Pollen → 0
  - Ventilator am Verflüssiger steht → rechner:kondensator
  - Heizkreispumpe kaputt → 0
  - Magnetit im Sieb → bauteil:trockner
  - Trockner zu → rechner:tau
  - Einspritzventil regelt nicht → 0
  - Grünes Glas mit Blasen drin → 0
  - Wozu ist die Heizung unten am Kompressor? → bauteil:oeldruck
  - Kondensator 40 µF messen → 0
  - Stickstoff drauf und über Nacht stehen lassen → thema:loeten
  - Vakuumpumpe wie lange laufen lassen → 0
  - Flare Verbindung richtig machen → 0
  - Wartungsverbot R507 → 0
  - Schein verlängern Kältemittel Kategorie 1 → 0
  - Splitgerät mit 2,5 kg Füllung, welches GWP ist noch erlaubt? → recht:fgas
  - Unfallverhütung Kälteanlagen → recht:sachkunde
  - Wofür steht Q1 im Plan? → rechner:tau
  - Warum muss das Gas überhitzt sein? → thema:fuellen
  - Stern-Dreieck-Anlauf → bauteil:druckgeber
  - Heizstab geht dauernd an bei der Wärmepumpe → 0
  - Welche Rohrgröße für die Saugleitung bei 5 kW? → rechner:raum
  - Wie viel Energie spare ich, wenn ich den Verflüssigungsdruck absenke? → rechner:kreis

## Teil 2: Die geprüfte Antwort erklären

### Meine Wärmepumpe schaltet ständig mit Hochdruckstörung ab.

21 s.

**Geprüft:** **Hochdruckstörung** / Mögliche Ursachen: Druckschalter, Druckgeber oder Verdrahtung; Verflüssigerlüfter; Verflüssiger verschmutzt oder Luftkurzschluss; Umgebung zu warm oder Verflüssiger zu klein; Zu wenig Luft durch den Verflüssiger; Fremdgas im Kreislauf und weitere. / **Ist der Hochdruck beim Abschalten wirklich hoch?** / Monteurhilfe anschließen oder Verlauf im Regler ansehen. Mit dem Abschaltwert am Druckschalter oder Typenschild vergleichen.

> **Prüfe erstmal:** Mess die **Hochdruckdaten** mit dem **Monteurhilfsgerät** oder schau im **Regler** nach dem Druckverlauf beim Abschalten. **Vergleiche mit dem Abschaltwert am Druckschalter** – ist er wirklich hoch?
> 
> *Warum?* Der Schalter schaltet ab, wenn der Druck zu hoch wird. Wenn er *nicht* wirklich hoch ist, liegt oft ein **Druckgeber oder eine falsche Verdrahtung** vor. **Achtet auf:** Ist der Verflüssiger frei von Eis oder Verschmutzung? Gibt es zu wenig Luft im Kreislauf?

### Warum vereist mein Verdampfer nur auf einer Seite?

18 s.

**Geprüft:** **Verdampfer vereist** / Mögliche Ursachen: Tauwasserablauf; Abtauung arbeitet nicht; Zu viel Feuchteeintrag; Luftmangel am Verdampfer; Verdampfungstemperatur zu niedrig oder zu selten abgetaut; Ungleiche Kältemittelverteilung und weitere. / **Wie sieht das Eis aus?**

> Dein Verdampfer vereist **nur auf einer Seite**, weil dort **Luftmangel** herrscht – also zu wenig Kältemittel oder zu wenig Luft strömt.
> Das passiert meist, wenn der **Luftstrom nicht gleichmäßig** durch den Verdampfer läuft, z. B. durch verstopfte Lüftungsöffnungen oder falsche Aufstellung.
> 
> **Achtung:** Prüfe erst, ob der **Gebläseantrieb** (Motor) funktioniert und ob die **Lüftungskanäle** frei sind. Falls der Verdampfer **gleichmäßig** vereist, könnte es an der **Kältemittelverteilung** liegen – aber hier erstmal die Luftzufuhr checken!

### Was sagen meine Messwerte, und was soll ich als Nächstes tun?

29 s.

**Geprüft:** **Gemessen** / - R449A: Saugdruck 1,35 bar, Hochdruck 15,20 bar (Überdruck) / - Überhitzung 22,3 K, Richtwert 5 bis 12 K: zu hoch / - Unterkühlung 0,5 K, Richtwert 2 bis 8 K: zu niedrig / - Schauglas: Blasen / - Temperatursprung am Filtertrockner: nein / **Vermutung** / Kältemittelmangel (passt sehr gut). Gesichert ist das erst nach dem Test. / Der Verflüssiger wird leer, die Unterkühlung verschwindet, das Expansionsventil bekommt Gasblasen und der Verdampfer wird unterversorgt. / **Nächster Schritt** / Leck suchen: Lecksuchgerät, Schaumspray, bei leerer Anlage Druckprobe mit trockenem Stickstoff. Ölspuren an Verbindungen beachten.

> Deine **Saugdruck (1,35 bar)** ist extrem niedrig – das Kältemittel läuft fast aus, der **Verflüssiger ist leer** (Unterkühlung fehlt, Blasen im Schauglas). Das **Expansionsventil bekommt Gasblasen**, weil es zu wenig Flüssigkeit bekommt – das macht die Anlage ineffizient und schadet dem **Verdampfer**.
> 
> **Nächster Schritt:** Suche **sofort ein Leck** mit Lecksuchgerät oder Schaumspray. Prüfe **Ölspuren an Verbindungen** – wenn du findest, wo das Kältemittel entweicht, reparier es **vor dem Nachfüllen**. Erst dann misst du mit Stickstoff nach, ob die Anlage wirklich leer ist. **Dokumentiere die Leckstelle und die Menge** – sonst riskierst du Überdruck oder Schaden.

### Welche Temperatur hat R32 bei 8 bar?

20 s.

**Geprüft:** R32 bei 8 bar Überdruck: Taupunkt 3,3 °C (für Überhitzung), Siedepunkt 3,3 °C (für Unterkühlung).

> **Temperatur bei 8 bar:** R32 ist bei diesem Druck **genau am Siedepunkt** (3,3 °C) – das bedeutet: es ist *nicht mehr flüssig, sondern dampft* und kühlt die Luft um diese Temperatur ab.
> 
> **Warum?** Der Druck von 8 bar ist so niedrig, dass R32 bei Raumtemperatur schon verdampft. Du siehst das an der **Unterkühlung** (3,3 °C): Der Kältemittelstrom ist noch flüssig, aber nicht mehr überhitzt – das zeigt, dass die Verdampfungskammer richtig läuft.
> 
> **Achtung:** Der *Taupunkt* (3,3 °C) ist hier nur für die **Überhitzungsmessung** relevant – wenn der Kältemittelstrom *nicht* mehr dampft, liegt er über dieser Temperatur.

### Muss eine Anlage mit 5 kg R454C geprüft werden?

26 s.

**Geprüft:** 5 kg R454C: 0,73 t CO₂-Äquivalent, davon 3,93 kg HFO. Dichtheitskontrolle alle 12 Monate (lösbare Verbindungen, ohne Leckage-Erkennungssystem).

> **Ja, die Anlage muss geprüft werden!**
> Dein **5 kg R454C** hat **0,73 t CO₂-Äquivalent** (also über 5 t) **und 3,93 kg HFO** – das trifft auf die **Dichtheitskontrolle alle 12 Monate** zu.
> Achtet auf **lösbare Verbindungen** (z. B. Rohrverbindungen) und **keine Leckage-Erkennung** (sonst verdoppelt sich das Intervall).
> 
> *Warum?* Die EU-F-Gas-Verordnung zwingt dich, das Leckage-Risiko zu prüfen – sonst drohen Bußgelder. **Kein Kältemittel ablassen, nur dicht machen!**

### Was ist Überhitzung?

24 s.

**Geprüft:** **Überhitzung** / Im Verdampfer kocht das Kältemittel. Wenn der letzte Tropfen verdampft ist, wird das Gas noch etwas wärmer. Diese Erwärmung nennt man Überhitzung. Sie ist dein Sicherheitsabstand: Solange das Gas überhitzt ist, kommt keine Flüssigkeit im Verdichter an. Du misst die Rohrtemperatur am Verdampferausgang und ziehst den Taupunkt zum Saugdruck ab.

> Überhitzung ist, wenn das Kältemittel im **Verdampfer** (dem Kühlteil) nochmal kurz erwärmt wird, **nachdem es fast alles verdampft hat**. Stell dir vor, du heizst Wasser auf – erst wird es kochend heiß, dann bleibt es noch ein bisschen warm, bis es fast ganz zu Dampf wird. Genau so ist’s mit dem Kältemittel: Es wird erst flüssig zu Gas, dann bleibt es noch kurz überhitzt.
> 
> **Warum ist das wichtig?**
> Damit der **Verdichter** (der Pumpe) nur Gas, aber **keine Flüssigkeit** ansaugt – Flüssigkeit würde ihn beschädigen! Du schaust, wie warm das Gas ist, und vergleichst es mit der Temperatur, die es *theoretisch* bei diesem Druck haben müsste (Taupunkt). Die Differenz ist die Überhitzung.
> 
> **Merksatz:**
> *"Überhitzung = Sicherheit für den Verdichter – misst du die Temperatur, ziehst du den Taupunkt ab!"*

### Was ist Unterkühlung?

18 s. Ausgeblendet: 10°C, 5°C.

**Geprüft:** **Unterkühlung** / Am Ende des Verflüssigers ist das Kältemittel flüssig. Kühlt es danach noch weiter ab, heißt das Unterkühlung. Sie sorgt dafür, dass in der Leitung zum Expansionsventil keine Gasblasen entstehen. Du ziehst die gemessene Rohrtemperatur vom Siedepunkt zum Hochdruck ab.

> Unterkühlung ist, wenn dein Kältemittel *nochmal* abkühlt – also kälter wird als es eigentlich sein sollte, wenn es flüssig ist. Stell dir vor, du kühlst Wasser auf 10°C ab, aber es bleibt bei 5°C kalt, obwohl es eigentlich bei 10°C siedet. Genau das passiert hier: das Kältemittel wird *unter* den Siedepunkt gekühlt.
> 
> **Warum ist das wichtig?**
> Damit es später im Kreislauf nicht zu kleinen Luftblasen (Gasblasen) kommt, die den Kreislauf blockieren könnten. Du rechnest einfach: **Temperatur im Rohr minus Siedepunkt** – das gibt dir die Unterkühlung.
> 
> **Merksatz:**
> *Unterkühlung = Extra-Kälte im flüssigen Kältemittel – verhindert Blasen, damit der Kreislauf läuft.*

### Wie viel Strom spart 1 K weniger Verflüssigungstemperatur?

15 s.

**Geprüft:** **Rechner Was bringt 1 K?** / Stromersparnis durch andere Drücke. / Formel: Ersparnis = 1 − COP alt / COP neu

> **Antwort:**
> Mess die aktuelle Verflüssigungstemperatur (z. B. mit Thermometer an der Kondensatoraußenseite) und vergleiche sie mit der optimalen Temperatur für dein Kältemittel. Rechne mit dem COP-Rechner: **2–3 % weniger Strom** pro Kelvin, wenn die Temperatur um 1 K sinkt.
> 
> **Warum?**
> Je kälter die Wärme abgibt (Verflüssigung), desto weniger Energie braucht die Pumpe – das spart Strom. Achte nur auf die **maximale Belastung** der Anlage, sonst überhitzt sie!

### Verdichter brummt und geht wieder aus. Einphasig.

25 s. Ausgeblendet: 230V, 10%.

**Geprüft:** **Verdichter läuft nicht an** / Mögliche Ursachen: Keine Anforderung; Motorschutz hat ausgelöst; Strömungswächter oder Öldruckschalter; Schütz oder Steuerspannung; Phasenausfall; Wicklung offen oder innerer Schutz noch heiß und weitere. / **Was passiert bei Anforderung?**

> **Prüfe erstmal die Stromversorgung:**
> Mess die **Spannung an der Steckdose** mit dem Multimeter – muss **230V ±10%** sein. Bei Einphasen: Kontrolliere mit dem **Phasenprüfer**, ob die richtige Phase (z. B. L1) angeschlossen ist. *Warum?* Der Verdichter braucht die richtige Spannung und Phase, sonst schaltet er aus oder läuft ungleichmäßig.
> 
> **Falls Strom da ist:**
> Höre auf das **Brummen** – wenn es nur kurz läuft, prüfe den **Kondensator** (Startkapazität). *Warum?* Der Kondensator gibt Energie für den Start, wenn er kaputt ist, startet er nicht durch.
> 
> **Nächster Schritt:**
> Falls der Verdichter **nicht anschaltet**, prüfe das **Startrelais** (kleiner Schalter im Gehäuse). Zieh es vorsichtig heraus und schalte den Strom ein – wenn es dann läuft, ist es defekt. *Warum?* Das Relais schaltet den Strom für den Start.

### Darf ich R404A noch nachfüllen?

28 s.

**Geprüft:** R404A (GWP 3.922) in Kälteanlagen: Nachfüllen mit Neuware verboten seit 1. Januar 2025. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2030. / R404A in Klimaanlagen und Wärmepumpen: Nachfüllen mit Neuware verboten seit 1. Januar 2026. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2032.

> **Handgriff:** Prüfe erst die **Dichtheit** mit dem **Lecktester** (ab 1,27 kg Kältemittel) und fülle nur **recycelte Ware** nach – **nicht Neuware**!
> 
> **Warum?**
> R404A ist seit **2025** in Kälteanlagen verboten, weil es zu viel Treibhausgas (GWP 3.922) freisetzt. Nur **aufgearbeitete Ware** (bis 2030) ist erlaubt – sonst riskierst du Strafen.
> 
> **Achtung:** Erst **Reparatur + Evakuierung** machen, dann **vollständig neu einwiegen** und Menge im **Anlagenbuch** dokumentieren.

### Wie prüfe ich ein 4-Wege-Ventil?

17 s.

**Geprüft:** **4-Wege-Umschaltventil** / Vertauscht die Rollen von Verdampfer und Verflüssiger zum Heizen, Kühlen und Abtauen. Ein kleines Pilotventil verschiebt den Kolben mit Hilfe der Druckdifferenz. / **Typische Fehler** / - Hängt in Mittelstellung: innerer Kurzschluss / - Spule defekt / - Zu wenig Druckdifferenz zum Umschalten / **Prüfen** / - Saugrohr vor und hinter dem Ventil: mehrere Kelvin Erwärmung sprechen für Undichtheit / - Spulenspannung in beiden Betriebsarten

> **Prüfe das Ventil so:**
> Mess die **Saugrohrtemperatur vor/nach dem Ventil** – wenn sie sich nur wenig erwärmt, ist es **undicht** (Druckverlust).
> **Spannung an der Spule** während Heizen/Kühlen messen – bei Defekt fehlt sie in einer Richtung.
> 
> **Warum?**
> Das Ventil muss Druckdifferenz nutzen, um zu schalten. Bei Undichtigkeit fehlt der Druck fürs Umschalten. Spannung prüft, ob die Elektronik funktioniert.

### Wie lange muss ich Vakuum ziehen?

19 s. Ausgeblendet: 25°C, 30 mbar.

**Geprüft:** **Rechner Vakuum und Restfeuchte** / Siedet das Wasser schon? Standprobe auswerten. / Formel: Siedetemperatur aus dem Sättigungsdruck des Wassers

> Du musst **bis zum Siedepunkt des Wassers** ziehen – das ist bei **Raumtemperatur (ca. 25°C) bei etwa 30 mbar Druck**. Prüfe das mit der **Standprobe** (Tauchmanometer oder Druckmessgerät), ob der Druck nicht mehr sinkt. **Wichtig:** Sobald Wasser dampft, ist die Luft fast weg – dann kannst du abstellen.
> 
> **Warum?**
> Der Druck sinkt, bis das Wasser bei Raumtemperatur kocht. Wenn der Druck nicht mehr fällt, ist die Anlage **trocken genug** – sonst würde noch Wasser verdampfen und den Druck erhöhen.
> 
> **Merksatz:**
> *"Zieh, bis der Druck bei 30 mbar steht – dann ist die Anlage leer!"*

ministral-3:3b: 12 von 12 Erklärungen ohne Widerspruch, bei 3 wurden Sätze ohne Beleg ausgeblendet, 22 s je Erklärung