import SwiftUI
import ZielgeradeKern

// Farbwelt «Alpenglühen» (vorläufiger Favorit des Auftraggebers, Q-INT-01-40).

extension Color {
    static let alpenAkzent = Color(red: 0xD9 / 255, green: 0x54 / 255, blue: 0x2B / 255)
    static let alpenOrange = Color(red: 0xF3 / 255, green: 0x9A / 255, blue: 0x4A / 255)
    static let alpenViolett = Color(red: 0x8E / 255, green: 0x3B / 255, blue: 0x8A / 255)
    /// Gedämpfter Ton für die Auswahl in der Seitenleiste auf dem Mac (Wunsch Auftraggeber 21.12.: Rot «abschwächen»);
    /// ruhiges Terrakotta, weisse Schrift bleibt lesbar.
    static let alpenAuswahl = Color(red: 0xA8 / 255, green: 0x6E / 255, blue: 0x5C / 255)
}

enum Alpenglühen {
    static let verlauf = LinearGradient(
        colors: [.alpenOrange, .alpenAkzent, .alpenViolett],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

/// Kleine Markierung, z. B. für Stand und Kritikalität.
struct Chip: View {
    let text: String
    var symbol: String?
    var farbe: Color = .secondary
    /// In einer gewählten Zeile (Mac: farbige Auswahl der Seitenleiste) wäre die eigene Farbe auf dem Akzent kaum lesbar;
    /// dort zeigt die Markierung Weiss auf leicht aufgehelltem Grund, wie die Texte der Zeile.
    @Environment(\.backgroundProminence) private var prominenz

    var body: some View {
        let hervorgehoben = prominenz == .increased
        HStack(spacing: 4) {
            if let symbol { Image(systemName: symbol).imageScale(.small) }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .foregroundStyle(hervorgehoben ? AnyShapeStyle(.white) : AnyShapeStyle(farbe))
        .background(hervorgehoben ? Color.white.opacity(0.22) : farbe.opacity(0.14), in: Capsule())
    }
}

extension Stand {
    var anzeige: String {
        switch self {
        case .geplant: "geplant"
        case .laufend: "laufend"
        case .abgeschlossen: "abgeschlossen"
        }
    }

    var farbe: Color {
        switch self {
        case .geplant: .alpenViolett
        case .laufend: .green
        case .abgeschlossen: .secondary
        }
    }

    var chip: Chip { Chip(text: anzeige, symbol: self == .laufend ? "play.fill" : nil, farbe: farbe) }
}

extension Kritikalitaet {
    var anzeige: String {
        switch self {
        case .hoch: "hoch"
        case .mittel: "mittel"
        case .tief: "tief"
        }
    }

    var symbol: String {
        switch self {
        case .hoch: "chevron.up.2"
        case .mittel: "equal"
        case .tief: "chevron.down"
        }
    }

    var chip: Chip {
        Chip(text: anzeige, symbol: symbol, farbe: self == .hoch ? .alpenAkzent : .secondary)
    }
}

extension Prioritaet {
    var anzeige: String {
        switch self {
        case .keine: "keine"
        case .tief: "tief"
        case .mittel: "mittel"
        case .hoch: "hoch"
        }
    }

    /// Wie in Apple Erinnerungen: «!», «!!», «!!!» (A-32).
    var zeichen: String? {
        switch self {
        case .keine: nil
        case .tief: "!"
        case .mittel: "!!"
        case .hoch: "!!!"
        }
    }
}

extension Kalendertag {
    var anzeige: String {
        datum().formatted(.dateTime.day().month(.abbreviated).year().locale(Locale(identifier: "de_CH")))
    }
}

extension Vorhaben {
    /// z. B. «ab 5. Jan. 2027 · bis 30. Sept. 2027».
    var zeitraum: String? {
        let teile = [startdatum.map { "ab \($0.anzeige)" }, geplantesEnde.map { "bis \($0.anzeige)" }].compactMap { $0 }
        return teile.isEmpty ? nil : teile.joined(separator: " · ")
    }
}

extension View {
    /// Blätter auf dem Mac in sinnvoller Grösse, auf dem iPhone mit kompaktem Titel.
    /// Blätter (Sheets) bekommen Bestand und Sprache ausdrücklich mit. Ältere macOS-Versionen geben die
    /// Umgebung nicht in jedem Fall an Blätter weiter; fehlt der Bestand, beendet SwiftUI die App.
    func blattUmgebung(_ bestand: Bestand) -> some View {
        self
            .environment(bestand)
            .environment(\.locale, Locale(identifier: "de_CH"))
    }

    func blattGestaltung() -> some View {
        #if os(macOS)
        return self.frame(minWidth: 460, minHeight: 520).formStyle(.grouped)
        #else
        return self.navigationBarTitleDisplayMode(.inline)
        #endif
    }
}
