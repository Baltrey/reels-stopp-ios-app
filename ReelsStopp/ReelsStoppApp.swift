import SwiftUI

@main
struct ReelsStoppApp: App {
    @StateObject private var usage = UsageStore()

    var body: some Scene {
        WindowGroup {
            TabView {
                SiteView(url: URL(string: "https://www.instagram.com/")!, usage: usage)
                    .tabItem { Label("Instagram", systemImage: "camera") }
                SiteView(url: URL(string: "https://m.youtube.com/")!, usage: usage)
                    .tabItem { Label("YouTube", systemImage: "play.rectangle") }
                SettingsView(usage: usage)
                    .tabItem { Label("Tidsgräns", systemImage: "timer") }
            }
        }
    }
}
