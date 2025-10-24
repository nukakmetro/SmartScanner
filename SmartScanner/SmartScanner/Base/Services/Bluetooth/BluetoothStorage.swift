//
//  BluetoothStorage.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import CoreData
import Foundation

final class BluetoothStorage {
    static let shared = BluetoothStorage()
    
    private let viewContext: NSManagedObjectContext
    
    private init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.viewContext = context
    }
    
    // MARK: - Создание группы
    func createGroup() -> BluetoothDevices {
        let group = BluetoothDevices(context: viewContext)
        group.uuid = UUID()
        group.timestamp = Date()
        return group
    }
    
    // MARK: - Создание устройства
    func createDevice(name: String, rssi: Int?) -> MyBluetoothDevice {
        let device = MyBluetoothDevice(context: viewContext)
        device.name = name
        if let rssi {
            device.rssi = Int64(rssi)
        }
        device.uuid = UUID()
        device.session = PersistenceController.shared.appSession
        
        return device
    }
    
    // MARK: - Добавление устройства в группу
    func addDevice(_ device: MyBluetoothDevice, to group: BluetoothDevices) {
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
    func fetchGroups() throws -> [BluetoothDevices] {
        let request: NSFetchRequest<BluetoothDevices> = BluetoothDevices.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        return try viewContext.fetch(request)
    }
    
    func devices(in group: BluetoothDevices) -> [MyBluetoothDevice] {
        return (group.devices?.allObjects as? [MyBluetoothDevice]) ?? []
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
