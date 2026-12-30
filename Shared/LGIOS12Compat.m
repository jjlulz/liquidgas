#import "LGIOS12Compat.h"
#import <objc/runtime.h>

// Install shims only when the running OS does not implement the selector.
// This avoids replacing native iOS 13+ dynamic colors or corner-curve behavior.
static const void *kLGIOS12CornerCurveKey = &kLGIOS12CornerCurveKey;

static id LGIOS12GetCornerCurve(CALayer *layer, SEL selector) {
    return objc_getAssociatedObject(layer, kLGIOS12CornerCurveKey) ?: @"circular";
}
static void LGIOS12SetCornerCurve(CALayer *layer, SEL selector, NSString *value) {
    objc_setAssociatedObject(layer, kLGIOS12CornerCurveKey, [value copy] ?: @"circular",
                             OBJC_ASSOCIATION_COPY_NONATOMIC);
}

#define LG_COLOR_SHIM(name, expression) \
    static UIColor *LGIOS12_##name(id cls, SEL selector) { return (expression); }

LG_COLOR_SHIM(SystemBlue, [UIColor colorWithRed:0.00 green:0.48 blue:1.00 alpha:1.0])
LG_COLOR_SHIM(SystemRed, [UIColor colorWithRed:1.00 green:0.23 blue:0.19 alpha:1.0])
LG_COLOR_SHIM(SystemGreen, [UIColor colorWithRed:0.20 green:0.78 blue:0.35 alpha:1.0])
LG_COLOR_SHIM(SystemGray, [UIColor colorWithWhite:0.56 alpha:1.0])
LG_COLOR_SHIM(SystemOrange, [UIColor colorWithRed:1.00 green:0.58 blue:0.00 alpha:1.0])
LG_COLOR_SHIM(SystemIndigo, [UIColor colorWithRed:0.35 green:0.34 blue:0.84 alpha:1.0])
LG_COLOR_SHIM(SystemYellow, [UIColor colorWithRed:1.00 green:0.80 blue:0.00 alpha:1.0])
LG_COLOR_SHIM(SystemPurple, [UIColor colorWithRed:0.69 green:0.32 blue:0.87 alpha:1.0])
LG_COLOR_SHIM(SystemGray5, [UIColor colorWithWhite:0.90 alpha:1.0])
LG_COLOR_SHIM(SystemBackground, [UIColor whiteColor])
LG_COLOR_SHIM(SystemGroupedBackground, [UIColor colorWithWhite:0.95 alpha:1.0])
LG_COLOR_SHIM(SecondarySystemGroupedBackground, [UIColor whiteColor])
LG_COLOR_SHIM(TertiarySystemFill, [UIColor colorWithWhite:0.50 alpha:0.16])
LG_COLOR_SHIM(TertiaryLabel, [UIColor colorWithWhite:0.45 alpha:0.55])
LG_COLOR_SHIM(Label, [UIColor blackColor])
LG_COLOR_SHIM(Separator, [UIColor colorWithWhite:0.22 alpha:0.29])
LG_COLOR_SHIM(SecondaryLabel, [UIColor colorWithWhite:0.24 alpha:0.60])

static void LGIOS12InstallClassColor(Class cls, const char *name, IMP implementation) {
    SEL selector = sel_registerName(name);
    if (!class_getClassMethod(cls, selector))
        class_addMethod(object_getClass(cls), selector, implementation, "@@:");
}

__attribute__((constructor))
static void LGIOS12InstallCompatibilityShims(void) {
    SEL getter = sel_registerName("cornerCurve");
    SEL setter = sel_registerName("setCornerCurve:");
    if (!class_getInstanceMethod(CALayer.class, getter))
        class_addMethod(CALayer.class, getter, (IMP)LGIOS12GetCornerCurve, "@@:");
    if (!class_getInstanceMethod(CALayer.class, setter))
        class_addMethod(CALayer.class, setter, (IMP)LGIOS12SetCornerCurve, "v@:@");

    LGIOS12InstallClassColor(UIColor.class, "systemBlueColor", (IMP)LGIOS12_SystemBlue);
    LGIOS12InstallClassColor(UIColor.class, "systemRedColor", (IMP)LGIOS12_SystemRed);
    LGIOS12InstallClassColor(UIColor.class, "systemGreenColor", (IMP)LGIOS12_SystemGreen);
    LGIOS12InstallClassColor(UIColor.class, "systemGrayColor", (IMP)LGIOS12_SystemGray);
    LGIOS12InstallClassColor(UIColor.class, "systemOrangeColor", (IMP)LGIOS12_SystemOrange);
    LGIOS12InstallClassColor(UIColor.class, "systemIndigoColor", (IMP)LGIOS12_SystemIndigo);
    LGIOS12InstallClassColor(UIColor.class, "systemYellowColor", (IMP)LGIOS12_SystemYellow);
    LGIOS12InstallClassColor(UIColor.class, "systemPurpleColor", (IMP)LGIOS12_SystemPurple);
    LGIOS12InstallClassColor(UIColor.class, "systemGray5Color", (IMP)LGIOS12_SystemGray5);
    LGIOS12InstallClassColor(UIColor.class, "systemBackgroundColor", (IMP)LGIOS12_SystemBackground);
    LGIOS12InstallClassColor(UIColor.class, "systemGroupedBackgroundColor", (IMP)LGIOS12_SystemGroupedBackground);
    LGIOS12InstallClassColor(UIColor.class, "secondarySystemGroupedBackgroundColor", (IMP)LGIOS12_SecondarySystemGroupedBackground);
    LGIOS12InstallClassColor(UIColor.class, "tertiarySystemFillColor", (IMP)LGIOS12_TertiarySystemFill);
    LGIOS12InstallClassColor(UIColor.class, "tertiaryLabelColor", (IMP)LGIOS12_TertiaryLabel);
    LGIOS12InstallClassColor(UIColor.class, "labelColor", (IMP)LGIOS12_Label);
    LGIOS12InstallClassColor(UIColor.class, "separatorColor", (IMP)LGIOS12_Separator);
    LGIOS12InstallClassColor(UIColor.class, "secondaryLabelColor", (IMP)LGIOS12_SecondaryLabel);
}
