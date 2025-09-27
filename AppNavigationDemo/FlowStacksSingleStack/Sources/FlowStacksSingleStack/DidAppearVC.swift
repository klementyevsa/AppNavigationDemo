//
//  DidAppearVC.swift
//  AppNavigationDemo
//
//  Created by Сергей Клементьев on 27.09.2025.
//

import SwiftUI
import UIKit

private final class _DidAppearVC: UIViewController {
  var onDidAppear: (() -> Void)?
  private var fired = false
  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    guard !fired else { return }
    fired = true
    onDidAppear?()
  }
}

private struct _DidAppearHost: UIViewControllerRepresentable {
  let onDidAppear: () -> Void
  func makeUIViewController(context: Context) -> _DidAppearVC {
    let vc = _DidAppearVC()
    vc.onDidAppear = onDidAppear
    vc.view.isUserInteractionEnabled = false
    vc.view.backgroundColor = .clear
    return vc
  }
  func updateUIViewController(_ uiViewController: _DidAppearVC, context: Context) {}
}

/// Вызывается один раз, когда view реально показалась (после анимации sheet/cover)
extension View {
  func onFirstDidAppear(_ action: @escaping () -> Void) -> some View {
    background(_DidAppearHost(onDidAppear: action).frame(width: 0, height: 0))
  }
}
