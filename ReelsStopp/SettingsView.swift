import SwiftUI

struct SettingsView: View {
    @ObservedObject var usage: UsageStore

    private var status: String {
        let minutes = Int((usage.secondsLeft / 60).rounded(.up))
        return minutes > 0 ? "\(minutes) min kvar idag" : "Tiden är slut för idag"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(status)
                    Stepper("\(usage.limitMinutes) min per dag", value: $usage.limitMinutes, in: 0...240, step: 5)
                } footer: {
                    Text("Tiden räknas ihop för Reels och Shorts och nollställs vid midnatt.")
                }
            }
            .navigationTitle("Tidsgräns")
        }
        .onAppear { usage.resetIfNewDay() }
    }
}
