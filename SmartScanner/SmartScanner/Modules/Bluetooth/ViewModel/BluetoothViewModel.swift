//
//  BluetoothViewModel.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import Combine
import Foundation
import SwiftUI

enum BluetootViewIntent: Hashable {
    case processedTappedSearch
    case processedTappedStopSearch
    case processedTappedCloseEndedView
}

/// Представляет найденное Bluetooth-устройство.
struct BluetootDeviceModel: Hashable {

    /// Уникальный идентификатор устройства.
    let uuid: UUID
    /// Имя устройства, если доступно.
    var name: String
    /// Уровень сигнала (RSSI).
    var rssi: Int?
    /// Текущее состояние подключения.
    var status: BluetoothStatus?
}

struct DevicesGroup: Hashable {
    var devices: [BluetootDeviceModel] = []
    var timestamp: Date?
    
    var timestampString: String? {
        timestamp?.string(format: "yyyy.MM.dd HH:mm:ss")
    }
}

struct BluetoothViewFlow {
    
    var timeCounter: CGFloat = 15
    
    var devicesGroup: DevicesGroup = .init()
    
    var oldGroups: [DevicesGroup] = []
    
    var isSearching: Bool = false
    
    var isFirstScan: Bool = true
    
    var isSearchEdned: Bool = false
    
    var showBackground: Bool = false
        
    var isEmptyView: Bool = true
    
    var showBluetoothAlert: Bool = false
    
    var isNotAccess: Bool = true
}

final class BluetoothViewModel: ObservableObject {
    
    // MARK: Internal propeties

    @Published var viewFlow: BluetoothViewFlow = .init()
    
    // MARK: Private propeties

    private var timer: BackgroundTimer = BackgroundTimer()
    
    private let bluetoothManager: BluetoothManager
    
    private let bluetoothStorage: BluetoothStorage = BluetoothStorage.shared
    
    private let viewContext: PersistenceController = PersistenceController.shared
    
    private var currentGroup: BluetoothDevices?
    
    // MARK: - Initialization
    
    init() {
        bluetoothManager = BluetoothManager()
        bluetoothManager.delegate = self
        
        viewFlow.oldGroups = getOldDevices().sorted {
            // сортируем по возрастанию времени
            ($0.timestamp ?? Date.distantPast) < ($1.timestamp ?? Date.distantPast)
        }
    }
    
    // MARK: - Internal methods

    func trigger(_ intent: BluetootViewIntent) {
        switch intent {
        case .processedTappedSearch:

            startSearch()
            
        case .processedTappedStopSearch:
            viewFlow.isSearching = false
            timer.stop()
            viewFlow.timeCounter = 15
            bluetoothManager.stopScan()
            save()
        case .processedTappedCloseEndedView:
            withAnimation {
                viewFlow.showBackground = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.viewFlow.isSearchEdned = false
            }
        }
    }
    
    // MARK: - Private methods
    
    private func startSearch() {
        viewFlow.isSearching = true
        viewFlow.isFirstScan = false
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Добавляем старую группу
            viewFlow.oldGroups.insert(viewFlow.devicesGroup, at: 0)
            
            // Создаём новую группу
            let newGroup = bluetoothStorage.createGroup()
            currentGroup = newGroup
            viewFlow.devicesGroup = .init(timestamp: newGroup.timestamp)
            
            bluetoothManager.startScan()
        }
        
        timer.startCountdown { [weak self] time in
            guard let self else { return }
            
            if viewFlow.isSearching {
                withAnimation {
                    self.viewFlow.timeCounter = time
                    print(time)
                }
            } else {
                withAnimation {
                    self.viewFlow.timeCounter = 15
                }
                timer.stop()
            }
            
        } completion: { [weak self] in
            guard let self else { return }
            
            viewFlow.isSearching = false
            viewFlow.isSearchEdned = true
            save()
        }
    }
    
    private func addDevice(_ newDevice: ScannedDevice) {
        let name = newDevice.name ?? "Отсутствует"
        let device = bluetoothStorage.createDevice(name: name, rssi: newDevice.rssi)
        currentGroup?.addToDevices(device)
        
        viewFlow.devicesGroup.devices
            .append(.init(
                uuid: newDevice.uuid,
                name: name,
                rssi: newDevice.rssi,
                status: newDevice.status
            )
        )
    }
    
    private func save() {
        // Сохраняем контекст в фоне
        do {
            try bluetoothStorage.save()
        } catch {
            print("Ошибка сохранения контекста: \(error)")
        }
    }
}

// MARK: - Extension BluetoothManagerDelegate

extension BluetoothViewModel: BluetoothManagerDelegate {
    func onChangeBluetoothAccess(_ status: BluetoothAccessStatus) {
        switch status {
        case .unauthorized:
            // Показываем алерт
            viewFlow.showBluetoothAlert = true
            viewFlow.isNotAccess = true
        default:
            viewFlow.showBluetoothAlert = false
            viewFlow.isNotAccess = false
        }
    }
    
    func onDeviceDiscovered(_ newDevice: ScannedDevice) {
        guard viewFlow.isSearching else { return }
        addDevice(newDevice)
        
        print(newDevice)
    }
    
    func onStatusChanged(_ id: UUID, _ status: BluetoothStatus) {
        if let index = viewFlow.devicesGroup.devices.firstIndex(where: { $0.uuid == id }) {
            viewFlow.devicesGroup.devices[index].status = status
        }
    }
    
    func onRSSIUpdated(_ id: UUID, _ rssi: Int) {
        if let index = viewFlow.devicesGroup.devices.firstIndex(where: { $0.uuid == id }) {
            viewFlow.devicesGroup.devices[index].rssi = rssi
        }
    }
}

extension BluetoothViewModel {
    func getOldDevices() -> [DevicesGroup] {
        do {
            let groups = try bluetoothStorage.fetchGroups()
            return groups.map { group in
                let devicesSet = group.devices as? Set<MyBluetoothDevice> ?? []
                let devicesArray = Array(devicesSet)
                return DevicesGroup(
                    devices: mapToDevices(devices: devicesArray),
                    timestamp: group.timestamp
                )
            }
        } catch {
            print("Ошибка при получении групп: \(error)")
            return []
        }
    }
    
    func mapToDevices(devices: [MyBluetoothDevice]) -> [BluetootDeviceModel] {
        devices.map { mapToDevice(device: $0)}
    }
    
    func mapToDevice(device: MyBluetoothDevice) -> BluetootDeviceModel {
        .init(uuid: device.uuid ?? .init(), name: device.name ?? "Отсутствует", rssi: Int(device.rssi))
    }
}

extension BluetoothStatus {
    var description: String {
        switch self {
        case .disconnected:
            return "Не подключено"
        case .connecting:
            return "Подключение..."
        case .connected:
            return "Подключено"
        case .failed:
            return "Ошибка подключения"
        }
    }
}
