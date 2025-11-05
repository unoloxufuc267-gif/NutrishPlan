// MARK: - ImagePicker.swift

import SwiftUI
import PhotosUI

struct ImagePicker: View {
    @Binding var imageData: Data?
    
    @State private var selectedItem: PhotosPickerItem?
    
    var body: some View {
        PhotosPicker(selection: $selectedItem, matching: .images) {
            Group {
                if let imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.secondaryAccentColor)
                        .frame(width: 120, height: 120)
                        .overlay(
                            Image(systemName: "camera.fill")
                                .font(.largeTitle)
                                .foregroundColor(.white)
                        )
                }
            }
            .overlay(
                Circle()
                    .stroke(Color.accentColor, lineWidth: 2)
            )
        }
        .onChange(of: selectedItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    imageData = data
                }
            }
        }
    }
}
