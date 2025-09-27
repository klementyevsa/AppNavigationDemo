import SwiftUI
import FlowStacks

// MARK: - Screen model

public enum Screen: Hashable {
    case item(Int)
    case profile(String)
    case settings
    case home
}

extension Notification.Name {
  static let fs_listMenuDeepLink = Notification.Name("fs_listMenuDeepLink")
  static let fs_singleDeepLink   = Notification.Name("fs_singleDeepLink")
  static let fs_tabsDeepLink     = Notification.Name("fs_tabsDeepLink")
}


// MARK: - Coordinator

public struct FlowStacksSingleStackRootCoordinator: View {
  @State var routes: [Route<Screen>] = []
  
  @State private var pendingInitial: [Route<Screen>] = []
  @State private var didApplyInitial = false
  
  public init(initialRoutes: [Route<Screen>] = []) {
    _pendingInitial = State(initialValue: initialRoutes)
  }

  public var body: some View {
        FlowStack($routes, withNavigation: true) {
            HomeView(onReady: applyInitialOnce)
                // One destination handler for the enum; switch inside
                .flowDestination(for: Screen.self) { screen in
                    switch screen {
                    case .item(let id):
                        ItemView(id: id)
                    case .profile(let username):
                        ProfileView(username: username)
                    case .settings:
                        SettingsView()
                    case .home:
                      HomeView(onReady: applyInitialOnce)
                    }
                }
        }
    }
  
  private func applyInitialOnce() {
    guard !didApplyInitial && !pendingInitial.isEmpty else { return }
    didApplyInitial = true
    routes = pendingInitial
    pendingInitial = []
  }
}

// MARK: - Screens

struct HomeView: View {
    let onReady: () -> Void
    @EnvironmentObject private var nav: FlowNavigator<Screen>

    var body: some View {
        List {
            Section("Push") {
                Button("Open item 1") { nav.push(.item(1)) }
                Button("Open item 2") { nav.push(.item(2)) }
                Button("Open @jpm profile") { nav.push(.profile("jpm")) }
            }
            Section("Sheet / Cover") {
                Button("Open Settings (sheet)") { nav.presentSheet(.settings) }
                Button("Open Settings (cover)") { nav.presentCover(.settings) }
            }
        }
        .navigationTitle("")
        .onFirstDidAppear {
          onReady()
        }
    }
}

struct ItemView: View {
    @EnvironmentObject private var nav: FlowNavigator<Screen>
    let id: Int

    var body: some View {
        VStack(spacing: 16) {
            Text("Item #\(id)").font(.title)
            Button("Next item") { nav.push(.item(id + 1)) }
            Button("Go to Settings (sheet)") { nav.presentSheet(.settings) }
            Button("Back to root") { nav.goBackToRoot() }
        }
        .padding()
        .navigationTitle("Item #\(id)")
    }
}

struct ProfileView: View {
    @EnvironmentObject private var nav: FlowNavigator<Screen>
    let username: String

    var body: some View {
        VStack(spacing: 16) {
            Text("@\(username)").font(.title)
            Button("Open Settings") { nav.presentSheet(.settings) }
            Button("Back to Home") { nav.goBackToRoot() }
        }
        .padding()
        .navigationTitle("Profile")
    }
}

struct SettingsView: View {
    @EnvironmentObject private var nav: FlowNavigator<Screen>

    var body: some View {
        Form {
            Toggle("Some setting", isOn: .constant(true))
            Button("Dismiss") { nav.dismiss() }
        }
        .navigationTitle("Settings")
    }
}
