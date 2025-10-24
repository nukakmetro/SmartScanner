//
//  BluetoothService.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import Foundation
import CoreBluetooth

/// Состояние подключения устройства.
enum BluetoothStatus {
    /// Устройство не подключено.
    case disconnected
    /// В процессе подключения.
    case connecting
    /// Подключено.
    case connected
    /// Ошибка подключения.
    case failed
}

enum BluetoothAccessStatus {
    case poweredOn
    case poweredOff
    case unauthorized
    case unknown

    init(managerState: CBManagerState, authorization: CBManagerAuthorization) {
        switch managerState {
        case .poweredOn:
            if authorization == .allowedAlways {
                self = .poweredOn
            } else {
                self = .unauthorized
            }
        case .poweredOff:
            self = .poweredOff
        case .unauthorized:
            self = .unauthorized
        default:
            self = .unknown
        }
    }
}

/// Представляет найденное Bluetooth-устройство.
struct ScannedDevice {

    /// Уникальный идентификатор устройства.
    let uuid: UUID
    /// Имя устройства, если доступно.
    var name: String?
    /// Уровень сигнала (RSSI).
    var rssi: Int?
    /// Текущее состояние подключения.
    var status: BluetoothStatus
    /// Объект `CBPeripheral`, представляющий устройство.
    var peripheral: CBPeripheral
}

protocol BluetoothManagerDelegate: AnyObject {
    /// при обнаружении нового устройства.
    func onDeviceDiscovered(_ newDevice: ScannedDevice)
    /// при изменении статуса подключения устройства.
    func onStatusChanged(_ id: UUID, _ status: BluetoothStatus)
    /// при обновлении уровня сигнала устройства.
    func onRSSIUpdated(_ id: UUID, _: Int)
    /// Доступ к блютузу
    func onChangeBluetoothAccess(_ status: BluetoothAccessStatus)
}

/// Сервис для сканирования и управления Bluetooth-устройствами (BLE).
/// Использует `CoreBluetooth` для поиска, подключения и чтения RSSI.
final class BluetoothManager: NSObject {

    // MARK: - Private properties

    /// Центральный менеджер Bluetooth.
    private var central: CBCentralManager!
    /// Список обнаруженных устройств по UUID.
    private(set) var devices: [UUID: ScannedDevice] = [:]

    // MARK: - Delegate

    weak var delegate: BluetoothManagerDelegate?

    // MARK: - Initialization

    /// Создает экземпляр `BluetoothService` и инициализирует `CBCentralManager`.
    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    // MARK: - Public methods

    /// Начинает сканирование Bluetooth-устройств.
    /// Сканирование работает только при `central.state == .poweredOn`.
    func startScan() {
        guard central.state == .poweredOn else { return }
        devices.removeAll()
        central.scanForPeripherals(withServices: nil,
                                   options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }

    /// Останавливает сканирование Bluetooth-устройств.
    func stopScan() {
        central.stopScan()
    }

    /// Подключается к устройству по его `UUID`.
    /// - Parameter uuid: Идентификатор устройства.
    func connect(to uuid: UUID) {
        guard let device = devices[uuid] else { return }
        devices[uuid]?.status = .connecting
        delegate?.onStatusChanged(uuid, .connecting)
        central.connect(device.peripheral, options: nil)
    }

    /// Отключается от устройства.
    /// - Parameter uuid: Идентификатор устройства.
    func disconnect(from uuid: UUID) {
        guard let device = devices[uuid] else { return }
        central.cancelPeripheralConnection(device.peripheral)
    }
}

// MARK: - CBCentralManagerDelegate

extension BluetoothManager: CBCentralManagerDelegate {

    /// Вызывается при изменении состояния Bluetooth.
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state != .poweredOn {
            devices.removeAll()
        }
        let status = BluetoothAccessStatus(
            managerState: central.state,
            authorization: CBManager.authorization
        )
        
        delegate?.onChangeBluetoothAccess(status)
    }

    /// Вызывается при обнаружении нового устройства.
    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {
        let uuid = peripheral.identifier
        let name = peripheral.name ?? (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
        let device = ScannedDevice(
            uuid: uuid,
            name: name,
            rssi: RSSI.intValue,
            status: .disconnected,
            peripheral: peripheral
        )
        devices[uuid] = device
        delegate?.onDeviceDiscovered(device)
    }

    /// Вызывается при успешном подключении к устройству.
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        let uuid = peripheral.identifier
        devices[uuid]?.status = .connected
        delegate?.onStatusChanged(uuid, .connected)
        peripheral.delegate = self
        peripheral.readRSSI()
    }

    /// Вызывается при неудачном подключении к устройству.
    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        let uuid = peripheral.identifier
        devices[uuid]?.status = .failed
        delegate?.onStatusChanged(uuid, .failed)
    }

    /// Вызывается при отключении устройства.
    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        let uuid = peripheral.identifier
        devices[uuid]?.status = .disconnected
        delegate?.onStatusChanged(uuid, .disconnected)
    }
}

// MARK: - CBPeripheralDelegate

extension BluetoothManager: CBPeripheralDelegate {

    /// Вызывается при чтении уровня сигнала (RSSI) подключенного устройства.
    func peripheral(_ peripheral: CBPeripheral, didReadRSSI RSSI: NSNumber, error: Error?) {
        let uuid = peripheral.identifier
        let rssi = RSSI.intValue
        devices[uuid]?.rssi = rssi
        delegate?.onRSSIUpdated(uuid, rssi)
    }
}
