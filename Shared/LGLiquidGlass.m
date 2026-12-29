#import "LGLiquidGlass.h"
#import "LGSharedUI.h"
#import "LGSharedDefs.h"
#import "LGMetalGlassRenderer.h"

#import <objc/runtime.h>
#import <QuartzCore/QuartzCore.h>

NSString * const LGLiquidGlassErrorDomain = @"dylv.liquidass.liquid-glass";

@interface LGLiquidGlassView ()
@property (nonatomic, strong, readwrite) LGMetalGlassRenderer *glass;
@property (nonatomic, copy, readwrite) NSDictionary<NSString *, id> *lgParameters;
@property (nonatomic, copy, readwrite) NSString *lgIdentifier;
@end

@implementation LGLiquidGlassView {
    BOOL _retryScheduled;
    CGFloat _lgBackdropZoom;
    NSMutableArray<CALayer *> *_radiusObservedLayers;
    CGRect _lastCapturedFrame;
    __weak UIView *_lastCapturedSuperview;
}

- (CGFloat)lgResolvedRadius {
    if (_lgCornerRadius > 0.0) return _lgCornerRadius;
    if (self.layer.cornerRadius > 0.0) return self.layer.cornerRadius;
    return self.superview.layer.cornerRadius;
}


+ (nullable instancetype)glassWithFrame:(CGRect)frame
                             identifier:(NSString *)identifier
                             parameters:(nullable NSDictionary<NSString *, id> *)parameters
                                  error:(NSError **)error {
    NSMutableDictionary *merged = [LGCustomViewDefaultConfiguration(@"") mutableCopy];
    for (NSString *key in @[ @"BezelWidth", @"GlassThickness", @"RefractionScale", @"RefractiveIndex", @"DispersionEnabled",
                             @"DispersionStrength", @"SpecularOpacity", @"Blur", @"LightTintColor", @"DarkTintColor" ])
        if (parameters[key]) merged[key] = parameters[key];

    LGLiquidGlassView *view = [[self alloc] initWithFrame:frame];
    if (!view) return nil;
    view.lgIdentifier = identifier;
    view.lgParameters = merged;
    [view attachGlass];
    view.glass.glassThickness = [merged[@"GlassThickness"] respondsToSelector:@selector(doubleValue)] ? [merged[@"GlassThickness"] doubleValue] : 10.0;
    view.glass.refractiveIndex = [merged[@"RefractiveIndex"] respondsToSelector:@selector(doubleValue)] ? [merged[@"RefractiveIndex"] doubleValue] : 1.45;
    view.glass.dispersionStrength = [merged[@"DispersionStrength"] respondsToSelector:@selector(doubleValue)] ? [merged[@"DispersionStrength"] doubleValue] : 0.02;
    view.glass.specularOpacity = [merged[@"SpecularOpacity"] respondsToSelector:@selector(doubleValue)] ? [merged[@"SpecularOpacity"] doubleValue] : 0.15;
    view.glass.specularEnabled = [merged[@"SpecularOpacity"] respondsToSelector:@selector(doubleValue)] ? [merged[@"SpecularOpacity"] doubleValue] > 0.0 : YES;
    __weak LGLiquidGlassView *weakView = view;
    dispatch_async(dispatch_get_main_queue(), ^{ [weakView attachGlass]; });
    return view;
}

- (void)attachGlass {
    if (!self.glass) {
        self.glass = [[LGMetalGlassRenderer alloc] initWithFrame:self.bounds];
        self.glass.userInteractionEnabled = NO;
        [self addSubview:self.glass];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"LGLiveBackdropViewFilterDidAttach" object:self.glass];
    }
    self.glass.frame = self.bounds;
    self.glass.glassCornerRadius = [self lgResolvedRadius];
    self.glass.layer.masksToBounds = YES;
    [self lgCaptureBackdropForMetalRenderer];
}

- (void)lgCaptureBackdropForMetalRenderer {
    UIView *container = self.superview;
    if (!container || CGRectIsEmpty(container.bounds) || !self.glass) return;
    CGRect frame = [self convertRect:self.bounds toView:container];
    if (_lastCapturedSuperview == container && CGRectEqualToRect(_lastCapturedFrame, frame)) return;
    _lastCapturedSuperview = container;
    _lastCapturedFrame = frame;
    CGFloat scale = self.window.screen.scale ?: UIScreen.mainScreen.scale;
    BOOL wasHidden = self.hidden;
    self.hidden = YES;
    UIGraphicsBeginImageContextWithOptions(container.bounds.size, NO, scale);
    CGContextRef context = UIGraphicsGetCurrentContext();
    if (context) [container.layer renderInContext:context];
    UIImage *snapshot = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    self.hidden = wasHidden;
    if (snapshot) {
        CGImageRef imageRef = snapshot.CGImage;
        if (imageRef) {
            CGFloat zoom = MAX(1.0, _lgBackdropZoom > 0.0 ? _lgBackdropZoom : 1.0);
            CGFloat w = frame.size.width * scale / zoom;
            CGFloat h = frame.size.height * scale / zoom;
            CGFloat x = frame.origin.x * scale + (frame.size.width * scale - w) * 0.5;
            CGFloat y = frame.origin.y * scale + (frame.size.height * scale - h) * 0.5;
            CGRect crop = CGRectMake(x, y, w, h);
            CGImageRef cropped = CGImageCreateWithImageInRect(imageRef, crop);
            if (cropped) {
                UIImage *backdrop = [UIImage imageWithCGImage:cropped scale:scale orientation:UIImageOrientationUp];
                [self.glass setBackdropImage:backdrop];
                CGImageRelease(cropped);
            }
        }
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self attachGlass];
}

- (void)lgUpdateRadiusObservation {
    NSMutableArray<CALayer *> *want = [NSMutableArray array];
    if (self.layer) [want addObject:self.layer];
    if (self.superview.layer) [want addObject:self.superview.layer];
    if ([want isEqualToArray:_radiusObservedLayers]) return;

    for (CALayer *layer in _radiusObservedLayers) {
        [layer removeObserver:self forKeyPath:@"cornerRadius"];
    }
    _radiusObservedLayers = [want mutableCopy];
    for (CALayer *layer in _radiusObservedLayers) {
        [layer addObserver:self forKeyPath:@"cornerRadius"
                   options:NSKeyValueObservingOptionNew context:NULL];
    }
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object
                        change:(NSDictionary *)change context:(void *)context {
    if (object == self.layer || object == self.superview.layer) {
        self.glass.layer.cornerRadius = [self lgResolvedRadius];
        self.glass.glassCornerRadius = [self lgResolvedRadius];
        [self lgCaptureBackdropForMetalRenderer];
        return;
    }
    [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
}

- (void)dealloc {
    for (CALayer *layer in _radiusObservedLayers) {
        [layer removeObserver:self forKeyPath:@"cornerRadius"];
    }
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (!self.window) return;
    [self lgUpdateRadiusObservation];
    [self attachGlass];
    if (_retryScheduled) return;
    _retryScheduled = YES;
    __weak LGLiquidGlassView *weakSelf = self;
    for (NSNumber *delay in @[ @0.25, @1.0, @3.0 ]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay.doubleValue * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            [weakSelf attachGlass];
        });
    }
}

#pragma mark - Properties

- (void)setLgCornerRadius:(CGFloat)radius {
    _lgCornerRadius = radius;
    self.layer.cornerRadius = radius;
    self.glass.glassCornerRadius = radius;
    [self lgCaptureBackdropForMetalRenderer];
}

- (void)setLgSpecularEnabled:(BOOL)enabled {
    _lgSpecularEnabled = enabled;
    self.glass.specularEnabled = enabled;
}

- (void)setLgSpecularOpacity:(CGFloat)opacity {
    _lgSpecularOpacity = opacity;
    self.glass.specularOpacity = opacity;
}

- (void)setLgBackdropZoom:(CGFloat)zoom {
    _lgBackdropZoom = MAX(1.0, zoom);
    _lastCapturedSuperview = nil;
    [self lgCaptureBackdropForMetalRenderer];
}

- (void)lgRefresh {
    _lastCapturedSuperview = nil;
    [self attachGlass];
}

@end

__attribute__((visibility("default")))
UIView *LGLiquidGlassViewCreate(CGRect frame, NSString *identifier,
                                NSDictionary<NSString *, id> *parameters,
                                NSError **error) {
    return [LGLiquidGlassView glassWithFrame:frame
                                  identifier:identifier
                                  parameters:parameters
                                       error:error];
}
