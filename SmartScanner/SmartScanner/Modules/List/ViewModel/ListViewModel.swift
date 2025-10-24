//
//  BluetoothViewModel.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import Combine
import Foundation
import SwiftUI

enum ListViewIntent: Hashable {
    case processedOnAppear
    case processedTappedSearch
}

// MARK: - Enum для поля сортировки
enum SortField: String, CaseIterable, Identifiable {
    case name = "Имя"
    case date = "Дата"
    
    var id: String { rawValue }
}

// MARK: - Enum для направления сортировки
enum SortOrder: String, CaseIterable, Identifiable {
    case ascending = "Up"
    case descending = "Down"
    
    var id: String { rawValue }
    
    var isUp: Bool {
        switch self {
        case .ascending:
            true
        case .descending:
            false
        }
    }
}

struct ListViewFlow {
    
    var timeCounter: CGFloat = 15
    
    var devices: [Device] = []
    
    var oldGroups: [DevicesGroup] = []
    
    var isSearching: Bool = false
    
    var isFirstScan: Bool = true
    
    var isSearchEdned: Bool = false
    
    var showBackground: Bool = false
        
    var isEmptyView: Bool = true
    
    var showBluetoothAlert: Bool = false
    
    var isNotAccess: Bool = true
    
    var selectedField: SortField = .name
    
    var selectedOrder: SortOrder = .ascending

}

final class ListViewModel: ObservableObject {
    
    // MARK: Internal propeties

    @Published var viewFlow: ListViewFlow = .init()
    
    // MARK: Private propeties
    
    private let viewContext: PersistenceController = PersistenceController.shared
    
    // MARK: - Initialization
    init() {
    }
    
    // MARK: - Internal methods

    func trigger(_ intent: ListViewIntent) {
        switch intent {
        case .processedOnAppear:
            // TODO: - добавить проверку по последней сессии
            DispatchQueue.main.async {
                let sessions = self.viewContext.fetchAllSessions()
                print("session count \(sessions.count)")
                for (index, session) in sessions.enumerated() {
                    print("Session \(index + 1) devices count: \(session.allDevices.count)")
                }

                // Все устройства из всех сессий
                self.viewFlow.devices = sessions.flatMap { $0.allDevices }
                print("Total devices count: \(self.viewFlow.devices.count)")
            }
        case .processedTappedSearch:
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                switch viewFlow.selectedField {
                case .name:
                    viewFlow.devices = devicesSortedByName(devices: viewFlow.devices, ascending: viewFlow.selectedOrder.isUp)
                    
                case .date:
                    viewFlow.devices = devicesSortedByDate(devices: viewFlow.devices, ascending: viewFlow.selectedOrder.isUp)
                }
            }
        }
    }
    
    // MARK: - Private methods
    
    func devicesSortedByName(devices: [Device], ascending: Bool = true) -> [Device] {
        return devices.sorted { lhs, rhs in
            let leftName: String
            let rightName: String
            switch lhs {
            case let .bluetooth(dev): leftName = dev.name
            case let .wifi(dev): leftName = dev.name
            }
            switch rhs {
            case let .bluetooth(dev): rightName = dev.name
            case let .wifi(dev): rightName = dev.name
            }
            return ascending ? (leftName < rightName) : (leftName > rightName)
        }
    }

    func devicesSortedByDate(devices: [Device], ascending: Bool = true) -> [Device] {
        return devices.sorted { lhs, rhs in
            let leftDate: Date
            let rightDate: Date
            switch lhs {
            case let .bluetooth(dev): leftDate = dev.date ?? .distantPast
            case let .wifi(dev): leftDate = dev.date ?? .distantPast
            }
            switch rhs {
            case let .bluetooth(dev): rightDate = dev.date ?? .distantPast
            case let .wifi(dev): rightDate = dev.date ?? .distantPast
            }
            return ascending ? (leftDate < rightDate) : (leftDate > rightDate)
        }
    }
}

enum Device: Hashable {
    case bluetooth(BluetootAppDeviceModel)
    case wifi(LanAppDeviceModel)
}

struct BluetootAppDeviceModel: Hashable {

    /// Уникальный идентификатор устройства.
    let uuid: UUID
    /// Имя устройства, если доступно.
    var name: String
    /// Уровень сигнала (RSSI).
    var rssi: Int?
    /// Текущее состояние подключения.
    var status: BluetoothStatus?
    
    var date: Date?
    
    var dateString: String? {
        date?.string(format: "yyyy.MM.dd")
    }
    
    var timeString: String? {
        date?.string(format: "HH:mm:ss")
    }
}

struct LanAppDeviceModel: Hashable {
    var uuid: UUID
    
    var name: String
    
    var ipAddress: String
    
    var mac: String
    
    var brand: String
    
    var date: Date?
    
    var dateString: String? {
        date?.string(format: "yyyy.MM.dd")
    }
    
    var timeString: String? {
        date?.string(format: "HH:mm:ss")
    }
}

extension AppSession {

    var allDevices: [Device] {
        var devices = [Device]()
        
        if let btDevices = bluetoothDevices as? Set<MyBluetoothDevice> {
            devices.append(contentsOf: btDevices.map { bt in
                .bluetooth(BluetootAppDeviceModel(
                    uuid: bt.uuid ?? .init(),
                    name: bt.name ?? "Отсутствует",
                    rssi: Int(bt.rssi),
                    status: .none,
                    date: bt.group?.timestamp,
                ))
            })
        }

        if let wifiDevices = wifiDevices as? Set<WifiDevice> {
            devices.append(contentsOf: wifiDevices.map { wifi in
                .wifi(LanAppDeviceModel(
                    uuid: wifi.uuid ?? .init(),
                    name: wifi.name ?? "Отсутствует",
                    ipAddress: wifi.ipAddress ?? "Отсутствует",
                    mac: wifi.mac ?? "Отсутствует",
                    brand: wifi.brand ?? "Отсутствует",
                    date: wifi.group?.timestamp,
                ))
            })
        }

        return devices
    }
}
