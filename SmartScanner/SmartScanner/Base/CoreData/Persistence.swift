//
//  Persistence.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    var appSession: AppSession?
    
    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        viewContext.reset()
        var devices: [MyBluetoothDevice] = []
        for x in 0..<10 {
            let newItem = MyBluetoothDevice(context: viewContext)
            newItem.name = String(x)
            newItem.rssi = Int64(x)
            newItem.uuid = .init()
            devices.append(newItem)
        }
        
        let newItem = BluetoothDevices(context: viewContext)
        newItem.devices = NSSet(array: devices)
        newItem.timestamp = Date()
        do {
            try viewContext.save()
        } catch {
            // Replace this implementation with code to handle the error appropriately.
            // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "SmartScanner")
        
//        // ✅ Удаляем старую базу перед каждым запуском
//        if let storeURL = container.persistentStoreDescriptions.first?.url {
//            try? FileManager.default.removeItem(at: storeURL)
//            try? FileManager.default.removeItem(at: storeURL.appendingPathExtension("shm"))
//            try? FileManager.default.removeItem(at: storeURL.appendingPathExtension("wal"))
//        }
        
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.

                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        _ = createAppSession()
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    // MARK: - Полная очистка всех данных
    func clearAllData() throws {
        let context = container.viewContext
        let entities = container.managedObjectModel.entities
        
        for entity in entities {
            guard let name = entity.name else { continue }
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: name)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            deleteRequest.resultType = .resultTypeObjectIDs
            
            let result = try context.execute(deleteRequest) as? NSBatchDeleteResult
            if let objectIDs = result?.result as? [NSManagedObjectID] {
                let changes: [AnyHashable: Any] = [NSDeletedObjectsKey: objectIDs]
                NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [context])
            }
        }
        try context.save()
    }
    
    mutating func createAppSession() -> AppSession {
        let viewContext = container.viewContext
        let session = AppSession(context: viewContext)
        session.date = Date()
        
        if viewContext.hasChanges {
            do {
                try viewContext.save()
            } catch {
                print("Ошибка создании сессии в кордате")
            }
        }
        appSession = session
        return session
    }
    
    func fetchAllSessions() -> [AppSession] {
        let viewContext = container.viewContext
        let request: NSFetchRequest<AppSession> = AppSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Ошибка получения сессий: \(error)")
            return []
        }
    }

    func fetchLastSession() -> AppSession? {
        let viewContext = container.viewContext
        let request: NSFetchRequest<AppSession> = AppSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        request.fetchLimit = 1
        do {
            return try viewContext.fetch(request).first
        } catch {
            print("Ошибка получения последней сессии: \(error)")
            return nil
        }
    }
}
