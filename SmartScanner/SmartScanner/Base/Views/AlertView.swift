import SwiftUI

struct AlertView<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var layoutManager: LayoutManager

    @State private var offsetY: CGFloat = 0
    @State private var selectedImageIndex: Int = -1
    @Binding var showBackground: Bool
    var content: () -> Content
    
    private var spaceHeight: CGFloat {
        layoutManager.safeAreaInsets.bottom + 50
    }
    
    var body: some View {
        BackgroundClearView(showBackground: $showBackground) {
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 8) {

                    content()
                        .frame(maxWidth: .infinity)

                }
                .offset(y: offsetY)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            if value.translation.height > 0 {
                                offsetY = value.translation.height
                                withAnimation {
                                    showBackground = false
                                }
                            } else {
                                withAnimation {
                                    showBackground = true
                                }
                            }
                        }
                        .onEnded { value in
                            if value.translation.height > 150 {
                                withAnimation {
                                    offsetY = UIScreen.main.bounds.height
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    dismiss()
                                }
                            } else {
                                withAnimation(.spring()) {
                                    offsetY = 0
                                    showBackground = true
                                }
                            }
                        }
                )
                
                Spacer()
                    .frame(height: spaceHeight)
            }
        }
    }
}

struct SelectImageView_Previews: PreviewProvider {
    
    static var previews: some View {
        PreviewManager.showPreviews(for: [
            AlertView(showBackground: .constant(true)) {
                Text("vvdfvfd")
            }
                .environmentObject(LayoutManager(previewMode: true))
                .asPreview()
        ])
    }
}
