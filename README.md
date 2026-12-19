# Forever Stock

Warenwirtschaft und Vermögensübersicht für **World of Warcraft Forever**.

Forever Stock kombiniert die gespeicherten Charakterbestände von Alts Forever mit den zuletzt erfassten Auktionshauspreisen von Auctionator. So lässt sich erkennen, wie viel Gold in Materialien auf den Taschen und Banken gebunden ist.

## Download

[ForeverStock_0.2.1.zip](downloads/ForeverStock_0.2.1.zip) (Version 0.2.1)

## Funktionen

- Bargold, geschätzter Materialwert und erfasstes Gesamtvermögen
- Charakterübergreifende Taschen- und Bankbewertung
- Materialkategorien, Live-Suche nach Namen oder Item-ID und sortierbare Listen
- Stückpreise, Gesamtwerte, Preisalter und Bestandsverteilung im Tooltip
- Kennzeichnung fehlender Preise und nicht erfasster Bank- oder Goldbestände

## Voraussetzungen

- **WoW Forever**, Interface 16001
- **Auctionator** (getestete Schnittstelle: API v1, Version 360)
- **Alts Forever** (API v2, Version 1.19.1)

Beide Addons müssen aktiviert sein. Forever Stock liest vorhandene Bestands- und Preisdaten, ohne sie zu verändern.

## Installation

1. ZIP herunterladen und entpacken.
2. Den Ordner `ForeverStock` nach `World of Warcraft/_forever_/Interface/AddOns/` kopieren.
3. Im Spiel `/reload` ausführen und `/fs` oder `/foreverstock` eingeben.

Eine Aktualisierung erfolgt durch Überschreiben des Addon-Ordners mit der neuen Version.

## Hinweise

Die Preise sind die zuletzt von Auctionator erfassten Scanpreise; der Marktwert ist kein garantierter Verkaufserlös. Nicht bewertbare Materialien fließen nicht in die Wertberechnung ein. Fremdcharaktere und Banken verwenden den zuletzt erfassten Stand. Erfasst werden erreichbare, nicht ausgeblendete Charaktere sowie deren Taschen- und Bankmaterialien, nicht Postfach oder angelegte Ausrüstung. Die Materialauswahl umfasst Handelswaren, Edelsteine und Essen/Trinken. Die API von Alts Forever v2 wird um einen nur lesenden Zugriff auf Item-ID-Schlüssel und Goldstände der Datenstruktur v2 ergänzt.

[Versionshistorie](CHANGELOG.md)
