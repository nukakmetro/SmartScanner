//
//  BluetoothView.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI
import Lottie

struct BluetoothView: View {
    
    @StateObject var viewModel: BluetoothViewModel = BluetoothViewModel()
    @EnvironmentObject var layoutManager: LayoutManager
    
    var body: some View {
        VStack {
            VStack(alignment: .leading) {
                Text("Поиск Bluetooth")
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
                BorderProgressBar(value: $viewModel.viewFlow.timeCounter) {
                    
                    VStack {
                        Text("Идет поиск Bluetooth устройств")
                            .font(.golos(size: 16))
                        
                        let lottieSize = layoutManager.orientation == .portrait ? layoutManager.viewSize.width / 4 : layoutManager.viewSize.height / 4
                        
                        LottieView(animation: .named("BluetoothSearch"))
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
            .disabled(viewModel.viewFlow.isNotAccess)
            .opacity(viewModel.viewFlow.isNotAccess ? 0.5 : 1)
        }
//        .fullScreenCover(isPresented: $viewModel.viewFlow.isSearchEdned) {
//            AlertView(showBackground: $viewModel.viewFlow.showBackground){
//                BorderProgressBar(value: .constant(15.0)) {
//                    
//                    VStack {
//                        Text("Найдено: \(viewModel.viewFlow.devicesGroup.devices.count)")
//                        .font(.golos(size: 16))
//                        
//                        let lottieSize = layoutManager.orientation == .portrait ? layoutManager.viewSize.width / 4 : layoutManager.viewSize.height / 4
//                        
//                        LottieView(animation: .named("BluetoothSearch"))
//                            .configure(\.contentMode, to: .scaleAspectFit)
//                            .frame(width: lottieSize, height: lottieSize)
//                        
//                        Button {
//                            viewModel.trigger(.processedTappedCloseEndedView)
//                        } label: {
//                            Text("Закрыть")
//                                .font(.golos(size: 16))
//                                .foregroundStyle(.foreground)
//                                .padding(.horizontal, 16)
//                                .padding(.vertical, 12)
//                        }
//                        .background(Color(hex: "95E9E3"))
//                        .cornerRadius(20)
//                        
//                    }
//                    .frame(width: 170)
//                }
//            }
//        }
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
                                
                                LottieView(animation: .named("BluetoothSearch"))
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
        .alert(
            "Нет доступа к Bluetooth",
            isPresented: $viewModel.viewFlow.showBluetoothAlert
        ) {
            Button("Отмена", role: .cancel) {}
            Button("Настройки") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("Разрешите доступ к Bluetooth в настройках приложения")
        }
    }
    
    var devicesView: some View {
        ForEach(viewModel.viewFlow.devicesGroup.devices.indices, id: \.self) { index in
            let value = viewModel.viewFlow.devicesGroup.devices[index]
            deviceView(value: value)
        }
    }
    
    func deviceView(value: BluetootDeviceModel) -> some View {
        DeviceCardView(device: value)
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

struct BluetoothView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = BluetoothViewModel()
        viewModel.viewFlow.isSearching = false
//        viewModel.viewFlow.isSearchEdned = true
        // Пример устройств
        let device1 = BluetootDeviceModel(
            uuid: UUID(),
            name: "Device 1",
            rssi: -40,
            status: .connected
        )

        let device2 = BluetootDeviceModel(
            uuid: UUID(),
            name: "Device 2",
            rssi: -55,
            status: .disconnected
        )

        let device3 = BluetootDeviceModel(
            uuid: UUID(),
            name: "nil",
            rssi: -60,
            status: .connecting
        )

        // Массив устройств
        let bluetoothDevices: [BluetootDeviceModel] = [device1, device2, device3]
//        viewModel.viewFlow.devicesGroup.devices = bluetoothDevices
//        viewModel.viewFlow.oldGroups.append(.init(devices: bluetoothDevices, timestamp: Date()))
        return PreviewManager.showPreviews(for: [
            NavigationView {
                BluetoothView(viewModel: viewModel)
            }
            .asPreview()
        ])
    }
}

struct BorderProgressBar<Content: View>: View {

    @Binding var value: CGFloat // текущее значение
    var maxValue: CGFloat = 15  // максимум
    var content: () -> Content   // внутренняя вьюшка
    
    @State private var isPressed = false

    var body: some View {
        let progress = min(value / maxValue, 1.0) // нормализация 0…1
        
        // Контент внутри рамки
        content()
            .padding()
//            .frame(maxWidth: size)
            .background(.regularMaterial)
            .cornerRadius(18)
            .overlay {
                // Фоновая рамка
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 4)
            }
            .overlay {
                // Прогресс по рамке
                RoundedRectangle(cornerRadius: 18)
                    .trim(from: 0, to: progress)
                    .stroke(Color(hex: "5EDED4"), style: StrokeStyle(lineWidth: 3, lineCap: .round))
//                    .rotationEffect(.degrees(-90))
            }
            .scaleEffect(isPressed ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: isPressed)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        isPressed = true
                    }
                    .onEnded { _ in
                        isPressed = false
                    }
            )
    }
}

struct DeviceCardView: View {
    let device: BluetootDeviceModel
    @State private var isPressed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Имя: \(device.name)")
                .font(.golos(size: 14))
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
            let rssi = device.rssi
            Text("rssi: \(rssi == nil ? "Отсутствует" : String(rssi ?? 0))")
                .font(.golos(size: 14))
                .multilineTextAlignment(.leading)
                .foregroundColor(.gray)

            if let status = device.status?.description {
                Text("Статус: \(status)")
                    .font(.golos(size: 14))
                    .foregroundColor(.gray)

            }
        }
        .frame(maxWidth: .infinity)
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
