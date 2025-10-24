//
//  BluetoothViewModel.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import Combine
import Foundation
import SwiftUI
import LanScanner

struct LanDeviceModel: Hashable {
    var uuid: UUID
    var name: String
    var ipAddress: String
    var mac: String
    var brand: String
}

enum WifiViewIntent: Hashable {
    case processedTappedSearch
    case processedTappedStopSearch
    case processedTappedCloseEndedView
}

struct WifiDevicesGroup: Hashable {
    var devices: [LanDeviceModel] = []
    var timestamp: Date?
    
    var timestampString: String? {
        timestamp?.string(format: "yyyy.MM.dd HH:mm:ss")
    }
}

struct WifiViewFlow {
    
    var progress: CGFloat = 10
    
    var title: String = ""
    
    var devicesGroup: WifiDevicesGroup = .init()
    
    var oldGroups: [WifiDevicesGroup] = []
    
    var isSearching: Bool = false
    
    var isFirstScan: Bool = true
    
    var isSearchEdned: Bool = false
    
    var showWifiAlert: Bool = false
    
    var isNotAccess: Bool = true
}

final class WifiViewModel: ObservableObject {
    
    // MARK: Internal propeties

    @Published var viewFlow: WifiViewFlow = .init()
    
    // MARK: Private propeties
    
    private lazy var scanner = LanScanner(delegate: self)
    
    private let wifiStorage: WifiStorage = WifiStorage.shared
    
    private let viewContext: PersistenceController = PersistenceController.shared
    
    private var currentGroup: WifiGroup?
    
    // MARK: - Initialization
    
    init() {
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
            scanner.stop()
            save()
        case .processedTappedCloseEndedView:
            viewFlow.isSearchEdned = false
        }
    }
    
    // MARK: - Private methods
    
    private func startSearch() {
        viewFlow.isSearching = true
        viewFlow.isFirstScan = false
        let ssid = scanner.getCurrentWifiSSID()
        if let ssid = ssid {
            print("Подключен Wi-Fi: \(ssid)")
        } else {
            print("Wi-Fi недоступен")
        }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Добавляем старую группу
            viewFlow.oldGroups.insert(viewFlow.devicesGroup, at: 0)
            
            // Создаём новую группу
            let newGroup = wifiStorage.createGroup()
            currentGroup = newGroup
            viewFlow.devicesGroup = .init(timestamp: newGroup.timestamp)
            
            scanner.start()
        }
    }
    
    private func addDevice(_ newDevice: LanDevice) {
        
        let device = wifiStorage.createDevice(
            name: newDevice.name,
            ip: newDevice.ipAddress,
            mac: newDevice.mac,
            brand: newDevice.brand
        )
        currentGroup?.addToDevices(device)
        
        viewFlow.devicesGroup.devices
            .append(
                .init(
                    uuid: device.uuid ?? .init(),
                    name: newDevice.name,
                    ipAddress: newDevice.ipAddress,
                    mac: newDevice.mac,
                    brand: newDevice.brand
                )
            )
    }
    
    private func save() {
        // Сохраняем контекст в фоне
        do {
            try wifiStorage.save()
        } catch {
            print("Ошибка сохранения контекста: \(error)")
        }
    }
}

extension WifiViewModel {
    
    func getOldDevices() -> [WifiDevicesGroup] {
        do {
            let groups = try wifiStorage.fetchGroups()
            return groups.map { group in
                let devicesSet = group.devices as? Set<WifiDevice> ?? []
                let devicesArray = Array(devicesSet)
                return WifiDevicesGroup(
                    devices: mapToDevices(devices: devicesArray),
                    timestamp: group.timestamp ?? Date()
                )
            }
        } catch {
            print("Ошибка при получении Wi-Fi групп: \(error)")
            return []
        }
    }
    
    func mapToDevices(devices: [WifiDevice]) -> [LanDeviceModel] {
        devices.map { mapToDevice(device: $0) }
    }
    
    func mapToDevice(device: WifiDevice) -> LanDeviceModel {
        .init(
            uuid: device.uuid ?? UUID(),
            name: device.name ?? "Отсутствует",
            ipAddress: device.ipAddress ?? "0.0.0.0",
            mac: device.mac ?? "00:00:00:00:00:00",
            brand: device.brand ?? "Неизвестно"
        )
    }
}

extension WifiViewModel: LanScannerDelegate {
    func lanScanHasUpdatedProgress(_ progress: CGFloat, address: String) {
        viewFlow.progress = 1.0 - progress
        viewFlow.title = address
        print(progress)
        print(address)
    }

    func lanScanDidFindNewDevice(_ device: LanDevice) {
        addDevice(device)
//        connectedDevices.append(device)
    }

    func lanScanDidFinishScanning() {
        viewFlow.isSearching = false
        viewFlow.isSearchEdned = true
        save()
    }
}
