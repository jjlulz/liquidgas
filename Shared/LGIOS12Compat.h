#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

// These Core Animation string constants are not exported by iOS 12.
// Keep them as literal strings so the iOS 12 binary has no missing symbols.
#ifndef kCACornerCurveContinuous
#define kCACornerCurveContinuous @"continuous"
#endif
#ifndef kCACornerCurveCircular
#define kCACornerCurveCircular @"circular"
#endif
