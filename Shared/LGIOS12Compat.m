#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

// Compatibility shims for APIs introduced after iOS 12. The package is
// intentionally restricted to iOS 12, so these selectors are absent natively.
static const void *kLGIOS12CornerCurveKey = &kLGIOS12CornerCurveKey;

@implementation CALayer (LGIOS12CornerCurve)
- (NSString *)cornerCurve {
    return objc_getAssociatedObject(self, kLGIOS12CornerCurveKey) ?: @"circular";
}
- (void)setCornerCurve:(NSString *)cornerCurve {
    objc_setAssociatedObject(self, kLGIOS12CornerCurveKey, [cornerCurve copy], OBJC_ASSOCIATION_COPY_NONATOMIC);
}
@end


@implementation UIColor (LGIOS12SystemColors)
+ (UIColor *)systemBlueColor { return [UIColor colorWithRed:0.00 green:0.48 blue:1.00 alpha:1.0]; }
+ (UIColor *)systemRedColor { return [UIColor colorWithRed:1.00 green:0.23 blue:0.19 alpha:1.0]; }
+ (UIColor *)systemGreenColor { return [UIColor colorWithRed:0.20 green:0.78 blue:0.35 alpha:1.0]; }
+ (UIColor *)systemGrayColor { return [UIColor colorWithWhite:0.56 alpha:1.0]; }
+ (UIColor *)systemBackgroundColor { return [UIColor whiteColor]; }
+ (UIColor *)systemGroupedBackgroundColor { return [UIColor colorWithWhite:0.95 alpha:1.0]; }
+ (UIColor *)secondarySystemGroupedBackgroundColor { return [UIColor whiteColor]; }
+ (UIColor *)tertiarySystemFillColor { return [UIColor colorWithWhite:0.50 alpha:0.16]; }
+ (UIColor *)tertiaryLabelColor { return [UIColor colorWithWhite:0.45 alpha:0.55]; }
+ (UIColor *)labelColor { return [UIColor blackColor]; }
+ (UIColor *)separatorColor { return [UIColor colorWithWhite:0.22 alpha:0.29]; }
+ (UIColor *)secondaryLabelColor { return [UIColor colorWithWhite:0.24 alpha:0.60]; }
@end
