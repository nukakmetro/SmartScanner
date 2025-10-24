//
//  LayoutManager.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import Combine
import SwiftUI

final class LayoutManager: ObservableObject {
    /// Безопасная зона экрана
    @Published var safeAreaInsets: EdgeInsets = .init()
    /// Текущая ориентация устройства
    @Published var orientation: OrientationView = .portrait
    /// Размеры экрана
    @Published var viewSize: CGSize = .zero
        
    init() {
    }
    
    init(previewMode: Bool = false) {
        // Значения для preview
        self.safeAreaInsets = EdgeInsets(top: 44, leading: 0, bottom: 34, trailing: 0)
        viewSize = UIScreen.main.bounds.size
    }
}
