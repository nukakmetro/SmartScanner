//
//  BluetoothView.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI
import Lottie

struct ListView: View {
    
    @StateObject var viewModel: ListViewModel = ListViewModel()
    @EnvironmentObject var layoutManager: LayoutManager
    
    var body: some View {
        VStack {
            
            VStack(alignment: .leading) {
                HStack(alignment: .top) {
                    Text("Поиск")
                        .font(.golos(size: 24))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Button {
                        viewModel.trigger(.processedTappedSearch)
                    } label: {
                        Text("Искать")
                            .font(.golos(size: 16))
                            .foregroundStyle(.foreground)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    }
                    .background(Color(hex: "95E9E3"))
                    .cornerRadius(20)
                    .padding(.bottom, 8)
                }
    
                HStack(spacing: 8) {
                    Picker("Сортировать по", selection: $viewModel.viewFlow.selectedField) {
                        ForEach(SortField.allCases) { field in
                            Text(field.rawValue).tag(field)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    Picker("Порядок", selection: $viewModel.viewFlow.selectedOrder) {
                        ForEach(SortOrder.allCases) { order in
                            Text(order.rawValue).tag(order)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(hex: "DEF5F5"))
            
            ScrollView {
                devices()
            }
        }
        .onAppear {
            viewModel.trigger(.processedOnAppear)
        }
        .background(Color(hex:"#F9FDFD"))
        .overlay(alignment: .bottom) {
            if viewModel.viewFlow.isSearching {
                BorderProgressBar(value: $viewModel.viewFlow.timeCounter) {
                    
                    VStack {
                        Text("Сортируем")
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
    }
    
    func devices() -> some View {
        LazyVStack {
            ForEach(viewModel.viewFlow.devices, id: \.self) { value in
                switch value {
                case .bluetooth(let device):
                    DeviceResultCardView(device: device)
                case .wifi(let device):
                    WifiResultDeviceCardView(device: device)
                }
            }
        }
    }
}

struct ListView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = ListViewModel()
        let devices: [Device] = [
            .bluetooth(.init(uuid: .init(), name: "dscdsc")),
            .wifi(.init(uuid: .init(), name: "dcd", ipAddress: "cvfdv", mac: "fdfv", brand: "cdcdf"))
        ]
        viewModel.viewFlow.devices = devices
        return PreviewManager.showPreviews(for: [
            NavigationView {
                ListView(viewModel: viewModel)
            }
            .asPreview()
        ])
    }
}


struct DeviceResultCardView: View {
    let device: BluetootAppDeviceModel
    @State private var isPressed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Имя: \(device.name)")
                .font(.golos(size: 16))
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
            
            Text("Дата: \(device.dateString ?? "-")")
                .font(.golos(size: 14))
                .foregroundColor(.gray)
            
            Text("Время: \(device.timeString ?? "-")")
                .font(.golos(size: 14))
                .foregroundColor(.gray)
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

struct WifiResultDeviceCardView: View {
    let device: LanAppDeviceModel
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
            
            Text("Дата: \(device.dateString ?? "-")")
                .font(.golos(size: 14))
                .foregroundColor(.gray)
            
            Text("Время: \(device.timeString ?? "-")")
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
