# KI-Prüfstand: qwen3:8b

Stand 2026-12-24T08:36 UTC

## Teil 1: Den richtigen Eintrag finden

60 umgangssprachliche Fragen, auf die die Suche nicht abgestimmt wurde.

- Vorauswahl: Modell allein 22/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 57/60, 19.8 s je Frage
  - Die Zelle zieht nicht mehr runter → 0
  - Beim Metzger ist das Fleisch warm → 0
  - Anlage rennt durch und schafft es nicht → pfad:nd
  - Klima pustet nur warm → 0
  - Scroll dreht nicht → 0
  - Schnee auf dem Luftkühler → 0
  - Wärmepumpe im Garten sieht aus wie ein Iglu → 0
  - Abtauung der Wärmepumpe dauert ewig → pfad:leistung
  - WP schaltet alle 5 Minuten ein → pfad:leistung
  - Druckleitung hat 120 °C → 0
  - Bei 35 Grad draußen fällt die Klima aus → pfad:heissgas
  - HP-Störung am Split → pfad:leistung
  - LP Alarm → 0
  - Heizkreispumpe kaputt → 0
  - Magnetit im Sieb → bauteil:magnetventil
  - Einspritzventil regelt nicht → 0
  - Spule vom Magnetventil durchgebrannt → ursache:start:e_schuetz
  - Grünes Glas mit Blasen drin → ursache:laut:e_gas
  - Wozu ist die Heizung unten am Kompressor? → 0
  - Wie viel Ohm hat ein 10k Fühler bei 0 Grad? → 0
  - Kondensator 40 µF messen → 0
  - Stickstoff drauf und über Nacht stehen lassen → thema:loeten
  - Vakuumpumpe wie lange laufen lassen → 0
  - Flare Verbindung richtig machen → 0
  - Kupfer löten ohne Zunder → 0
  - Kältemittel zurückgewinnen → 0
  - Kunde fragt, ob seine Anlage überwacht werden muss → 0
  - Wartungsverbot R507 → liste:wartung
  - Schein verlängern Kältemittel Kategorie 1 → 0
  - Splitgerät mit 2,5 kg Füllung, welches GWP ist noch erlaubt? → 0
  - Wofür steht Q1 im Plan? → 0
  - Stern-Dreieck-Anlauf → rechner:kondensator
  - Heizstab geht dauernd an bei der Wärmepumpe → ursache:schutz:e_heiz
  - Wie viel Watt hat der Motor bei 8 Ampere? → 0
  - Rohr schwitzt im Sommer → ursache:wasser:e_schw
  - Welche Rohrgröße für die Saugleitung bei 5 kW? → 0
  - Raumvolumen für 2 kg R32 → rechner:fuellung
  - Wie viel Energie spare ich, wenn ich den Verflüssigungsdruck absenke? → 0
- alle Überschriften: Modell allein 16/60, Suche allein 59/60, Suche und bei Unsicherheit das Modell 55/60, 5.2 s je Frage
  - Die Zelle zieht nicht mehr runter → x:quiz
  - Beim Metzger ist das Fleisch warm → 0
  - Es kommt nur lauwarme Luft aus dem Gerät → thema:fuellen
  - Klima pustet nur warm → x:ph
  - Scroll dreht nicht → 0
  - Schütz klebt → 0
  - Strom weg, sobald die Kühlung angeht → x:quiz
  - Überlastrelais ausgelöst → bauteil:abtauung
  - Von der Decke tropft es unterm Kassettengerät → x:ph
  - Schnee auf dem Luftkühler → x:ph
  - Lamellen dicht mit Eis → pfad:wpeis
  - Wärmepumpe im Garten sieht aus wie ein Iglu → liste:wp
  - Druckleitung hat 120 °C → thema:co2trans
  - Kondensationsdruck steigt immer weiter → pfad:nd
  - Bei 35 Grad draußen fällt die Klima aus → x:ph
  - HP-Störung am Split → pfad:nd
  - LP Alarm → 0
  - Verflüssiger voller Pollen → liste:wp
  - Ventilator am Verflüssiger steht → bauteil:verfluessiger
  - Heizkreispumpe kaputt → 0
  - Magnetit im Sieb → liste:wp
  - Einspritzventil regelt nicht → 0
  - Spule vom Magnetventil durchgebrannt → pfad:laut
  - Grünes Glas mit Blasen drin → liste:wp
  - Wozu ist die Heizung unten am Kompressor? → 0
  - Wie viel Ohm hat ein 10k Fühler bei 0 Grad? → 0
  - Kondensator 40 µF messen → 0
  - Stickstoff drauf und über Nacht stehen lassen → thema:loeten
  - Vakuumpumpe wie lange laufen lassen → 0
  - Flare Verbindung richtig machen → liste:wp
  - Kupfer löten ohne Zunder → liste:wp
  - Kunde fragt, ob seine Anlage überwacht werden muss → recht:dguv
  - Wartungsverbot R507 → recht:inverkehr
  - Schein verlängern Kältemittel Kategorie 1 → 0
  - Splitgerät mit 2,5 kg Füllung, welches GWP ist noch erlaubt? → x:train
  - Unfallverhütung Kälteanlagen → recht:betrsichv
  - Wofür steht Q1 im Plan? → bauteil:tev
  - Warum muss das Gas überhitzt sein? → thema:fuellen
  - Stern-Dreieck-Anlauf → bauteil:pwt
  - Heizstab geht dauernd an bei der Wärmepumpe → 0
  - Wie viel Watt hat der Motor bei 8 Ampere? → 0
  - Rohr schwitzt im Sommer → thema:waermepumpe
  - Welche Rohrgröße für die Saugleitung bei 5 kW? → 0
  - Wie viel Energie spare ich, wenn ich den Verflüssigungsdruck absenke? → thema:unterkuehlung

## Teil 2: Die geprüfte Antwort erklären

### Meine Wärmepumpe schaltet ständig mit Hochdruckstörung ab.

39 s.

**Geprüft:** **Hochdruckstörung** / Mögliche Ursachen: Druckschalter, Druckgeber oder Verdrahtung; Verflüssigerlüfter; Verflüssiger verschmutzt oder Luftkurzschluss; Umgebung zu warm oder Verflüssiger zu klein; Zu wenig Luft durch den Verflüssiger; Fremdgas im Kreislauf und weitere. / **Ist der Hochdruck beim Abschalten wirklich hoch?** / Monteurhilfe anschließen oder Verlauf im Regler ansehen. Mit dem Abschaltwert am Druckschalter oder Typenschild vergleichen.

> Der Hochdruck ist beim Abschalten tatsächlich hoch. Mess erst den Druck am Schalter oder im Regler und vergleiche mit dem Typenschild. Prüfe, ob der Verflüssiger verschmutzt, zu klein oder nicht ausreichend belüftet ist. Achte auf eine zu warme Umgebung oder Luftkurzschlüsse.

### Warum vereist mein Verdampfer nur auf einer Seite?

29 s.

**Geprüft:** **Verdampfer vereist** / Mögliche Ursachen: Tauwasserablauf; Abtauung arbeitet nicht; Zu viel Feuchteeintrag; Luftmangel am Verdampfer; Verdampfungstemperatur zu niedrig oder zu selten abgetaut; Ungleiche Kältemittelverteilung und weitere. / **Wie sieht das Eis aus?**

> Der Verdampfer vereist nur auf einer Seite, weil die Kältemittelverteilung ungleichmäßig ist. Das Eis bildet sich meist an der Seite, wo das Kältemittel schlecht fliesst. Achte darauf, ob der Abtauung funktioniert und ob der Tauwasserablauf frei ist. Prüfe auch, ob genug Luft am Verdampfer vorhanden ist.

### Was sagen meine Messwerte, und was soll ich als Nächstes tun?

45 s.

**Geprüft:** **Gemessen** / - R449A: Saugdruck 1,35 bar, Hochdruck 15,20 bar (Überdruck) / - Überhitzung 22,3 K, Richtwert 5 bis 12 K: zu hoch / - Unterkühlung 0,5 K, Richtwert 2 bis 8 K: zu niedrig / - Schauglas: Blasen / - Temperatursprung am Filtertrockner: nein / **Vermutung** / Kältemittelmangel (passt sehr gut). Gesichert ist das erst nach dem Test. / Der Verflüssiger wird leer, die Unterkühlung verschwindet, das Expansionsventil bekommt Gasblasen und der Verdampfer wird unterversorgt. / **Nächster Schritt** / Leck suchen: Lecksuchgerät, Schaumspray, bei leerer Anlage Druckprobe mit trockenem Stickstoff. Ölspuren an Verbindungen beachten.

> Du hast einen Kältemittelmangel. Das zeigt sich an der zu niedrigen Unterkühlung und dem fehlenden Schauglasblasen. Der Verdampfer wird unterversorgt. Als Nächstes sollst du Lecks suchen – mit Lecksuchgerät, Schaumspray oder Druckprobe. Achte auf Ölspuren an Verbindungen.

### Welche Temperatur hat R32 bei 8 bar?

30 s.

**Geprüft:** R32 bei 8 bar Überdruck: Taupunkt 3,3 °C (für Überhitzung), Siedepunkt 3,3 °C (für Unterkühlung).

> Du meinst den Taupunkt oder Siedepunkt bei 8 bar Überdruck. Bei 8 bar ist R32 in der Flüssigphase, weil der Siedepunkt bei 1013 mbar −51,7 °C ist. Bei 8 bar ist der Druck so hoch, dass die Temperatur 3,3 °C beträgt. Achte darauf, dass der Druck nicht zu hoch wird, um Sicherheitsrisiken zu vermeiden.

### Muss eine Anlage mit 5 kg R454C geprüft werden?

44 s.

**Geprüft:** 5 kg R454C: 0,73 t CO₂-Äquivalent, davon 3,93 kg HFO. Dichtheitskontrolle alle 12 Monate (lösbare Verbindungen, ohne Leckage-Erkennungssystem).

> Du musst prüfen, weil 5 kg R454C 3,93 kg HFO entsprechen, was über 1 kg liegt. Die Prüfung ist alle 12 Monate fällig. Achte auf lösbare Verbindungen und keine Leckage. Die Prüfung umfasst Dichtheit, Saug- und Hochdruck sowie Temperatur.

### Was ist Überhitzung?

30 s.

**Geprüft:** **Überhitzung** / Im Verdampfer kocht das Kältemittel. Wenn der letzte Tropfen verdampft ist, wird das Gas noch etwas wärmer. Diese Erwärmung nennt man Überhitzung. Sie ist dein Sicherheitsabstand: Solange das Gas überhitzt ist, kommt keine Flüssigkeit im Verdichter an. Du misst die Rohrtemperatur am Verdampferausgang und ziehst den Taupunkt zum Saugdruck ab.

> Du fragst, warum das Kältemittel im Verdampfer noch warm wird, nachdem es verdampft ist. Das ist die Überhitzung. Sie sorgt dafür, dass kein Flüssigkältemittel in den Verdichter gelangt. Du musst die Temperatur am Verdampferausgang messen und den Taupunkt vom Saugdruck abziehen. Merke: Überhitzung schützt den Verdichter vor Schaden.

### Was ist Unterkühlung?

18 s.

**Geprüft:** **Unterkühlung** / Am Ende des Verflüssigers ist das Kältemittel flüssig. Kühlt es danach noch weiter ab, heißt das Unterkühlung. Sie sorgt dafür, dass in der Leitung zum Expansionsventil keine Gasblasen entstehen. Du ziehst die gemessene Rohrtemperatur vom Siedepunkt zum Hochdruck ab.

> Du fragst, warum das Kältemittel nach dem Verflüssiger noch kühler wird. Das nennt sich Unterkühlung. Es verhindert, dass Gasblasen in der Leitung entstehen. Du rechnest die Temperaturunterschiede aus. Merke: Unterkühlung sorgt für saubere Flüssigkeit im System.

### Wie viel Strom spart 1 K weniger Verflüssigungstemperatur?

25 s.

**Geprüft:** **Rechner Was bringt 1 K?** / Stromersparnis durch andere Drücke. / Formel: Ersparnis = 1 − COP alt / COP neu

> Du sparst etwa 2 bis 3 % Strom, wenn die Verflüssigungstemperatur um 1 K sinkt.  
> Das liegt an der COP-Formel im Rechner.  
> Achte darauf, dass die Temperaturangaben korrekt sind.  
> Der Rechner zeigt das für dein Kältemittel an.  
> Nur die Temperaturunterschiede beeinflussen den Stromverbrauch.

### Verdichter brummt und geht wieder aus. Einphasig.

27 s.

**Geprüft:** **Verdichter läuft nicht an** / Mögliche Ursachen: Keine Anforderung; Motorschutz hat ausgelöst; Strömungswächter oder Öldruckschalter; Schütz oder Steuerspannung; Phasenausfall; Wicklung offen oder innerer Schutz noch heiß und weitere. / **Was passiert bei Anforderung?**

> Du prüfst, ob der Verdichter bei Anforderung anspringt. Wenn er brummt und dann ausfällt, könnte der Motorschutz ausgelöst haben oder der Strom nicht ausreicht. Achte darauf, ob der Strom aus der falschen Phase kommt oder der Motor noch heiß ist. Prüfe zuerst die Steuerspannung und den Schütz.

### Darf ich R404A noch nachfüllen?

52 s.

**Geprüft:** R404A (GWP 3.922) in Kälteanlagen: Nachfüllen mit Neuware verboten seit 1. Januar 2025. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2030. / R404A in Klimaanlagen und Wärmepumpen: Nachfüllen mit Neuware verboten seit 1. Januar 2026. Gekennzeichnete aufgearbeitete oder selbst zurückgewonnene recycelte Ware bis 1. Januar 2032.

> Du darfst R404A nachfüllen, aber nur mit recyceltem oder aufgearbeitetem Kältemittel. Neuware ist ab 1. Januar 2025 (Kälteanlagen) und 2026 (Klima/Wärmepumpen) verboten. Achte darauf, dass das recycelte Kältemittel gekennzeichnet ist und bis 2030 bzw. 2032 verwendet wird. Füll immer im Vakuum und kontrolliere die Dichtheit.

### Wie prüfe ich ein 4-Wege-Ventil?

35 s.

**Geprüft:** **4-Wege-Umschaltventil** / Vertauscht die Rollen von Verdampfer und Verflüssiger zum Heizen, Kühlen und Abtauen. Ein kleines Pilotventil verschiebt den Kolben mit Hilfe der Druckdifferenz. / **Typische Fehler** / - Hängt in Mittelstellung: innerer Kurzschluss / - Spule defekt / - Zu wenig Druckdifferenz zum Umschalten / **Prüfen** / - Saugrohr vor und hinter dem Ventil: mehrere Kelvin Erwärmung sprechen für Undichtheit / - Spulenspannung in beiden Betriebsarten

> Du prüfst das 4-Wege-Ventil, indem du die Spulenspannung in beiden Betriebsarten misst. Achte darauf, dass die Spannung ankommt. Mess die Temperatur an den vier Anschlüssen, um zu sehen, ob das Ventil richtig umschaltet. Schau auch, ob das Saugrohr vor und hinter dem Ventil richtig warm ist. Prüfe, ob die Druckdifferenz ausreicht, damit das Ventil wechselt.

### Wie lange muss ich Vakuum ziehen?

24 s.

**Geprüft:** **Rechner Vakuum und Restfeuchte** / Siedet das Wasser schon? Standprobe auswerten. / Formel: Siedetemperatur aus dem Sättigungsdruck des Wassers

> Du musst Vakuum ziehen, bis Wasser bei Raumtemperatur kocht. Das merkst du, wenn der Druck nicht mehr sinkt. Achte darauf, dass der Druck stabil bleibt, damit keine Luft mehr in der Anlage ist.  
> Merksatz: Vakuum ziehen, bis Wasser kocht – dann ist die Anlage leer.

qwen3:8b: 12 von 12 Erklärungen ohne Widerspruch, bei 0 wurden Sätze ohne Beleg ausgeblendet, 33 s je Erklärung