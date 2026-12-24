# KälteFuchs

**Dein digitaler Fachkollege für Kälte und Klima.** Native iPhone-App für Azubis, Gesellen, Kundendienst, Meister und Planer.

> Entwicklungsstand 0.5, noch nicht im App Store. Die App unterstützt Fachkräfte. Sie ersetzt keine Sachkunde, keine Gefährdungsbeurteilung und keine Herstellerunterlage.

<p>
  <img src="docs/messen.webp" width="180" alt="Startseite mit Saug- und Druckseite, Überhitzung und Unterkühlung">
  <img src="docs/auswertung.webp" width="180" alt="Auswertung mit nächster Messung und Vermutungen">
  <img src="docs/stoerung.webp" width="180" alt="Ergebnis einer Störungssuche">
  <img src="docs/magnetfeld.webp" width="180" alt="Magnetfeldtester">
</p>

## Was sie kann

| Bereich | Inhalt |
|---|---|
| **Messen** | Monteurhilfe für 112 Kältemittel, auch alte und seltene: Drücke antippen, ziehen, ansagen oder aus testo Smart übernehmen (digitale Monteurhilfen wie testo 570s), Überhitzung und Unterkühlung sofort. „Auswerten“ vergleicht mit typischen Fehlerbildern und nennt die nächste sinnvolle Messung. |
| **Störung** | Zwölf geführte Störungssuchen, auch für Regler und Abtauung, Fehlercodes mit Originalquelle und nächstem Prüfschritt (Carel ir33+, MPXPRO und easy, Dixell XR, Danfoss EKC 202, Daikin Altherma), eigene Codes, Fremdgastest, Notfall und Erste Hilfe |
| **Werkzeug** | 18 Rechner, Magnetfeldtester für Magnetventile und Motoren, log-p-h-Diagramm, Einheiten, Bauteile, 25 Themen in drei Stufen, Vorschriften, Prüfungsfragen, Rechentrainer, Störungssimulator |
| **Anlagen** | Historie, QR-Code, Fristen nach F-Gase-Verordnung, Checklisten, Druck- und Vakuumprobe, Arbeitsbericht als PDF mit Unterschrift |
| **Fuchs** | Frage tippen, ansagen oder über Siri stellen: Die Antwort kommt aus Rechenkern und Nachschlagewerk. Typenschild, Reglermeldung und Schaltplan per Foto. Antworten lassen sich vorlesen. |

Messen, Diagnose, Nachschlagen, Lernen und Berichte laufen ohne Netz und ohne Konto. Daten bleiben auf dem Gerät.

## Woher die Antworten kommen

1. **Rechenkern:** Zahlen stammen aus geprüften Funktionen und Stoffdatentabellen, nie aus einem Sprachmodell.
2. **Nachschlagewerk:** Der Fuchs setzt seine Antwort aus geprüften Einträgen zusammen. Fehlt ein Beleg, sagt er das. Unbekannte Fehlercodes und Drehmomente rät er nicht.
3. **Sprachmodell, nur als Helfer:** Es wählt bei unklarer Frage den passenden Eintrag aus und kann die Antwort auf Wunsch erklären. Sätze mit unbelegten Zahlen oder Codes blendet die App aus. Möglich sind Apples Modell auf dem Gerät oder ein eigener Dienst mit OpenAI-kompatibler Schnittstelle. Versteht das Modell Bilder, bekommt es das Foto mit. Starke Modelle können auf Wunsch bei jeder Frage mitantworten, getrennt von der geprüften Antwort.

Schutzeinrichtungen überbrücken und Kältemittel ablassen lehnt der Fuchs ab und zeigt den sicheren Weg. Fragen, die nach einem Unfall klingen, beantwortet er zuerst mit dem Notruf und den Sofortmaßnahmen.

## Aufbau

```
kern/     Rechenkern, Diagnose, Wissen, Fuchs, Bericht (JavaScript ohne Oberfläche und ohne Netz)
kern/tests/   Tests, Fragenkatalog, Prüfstand für Sprachmodelle
ios/      SwiftUI-App, ruft den Kern über JavaScriptCore auf
web/      Vorschau im Browser, braucht die Dateien aus kern/ daneben
daten/    Erzeugung und Prüfung der Stoffdaten
```

Der Kern ist die gemeinsame Grundlage. Eine Android-App braucht nur eine eigene Oberfläche und dieselbe JSON-Schnittstelle (`kern/bruecke.js`).

## Bauen und testen

```sh
node --test kern/tests/*.test.js          # Kern, ohne weitere Pakete
open ios/KaelteFuchs.xcodeproj            # Xcode 27, iOS 26 oder neuer
node kern/tests/ki.mjs http://localhost:11434/v1 granite4:3b   # kleines Sprachmodell prüfen, zum Beispiel mit Ollama
KI_SCHLUESSEL=… node kern/tests/vergleich.mjs https://api.anbieter.de/v1 modell bericht.md   # starkes Modell: Fachwissen, Bilder, Erklärungen
```

Den Vergleich starker Modelle startet auch der Ablauf „KI-Vergleich“ unter „Actions“, sobald der Schlüssel des Anbieters als Geheimnis eingetragen ist.

GitHub Actions baut die App bei jeder Änderung und bedient sie im Simulator so, wie Azubi, Geselle und Meister es tun.

## Aufs iPhone

**Mit Mac:** `ios/KaelteFuchs.xcodeproj` in Xcode 27 öffnen, unter „Signing & Capabilities“ das eigene Team eintragen, iPhone anschließen, starten. Mit einem kostenlosen Apple-Konto läuft die App sieben Tage und muss dann neu aufgespielt werden.

**Ohne Mac, mit eigenem Zertifikat:** Der Ablauf „iOS-App“ legt bei jeder Änderung die Datei `KaelteFuchs.ipa` im Branch `ci-Geraet` ab. Sie ist nicht signiert. Wer ein Entwicklerzertifikat mit passendem Profil hat, signiert und installiert sie auf dem iPhone selbst, zum Beispiel mit der App Feather. Nötig ist iOS 26 oder neuer. Ohne gültiges Zertifikat startet die App nicht mehr, deshalb vorher in den Einstellungen unter „Deine Daten“ eine Sicherung erstellen.

**Ohne Mac, über TestFlight:** Dafür ist ein kostenpflichtiges Apple-Entwicklerkonto nötig.

1. Im Entwicklerkonto unter „Identifiers“ die Kennung `de.kaeltefuchs.app` anlegen, danach in App Store Connect die App dazu.
2. In App Store Connect unter „Benutzer und Zugriff“ einen API-Schlüssel mit der Rolle „Admin“ erzeugen.
3. Hier im Repository unter „Settings“, „Secrets and variables“, „Actions“ vier Geheimnisse eintragen: `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID` und `ASC_KEY` (Inhalt der .p8-Datei).
4. Unter „Actions“ den Ablauf „TestFlight“ von Hand starten. Er baut, signiert und lädt hoch.

Der Bau für echte Geräte wird bei jeder Änderung geprüft. Signieren und Hochladen sind vorbereitet, aber noch nicht gelaufen, weil dafür ein Entwicklerkonto nötig ist.

## Quellen und Rechte

Stoffdaten: berechnet mit CoolProp, abgeglichen mit Angaben von Bitzer, Honeywell und Arkema. Zusammensetzung und Sicherheitsgruppen nach ASHRAE 34. Wie die Tabellen entstehen, steht in [daten](daten/README.md). Rechtsstand: Dezember 2026, Quellen stehen am jeweiligen Eintrag. Lizenzen und Rechte: [LIZENZEN.md](LIZENZEN.md).
