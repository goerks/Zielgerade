import DurchstichKern
import SwiftUI

/// Minimale App für iPhone, iPad und Mac. Wird im Container nur erzeugt, gebaut erst auf macOS (CI).
@main
struct DurchstichApp: App {
    @State private var liste = Liste()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                List(liste.eintraege, id: \.titel) { Text($0.titel) }
                    .navigationTitle("Durchstich")
                    .toolbar {
                        Button("Hinzufügen") { liste.hinzufuegen(Eintrag(titel: "Eintrag \(liste.eintraege.count + 1)")) }
                    }
            }
        }
    }
}
