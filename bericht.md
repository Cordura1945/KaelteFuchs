# KI-Prüfstand: gpt-oss:20b

Stand 2026-12-24T08:37 UTC

## Teil 1: Den richtigen Eintrag finden

60 umgangssprachliche Fragen, auf die die Suche nicht abgestimmt wurde.

- Vorauswahl: Modell allein 47/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 58/60, 41.6 s je Frage
  - Schnee auf dem Luftkühler → pfad:wpeis
  - WP schaltet alle 5 Minuten ein → pfad:hd
  - Ventilator am Verflüssiger steht → pfad:start
  - Spule vom Magnetventil durchgebrannt → 0
  - Stickstoff drauf und über Nacht stehen lassen → thema:loeten
  - Kupfer löten ohne Zunder → 0
  - Kältemittel zurückgewinnen → 0
  - Kunde fragt, ob seine Anlage überwacht werden muss → 0
  - Splitgerät mit 2,5 kg Füllung, welches GWP ist noch erlaubt? → rechner:fgas
  - Unfallverhütung Kälteanlagen → recht:betrsichv
  - Heizstab geht dauernd an bei der Wärmepumpe → ursache:schutz:e_heiz
  - Rohr schwitzt im Sommer → ursache:wasser:e_schw
  - Welche Rohrgröße für die Saugleitung bei 5 kW? → 0
- alle Überschriften: Modell allein 39/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 56/60, 22.1 s je Frage
  - Die Zelle zieht nicht mehr runter → pfad:wasser
  - Beim Metzger ist das Fleisch warm → thema:ueberhitzung
  - Anlage rennt durch und schafft es nicht → rechner:verlust
  - Schütz klebt → pfad:schutz
  - Wärmepumpe im Garten sieht aus wie ein Iglu → bauteil:verdampfer
  - Druckleitung hat 120 °C → thema:ueberhitzung
  - HP-Störung am Split → pfad:eis
  - Verflüssiger voller Pollen → bauteil:trockner
  - Ventilator am Verflüssiger steht → bauteil:drehzahl
  - Heizkreispumpe kaputt → 0
  - Kondensator 40 µF messen → 0
  - Stickstoff drauf und über Nacht stehen lassen → thema:vakuum
  - Kunde fragt, ob seine Anlage überwacht werden muss → 0
  - Wartungsverbot R507 → recht:fgas
  - Schein verlängern Kältemittel Kategorie 1 → recht:fgas
  - Splitgerät mit 2,5 kg Füllung, welches GWP ist noch erlaubt? → recht:verbote
  - Unfallverhütung Kälteanlagen → recht:betrsichv
  - Wofür steht Q1 im Plan? → rechner:luft
  - Heizstab geht dauernd an bei der Wärmepumpe → pfad:leistung
  - Wie viel Watt hat der Motor bei 8 Ampere? → rechner:wicklung
  - Wie viel Energie spare ich, wenn ich den Verflüssigungsdruck absenke? → rechner:luft

## Teil 2: Die geprüfte Antwort erklären

### Meine Wärmepumpe schaltet ständig mit Hochdruckstörung ab.

133 s.

**Geprüft:** **Hochdruckstörung** / Mögliche Ursachen: Druckschalter, Druckgeber oder Verdrahtung; Verflüssigerlüfter; Verflüssiger verschmutzt oder Luftkurzschluss; Umgebung zu warm oder Verflüssiger zu klein; Zu wenig Luft durch den Verflüssiger; Fremdgas im Kreislauf und weitere. / **Ist der Hochdruck beim Abschalten wirklich hoch?** / Monteurhilfe anschließen oder Verlauf im Regler ansehen. Mit dem Abschaltwert am Druckschalter oder Typenschild vergleichen.

> - **Zuerst messen**: Schließe den Monteurhilfe‑Sensor an und prüfe den Hochdruck beim Abschalten. Vergleiche den Messwert mit dem Abschaltwert am Druckschalter bzw. dem Typenschild.  
> - **Druckschalter/Druckgeber**: Prüfe, ob der Schalter korrekt kalibriert ist und ob die Verdrahtung sauber ist.  
> - **Verflüssiger**: Schau dir den Lüfter an, ob er läuft, und kontrolliere, ob der Verflüssiger verschmutzt oder Luftkurzschlüsse hat.  
> - **Umgebungstemperatur**: Ist die Außentemperatur zu hoch oder ist der Verflüssiger zu klein für die aktuelle Last?  
> - **Luft im Kreislauf**: Entlüfte den Verflüssiger und prüfe, ob Luft im Heizkreis oder im Kältekreis ist.  
> - **Fremdgas/Überfüllung**: Falls möglich, kontrolliere den Kältemittelstand und suche nach Fremdgas.  
> 
> Wenn du die Messwerte hast, kannst du gezielt die Ursache eingrenzen. Falls du noch nicht gemessen hast, starte mit dem Hochdruck beim Abschalten und dem Druckschalterwert.

### Warum vereist mein Verdampfer nur auf einer Seite?

139 s.

**Geprüft:** **Verdampfer vereist** / Mögliche Ursachen: Tauwasserablauf; Abtauung arbeitet nicht; Zu viel Feuchteeintrag; Luftmangel am Verdampfer; Verdampfungstemperatur zu niedrig oder zu selten abgetaut; Ungleiche Kältemittelverteilung und weitere. / **Wie sieht das Eis aus?**

> - Prüfe, ob der Verdampfer gleichmäßig belüftet ist. Einseitiges Eis deutet oft auf **Luftmangel am Verdampfer** hin. Kontrolliere Lüfterstrom, Drehrichtung, Flügel und Filter. Wenn ein Filter verstopft oder der Lüfter nicht richtig läuft, bekommt die andere Seite mehr Luft und bleibt trocken.  
> - Schau dir den **Expansionsventil‑Bereich** an. Ist das Ventil unterversorgt, kann es sein, dass vor dem Ventil genug Flüssigkeit ist, aber dahinter zu wenig. Das führt zu einer ungleichmäßigen Kältemittelverteilung und einseitigem Vereisen. Prüfe Fühlersitz, Sieb, Düse und Ansteuerung.  
> - Prüfe den **Tauwasserablauf**. Wenn das Wasser nicht abfließt, kann es unten einseitig einfrieren. Kontrolliere Ablauf, Begleitheizung, Siphon und Gefälle.  
> - Falls alles sonst in Ordnung ist, könnte ein **ungleichmäßiger Luftstrom** durch die Verdampferseite selbst vorliegen. Schau dir die Verdampferoberfläche an – ist dort ein Defekt oder eine Verunreinigung?  
> 
> Falls du noch nicht alle Punkte geprüft hast, frage nach:  
> 1. Ist der Lüfter auf beiden Seiten gleich stark?  
> 2. Läuft das Expansionsventil gleichmäßig?  
> 3. Ist der Tauwasserablauf frei?  
> 
> Mit diesen Messungen kannst du die Ursache eingrenzen.

### Was sagen meine Messwerte, und was soll ich als Nächstes tun?

127 s.

**Geprüft:** **Gemessen** / - R449A: Saugdruck 1,35 bar, Hochdruck 15,20 bar (Überdruck) / - Überhitzung 22,3 K, Richtwert 5 bis 12 K: zu hoch / - Unterkühlung 0,5 K, Richtwert 2 bis 8 K: zu niedrig / - Schauglas: Blasen / - Temperatursprung am Filtertrockner: nein / **Vermutung** / Kältemittelmangel (passt sehr gut). Gesichert ist das erst nach dem Test. / Der Verflüssiger wird leer, die Unterkühlung verschwindet, das Expansionsventil bekommt Gasblasen und der Verdampfer wird unterversorgt. / **Nächster Schritt** / Leck suchen: Lecksuchgerät, Schaumspray, bei leerer Anlage Druckprobe mit trockenem Stickstoff. Ölspuren an Verbindungen beachten.

> Deine Messwerte zeigen klar einen Kältemittelmangel:  
> - Saugdruck 1,35 bar, Hochdruck 15,20 bar → hoher Druck, niedriger Saugdruck.  
> - Überhitzung 22,3 K (Richtwert 5–12 K) → zu hoch.  
> - Unterkühlung 0,5 K (Richtwert 2–8 K) → zu niedrig.  
> - Schauglas mit Blasen, kein Temperatursprung am Filtertrockner.  
> 
> Das passt exakt zu [2] Kältemittelmangel: Verflüssiger leer, Verdampfer unterversorgt, Expansionsventil mit Gasblasen.  
> 
> **Nächster Schritt**  
> 1. Lecksuche: Lecksuchgerät, Schaumspray, ggf. Druckprobe mit trockenem Stickstoff.  
> 2. Ölspuren an Verbindungen prüfen – Hinweis auf Leckstelle.  
> 3. Nach dem Leck reparieren, Anlage evakuieren, nach Gewicht füllen.  
> 4. Nach 24 h Betriebszeit erneut prüfen, falls kontrollpflichtig.  
> 
> So stellst du sicher, dass die Unterkühlung wieder im Richtbereich liegt und die Anlage wieder effizient läuft.

### Welche Temperatur hat R32 bei 8 bar?

48 s.

**Geprüft:** R32 bei 8 bar Überdruck: Taupunkt 3,3 °C (für Überhitzung), Siedepunkt 3,3 °C (für Unterkühlung).

> - Bei 8 bar Überdruck liegt der Taupunkt von R32 bei **3,3 °C** (für Überhitzung) und der Siedepunkt ebenfalls bei **3,3 °C** (für Unterkühlung) [2].

### Muss eine Anlage mit 5 kg R454C geprüft werden?

103 s.

**Geprüft:** 5 kg R454C: 0,73 t CO₂-Äquivalent, davon 3,93 kg HFO. Dichtheitskontrolle alle 12 Monate (lösbare Verbindungen, ohne Leckage-Erkennungssystem).

> Ja, die Anlage muss geprüft werden.  
> - 5 kg R454C entsprechen 0,73 t CO₂‑Äquivalent und 3,93 kg HFO.  
> - Nach § 2 F‑Gase‑Verordnung (EU) 2024/573 ist eine Dichtheitskontrolle bei Anlagen, die mehr als 1 kg HFO enthalten, verpflichtend.  
> - Zusätzlich gilt die Regel für CO₂‑Äquivalent: ab 5 t CO₂‑Äquivalent (hier 0,73 t) ist die Kontrolle ebenfalls fällig.  
> 
> Daher ist die Dichtheitskontrolle alle 12 Monate erforderlich.  
> Quellen: [2], [5]

### Was ist Überhitzung?

104 s.

**Geprüft:** **Überhitzung** / Im Verdampfer kocht das Kältemittel. Wenn der letzte Tropfen verdampft ist, wird das Gas noch etwas wärmer. Diese Erwärmung nennt man Überhitzung. Sie ist dein Sicherheitsabstand: Solange das Gas überhitzt ist, kommt keine Flüssigkeit im Verdichter an. Du misst die Rohrtemperatur am Verdampferausgang und ziehst den Taupunkt zum Saugdruck ab.

> Überhitzung ist, wenn das Kältemittel im Verdampfer vollständig verdampft ist und das Gas noch etwas wärmer wird.  
> - Sie ist dein Sicherheitsabstand: solange das Gas überhitzt ist, kommt keine Flüssigkeit in den Verdichter.  
> - Du misst die Rohrtemperatur am Verdampferausgang und ziehst den Taupunkt zum Saugdruck ab.  
> 
> Das bedeutet:  
> - **Verdampfer**: Kältemittel wird von flüssig zu gasförmig.  
> - **Taupunkt**: Temperatur, bei der das Gas zu kondensieren beginnt.  
> - **Saugdruck**: Druck im Verdampfer, der die Temperatur bestimmt.  
> 
> Wenn du die Temperatur am Ausgang misst und sie höher als der Taupunkt ist, hast du Überhitzung.  
> 
> Merksatz: *„Überhitzung = Gas bleibt gasförmig, Flüssigkeit kommt nicht in den Verdichter.“*

### Was ist Unterkühlung?

100 s.

**Geprüft:** **Unterkühlung** / Am Ende des Verflüssigers ist das Kältemittel flüssig. Kühlt es danach noch weiter ab, heißt das Unterkühlung. Sie sorgt dafür, dass in der Leitung zum Expansionsventil keine Gasblasen entstehen. Du ziehst die gemessene Rohrtemperatur vom Siedepunkt zum Hochdruck ab.

> Unterkühlung bedeutet, dass das Kältemittel am Ende des Verflüssigers noch flüssig bleibt und weiter abkühlt, bevor es in die Leitung zum Expansionsventil gelangt. Dadurch entstehen keine Gasblasen, die den Ablauf stören könnten. Du bestimmst die Unterkühlung, indem du die gemessene Rohrtemperatur vom Siedepunkt (Siedetemperatur bei aktuellem Druck) abziehst.  
> 
> - Bei CO₂ über 31 °C kann es nicht mehr verflüssigen, der Verflüssiger wirkt dann als Gaskühler.  
> - Typische Fehler: verschmutzte Lamellen, Lüfter‑/Drehzahlreglerdefekt, Fremdgas oder Überfüllung.  
> - Prüfen: Verflüssigungstemperatur minus Lufteintritt, Unterkühlung am Austritt, Stillstandstest auf Fremdgas.  
> - Der Kältemittelsammler speichert Flüssigkeit und Gas nebeneinander; echte Unterkühlung entsteht meist erst dahinter.  
> 
> **Merksatz:** Unterkühlung = „Flüssigkeit bleibt am Austritt flüssig und kühlt weiter ab, damit keine Gasblasen im Expansionsventil entstehen.“

### Wie viel Strom spart 1 K weniger Verflüssigungstemperatur?

58 s.

**Geprüft:** **Rechner Was bringt 1 K?** / Stromersparnis durch andere Drücke. / Formel: Ersparnis = 1 − COP alt / COP neu

> - 1 K weniger Verflüssigungstemperatur spart laut Faustregel etwa **2 % bis 3 % Strom**.  
>   Das ergibt sich aus der Formel Er = 1 − COP_alt / COP_neu und der Aussage in Quelle [2].

### Verdichter brummt und geht wieder aus. Einphasig.

174 s. Ausgeblendet: 24 V.

**Geprüft:** **Verdichter läuft nicht an** / Mögliche Ursachen: Keine Anforderung; Motorschutz hat ausgelöst; Strömungswächter oder Öldruckschalter; Schütz oder Steuerspannung; Phasenausfall; Wicklung offen oder innerer Schutz noch heiß und weitere. / **Was passiert bei Anforderung?**

> - **Erstmal prüfen, ob der Verdichter überhaupt angefordert wird**  
>   - Schalte die Steuerung ein, beobachte die Anforderungssignale (z. B. Schütz‑Spannung).  
>   - Falls keine Anforderung, dann ist das Problem nicht am Motor.
> 
> - **Motorschutz prüfen**  
>   - Messung: Anlaufstrom (S1‑S2) und Reststrom.  
>   - Prüfe, ob der Motorschutz ausgelöst hat (z. B. Überstrom‑Schalter, Thermistor).  
>   - Falls ausgelöst, schalte den Schutz wieder ein und beobachte, ob er erneut auslöst.
> 
> - **Öldruck‑/Strömungswächter**  
>   - Messung: Öldruck an der Ölpumpe, Strömung am Verdichter.  
>   - Bei zu niedrigem Druck oder fehlender Strömung, prüfe die Ölpumpe und Filter.
> 
> - **Schütz‑ und Steuerspannung**  
>   - Messung: Spannung an Schütz‑Klemmen (R, S, C).  
>   - Prüfe, ob die Steuerspannung (z. B. 24 V) vorhanden ist und ob der Schütz schließt.
> 
> - **Phasenausfall oder Wicklung**  
>   - Messung: Strom je Phase, Isolationswiderstand (zwischen Phase und Erde).  
>   - Bei fehlender Phase oder hoher Isolationswerte, liegt ein Wicklungsfehler vor.
> 
> - **Kondensator/Startrelais**  
>   - Messung: Kondensator‑Kapazität, Startrelais‑Spannung.  
>   - Defekte Kondensatoren oder Relais führen zu „Brummen“ und sofortigem Ausfall.
> 
> - **Mechanische Blockade**  
>   - Prüfe, ob der Kolben oder die Scroll mechanisch feststeckt (z. B. durch Flüssigkeitsschlag).  
>   - Bei festgefahrenem Verdichter muss der Motor ausgetauscht werden.
> 
> **Kurzcheckliste**  
> - Anforderungssignal?  
> - Motorschutz ausgelöst?  
> - Öldruck/Strömung?  
> - Schütz‑Spannung?  
> - Phasenstrom/Isolationswert?  
> - Kondensator/Startrelais?  
> 
> Wenn du die drei wichtigsten Messwerte (Anlaufstrom, Öldruck, Schütz‑Spannung) hast, kann ich dir gezielter sagen, wo der Fehler liegt.

### Darf ich R404A noch nachfüllen?

112 s.

**Geprüft:** R404A (GWP 3.922) in Kälteanlagen: Nachfüllen mit Neuware verboten seit 1. Januar 2025. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2030. / R404A in Klimaanlagen und Wärmepumpen: Nachfüllen mit Neuware verboten seit 1. Januar 2026. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2032.

> - In einer Kälteanlage darf R404A seit dem 1. Januar 2025 **nicht** mit Neuware nachgefüllt werden. Nur gekennzeichnete, aufgearbeitete oder selbst zurückgewonnene recycelte Ware ist bis zum 1. Januar 2030 zulässig.  
> - In einer Klimaanlage oder Wärmepumpe ist das Nachfüllen mit Neuware seit dem 1. Januar 2026 verboten; recycelte Ware bleibt bis zum 1. Januar 2032 erlaubt.  
> - Prüfe also zuerst, ob es sich um eine Kälteanlage oder um Klima/Wärmepumpe und ob die Ware recycelt bzw. aufgearbeitet ist.  
> - Falls du neu gefülltes R404A hast, darfst du es **nicht** einsetzen – das würde gegen die Verordnung verstoßen.  
> - Falls du noch Fragen zur Menge oder zum Ablauf hast, sag Bescheid.

### Wie prüfe ich ein 4-Wege-Ventil?

123 s.

**Geprüft:** **4-Wege-Umschaltventil** / Vertauscht die Rollen von Verdampfer und Verflüssiger zum Heizen, Kühlen und Abtauen. Ein kleines Pilotventil verschiebt den Kolben mit Hilfe der Druckdifferenz. / **Typische Fehler** / - Hängt in Mittelstellung: innerer Kurzschluss / - Spule defekt / - Zu wenig Druckdifferenz zum Umschalten / **Prüfen** / - Saugrohr vor und hinter dem Ventil: mehrere Kelvin Erwärmung sprechen für Undichtheit / - Spulenspannung in beiden Betriebsarten

> - **Spulenspannung prüfen**  
>   - Messe die Spannung an der Spule in beiden Betriebsarten (Heizen/Kühlen). Fehlt die Spannung, ist die Spule defekt. [2]
> 
> - **Druckdifferenz kontrollieren**  
>   - Vergleiche die Temperaturen an den vier Anschlüssen (Saug‑/Absaug‑ und Druck‑/Saug‑Anschlüsse). Eine zu geringe Differenz bedeutet, dass das Ventil nicht umschaltet. [2]
> 
> - **Saugrohr‑Temperatur**  
>   - Messe vor und hinter dem Ventil. Mehrere Kelvin Erwärmung deuten auf Undichtheit hin. [2]
> 
> - **Kurzschluss‑Test**  
>   - Prüfe, ob das Ventil in Mittelstellung hängt (innerer Kurzschluss). Falls ja, muss es ausgetauscht werden. [2]
> 
> Falls du noch nicht die Spulenspannung gemessen hast, frage nach:  
> 1. Spannung an der Spule in Heiz‑ und Kühlmodus  
> 2. Temperatur an den vier Anschlüssen  
> 3. Saugrohr‑Temperatur vor und hinter dem Ventil  
> 
> Damit kannst du gezielt entscheiden, ob Spule, Ventil oder Druckdifferenz das Problem ist.

### Wie lange muss ich Vakuum ziehen?

94 s. Ausgeblendet: 0,5 mbar, 30 – 60 Minuten, 30 Minuten.

**Geprüft:** **Rechner Vakuum und Restfeuchte** / Siedet das Wasser schon? Standprobe auswerten. / Formel: Siedetemperatur aus dem Sättigungsdruck des Wassers

> Hey, die Dauer des Vakuums hängt davon ab, wie sauber die Anlage ist und wie groß der Druckabfall sein soll.  
> - **Ziel**: Druck unter 0,5 mbar (≈ 50 Pa) halten, damit Wasser schon bei Raumtemperatur kocht und als Dampf abgesaugt wird.  
> - **Praxis**:  
>   - **Kurz**: 30 – 60 Minuten, wenn die Anlage sauber ist und die Pumpe stark genug ist.  
>   - **Lang**: 1 – 2 h, wenn du sicherstellen willst, dass alle Restfeuchte entfernt ist.  
> - **Check**: Schau nach 30 Minuten den Druck an. Bleibt er gleich oder sinkt er weiter? Dann weiterziehen.  
> - **Stop**: Sobald der Druck stabil ist (keine weitere Abnahme über 5 min), schaltest du die Pumpe ab und prüfst, ob der Druck stehen bleibt.  
> 
> Kurz gesagt: **Ziehe das Vakuum 30 – 60 Minuten, bis der Druck stabil unter 0,5 mbar liegt**. Dann ist die Anlage bereit zum Befüllen. [3]

gpt-oss:20b: 12 von 12 Erklärungen ohne Widerspruch, bei 2 wurden Sätze ohne Beleg ausgeblendet, 110 s je Erklärung