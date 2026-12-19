# Forever Stock 0.2.1
WoW Forever, Interface 16001.

Installation:
- Ordner ForeverStock nach _forever_/Interface/AddOns kopieren.
- Auctionator und AltsForever müssen aktiviert sein.
- Spiel starten oder /reload, dann /fs oder /foreverstock eingeben.

Materialien, Kategorien und Charaktere; Spaltenköpfe sortieren die Liste.
Auf eine Kategorie/einen Charakter klicken, um die Materialansicht zu filtern.
Inventar und Bank werden aus Alts Forever gelesen, ohne dessen Daten zu verändern.
Nur erreichbare, nicht ausgeblendete Charaktere und deren Taschen/Banken.
Unbekannte Bankstände: betreffenden Charakter einloggen und Bank öffnen.
Preise stammen aus dem letzten Auctionator-Scan. Kein Preis = kein berechneter Wert.
Materialauswahl: Handelswaren, Edelsteine und Essen/Trinken. Unbekannte
Artikel erscheinen bis zur Klassifizierung gesondert. Bekannterweise beim
Aufheben gebundene Artikel werden ausgeschlossen; tatsächlich gebundene
BoE-Instanzen können mit aggregierten Beständen nicht unterschieden werden.
Bankstand und Marktpreis können veraltet sein. Keine Verkäufe, keine Gebührenberechnung.
Alts Forever API v2 liefert keine Aufzählung aller Item-IDs; daher liest das
Addon die Item-ID-Schlüssel der Datenstruktur v2 und ruft die öffentliche
CountOn-API für die Mengen auf.

Erste Testversion: noch nicht live im Spiel verifiziert.

Bargold: gespeichertes Charaktergeld aus Alts Forever, für den aktiven Charakter live. Erfasstes Gesamtvermögen = Bargold + bekannter Materialmarktwert. Kategoriefilter ändern das Gesamtvermögen nicht, Charakterfilter schon. Unbekannte Goldbestände werden separat ausgewiesen.

Materialsuche: im Suchfeld einen Namen (auch Teilwort) oder eine vollständige Item-ID eingeben. Die Liste filtert sofort; X löscht die Suche. Kategorie- und Charakterfilter werden berücksichtigt. Vermögenskennzahlen bleiben von der Textsuche unabhängig.
