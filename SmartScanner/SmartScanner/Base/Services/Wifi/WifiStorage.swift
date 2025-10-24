//
//  BluetoothStorage.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import CoreData
import Foundation

final class WifiStorage {
    static let shared = WifiStorage()
    
    private let viewContext: NSManagedObjectContext
    
    private init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.viewContext = context
    }
    
    // MARK: - Создание группы
    func createGroup() -> WifiGroup {
        let group = WifiGroup(context: viewContext)
        group.uuid = UUID()
        group.timestamp = Date()
        return group
    }
    
    // MARK: - Создание устройства
    func createDevice(name: String, ip: String?, mac: String?, brand: String?) -> WifiDevice {
        let device = WifiDevice(context: viewContext)
        device.name = name
        device.ipAddress = ip
        device.mac = mac
        device.brand = brand
        device.uuid = UUID()
        device.session = PersistenceController.shared.appSession

        return device
    }
    
    // MARK: - Добавление устройства в группу
    func addDevice(_ device: WifiDevice, to group: WifiGroup) {
        let devices = group.devices?.mutableCopy() as? NSMutableSet ?? NSMutableSet()
        devices.add(device)
        group.devices = devices
    }
    
    // MARK: - Сохранение изменений
    func save() throws {
        if viewContext.hasChanges {
            try viewContext.save()
        }
    }
    
    // MARK: - Получение данных
    func fetchGroups() throws -> [WifiGroup] {
        let request: NSFetchRequest<WifiGroup> = WifiGroup.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        return try viewContext.fetch(request)
    }
    
    func devices(in group: WifiGroup) -> [WifiDevice] {
        return (group.devices?.allObjects as? [WifiDevice]) ?? []
    }
    
    // MARK: - Очистка
    func deleteAll() throws {
        let groups = try fetchGroups()
        for group in groups {
            viewContext.delete(group)
        }
        try viewContext.save()
    }
}
