
import MetalKit

import simd

extension simd_float4x4 {
    init(rotationAngle angle: Float, axis: float3) {
        let normalizedAxis = normalize(axis)
        let x = normalizedAxis.x
        let y = normalizedAxis.y
        let z = normalizedAxis.z
        let c = cos(angle)
        let s = sin(angle)
        let t = 1 - c

        self.init(columns: (
            float4(t*x*x + c,     t*x*y - s*z, t*x*z + s*y, 0),
            float4(t*x*y + s*z,   t*y*y + c,   t*y*z - s*x, 0),
            float4(t*x*z - s*y,   t*y*z + s*x, t*z*z + c,   0),
            float4(0, 0, 0, 1)
        ))
    }

    init(translation: float3) {
        self = matrix_identity_float4x4
        columns.3 = float4(translation, 1)
    }

    init(perspectiveFov fovY: Float, aspect: Float, nearZ: Float, farZ: Float) {
        let y = 1 / tan(fovY * 0.5)
        let x = y / aspect
        let z = farZ / (nearZ - farZ)
        self.init(columns: (
            float4(x, 0, 0, 0),
            float4(0, y, 0, 0),
            float4(0, 0, z, -1),
            float4(0, 0, z * nearZ, 0)
        ))
    }
}

struct Uniforms {
        var mvpMatrix: simd_float4x4
    }

class MetalRenderer: NSObject, MTKViewDelegate {
    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    var pipelineState: MTLRenderPipelineState!
    let vertexBuffer: MTLBuffer
    let indexBuffer: MTLBuffer
    let uniformBuffer: MTLBuffer
    
    
    
    let vertices: [float3] = [
        float3(-1, -1, -1), //back left bottom 0
        float3(1, -1, -1), //back right bottom 1
        float3(-1, 1, -1), // back top left 2
        float3(1, 1, -1), //back top right 3
        float3(-1, -1, 1), //front bottom left 4
        float3(1, -1, 1), //front bottom right 5
        float3(1, 1, 1), // front top right 6
        float3(-1, 1,1),//front top left 7
    ]
    
    let indices: [UInt16] = [
        4, 5, 6,//front face 1
        6, 7, 4,//front face 2
        1, 0, 2,//back face 1
        2, 3, 1,//back face 2
        0, 4, 7,//left face 1
        7, 2, 0,//left face 2
        5, 1, 3,//right face 1
        3, 6, 5,//right face 2
        7, 6, 3,//top face 1
        3, 2, 7,//top face 2
        0, 1, 5,//bottom face 1
        5, 4, 0,//bottom face 2
    ]

    
    
    
    
    init(mtkView: MTKView) {
        self.device = mtkView.device!
        self.commandQueue = device.makeCommandQueue()!
        guard let buff = device.makeBuffer(bytes: vertices, length: MemoryLayout<float3>.stride * vertices.count, options: []) else {
            fatalError("failed to create vertex buffer")
        }
        
        vertexBuffer = buff
        
        guard let indBuff = device.makeBuffer(bytes: indices, length: indices.count * MemoryLayout<UInt16>.stride, options: []) else {
            fatalError("failed to create index buffer")
        }
        
        indexBuffer = indBuff
        
        guard let uBuffer = device.makeBuffer(length: MemoryLayout<Uniforms>.stride, options: []) else {
            fatalError("failed to create uniform buffer")
        }
        uniformBuffer = uBuffer
        
    
        super.init()
        mtkView.delegate = self
        mtkView.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
                
        let library = device.makeDefaultLibrary()!
        let vertexFunc = library.makeFunction(name: "vertex_main")
        let fragmentFunc = library.makeFunction(name: "fragment_main")
        
        
        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = vertexFunc
        pipelineDescriptor.fragmentFunction = fragmentFunc
        pipelineDescriptor.colorAttachments[0].pixelFormat = mtkView.colorPixelFormat
        
        do {
            pipelineState = try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
        } catch {
            fatalError("Failed to create pipeline state : \(error)")
        }
    }
    
    //MARK: - MTKViewDelegate
    
    func mtkView(_ view: MTKView, drawableSizeWillChange size:CGSize) {}
    
    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let descriptor = view.currentRenderPassDescriptor else {return}
        
        let angle = Float(Date().timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 2 * .pi))
        let rotation = simd_float4x4(rotationAngle: angle, axis: float3(1,0,0))
        let aspect = Float(view.drawableSize.width / view.drawableSize.height)
        let proj = simd_float4x4(perspectiveFov: Float.pi/4, aspect: aspect, nearZ: 0.1, farZ: 100)
        let model = simd_float4x4(translation: float3(0,0,-20)) * rotation
        let mvp = proj * model
        var uniforms = Uniforms(mvpMatrix: mvp)
        uniformBuffer.contents().copyMemory(from: &uniforms, byteCount: MemoryLayout<Uniforms>.stride)
        
        let commandBuffer = commandQueue.makeCommandBuffer()!
        let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor)!
        encoder.setRenderPipelineState(pipelineState)
        encoder.setVertexBuffer(vertexBuffer,offset: 0, index: 0)
        encoder.setVertexBuffer(uniformBuffer, offset: 0 , index: 1)
        encoder.drawIndexedPrimitives(type: .triangle, indexCount: indices.count, indexType: .uint16, indexBuffer: indexBuffer, indexBufferOffset: 0)
        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
