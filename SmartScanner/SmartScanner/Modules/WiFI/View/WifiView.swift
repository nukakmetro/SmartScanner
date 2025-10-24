//
//  BluetoothView.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI
import Lottie

struct WifiView: View {
    
    @StateObject var viewModel: WifiViewModel = WifiViewModel()
    @EnvironmentObject var layoutManager: LayoutManager
    
    var body: some View {
        VStack {
            
            VStack(alignment: .leading) {
                Text("Поиск Wi-fi")
                    .font(.golos(size: 24))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(hex: "DEF5F5"))

            ScrollView(.vertical) {
                LazyVStack {
                    if !viewModel.viewFlow.isFirstScan {
                        Text("Найдено: \(viewModel.viewFlow.devicesGroup.devices.count)")
                        .font(.golos(size: 16))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    }
                    
                    devicesView
                    
                    if viewModel.viewFlow.oldGroups.contains(where: { !($0.devices.isEmpty) }) {
                        oldDevicesView
                    } else if
                        viewModel.viewFlow.devicesGroup.devices.isEmpty,
                        !viewModel.viewFlow.isSearching,
                        viewModel.viewFlow.isFirstScan
                    {
                        Text("Приветсвуем! Что бы найти ближайшие устройства нажмите Начать Поиск.")
                            .font(.golos(size: 16))
                            .foregroundStyle(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .multilineTextAlignment(.leading)
                            .padding(.horizontal, 8)
                    }
                }
                .frame(maxWidth: .infinity)
                
                Spacer()
                    .frame(height: 40)
            }
            .frame(maxWidth: .infinity)
        }
        .background(Color(hex:"#F9FDFD"))
        .overlay(alignment: .bottom) {
            if viewModel.viewFlow.isSearching {
                BorderProgressBar(value: $viewModel.viewFlow.progress, maxValue: 1) {
                    
                    VStack {
                        Text("Идет сканирование wi-fi сети")
                            .font(.golos(size: 16))
                        
                        Text(viewModel.viewFlow.title)
                            .font(.golos(size: 12))
                        
                        let lottieSize = layoutManager.orientation == .portrait ? layoutManager.viewSize.width / 4 : layoutManager.viewSize.height / 4
                        
                        LottieView(animation: .named("WiFiSearch"))
                            .configure(\.contentMode, to: .scaleAspectFit)
                            .playing(loopMode: .loop)
                            .frame(width: lottieSize, height: lottieSize)
                        
                        Spacer()
                            .frame(height: 16)
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .overlay(alignment: .bottom) {
            Button {
                if !viewModel.viewFlow.isSearching {
                    
                    viewModel.trigger(.processedTappedSearch)
                } else {
                    viewModel.trigger(.processedTappedStopSearch)
                }
            } label: {
                Text(viewModel.viewFlow.isSearching ? "Отменить поиск" : "Начать поиск")
                    .font(.golos(size: 16))
                    .foregroundStyle(.foreground)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            }
            .frame(width: 170)
            .background(Color(hex: "95E9E3"))
            .cornerRadius(20)
            .padding(.bottom, 8)
        }
        .overlay {
            if viewModel.viewFlow.isSearchEdned {
                Color.black.opacity(0.3)
                    .frame(maxWidth: .infinity)
                    .padding(.top, -layoutManager.safeAreaInsets.top)
                    .ignoresSafeArea()
                    .overlay(alignment: .bottom) {
                        BorderProgressBar(value: .constant(15.0)) {
                            
                            VStack {
                                Text("Найдено: \(viewModel.viewFlow.devicesGroup.devices.count)")
                                .font(.golos(size: 16))
                                
                                let lottieSize = layoutManager.orientation == .portrait ? layoutManager.viewSize.width / 4 : layoutManager.viewSize.height / 4
                                
                                LottieView(animation: .named("WiFiSearch"))
                                    .configure(\.contentMode, to: .scaleAspectFit)
                                    .frame(width: lottieSize, height: lottieSize)
                                
                                Button {
                                    viewModel.trigger(.processedTappedCloseEndedView)
                                } label: {
                                    Text("Закрыть")
                                        .font(.golos(size: 16))
                                        .foregroundStyle(.foreground)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                }
                                .background(Color(hex: "95E9E3"))
                                .cornerRadius(20)
                                
                            }
                            .frame(width: 170)
                        }
                        .padding(.bottom, 8)
                    }
            }
        }
    }
    
    var devicesView: some View {
        ForEach(viewModel.viewFlow.devicesGroup.devices, id: \.self) { value in
            deviceView(value: value)
        }
    }
    
    func deviceView(value: LanDeviceModel) -> some View {
        WifiDeviceCardView(device: value)
    }
    
    var oldDevicesView: some View {
        CustomExpandableView(text: "Прошлые результаты ") {
            ForEach(viewModel.viewFlow.oldGroups, id: \.self) { group in
                if group.devices.isEmpty {
                    EmptyView()
                } else {
                    Text(group.timestampString ?? "Время")
                        .padding(.horizontal)
                        .font(.golos(size: 16))
                    
                    ForEach(group.devices, id: \.uuid) { value in
                        deviceView(value: value)
                    }
                }
            }
        }
    }
}

struct Wifi_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = WifiViewModel()
        viewModel.viewFlow.title = "1243.3324.23432"
        let devices: [LanDeviceModel] = [
            LanDeviceModel(uuid: UUID(), name: "Роутер", ipAddress: "192.168.0.1", mac: "AA:BB:CC:DD:EE:01", brand: "TP-Link"),
            LanDeviceModel(uuid: UUID(), name: "Ноутбук", ipAddress: "192.168.0.101", mac: "AA:BB:CC:DD:EE:02", brand: "Apple"),
            LanDeviceModel(uuid: UUID(), name: "Смартфон", ipAddress: "192.168.0.102", mac: "AA:BB:CC:DD:EE:03", brand: "Samsung"),
            LanDeviceModel(uuid: UUID(), name: "IP-камера", ipAddress: "192.168.0.150", mac: "AA:BB:CC:DD:EE:04", brand: "Xiaomi"),
            LanDeviceModel(uuid: UUID(), name: "Принтер", ipAddress: "192.168.0.200", mac: "AA:BB:CC:DD:EE:05", brand: "HP")
        ]
//        viewModel.viewFlow.devicesGroup = .init(devices: devices, timestamp: Date())
        viewModel.viewFlow.oldGroups.append(.init(devices: devices, timestamp: Date()))
        return PreviewManager.showPreviews(for: [
            NavigationView {
                WifiView(viewModel: viewModel)
            }
            .asPreview()
        ])
    }
}

struct WifiDeviceCardView: View {
    let device: LanDeviceModel
    @State private var isPressed = false
    @State private var reveal = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Имя: \(device.name)")
                .font(.golos(size: 16))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text("IP: \(device.ipAddress)")
                .font(.golos(size: 14))
                .foregroundColor(.gray)
            
            Text("MAC: \(device.mac)")
                .font(.golos(size: 14))
                .foregroundColor(.gray)
                .overlay {
                    if reveal {
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .padding(.horizontal, -8)
                            .cornerRadius(4)
                            .animation(.easeInOut(duration: 1.2), value: reveal)
                    }
                }
                .onTapGesture {
                    reveal.toggle()
                }

            Text("Бренд: \(device.brand == "" ? "Отсутствует" : device.brand)")
                .font(.golos(size: 14))
                .foregroundColor(.gray)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(hex: "#FBFFFF"))
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(isPressed ? Color(hex: "#FBFFFF") : .gray.opacity(0.2), lineWidth: 1)
        )
        .scaleEffect(isPressed ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .onTapGesture {
            isPressed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                isPressed = false
            }
        }
        .padding(.horizontal)
    }
}
