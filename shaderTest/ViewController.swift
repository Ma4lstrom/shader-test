
import UIKit
import MetalKit

class ViewController: UIViewController {
    var mtkView: MTKView!
    var renderer: MetalRenderer!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        mtkView = MTKView(frame: view.bounds)
        
        view.addSubview(mtkView)
        
        mtkView.device = MTLCreateSystemDefaultDevice()
        
            
        renderer = MetalRenderer(mtkView: mtkView)
        
    }
}
