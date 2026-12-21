# ADR-0009: Navigation und Bearbeiten je Gerät

- **Status:** Entwurf · vorgeschlagen (fachlich freigegeben mit Variante C, Q-INT-01-77; technische Einzelheiten sind ein Vorschlag des Agenten in der Rolle Architekt)
- **Datum:** 2026-12-20
- **Rolle:** Architekt (Agent)
- **Quellen:** Q-INT-01-73 bis Q-INT-01-75, Q-INT-01-77, NFA-BEN-05 bis NFA-BEN-07, UC-04, UC-08, UC-13, UC-14

## Kontext

Bis Inkrement 2 sah die App auf allen Geräten gleich aus: eine Liste der Vorhaben, darin ein Vorhaben, Erfassen in Blättern. Auf iPad und Mac blieb Platz ungenutzt, und man musste zurück, um das Vorhaben zu wechseln. Bearbeiten gab es nicht. Der Auftraggeber hat im [Prototyp](../../50-prototyp/inkrement-3.html) Variante C gewählt: schnelles Bearbeiten in der Zeile, alle Angaben in einem Inspektor.

## Entscheid (Vorschlag)

1. **Gerüst:** SwiftUI `NavigationSplitView` mit zwei Spalten: Seitenleiste mit allen Vorhaben (Abschnitte *laufend*, *geplant*) und das gewählte Vorhaben. SwiftUI macht daraus auf dem iPhone von selbst einen Stapel (Liste → Vorhaben), auf iPad und Mac stehen die Spalten nebeneinander; im iPad-Hochformat lässt sich die Seitenleiste ein- und ausblenden (A-46).
2. **Inspektor:** SwiftUI `.inspector` (ab iOS 17 und macOS 14) zeigt die Angaben der gewählten Aufgabe oder des Termins, ohne Auswahl die Angaben des Vorhabens. Auf iPad und Mac ist er eine rechte Spalte, auf dem iPhone ein Blatt. Änderungen wirken sofort; eine leere oder ungültige Bezeichnung wird nicht übernommen.
3. **In der Zeile:** Bezeichnung als Textfeld (Eingabetaste oder Verlassen übernimmt, Esc verwirft), Kästchen zum Abhaken, Menüs für Fälligkeit und Priorität.
4. **Bedienung je Gerät** (A-47): Wischen und Kontextmenü (langes Drücken bzw. Rechtsklick) auf allen Geräten, `.swipeActions` auf iPhone und iPad; Kurzbefehle über `.keyboardShortcut` und die Menüleiste des Mac (gelten auf dem iPad mit Tastatur ebenso); Entfernen mit ⌫ über `onDeleteCommand` auf dem Mac. «Rückgängig» als Hinweis am unteren Rand, auf dem Mac zusätzlich ⌘Z.
5. **Zustand der Auswahl** (gewähltes Vorhaben, gewählte Aufgabe) liegt in der Oberfläche, nicht im Kern. Der Kern bleibt plattformunabhängig und unter Linux testbar.

## Folgen

- Weniger eigener Code für die Gerätevarianten, weil SwiftUI die Spalten je nach Grösse anordnet.
- Die UI-Tests laufen zusätzlich auf einem iPad-Simulator, weil sich die Darstellung dort unterscheidet.
- Sammelansichten über alle Vorhaben (Paket «Überblick») lassen sich später als weitere Einträge der Seitenleiste ergänzen.
