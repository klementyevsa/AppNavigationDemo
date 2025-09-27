import SwiftUI
import FlowStacks

enum AppTab: Hashable { case home, catalog, profile }

enum AppSheet: Hashable { case settings }

@MainActor
public final class AppState: ObservableObject {
  
    public init() {} 
    @Published var selectedTab: AppTab = .home
    @Published var sheet: AppSheet? = nil

    // Start each tab with a root to guarantee NavigationView is in place
    @Published var homeRoutes: [Route<HomeScreen>] = []
    @Published var catalogRoutes: [Route<CatalogScreen>] = []
    @Published var profileRoutes: [Route<ProfileScreen>] = []
}

// MARK: - MultiCoordinatorDemoApp.swift


public struct FlowStacksTabViewRootCoordinator: View {
    @StateObject private var app = AppState()
  
    public init() {}

    public var body: some View {
      RootCoordinatorV2()
          .environmentObject(app)
    }
}

// MARK: - RootCoordinator.swift

struct RootCoordinatorV2: View {
    @EnvironmentObject private var app: AppState

    var body: some View {
        TabView(selection: $app.selectedTab) {
            HomeCoordinatorV2(routes: $app.homeRoutes)
                .tabItem { Label("Home", systemImage: "house") }
                .tag(AppTab.home)

            CatalogCoordinatorV2(routes: $app.catalogRoutes)
                .tabItem { Label("Catalog", systemImage: "bag") }
                .tag(AppTab.catalog)

            ProfileCoordinatorV2(routes: $app.profileRoutes)
                .tabItem { Label("Profile", systemImage: "person") }
                .tag(AppTab.profile)
        }
        .sheet(item: Binding(
          get: {
            app.sheet.map(IdentifiedSheet.init)
          },
          set: {
            app.sheet = $0?.value
          }
        )) { identified in
            switch identified.value {
            case .settings:
                NavigationView { SettingsViewV2() }
            }
        }
    }
}

struct IdentifiedSheet<T: Hashable>: Identifiable { let value: T; var id: T { value } }

// MARK: - HomeFeature.swift

enum HomeScreen: Hashable { case dashboard, newsDetail(id: Int) }

struct HomeCoordinatorV2: View {
    @Binding var routes: [Route<HomeScreen>]

    var body: some View {
        FlowStack($routes, withNavigation: true) {
            HomeViewV2()
                .flowDestination(for: HomeScreen.self) { screen in
                    switch screen {
                    case .dashboard: HomeViewV2()
                    case .newsDetail(let id): NewsDetailViewV2(id: id)
                    }
                }
        }
    }
}

struct HomeViewV2: View {
    @EnvironmentObject private var app: AppState
    @EnvironmentObject private var nav: FlowNavigator<HomeScreen>

    var body: some View {
        List {
            Section("Home") {
                Button("Open News #1") { nav.push(.newsDetail(id: 1)) }
            }
            Section("Cross‑feature navigation") {
                Button("Deep Link Demo") {
    app.selectedTab = .catalog
    app.catalogRoutes = [.push(.item(id: 1)), .push(.item(id: 2)), .push(.item(id: 3)), .push(.item(id: 4))]
}
                Button("Open Settings (sheet)") { app.sheet = .settings }
            }
        }
        .navigationTitle("Home")
    }
}

struct NewsDetailViewV2: View {
    let id: Int
    var body: some View {
        VStack(spacing: 12) {
            Text("News #\(id)").font(.title)
            Text("Detailed article text…")
        }
        .padding()
        .navigationTitle("News")
    }
}

// MARK: - CatalogFeature.swift

enum CheckoutStep: Hashable { case cart, shipping, payment, confirmation(orderId: String) }

enum CatalogScreen: Hashable {
    case list
    case item(id: Int)
    case reviews(itemId: Int)
    case checkout(CheckoutStep)
}

struct CatalogCoordinatorV2: View {
    @Binding var routes: [Route<CatalogScreen>]

    var body: some View {
        FlowStack($routes, withNavigation: true) {
            CatalogListViewV2()
                .flowDestination(for: CatalogScreen.self) { screen in
                    switch screen {
                    case .list:
                        CatalogListViewV2()
                    case .item(let id):
                        ItemViewV2(id: id)
                    case .reviews(let itemId):
                        ReviewsViewV2(itemId: itemId)
                    case .checkout(let step):
                        CheckoutCoordinatorV2(step: step)
                    }
                }
        }
    }
}

struct CatalogListViewV2: View {
    @EnvironmentObject private var nav: FlowNavigator<CatalogScreen>

    var body: some View {
        List {
            ForEach(1..<6) { id in
                Button("Open Item #\(id)") { nav.push(.item(id: id)) }
            }
            Button("Checkout flow") { nav.push(.checkout(.cart)) }
        }
        .navigationTitle("Catalog")
    }
}

struct ItemViewV2: View {
    @EnvironmentObject private var nav: FlowNavigator<CatalogScreen>
    let id: Int
    var body: some View {
        VStack(spacing: 16) {
            Text("Item #\(id)").font(.title)
            Button("Reviews") { nav.push(.reviews(itemId: id)) }
            Button("Checkout") { nav.push(.checkout(.cart)) }
        }
        .padding()
        .navigationTitle("Item")
    }
}

struct ReviewsViewV2: View {
    let itemId: Int
    var body: some View {
        VStack(spacing: 12) {
            Text("Reviews for Item #\(itemId)")
            Text("…")
        }
        .padding()
        .navigationTitle("Reviews")
    }
}

// The checkout UI is orchestrated by the same FlowNavigator<CatalogScreen>
struct CheckoutCoordinatorV2: View {
    @EnvironmentObject private var nav: FlowNavigator<CatalogScreen>
    let step: CheckoutStep

    var body: some View {
        Group {
            switch step {
            case .cart:
                CartViewV2(onNext: { nav.push(.checkout(.shipping)) })
            case .shipping:
                ShippingViewV2(onNext: { nav.push(.checkout(.payment)) })
            case .payment:
                PaymentViewV2(onConfirm: { nav.push(.checkout(.confirmation(orderId: UUID().uuidString.prefix(6).description))) })
            case .confirmation(let orderId):
                ConfirmationViewV2(orderId: orderId)
            }
        }
        .navigationTitle("Checkout")
    }
}

struct CartViewV2: View {
    let onNext: () -> Void
    var body: some View {
        VStack(spacing: 16) {
            Text("Cart").font(.title)
            Button("Next: Shipping", action: onNext)
        }
        .padding()
    }
}

struct ShippingViewV2: View {
    let onNext: () -> Void
    var body: some View {
        VStack(spacing: 16) {
            Text("Shipping").font(.title)
            Button("Next: Payment", action: onNext)
        }
        .padding()
    }
}

struct PaymentViewV2: View {
    let onConfirm: () -> Void
    var body: some View {
        VStack(spacing: 16) {
            Text("Payment").font(.title)
            Button("Confirm", action: onConfirm)
        }
        .padding()
    }
}

struct ConfirmationViewV2: View {
    let orderId: String
    var body: some View {
        VStack(spacing: 12) {
            Text("Thanks!")
            Text("Order #\(orderId)")
        }
        .padding()
    }
}

// MARK: - ProfileFeature.swift

enum ProfileScreen: Hashable { case overview, edit }

struct ProfileCoordinatorV2: View {
    @Binding var routes: [Route<ProfileScreen>]

    var body: some View {
        FlowStack($routes, withNavigation: true) {
            ProfileOverviewViewV2()
                .flowDestination(for: ProfileScreen.self) { screen in
                    switch screen {
                    case .overview: ProfileOverviewViewV2()
                    case .edit: ProfileEditViewV2()
                    }
                }
        }
    }
}

struct ProfileOverviewViewV2: View {
    @EnvironmentObject private var nav: FlowNavigator<ProfileScreen>
    @EnvironmentObject private var app: AppState
    var body: some View {
        List {
            Button("Edit Profile") { nav.push(.edit) }
            Button("Open Settings (sheet)") { app.sheet = .settings }
        }
        .navigationTitle("Profile")
    }
}

struct ProfileEditViewV2: View {
    @EnvironmentObject private var nav: FlowNavigator<ProfileScreen>
    var body: some View {
        Form {
            TextField("Name", text: .constant("John"))
            Button("Save") { nav.goBack() }
        }
        .navigationTitle("Edit Profile")
    }
}

struct SettingsViewV2: View {
    var body: some View {
        Form {
            Toggle("Some setting", isOn: .constant(true))
        }
        .navigationTitle("Settings")
    }
}
