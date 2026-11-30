// SPDX-License-Identifier: AGPL-3.0-only
// Copyright (c) 2026 MainasuK

#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>
#import <objc/runtime.h>

static void (*originalRender)(id, SEL, void *);
static void compatibleRender(id renderer, SEL selector, void *frame) {
    if (!objc_getAssociatedObject(renderer, @selector(compatibleRender))) {
        CAMetalLayer *layer = [renderer valueForKey:@"_layer"];
        id<MTLDevice> device = layer.device;
        // The client supplies video-range NV12. Compile a standard BT.709
        // conversion because the bundled direct pipeline renders gray on A18 Pro.
        NSString *source =
            @"#include <metal_stdlib>\n"
             "using namespace metal;\n"
             "struct Vertex { float4 position [[position]]; float2 uv; };\n"
             "vertex Vertex cv_vertex(uint index [[vertex_id]]) {\n"
             "    float2 positions[3] = {float2(-1,-1), float2(3,-1), float2(-1,3)};\n"
             "    float2 p = positions[index];\n"
             "    Vertex output;\n"
             "    output.position = float4(p, 0, 1);\n"
             "    output.uv = float2((p.x+1)*0.5, (1-p.y)*0.5);\n"
             "    return output;\n"
             "}\n"
             "fragment float4 cv_fragment(Vertex input [[stage_in]],\n"
             "    texture2d<float> y [[texture(0)]],\n"
             "    texture2d<float> uv [[texture(1)]]) {\n"
             "    constexpr sampler s(filter::linear, address::clamp_to_edge);\n"
             "    float luma = (y.sample(s,input.uv).r-16.0/255.0)*255.0/219.0;\n"
             "    float2 chroma = (uv.sample(s,input.uv).rg-128.0/255.0)*255.0/224.0;\n"
             "    return float4(luma+1.5748*chroma.y,\n"
             "        luma-0.187324*chroma.x-0.468124*chroma.y,\n"
             "        luma+1.8556*chroma.x, 1);\n"
             "}\n";
        NSError *error = nil;
        id<MTLLibrary> library = [device newLibraryWithSource:source options:nil error:&error];
        MTLRenderPipelineDescriptor *descriptor = [MTLRenderPipelineDescriptor new];
        descriptor.vertexFunction = [library newFunctionWithName:@"cv_vertex"];
        descriptor.fragmentFunction = [library newFunctionWithName:@"cv_fragment"];
        descriptor.colorAttachments[0].pixelFormat = layer.pixelFormat;
        id<MTLRenderPipelineState> pipeline = library ? [device newRenderPipelineStateWithDescriptor:descriptor error:&error] : nil;
        if (pipeline) {
            [renderer setValue:pipeline forKey:@"_direct_pipeline_state"];
            NSLog(@"[GenshinColorFix] Installed standard NV12 conversion");
        } else {
            NSLog(@"[GenshinColorFix] Pipeline creation failed: %@", error);
        }
        objc_setAssociatedObject(renderer, @selector(compatibleRender), @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    originalRender(renderer, selector, frame);
}
__attribute__((constructor)) static void installColorFix(void) {
    @autoreleasepool {
        if (![NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.hoyoverse.cloudgames.GenshinImpact"] ||
            !NSProcessInfo.processInfo.isMacCatalystApp) {
            return;
        }
        Class cls = NSClassFromString(@"MetalRenderer");
        SEL sel = NSSelectorFromString(@"render:");
        Method method = class_getInstanceMethod(cls, sel);
        if (method) {
            originalRender = (void (*)(id, SEL, void *))method_getImplementation(method);
            class_replaceMethod(cls, sel, (IMP)compatibleRender, method_getTypeEncoding(method));
        }
    }
}
