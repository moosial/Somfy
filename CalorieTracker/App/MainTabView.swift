import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .dashboard
    @State private var showSpeechSheet = false

    enum Tab: Int {
        case dashboard, diary, speech, progress, profile
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem { Label("Today", systemImage: "house.fill") }
                .tag(Tab.dashboard)

            FoodDiaryView()
                .tabItem { Label("Diary", systemImage: "fork.knife") }
                .tag(Tab.diary)

            // Placeholder tab — tap triggers sheet
            Color.clear
                .tabItem { Label("Voice", systemImage: "mic.circle.fill") }
                .tag(Tab.speech)

            ProgressView()
                .tabItem { Label("Progress", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(Tab.progress)

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.2.fill") }
                .tag(Tab.profile)
        }
        .tint(.accentColor)
        .onChange(of: selectedTab) { _, newTab in
            if newTab == .speech {
                showSpeechSheet = true
                selectedTab = .dashboard
            }
        }
        .sheet(isPresented: $showSpeechSheet) {
            SpeechInputView()
        }
    }
}
