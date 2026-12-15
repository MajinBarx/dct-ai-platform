# Entwurf und offene Punkte

[English](../design.md) · **Deutsch** · [Français](../fr/design.md) · [Español](../es/design.md) · [简体中文](../zh-CN/design.md) · [日本語](../ja/design.md) · [한국어](../ko/design.md) · [Svenska](../sv/design.md) · [Suomi](../fi/design.md) · [Deutsch (Schweiz)](../de-CH/design.md) · [Afrikaans](../af/design.md)

AI Platform Control ist eine experimentelle Mod für DataCenter Tycoon von JCoNet LTD. AI Platform ist ein eigener vierter Rack-Modus neben Projects, Mining und Cloud. Ein zugewiesenes Rack liefert seine gesamte Produktion an die Plattform; die Firma erhält davon nichts. Nicht zugewiesene Racks behalten ihr normales Verhalten. Es gibt weder eine prozentuale Aufteilung noch eine Reserve.

Nur betriebsbereite, zugewiesene Racks bestimmen die Kapazität. Derzeit begrenzt das Spiel die Nachfrage auf diese Kapazität. Überschüssige Racks laufen weiter; ungenutzte Token werden weder gespeichert noch gutgeschrieben. Das Ziel bleibt: Nachfrage darf über die Kapazität wachsen, die Seite zeigt den Fehlbetrag und fordert weitere Racks an, und nicht benötigte Racks bleiben zugewiesen, erzeugen im Leerlauf aber keine Token.

[English · Design](../design.md)
