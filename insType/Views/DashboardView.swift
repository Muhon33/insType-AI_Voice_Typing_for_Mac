import SwiftUI

struct DashboardView: View {
    @ObservedObject var state: AppState
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
            List {
                NavigationLink(destination: DashboardMain()) {
                    Label("insType Dashboard", systemImage: "square.grid.2x2")
                }
                NavigationLink(destination: Text("Customize")) {
                    Label("Customize", systemImage: "slider.horizontal.3")
                }
                NavigationLink(destination: SettingsView(state: state)) {
                    Label("Settings", systemImage: "gear")
                }
            }
            .listStyle(.sidebar)
        } detail: {
            DashboardMain()
        }
        .frame(minWidth: 700, minHeight: 450)
    }
}

struct DashboardMain: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Good afternoon, User")
                .font(.system(size: 28, weight: .bold))
            
            HStack(spacing: 20) {
                StatCard(title: "Total Sessions", value: "5", icon: "mic")
                StatCard(title: "Total Words", value: "42", icon: "text.alignleft")
                StatCard(title: "Time Saved", value: "1m", icon: "clock")
            }
            
            Spacer()
        }
        .padding(40)
        .background(Color(NSColor.windowBackgroundColor))
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading) {
            Image(systemName: icon).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.title.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .padding()
        .frame(width: 160, height: 100)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}
