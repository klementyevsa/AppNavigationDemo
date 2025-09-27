import SwiftUI
import FlowStacks

// MARK: - App domain

enum AppSheet: Hashable { case settings }

enum HomeScreen: Hashable { case dashboard, newsDetail(id: Int) }

enum CheckoutStep: Hashable { case cart, shipping, payment, confirmation(orderId: String) }

enum CatalogScreen: Hashable { case list, item(id: Int), reviews(itemId: Int), checkout(CheckoutStep) }

enum ProfileScreen: Hashable { case overview, edit }

/// Весь апп управляется одним стеком экранов AppScreen
enum AppScreen: Hashable {
    case menu
    case home(HomeScreen)
    case catalog(CatalogScreen)
    case profile(ProfileScreen)
}

@MainActor
public final class AppStateListMenu: ObservableObject {
  
    public init() {} 
    @Published var sheet: AppSheet? = nil
    @Published var routes: [Route<AppScreen>] = []
}

// MARK: - Root (single FlowStack)

public struct FlowStacksMultipleStackRootCoordinator: View {
    @EnvironmentObject private var app: AppStateListMenu
    public init() {} 

    public var body: some View {
        FlowStack($app.routes, withNavigation: true) {
            MenuView()
                .flowDestination(for: AppScreen.self) { screen in
                    switch screen {
                    case .menu:
                        MenuView()
                    case .home(let hs):
                        HomeCoordinatorView(screen: hs)
                    case .catalog(let cs):
                        CatalogCoordinatorView(screen: cs)
                    case .profile(let ps):
                        ProfileCoordinatorView(screen: ps)
                    }
                }
        }
        .sheet(item: Binding(
            get: { app.sheet.map(IdentifiedSheet.init) },
            set: { if $0 == nil { app.sheet = nil } }
        )) { identified in
            switch identified.value {
            case .settings:
                NavigationView { SettingsView() }
            }
        }
    }
}

struct IdentifiedSheet<T: Hashable>: Identifiable { let value: T; var id: T { value } }

// MARK: - Menu

struct MenuView: View {
    @EnvironmentObject private var app: AppStateListMenu
    @EnvironmentObject private var nav: FlowNavigator<AppScreen>

    var body: some View {
        List {
            Section("Open coordinators") {
                Button("Home") { nav.push(.home(.dashboard)) }
                Button("Catalog") { nav.push(.catalog(.list)) }
                Button("Profile") { nav.push(.profile(.overview)) }
            }
            Section("Deep links shortcuts") {
                Button("Catalog → Item #42") {
                    // двухфазно: сначала базовый стек, потом докидываем пуш (на следующий тик)
                  app.routes = [.push(.catalog(.list)), .push(.catalog(.item(id: 42))), .sheet(.profile(.overview), withNavigation: true), .cover(.profile(.edit), withNavigation: true)]
                  DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                      app.routes = []
                    }
                }
                Button("Settings (sheet)") { app.sheet = .settings }
            }
        }
        .navigationTitle("Menu")
    }
}

// MARK: - Home coordinator (headless)

struct HomeCoordinatorView: View {
    @EnvironmentObject private var nav: FlowNavigator<AppScreen>
    let screen: HomeScreen

    var body: some View {
        switch screen {
        case .dashboard:
            List {
                Button("Open News #1") { nav.push(.home(.newsDetail(id: 1))) }
                Button("Back to Menu") { nav.goBackToRoot() }
            }
            .navigationTitle("Home")
        case .newsDetail(let id):
            VStack(spacing: 12) {
                Text("News #\(id)").font(.title)
                Button("Back") { nav.goBack() }
            }
            .padding()
            .navigationTitle("News")
        }
    }
}

// MARK: - Catalog coordinator (headless)

struct CatalogCoordinatorView: View {
    @EnvironmentObject private var nav: FlowNavigator<AppScreen>
    let screen: CatalogScreen

    var body: some View {
        switch screen {
        case .list:
            List {
                ForEach(1..<6) { id in
                    Button("Open Item #\(id)") { nav.push(.catalog(.item(id: id))) }
                }
                Button("Checkout flow") { nav.push(.catalog(.checkout(.cart))) }
                Button("Back to Menu") { nav.goBackToRoot() }
            }
            .navigationTitle("Catalog")

        case .item(let id):
            VStack(spacing: 16) {
                Text("Item #\(id)").font(.title)
                Button("Reviews") { nav.push(.catalog(.reviews(itemId: id))) }
                Button("Checkout") { nav.push(.catalog(.checkout(.cart))) }
            }
            .padding()
            .navigationTitle("Item")

        case .reviews(let itemId):
            VStack(spacing: 12) {
                Text("Reviews for Item #\(itemId)")
                Button("Back") { nav.goBack() }
            }
            .padding()
            .navigationTitle("Reviews")

        case .checkout(let step):
            CheckoutFlowView(step: step)
        }
    }
}

struct CheckoutFlowView: View {
    @EnvironmentObject private var nav: FlowNavigator<AppScreen>
    let step: CheckoutStep

    var body: some View {
        Group {
            switch step {
            case .cart:
                VStack(spacing: 16) {
                    Text("Cart").font(.title)
                    Button("Next: Shipping") { nav.push(.catalog(.checkout(.shipping))) }
                }
            case .shipping:
                VStack(spacing: 16) {
                    Text("Shipping").font(.title)
                    Button("Next: Payment") { nav.push(.catalog(.checkout(.payment))) }
                }
            case .payment:
                VStack(spacing: 16) {
                    Text("Payment").font(.title)
                    Button("Confirm") {
                        nav.push(.catalog(.checkout(.confirmation(
                            orderId: String(UUID().uuidString.prefix(6))
                        ))))
                    }
                }
            case .confirmation(let orderId):
                VStack(spacing: 12) {
                    Text("Thanks!")
                    Text("Order #\(orderId)")
                }
            }
        }
        .padding()
        .navigationTitle("Checkout")
    }
}

// MARK: - Profile coordinator (headless)

struct ProfileCoordinatorView: View {
    @EnvironmentObject private var nav: FlowNavigator<AppScreen>
    @EnvironmentObject private var app: AppStateListMenu   // ← фикс: без лишнего >
    let screen: ProfileScreen

    var body: some View {
        switch screen {
        case .overview:
            List {
                Button("Edit Profile") { nav.push(.profile(.edit)) }
                Button("Open Settings (sheet)") { app.sheet = .settings }
                Button("Back to Menu") { nav.goBackToRoot() }
            }
            .navigationTitle("Profile")
        case .edit:
            Form {
                TextField("Name", text: .constant("John"))
                Button("Save") { nav.goBack() }
            }
            .navigationTitle("Edit Profile")
        }
    }
}

// MARK: - Settings

struct SettingsView: View {
    var body: some View {
        Form { Toggle("Some setting", isOn: .constant(true)) }
            .navigationTitle("Settings")
    }
}
