# KI-Prüfstand: granite4:3b

Stand 2026-12-24T08:35 UTC

## Teil 1: Den richtigen Eintrag finden

60 umgangssprachliche Fragen, auf die die Suche nicht abgestimmt wurde.

- Vorauswahl: Modell allein 49/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 57/60, 5.6 s je Frage
  - Scroll dreht nicht → 0
  - Druckleitung hat 120 °C → liste:wartung
  - Kondensationsdruck steigt immer weiter → thema:vakuum
  - Bei 35 Grad draußen fällt die Klima aus → pfad:start
  - Ventilator am Verflüssiger steht → ursache:hd:e_flaeche
  - Einspritzventil regelt nicht → recht:dguv
  - Spule vom Magnetventil durchgebrannt → bauteil:vierwege
  - Grünes Glas mit Blasen drin → ursache:laut:e_gas
  - Wozu ist die Heizung unten am Kompressor? → pfad:eis
  - Kunde fragt, ob seine Anlage überwacht werden muss → liste:dicht
  - Splitgerät mit 2,5 kg Füllung, welches GWP ist noch erlaubt? → recht:verbote
- alle Überschriften: Modell allein 4/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 52/60, 1.5 s je Frage
  - Die Zelle zieht nicht mehr runter → 0
  - Beim Metzger ist das Fleisch warm → 0
  - Anlage rennt durch und schafft es nicht → pfad:eis
  - Es kommt nur lauwarme Luft aus dem Gerät → pfad:eis
  - Klima pustet nur warm → pfad:eis
  - Heizung bleibt kalt, Wärmepumpe läuft aber → pfad:eis
  - Gerät macht klack und dann passiert nichts → pfad:eis
  - Verdichter will anlaufen, schafft es aber nicht → rechner:wicklung
  - Scroll dreht nicht → pfad:eis
  - Schütz klebt → 0
  - Strom weg, sobald die Kühlung angeht → rechner:verlust
  - RCD löst nachts aus → rechner:fgas
  - Überlastrelais ausgelöst → rechner:fgas
  - Von der Decke tropft es unterm Kassettengerät → rechner:fgas
  - Kondenswasser läuft nicht ab → pfad:eis
  - Schnee auf dem Luftkühler → rechner:vakuum
  - Lamellen dicht mit Eis → rechner:fgas
  - Wärmepumpe im Garten sieht aus wie ein Iglu → rechner:fgas
  - Abtauung der Wärmepumpe dauert ewig → rechner:fgas
  - Druckleitung hat 120 °C → rechner:rohr
  - Verdichter wird kochend heiß → rechner:verlust
  - Kondensationsdruck steigt immer weiter → rechner:fgas
  - Bei 35 Grad draußen fällt die Klima aus → rechner:fgas
  - HP-Störung am Split → pfad:eis
  - LP Alarm → rechner:vakuum
  - Saugdruck fällt ab bis ins Vakuum → pfad:eis
  - Verflüssiger voller Pollen → rechner:vakuum
  - Ventilator am Verflüssiger steht → rechner:fuehler
  - Heizkreispumpe kaputt → pfad:start
  - Magnetit im Sieb → rechner:verlust
  - Trockner zu → rechner:vakuum
  - Einspritzventil regelt nicht → rechner:vakuum
  - Spule vom Magnetventil durchgebrannt → rechner:rohr
  - Grünes Glas mit Blasen drin → rechner:rohr
  - Wozu ist die Heizung unten am Kompressor? → rechner:fgas
  - Wie viel Ohm hat ein 10k Fühler bei 0 Grad? → rechner:vakuum
  - Kondensator 40 µF messen → rechner:vakuum
  - Stickstoff drauf und über Nacht stehen lassen → rechner:vakuum
  - Flare Verbindung richtig machen → rechner:rohr
  - Kupfer löten ohne Zunder → rechner:fgas
  - Kältemittel zurückgewinnen → rechner:fgas
  - Wie fülle ich R407C ein, flüssig oder gasförmig? → rechner:rohr
  - Kunde fragt, ob seine Anlage überwacht werden muss → rechner:verlust
  - Wartungsverbot R507 → rechner:verlust
  - Schein verlängern Kältemittel Kategorie 1 → rechner:kreis
  - Splitgerät mit 2,5 kg Füllung, welches GWP ist noch erlaubt? → rechner:fgas
  - Unfallverhütung Kälteanlagen → 0
  - Wofür steht Q1 im Plan? → rechner:vakuum
  - Warum muss das Gas überhitzt sein? → rechner:fgas
  - Was passiert im Verflüssiger? → bauteil:sammler
  - Stern-Dreieck-Anlauf → rechner:drucktest
  - Heizstab geht dauernd an bei der Wärmepumpe → pfad:nd
  - Rohr schwitzt im Sommer → rechner:fgas
  - Welche Rohrgröße für die Saugleitung bei 5 kW? → rechner:optimierung
  - Raumvolumen für 2 kg R32 → rechner:fgas
  - Wie viel Energie spare ich, wenn ich den Verflüssigungsdruck absenke? → rechner:fgas

## Teil 2: Die geprüfte Antwort erklären

### Meine Wärmepumpe schaltet ständig mit Hochdruckstörung ab.

17 s.

**Geprüft:** **Hochdruckstörung** / Mögliche Ursachen: Druckschalter, Druckgeber oder Verdrahtung; Verflüssigerlüfter; Verflüssiger verschmutzt oder Luftkurzschluss; Umgebung zu warm oder Verflüssiger zu klein; Zu wenig Luft durch den Verflüssiger; Fremdgas im Kreislauf und weitere. / **Ist der Hochdruck beim Abschalten wirklich hoch?** / Monteurhilfe anschließen oder Verlauf im Regler ansehen. Mit dem Abschaltwert am Druckschalter oder Typenschild vergleichen.

> Hallo! Deine Wärmepumpe schaltet möglicherweise aufgrund von Problemen mit dem Druckschalter oder Druckgeber ab. Überprüfe zuerst, ob der Druck tatsächlich hoch ist, indem du den Druckschalter oder den Typenschild vergleichst. Wenn das in Ordnung ist, schaut nach, ob der Verflüssiger verschmutzt oder zu klein ist. Auch die Umgebungstemperatur spielt eine Rolle. Wenn alles in Ordnung ist, könnte der Verflüssiger zu wenig Luft bekommen oder es könnte Fremdgas im Kreislauf sein.

### Warum vereist mein Verdampfer nur auf einer Seite?

8 s.

**Geprüft:** **Verdampfer vereist** / Mögliche Ursachen: Tauwasserablauf; Abtauung arbeitet nicht; Zu viel Feuchteeintrag; Luftmangel am Verdampfer; Verdampfungstemperatur zu niedrig oder zu selten abgetaut; Ungleiche Kältemittelverteilung und weitere. / **Wie sieht das Eis aus?**

> Dein Verdampfer vereist nur auf einer Seite, weil es wahrscheinlich eine ungleiche Verteilung des Kältemittels oder ein Problem mit der Abtauung auf dieser Seite gibt. Überprüfe, ob die Abtauung funktioniert und ob es keine Luftansammlungen gibt.

### Was sagen meine Messwerte, und was soll ich als Nächstes tun?

14 s.

**Geprüft:** **Gemessen** / - R449A: Saugdruck 1,35 bar, Hochdruck 15,20 bar (Überdruck) / - Überhitzung 22,3 K, Richtwert 5 bis 12 K: zu hoch / - Unterkühlung 0,5 K, Richtwert 2 bis 8 K: zu niedrig / - Schauglas: Blasen / - Temperatursprung am Filtertrockner: nein / **Vermutung** / Kältemittelmangel (passt sehr gut). Gesichert ist das erst nach dem Test. / Der Verflüssiger wird leer, die Unterkühlung verschwindet, das Expansionsventil bekommt Gasblasen und der Verdampfer wird unterversorgt. / **Nächster Schritt** / Leck suchen: Lecksuchgerät, Schaumspray, bei leerer Anlage Druckprobe mit trockenem Stickstoff. Ölspuren an Verbindungen beachten.

> Deine Messwerte zeigen, dass das System unter Druck steht, aber das Verdampfer zu wenig verdampft. Das bedeutet, dass es entweder ein Leck im Verdampfer oder ein zu kleines Ventil gibt. Du solltest also den Verdampfer auf Leckerfänge und die Ventile prüfen.

### Welche Temperatur hat R32 bei 8 bar?

6 s.

**Geprüft:** R32 bei 8 bar Überdruck: Taupunkt 3,3 °C (für Überhitzung), Siedepunkt 3,3 °C (für Unterkühlung).

> R32 bei 8 bar hat einen Taupunkt von 3,3 °C. Das bedeutet, dass das Gas bei dieser Druckstufe bei 3,3 °C verdampfen kann.

### Muss eine Anlage mit 5 kg R454C geprüft werden?

14 s.

**Geprüft:** 5 kg R454C: 0,73 t CO₂-Äquivalent, davon 3,93 kg HFO. Dichtheitskontrolle alle 12 Monate (lösbare Verbindungen, ohne Leckage-Erkennungssystem).

> Ja, eine Anlage mit 5 kg R454C muss geprüft werden. Die F-Gase-Verordnung (EU) 2024/573 legt fest, dass für Mischungen mit HFO ab 1 kg HFO und für Mischungen mit CO₂ ab 5 t CO₂-Äquivalent eine Dichtheitskontrolle alle 12 Monate durchgeführt werden muss.

### Was ist Überhitzung?

9 s.

**Geprüft:** **Überhitzung** / Im Verdampfer kocht das Kältemittel. Wenn der letzte Tropfen verdampft ist, wird das Gas noch etwas wärmer. Diese Erwärmung nennt man Überhitzung. Sie ist dein Sicherheitsabstand: Solange das Gas überhitzt ist, kommt keine Flüssigkeit im Verdichter an. Du misst die Rohrtemperatur am Verdampferausgang und ziehst den Taupunkt zum Saugdruck ab.

> Überhitzung ist die Erwärmung des Kältemittels nach der Verdampfung. Es bleibt noch wärmer, als es zum Verdichten im Verdichter braucht. Das ist der Sicherheitsabstand, damit keine Flüssigkeit ins Verdichter kommt. Man misst die Temperatur am Verdampferausgang und zieht den Taupunkt vom Saugdruck ab.

### Was ist Unterkühlung?

4 s.

**Geprüft:** **Unterkühlung** / Am Ende des Verflüssigers ist das Kältemittel flüssig. Kühlt es danach noch weiter ab, heißt das Unterkühlung. Sie sorgt dafür, dass in der Leitung zum Expansionsventil keine Gasblasen entstehen. Du ziehst die gemessene Rohrtemperatur vom Siedepunkt zum Hochdruck ab.

> Unterkühlung ist die Abkühlung des Kältemittels nach dem Verflüssiger. Sie verhindert, dass Gas in Rohrleitungen entweicht. Die Temperatur wird vom Siedepunkt abgezogen.

### Wie viel Strom spart 1 K weniger Verflüssigungstemperatur?

**Mangel:** nicht auf Deutsch. 4 s.

**Geprüft:** **Rechner Was bringt 1 K?** / Stromersparnis durch andere Drücke. / Formel: Ersparnis = 1 − COP alt / COP neu

> 1 K weniger Verflüssigungstemperatur spart etwa 2 bis 3 % Strom.

### Verdichter brummt und geht wieder aus. Einphasig.

9 s.

**Geprüft:** **Verdichter läuft nicht an** / Mögliche Ursachen: Keine Anforderung; Motorschutz hat ausgelöst; Strömungswächter oder Öldruckschalter; Schütz oder Steuerspannung; Phasenausfall; Wicklung offen oder innerer Schutz noch heiß und weitere. / **Was passiert bei Anforderung?**

> Der Verdichter brummt und geht wieder aus, weil der Motorschutz ausgelöst hat. Das liegt daran, dass der Verdichter möglicherweise einen Phasenausfall oder eine zu enge Regelung hat, was dazu führt, dass er nicht anhält. Überprüfe zuerst, ob es einen Phasenausfall gibt und die Regelung passt.

### Darf ich R404A noch nachfüllen?

15 s.

**Geprüft:** R404A (GWP 3.922) in Kälteanlagen: Nachfüllen mit Neuware verboten seit 1. Januar 2025. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2030. / R404A in Klimaanlagen und Wärmepumpen: Nachfüllen mit Neuware verboten seit 1. Januar 2026. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2032.

> Nein, Fuchs, du darfst R404A nachfüllen, aber nur mit recycelter oder aufgearbeiteter Ware. Nach 1. Januar 2025 für Kälteanlagen und 1. Januar 2026 für Klimaanlagen und Wärmepumpen ist das Verbot von Neuware mit hohem GWP, wie R404A, in Kraft. Achte auf die richtige Füllmenge und die Sicherheitsgruppe A1 von R404A.

### Wie prüfe ich ein 4-Wege-Ventil?

10 s.

**Geprüft:** **4-Wege-Umschaltventil** / Vertauscht die Rollen von Verdampfer und Verflüssiger zum Heizen, Kühlen und Abtauen. Ein kleines Pilotventil verschiebt den Kolben mit Hilfe der Druckdifferenz. / **Typische Fehler** / - Hängt in Mittelstellung: innerer Kurzschluss / - Spule defekt / - Zu wenig Druckdifferenz zum Umschalten / **Prüfen** / - Saugrohr vor und hinter dem Ventil: mehrere Kelvin Erwärmung sprechen für Undichtheit / - Spulenspannung in beiden Betriebsarten

> Um ein 4-Wege-Umschaltventil zu prüfen, beobachte zunächst, ob es in der Mitte hängt. Dann kontrolliere die Saugrohre vor und hinter dem Ventil. Wenn sie unterschiedlich warm sind, gibt es Probleme. Schließlich prüfe die Spannung an der Spule in beiden Betriebsarten.

### Wie lange muss ich Vakuum ziehen?

6 s.

**Geprüft:** **Rechner Vakuum und Restfeuchte** / Siedet das Wasser schon? Standprobe auswerten. / Formel: Siedetemperatur aus dem Sättigungsdruck des Wassers

> Du brauchst genug Zeit, um alle Luft und Wasser aus der Anlage zu entfernen. Die Vakuumpumpe hilft dabei, den Druck niedrig zu machen. Dann schalte ab und prüfe, ob der Druck stabil bleibt.

granite4:3b: 11 von 12 Erklärungen ohne Widerspruch, bei 0 wurden Sätze ohne Beleg ausgeblendet, 10 s je Erklärung