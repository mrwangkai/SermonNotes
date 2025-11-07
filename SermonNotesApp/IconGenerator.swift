import SwiftUI
import UIKit

// MARK: - App Icon Generator
// This generates a beautiful app icon for the Sermon Notes app

struct AppIconView: View {
    var body: some View {
        ZStack {
            // Purple gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.5, green: 0.3, blue: 0.8),  // Purple
                    Color(red: 0.4, green: 0.2, blue: 0.7)   // Darker purple
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 8) {
                // Bible/Book icon
                Image(systemName: "book.fill")
                    .font(.system(size: 340, weight: .medium))
                    .foregroundColor(.white)

                // Small bookmark accent
                Image(systemName: "bookmark.fill")
                    .font(.system(size: 120, weight: .medium))
                    .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.4))
                    .offset(x: 80, y: -180)
            }
        }
    }
}

#if os(iOS)
// Function to render the icon view to an image
@MainActor
func generateAppIcon(size: CGSize) -> UIImage {
    let view = AppIconView()
    let controller = UIHostingController(rootView: view)
    controller.view.bounds = CGRect(origin: .zero, size: size)
    controller.view.backgroundColor = .clear

    let renderer = UIGraphicsImageRenderer(size: size)
    return renderer.image { context in
        controller.view.layer.render(in: context.cgContext)
    }
}

// Generate and save icons
@MainActor
func saveAppIcons() {
    let sizes: [String: CGSize] = [
        "icon-1024": CGSize(width: 1024, height: 1024),  // iOS main
        "icon-180": CGSize(width: 180, height: 180),      // iPhone 3x
        "icon-167": CGSize(width: 167, height: 167),      // iPad Pro
        "icon-152": CGSize(width: 152, height: 152),      // iPad 2x
        "icon-120": CGSize(width: 120, height: 120),      // iPhone 2x
        "icon-76": CGSize(width: 76, height: 76),         // iPad 1x
    ]

    for (name, size) in sizes {
        let image = generateAppIcon(size: size)
        if let data = image.pngData() {
            let filename = "\(name).png"
            print("Generated: \(filename)")
            // In production, save to Assets.xcassets/AppIcon.appiconset/
        }
    }
}
#endif
