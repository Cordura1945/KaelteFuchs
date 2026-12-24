"""Stellt einen KI-Dienst mit OpenAI-kompatibler Schnittstelle nach. So prüfen die App-Tests Verbindung, Anzeige und Antwortprüfung ohne Modell und ohne Kosten.
Wie manche starken Modelle kommt er mit Temperatur und Längengrenze nicht zurecht: Er lehnt sie ab oder denkt nur und antwortet nicht. Jede Antwort enthält absichtlich eine Angabe ohne Beleg (99 bar)."""
import json, sys, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

class Dienst(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        self.send_response(200); self.end_headers(); self.wfile.write(b'bereit')
    def do_POST(self):
        j = json.loads(self.rfile.read(int(self.headers.get('Content-Length', 0))))
        inhalt = j['messages'][-1]['content']
        bild = isinstance(inhalt, list) and any(t.get('type') == 'image_url' and t['image_url']['url'].startswith('data:image/jpeg;base64,') for t in inhalt)
        text = inhalt if isinstance(inhalt, str) else inhalt[0]['text']
        begrenzt = 'temperature' in j or 'max_tokens' in j
        if begrenzt and bild:
            self.send_response(400); self.end_headers(); self.wfile.write(b'{"error":"unsupported parameter"}'); return
        if text.rstrip().endswith('NUMMERN'): a = '1'
        elif bild: a = 'Auf dem Foto steht ein Typenschild mit 0,76 kg R32. Der Betriebsdruck beträgt 99 bar. Vergleich die Angaben mit dem Original.'
        else: a = 'Zu wenig Kältemittel lässt den Verdampfer hungern. Der Betriebsdruck beträgt 99 bar. Sieh zuerst ins Schauglas.'
        self.send_response(200); self.send_header('Content-Type', 'text/event-stream'); self.end_headers()
        def sende(c): self.wfile.write(('data: ' + json.dumps({'choices': [{'delta': {'content': c}}]}) + '\n\n').encode()); self.wfile.flush(); time.sleep(0.05)
        # Mal als Text, mal in Teilen mit Gedanken davor: beides kommt bei echten Anbietern vor
        if bild or begrenzt: sende([{'type': 'thinking', 'thinking': [{'type': 'text', 'text': 'Das gehört nicht in die Antwort.'}]}])
        for w in [] if begrenzt else a.split(' '): sende([{'type': 'text', 'text': w + ' '}] if bild else w + ' ')
        self.wfile.write(b'data: [DONE]\n\n')

if __name__ == '__main__': ThreadingHTTPServer(('127.0.0.1', int(sys.argv[1]) if len(sys.argv) > 1 else 11434), Dienst).serve_forever()
