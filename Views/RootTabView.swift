import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                FlatsView()
            }
            .tabItem {
                Label("Flats", systemImage: "house")
            }

            NavigationStack {
                HistoryView()
            }
            .tabItem {
                Label("History", systemImage: "clock.arrow.circlepath")
            }
        }
    }
}
