//
//  AppNavigationSolutionsDemoApp.swift
//  AppNavigationSolutionsDemo
//
//  Created by Сергей Клементьев on 27.09.2025.
//

import SwiftUI
import FlowStacks
import FlowStacksSingleStack
import FlowStacksMultipleRoutes
import FlowStacksTabView

// MARK: - Root routing (FlowStacks)
@main
struct AppNavigationSolutionsDemoApp: App {
  // состояния, которые нужны самим демо
  @StateObject private var listMenuState = FlowStacksMultipleRoutes.AppStateListMenu() // для headless-меню демо
  @StateObject private var tabsState     = FlowStacksTabView.AppState()         // для Tabs-демо

  @State private var routes: [Route<RootRoute>] = []

  var body: some Scene {
    WindowGroup {
      FlowStack($routes, withNavigation: true) {
        RootMenu()
          .environmentObject(listMenuState)
          .environmentObject(tabsState)
          .flowDestination(for: RootRoute.self) { route in
            switch route {
            case .menu:
              RootMenu()
                .environmentObject(listMenuState)
                .environmentObject(tabsState)

            case .listMenuSheet:
              // демо с собственным FlowStack — открываем модально
              FlowStacksMultipleStackRootCoordinator()
                .environmentObject(listMenuState)

            case .singleSheet(let initial):
              FlowStacksSingleStackRootCoordinator(initialRoutes: initial) // из SPM пакета

            case .tabsCover:
              FlowStacksTabViewRootCoordinator()
                .environmentObject(tabsState)
            }
          }
      }
    }
  }
}

// корневые маршруты AppShell (демо открываем sheet/cover)
enum RootRoute: Hashable {
  case menu
  case listMenuSheet
  case singleSheet(initial: [Route<FlowStacksSingleStack.Screen>])
  case tabsCover
}

struct RootMenu: View {
  @EnvironmentObject private var listMenuState: AppStateListMenu
  @EnvironmentObject private var tabsState: AppState
  @EnvironmentObject private var nav: FlowNavigator<RootRoute>

  var body: some View {
    List {
      Section("Open demos") {
        Button("ListMenu (sheet)") { nav.presentSheet(.listMenuSheet) }
        Button("SingleStack (sheet)") { nav.presentSheet(.singleSheet(initial: [])) }
        Button("Tabs (cover)") { nav.presentCover(.tabsCover) }
      }
      Section("Deep link shortcuts") {
//        Button("menu → catalog/item/42") {
//          // Открываем нужную модалку и пробрасываем URL внутрь фичи
//          nav.presentSheet(.listMenuSheet)
//        }
//        Button("tabs → catalog/checkout") {
//          nav.presentCover(.tabsCover)
//        }
        Button("single → item/2") {
          nav.presentSheet(.singleSheet(initial: [.push(.item(1)), .push(.item(2)), .push(.item(3))]))
        }
      }
    }
    .navigationTitle("All Demos")
  }
}
