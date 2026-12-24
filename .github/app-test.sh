#!/bin/bash
# Baut die App für den Simulator („bauen“) und bedient sie dort („testen“). Aufgerufen aus ios.yml und ios26.yml.
# Umgebung: XC Xcode-Fassung oder leer, OSV iOS-Fassung, SCHALTER zusätzliche Baueinstellung, TEILE „Name:Tests:Gerät“ mit | getrennt, T Zugang zum Ablegen der Ergebnisse
set -e
cd "$GITHUB_WORKSPACE"
if [ "$1" = bauen ]; then
  if [ -n "$XC" ]; then sudo xcode-select -s "/Applications/Xcode_$XC.app"; fi; xcodebuild -version
  mehr=(); if [ -n "$SCHALTER" ]; then mehr=("$SCHALTER"); fi
  xcodebuild build-for-testing "${mehr[@]}" -project ios/KaelteFuchs.xcodeproj -scheme KaelteFuchs -destination "platform=iOS Simulator,name=iPhone 17,OS=$OSV" -derivedDataPath "$RUNNER_TEMP/dd" > "$RUNNER_TEMP/bau.log" 2>&1 || { echo FEHLER > "$RUNNER_TEMP/bau.kaputt"; grep -E "error:|ld: |BUILD FAILED" "$RUNNER_TEMP/bau.log" | sort -u | head -60; }
  # Kennt das System die Siri-Befehle?
  M=$(find "$RUNNER_TEMP/dd/Build/Products" -path "*KaelteFuchs.app/Metadata.appintents/extract.actionsdata" | head -1); if [ -n "$M" ]; then echo "warning: KF Siri: $(python3 -c "import json,sys;d=json.load(open(sys.argv[1]));print(list(d.get('actions',{}).keys()),[p.get('key') for s in d.get('autoShortcuts',[]) for p in s.get('phraseTemplates',[])])" "$M" 2>&1 | tail -1)" >> "$RUNNER_TEMP/bau.log"; else echo "warning: KF Siri: keine Befehle im Paket" >> "$RUNNER_TEMP/bau.log"; fi
else
  cd "$GITHUB_WORKSPACE"; schlecht=0
  # Kennung eines Simulators mit der gewünschten iOS-Fassung, für „iPad“ ein passendes Modell
  kennung() { xcrun simctl list devices available -j | python3 -c "import json,sys;w=sys.argv[1];o=sys.argv[2].replace('.','-');l=[(x['name'],x['udid']) for k,v in json.load(sys.stdin)['devices'].items() if o in k for x in v];p=[u for n,u in l if n==w] or [u for n,u in l if n.startswith(w) and ('A16' in n or 'Air 11' in n)] or [u for n,u in l if n.startswith(w)];print(p[0] if p else '')" "$1" "$OSV"; }
  while IFS=: read -r teil tests geraet; do
    erg="$RUNNER_TEMP/erg-$teil"; mkdir -p "$erg"; stand=success
    grep -hE "error:|ld: |FAILED|SUCCEEDED" "$RUNNER_TEMP/bau.log" | sort -u | head -200 > "$erg/bau.txt" || true
    grep -hE "warning:" "$RUNNER_TEMP/bau.log" | sort -u | head -80 > "$erg/warnungen.txt" || true
    if [ -f "$RUNNER_TEMP/bau.kaputt" ]; then stand=failure; else
      # Der Cloud-Mac ist langsam: erst den Simulator ganz hochfahren. Startet kein einziger Test, liegt es am Simulator, dann noch einmal.
      id=$(kennung "$geraet"); echo "$teil auf $geraet ($id)"; wdh="-retry-tests-on-failure -test-iterations 2"
      for versuch in 1 2 3; do
        stand=success; rm -rf "$RUNNER_TEMP/$teil.xcresult"; 
        (xcrun simctl bootstatus "$id" -b > /dev/null 2>&1 < /dev/null & p=$!; for i in $(seq 36); do kill -0 $p 2> /dev/null || break; sleep 5; done; kill $p 2> /dev/null || true)
        xcodebuild test-without-building -project ios/KaelteFuchs.xcodeproj -scheme KaelteFuchs -destination "platform=iOS Simulator,id=$id" -derivedDataPath "$RUNNER_TEMP/dd" -resultBundlePath "$RUNNER_TEMP/$teil.xcresult" -only-testing:"$tests" $wdh > "$RUNNER_TEMP/$teil.log" 2>&1 < /dev/null || stand=failure
        if [ $stand = success ] || grep -q "Test Case '.*started" "$RUNNER_TEMP/$teil.log"; then break; fi
        echo "KF: $teil startete nicht, Versuch $versuch"; xcrun simctl shutdown all || true; sleep 5
      done
      grep -hE "error:|Test Case|FAILED|SUCCEEDED|KF:|Terminating|crash" "$RUNNER_TEMP/$teil.log" | tail -500 > "$erg/test.txt" || true
      if [ -d "$RUNNER_TEMP/$teil.xcresult" ]; then xcrun xcresulttool export attachments --path "$RUNNER_TEMP/$teil.xcresult" --output-path "$erg/bilder" > /dev/null || true; for f in "$erg"/bilder/*.png; do [ -f "$f" ] && sips -Z 1300 -s format jpeg -s formatOptions 82 "$f" --out "${f%.png}.jpg" > /dev/null && rm "$f"; done; fi
      # Bildschirmvideos fehlgeschlagener Tests sind für ein Repository zu groß
      find "$erg" -type f \( -name '*.mp4' -o -name '*.mov' -o -size +5M \) -delete 2> /dev/null || true
      [ "$teil" = KI ] && tail -60 "$RUNNER_TEMP/dienst.log" > "$erg/dienst.txt" 2> /dev/null || true
      xcrun simctl shutdown all || true
    fi
    [ $stand = success ] || { schlecht=1; echo "== $teil"; grep -hE "error:" "$erg/test.txt" "$erg/bau.txt" | sort -u | head -30; }
    echo "$GITHUB_SHA $teil $stand" > "$erg/STAND"
    (cd "$erg" && git init -q -b "ci-$teil" . && git add -A && git -c user.name=CI -c user.email=ci@kaeltefuchs.invalid commit -qm "Ergebnis $teil zu $GITHUB_SHA" && git push -qf "https://x-access-token:$T@github.com/$GITHUB_REPOSITORY" "ci-$teil")
  done <<< "$(echo "$TEILE" | tr '|' '\n')"
  exit $schlecht
fi
