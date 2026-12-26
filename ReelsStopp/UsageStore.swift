import Foundation

/// Räknar dagens tid på Reels och Shorts. Gränsen är gemensam för båda.
@MainActor
final class UsageStore: ObservableObject {
    private static let maxStep: Double = 2

    @Published var limitMinutes: Int {
        didSet { defaults.set(limitMinutes, forKey: "limitMinutes") }
    }
    @Published private(set) var seconds: Double

    private var day: String
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        limitMinutes = defaults.object(forKey: "limitMinutes") as? Int ?? 15
        seconds = defaults.double(forKey: "seconds")
        day = defaults.string(forKey: "day") ?? ""
        resetIfNewDay()
    }

    var secondsLeft: Double { max(0, Double(limitMinutes) * 60 - seconds) }

    /// Anropas varje sekund från webbvyn. Svarar om tiden är slut.
    func tick(watching: Bool, elapsed: Double) -> Bool {
        resetIfNewDay()
        if watching && secondsLeft > 0 {
            // Långa hopp, som när telefonen varit låst, räknas inte som tittartid.
            seconds += min(max(elapsed, 0), Self.maxStep)
            defaults.set(seconds, forKey: "seconds")
        }
        return secondsLeft == 0
    }

    func resetIfNewDay() {
        let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: Date())
        let today = "\(parts.year!)-\(parts.month!)-\(parts.day!)"
        guard day != today else { return }
        day = today
        seconds = 0
        defaults.set(today, forKey: "day")
        defaults.set(0.0, forKey: "seconds")
    }
}
