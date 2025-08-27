

import SwiftUI
import UIKit

struct ViewControllerWrapper: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> ViewController {
        return ViewController()
    }
    
    func updateUIViewController(_ uiViewController: ViewController, context: Context) {}
}

@main
struct shaderTestApp: App {
    var body: some Scene {
        WindowGroup {
            ViewControllerWrapper()
        }
    }
}
