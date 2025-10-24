//
//  View+Ext.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI

/// Енам по ориентации устройства
enum OrientationView {
    /// Портрет вид (вертикальный)
    case portrait
    /// Верх экрана смотрит в левую сторону
    case landscapeLeft
    /// Верх экрана смотрит в правую сторону
    case landscapeRight
}

/// Вью модифаер для считывания и обновления ориентации
private struct DeviceOrientationViewModifier: ViewModifier {
    @State var lastOrientation: OrientationView = .portrait
    /// Если айпад то тру
    let isIpad = UIDevice.current.userInterfaceIdiom == .pad

    let action: (OrientationView) -> Void

    func body(content: Content) -> some View {
        content
            .onAppear {
                action(getOrientation())
            }
            .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
                DispatchQueue.main.async {
                    action(getOrientation())
                }
            }
    }
    
    /// Получение текущей ориентации
    private func getOrientation() -> OrientationView {
        // Для айпада обрабатываем portraitUpsideDown, и в этом случае приравниваем к portrait
        if isIpad {
            var currentOrientaion: OrientationView = lastOrientation
            
            switch UIDevice.current.orientation {
            case .portrait:
                currentOrientaion = .portrait
            case .landscapeLeft:
                currentOrientaion = .landscapeLeft
            case .landscapeRight:
                currentOrientaion = .landscapeRight
            case .portraitUpsideDown:
                currentOrientaion = .portrait
            default:
                currentOrientaion = lastOrientation
            }
            lastOrientation = currentOrientaion
            return currentOrientaion

        } else {
            var currentOrientaion: OrientationView = lastOrientation
            
            switch UIDevice.current.orientation {
            case .portrait:
                currentOrientaion = .portrait
            case .landscapeLeft:
                currentOrientaion = .landscapeLeft
            case .landscapeRight:
                currentOrientaion = .landscapeRight
            default:
                currentOrientaion = lastOrientation
            }
            lastOrientation = currentOrientaion
            return currentOrientaion
        }
    }
}

/// Метод добавляет отслеживание ориентации на определную вью
extension View {
    func onOrientationChange(_ action: @escaping (OrientationView) -> Void) -> some View {
        modifier(DeviceOrientationViewModifier(action: action))
    }
}
