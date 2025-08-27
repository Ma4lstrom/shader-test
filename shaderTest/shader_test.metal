

#include <metal_stdlib>
using namespace metal;


struct VertexIn {
    float3 position;
};

struct VertexOut {
    float4 position [[position]];
};

struct Uniforms {
    float4x4 mvpMatrix;
};

vertex VertexOut vertex_main(const device VertexIn* vertices [[buffer(0)]],constant Uniforms& uniforms[[buffer(1)]], uint vertexID [[vertex_id]]) {
    VertexOut out;
    float4 pos = float4(vertices[vertexID].position, 1.0);
    out.position = uniforms.mvpMatrix * pos;
    return out;
}

fragment float4 fragment_main() {
    return float4(1,0,1,1);
}
