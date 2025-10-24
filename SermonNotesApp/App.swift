import SwiftUI

@main
struct SermonScribeApp: App {
    @State private var sermonStore = SermonStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(sermonStore)
        }
    }
}