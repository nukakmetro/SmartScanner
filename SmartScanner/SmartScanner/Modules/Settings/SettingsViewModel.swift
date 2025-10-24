//
//  SettingsViewModel.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI
import Combine

enum SettingsIntent: Hashable {
    case processedTappedClear

}

struct SettingsViewFlow {
    
}

final class SettingsViewModel: ObservableObject {
    
    // MARK: Internal propeties

    @Published var viewFlow: SettingsViewFlow = .init()
    
    // MARK: Private propeties

    private let viewContext: PersistenceController = PersistenceController.shared

    // MARK: - Initialization
    
    init() {

    }
    
    // MARK: - Internal methods

    func trigger(_ intent: SettingsIntent) {
        switch intent {
        case .processedTappedClear:
            do {
                try viewContext.clearAllData()
            } catch {
                print("Ошибка очистки данных")
            }
        }
    }
}
