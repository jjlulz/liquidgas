#import "LGMetalGlassRenderer.h"
#import <simd/simd.h>
#import <string.h>
#import <stdint.h>
#include <notify.h>

// Layout mirrors ShaderUniforms in LiquidGlassKit's LiquidGlassFragment.metal.
typedef struct {
    vector_float2 resolution;
    float contentsScale;
    vector_float2 touchPoint;
    float shapeMergeSmoothness;
    float cornerRadius;
    float cornerRoundnessExponent;
    vector_float4 materialTint;
    float glassThickness;
    float refractiveIndex;
    float dispersionStrength;
    float fresnelDistanceRange;
    float fresnelIntensity;
    float fresnelEdgeSharpness;
    float glareDistanceRange;
    float glareAngleConvergence;
    float glareOppositeSideBias;
    float glareIntensity;
    float glareEdgeSharpness;
    float glareDirectionOffset;
    int32_t rectangleCount;
    vector_float4 rectangles[16];
} LGMetalShaderUniforms;

@interface LGMetalGlassRenderer ()
@property (nonatomic, strong) MTKView *metalView;
@property (nonatomic, strong) id<MTLDevice> device;
@property (nonatomic, strong) id<MTLCommandQueue> commandQueue;
@property (nonatomic, strong) id<MTLRenderPipelineState> pipeline;
@property (nonatomic, strong) id<MTLTexture> backdropTexture;
@property (nonatomic, strong) id<MTLBuffer> uniformsBuffer;
@end

static id<MTLDevice> LGMetalSharedDevice(void) {
    static id<MTLDevice> device;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ device = MTLCreateSystemDefaultDevice(); });
    return device;
}

static id<MTLRenderPipelineState> LGMetalSharedPipeline(id<MTLDevice> device) {
    static id<MTLRenderPipelineState> pipeline;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        if (!device) return;
        NSString *base = @"/Library/MobileSubstrate/DynamicLibraries/LiquidAssLiquidGlass";
        NSString *vertexSource = [NSString stringWithContentsOfFile:[base stringByAppendingString:@"Vertex.metal"]
                                                           encoding:NSUTF8StringEncoding error:nil];
        NSString *fragmentSource = [NSString stringWithContentsOfFile:[base stringByAppendingString:@".metal"]
                                                             encoding:NSUTF8StringEncoding error:nil];
        if (!vertexSource || !fragmentSource) return;
        NSError *error = nil;
        id<MTLLibrary> vertexLibrary = [device newLibraryWithSource:vertexSource options:nil error:&error];
        id<MTLLibrary> fragmentLibrary = [device newLibraryWithSource:fragmentSource options:nil error:&error];
        id<MTLFunction> vertex = [vertexLibrary newFunctionWithName:@"fullscreenQuad"];
        id<MTLFunction> fragment = [fragmentLibrary newFunctionWithName:@"liquidGlassEffect"];
        if (!vertex || !fragment) return;
        MTLRenderPipelineDescriptor *descriptor = [MTLRenderPipelineDescriptor new];
        descriptor.vertexFunction = vertex;
        descriptor.fragmentFunction = fragment;
        descriptor.colorAttachments[0].pixelFormat = MTLPixelFormatBGRA8Unorm;
        pipeline = [device newRenderPipelineStateWithDescriptor:descriptor error:&error];
    });
    return pipeline;
}

@implementation LGMetalGlassRenderer

+ (Class)layerClass { return [CALayer class]; }

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    _glassCornerRadius = 18.0;
    _glassThickness = 10.0;
    _refractiveIndex = 1.45;
    _dispersionStrength = 0.02;
    _specularEnabled = YES;
    _specularOpacity = 0.15;
    _materialTintColor = [UIColor colorWithWhite:1.0 alpha:0.12];
    self.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.12];
    self.opaque = NO;
    [self lg_setupMetal];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (!self) return nil;
    _glassCornerRadius = 18.0;
    _glassThickness = 10.0;
    _refractiveIndex = 1.45;
    _dispersionStrength = 0.02;
    _specularEnabled = YES;
    _specularOpacity = 0.15;
    _materialTintColor = [UIColor colorWithWhite:1.0 alpha:0.12];
    self.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.12];
    self.opaque = NO;
    [self lg_setupMetal];
    return self;
}

- (void)lg_setupMetal {
    self.device = LGMetalSharedDevice();
    if (!self.device) return; // Metal unavailable: leave a translucent fallback, never crash SpringBoard.
    self.pipeline = LGMetalSharedPipeline(self.device);
    if (!self.pipeline) return;
    self.commandQueue = [self.device newCommandQueue];
    if (!self.commandQueue) return;
    self.uniformsBuffer = [self.device newBufferWithLength:sizeof(LGMetalShaderUniforms)
                                                   options:MTLResourceStorageModeShared];
    if (!self.uniformsBuffer) return;

    self.metalView = [[MTKView alloc] initWithFrame:self.bounds device:self.device];
    self.metalView.delegate = self;
    self.metalView.framebufferOnly = YES;
    self.metalView.colorPixelFormat = MTLPixelFormatBGRA8Unorm;
    self.metalView.clearColor = MTLClearColorMake(0, 0, 0, 0);
    self.metalView.opaque = NO;
    self.metalView.backgroundColor = [UIColor clearColor];
    self.metalView.enableSetNeedsDisplay = YES;
    self.metalView.paused = YES;
    self.metalView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:self.metalView];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.metalView.frame = self.bounds;
    [self refresh];
}

- (void)setBackdropImage:(UIImage *)image {
    _backdropImage = image;
    self.backdropTexture = nil;
    CGImageRef cgImage = image.CGImage;
    if (cgImage && self.device) {
        NSDictionary *options = @{ MTKTextureLoaderOptionSRGB: @NO,
                                   MTKTextureLoaderOptionTextureUsage: @(MTLTextureUsageShaderRead) };
        NSError *error = nil;
        MTKTextureLoader *loader = [[MTKTextureLoader alloc] initWithDevice:self.device];
        self.backdropTexture = [loader newTextureWithCGImage:cgImage options:options error:&error];
    }
    [self refresh];
}

- (void)setGlassCornerRadius:(CGFloat)value { _glassCornerRadius = MAX(0, value); [self refresh]; }
- (void)setGlassThickness:(CGFloat)value { _glassThickness = MAX(0, value); [self refresh]; }
- (void)setRefractiveIndex:(CGFloat)value { _refractiveIndex = MAX(1.0, value); [self refresh]; }
- (void)setDispersionStrength:(CGFloat)value { _dispersionStrength = MAX(0, value); [self refresh]; }
- (void)setSpecularEnabled:(BOOL)value { _specularEnabled = value; [self refresh]; }
- (void)setSpecularOpacity:(CGFloat)value { _specularOpacity = MIN(1.0, MAX(0.0, value)); [self refresh]; }
- (void)setMaterialTintColor:(UIColor *)value { _materialTintColor = value; [self refresh]; }

- (void)refresh {
    if (!self.uniformsBuffer || !self.metalView) return;
    CGFloat scale = self.contentScaleFactor > 0 ? self.contentScaleFactor : UIScreen.mainScreen.scale;
    LGMetalShaderUniforms uniforms = {0};
    uniforms.resolution = (vector_float2){ (float)(self.bounds.size.width * scale), (float)(self.bounds.size.height * scale) };
    uniforms.contentsScale = (float)scale;
    uniforms.shapeMergeSmoothness = 0.2f;
    uniforms.cornerRadius = (float)self.glassCornerRadius;
    uniforms.cornerRoundnessExponent = 4.0f;
    uniforms.glassThickness = (float)self.glassThickness;
    uniforms.refractiveIndex = (float)self.refractiveIndex;
    uniforms.dispersionStrength = (float)self.dispersionStrength;
    uniforms.fresnelDistanceRange = 70.0f;
    uniforms.fresnelIntensity = self.specularEnabled ? (float)self.specularOpacity : 0.0f;
    uniforms.fresnelEdgeSharpness = 2.0f;
    uniforms.glareDistanceRange = 30.0f;
    uniforms.glareAngleConvergence = 0.1f;
    uniforms.glareOppositeSideBias = 1.0f;
    uniforms.glareIntensity = self.specularEnabled ? (float)(self.specularOpacity * 0.8) : 0.0f;
    uniforms.glareEdgeSharpness = 1.0f;
    uniforms.glareDirectionOffset = -0.785398163f;
    uniforms.rectangleCount = 1;
    uniforms.rectangles[0] = (vector_float4){0, 0, (float)self.bounds.size.width, (float)self.bounds.size.height};

    UIColor *tint = self.materialTintColor ?: [UIColor clearColor];
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [tint getRed:&r green:&g blue:&b alpha:&a];
    uniforms.materialTint = (vector_float4){(float)r, (float)g, (float)b, (float)a};
    memcpy(self.uniformsBuffer.contents, &uniforms, sizeof(uniforms));
    [self.metalView setNeedsDisplay];
}

- (void)drawInMTKView:(MTKView *)view {
    if (!self.pipeline || !self.backdropTexture || !self.uniformsBuffer) return;
    MTLRenderPassDescriptor *pass = view.currentRenderPassDescriptor;
    id<CAMetalDrawable> drawable = view.currentDrawable;
    if (!pass || !drawable) return;
    id<MTLCommandBuffer> command = [self.commandQueue commandBuffer];
    if (!command) return;
    id<MTLRenderCommandEncoder> encoder = [command renderCommandEncoderWithDescriptor:pass];
    [encoder setRenderPipelineState:self.pipeline];
    [encoder setFragmentBuffer:self.uniformsBuffer offset:0 atIndex:0];
    [encoder setFragmentTexture:self.backdropTexture atIndex:0];
    [encoder drawPrimitives:MTLPrimitiveTypeTriangleStrip vertexStart:0 vertexCount:4];
    [encoder endEncoding];
    [command presentDrawable:drawable];
    [command commit];
    notify_post("dylv.liquidass/GlassDraws");
}

- (void)mtkView:(MTKView *)view drawableSizeWillChange:(CGSize)size { [self refresh]; }

@end
