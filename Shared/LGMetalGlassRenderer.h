#import <UIKit/UIKit.h>
#import <MetalKit/MetalKit.h>

NS_ASSUME_NONNULL_BEGIN

/// iOS 12-compatible Objective-C host for the LiquidGlassKit Metal fragment shader.
/// Supply a snapshot of the content behind this view with -setBackdropImage:.
@interface LGMetalGlassRenderer : UIView <MTKViewDelegate>
@property (nonatomic, strong, nullable) UIImage *backdropImage;
@property (nonatomic, assign) CGFloat glassCornerRadius;
@property (nonatomic, assign) CGFloat glassThickness;
@property (nonatomic, assign) CGFloat refractiveIndex;
@property (nonatomic, assign) CGFloat dispersionStrength;
@property (nonatomic, assign, getter=isSpecularEnabled) BOOL specularEnabled;
@property (nonatomic, assign) CGFloat specularOpacity;
@property (nonatomic, strong, nullable) UIColor *materialTintColor;
- (void)setBackdropImage:(nullable UIImage *)image;
- (void)refresh;
@end

NS_ASSUME_NONNULL_END
