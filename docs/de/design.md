# Was AI Platform Control leisten soll

[English](../design.md) · **Deutsch** · [Français](../fr/design.md) · [Español](../es/design.md)

AI Platform soll neben Mining, Projects und Cloud ein eigenständiger vierter Betriebsmodus werden. Das Spiel soll ein zugewiesenes Rack tatsächlich für die Plattform einsetzen, statt es lediglich als unbeschäftigtes Projects-Rack anders zu beschriften. Eine Plattform soll nur zugewiesene Produktion verwenden. Die Wahl des Modells soll sich auf die Anfrageverarbeitung auswirken.

## Zuweisung von Betriebsmodi

- Biete sowohl am Rack als auch für Gruppen unter Agent Ops > Compute eine gemeinsame Auswahl für alle vier Betriebsmodi an. Kein Rack soll zugleich einem anderen Modus zugewiesen erscheinen. Löse Konflikte mit laufenden Standardaufträgen und zeige ausstehende Wechsel an, statt eine Zuweisung vorzeitig als abgeschlossen zu melden.
- Spieler wählen ein trainiertes Modell und den Anteil der zugewiesenen Produktion für die Plattform. Zeige zugewiesene Racks, Anteil, Reserve, Ausgaben und tatsächliche Anfrageleistung.
- Behält man einen Spielstand bei einem Modellwechsel oder erneuten Laden bei, sollen Zuweisungen bestehen bleiben und andere Racks unverändert sein. Der experimentelle Build stellt AI Platform als Mod-Option dar, die auf angehefteten, unbeschäftigten Projects-Racks mit sichtbaren Namensmarkierungen beruht. Das ist nicht der fertige vierte Betriebsmodus.

## Kapazität, Nachfrage und Leerlauf

- Nur geeignete, betriebsbereite Racks, die AI Platform zugewiesen sind, tragen zur Kapazität bei. Ein Rack hinzuzufügen oder zu entfernen ändert die Kapazitätsgrenze, nicht die Kundennachfrage. Das gewählte Modell und die verfügbare Hardware sollen bestimmen, wie viele Anfragen die Racks verarbeiten können.
- Die Kundennachfrage soll wie im normalen Spiel wachsen können, auch über die Kapazitätsgrenze hinaus. Zeige Nachfrage, verfügbare Kapazität und tatsächlich bearbeitete Anfragen getrennt an. Wenn die Nachfrage die Kapazität übersteigt, zeige den Engpass und fordere den Spieler auf, weitere Racks zuzuweisen. Begrenze die angezeigte Nachfrage nicht künstlich und nutze keine Kapazität nicht zugewiesener Racks.
- Nutze nur so viel der zugewiesenen Kapazität, wie die aktuelle Nachfrage erfordert. Nicht benötigte Racks bleiben zugewiesen, gehen aber in den Leerlauf und erzeugen keine Token. Ohne Nachfrage bleiben alle zugewiesenen Racks im Leerlauf. Steigt die Nachfrage, nehmen verfügbare Racks die Arbeit wieder auf. Wende den eingestellten Anteil nur auf tatsächlich erzeugte, berechtigte Token an, nie auf Leerlauf oder theoretische Kapazität. Ungenutzte Kapazität erzeugt keinen Überschuss, der verfällt, gespeichert oder der Firma gutgeschrieben wird.

## Token-Regeln

Nur die Produktion zugewiesener Racks wird nach dem eingestellten Anteil aufgeteilt. Bei 0 % geht alles an die Firma, bei 100 % die gesamte berechtigte Produktion an die Plattform. Den restlichen Anteil erhält die Firma genau einmal. Produktion nicht zugewiesener Racks, Boni und Rückerstattungen bleiben unverändert. Die Plattform gibt nur ihre eigene Reserve aus. Sobald das letzte zugewiesene Rack getrennt wird, muss der Zufluss aufhören. Eine vorhandene Reserve darf die Plattform weiter ausgeben.

## Modelle, Spielstände und die Systems-Seite

Ein Modellwechsel soll einen messbaren Unterschied bei der Anfrageverarbeitung verursachen, nicht nur den Namen oder die angezeigten Werte ändern. Verwende die Standardsimulation, wenn sie diesen Unterschied bereits abbildet. Vergleiche Modelle mit denselben Racks, demselben Produktionsanteil und vergleichbarer Nachfrage. Erfasse Ausgaben aus der Reserve getrennt von der Anfrageverarbeitung im Spiel.

Zuweisungen, Modellauswahl und Anteil sollen beim erneuten Laden erhalten bleiben. Für die Reserve braucht es klare Regeln zum Speichern und Kartenwechsel, damit keine Token unbemerkt verloren gehen oder doppelt verbucht werden. In 0.2.2 werden Reserve und Ausgabenzähler beim Neuladen oder Kartenwechsel zurückgesetzt.

AI Platform erhält eine eigene Seite unter Company > Systems. Fehlt im Startspielstand ein trainiertes Modell, eine Plattform oder ein geeignetes Rack, soll die Seite erklären, was fehlt und was der Spieler als Nächstes tun kann. Ist die Umleitung nicht verfügbar, zeige den Grund an, statt bei Loading hängen zu bleiben oder Warnungen zu wiederholen. Öffnen, Wechseln und Scrollen sollen auch in größeren Spielständen flüssig bleiben. Bei ausgeblendeter Seite soll es keine Hintergrundscans geben.
