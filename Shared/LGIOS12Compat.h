#pragma once

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

// Compatibility declarations for the corner-curve and semantic-color
// selectors that are missing from pre-iOS-13 SDK headers. The port is built
// with a current SDK and an iOS 12 deployment target.
#ifndef kCACornerCurveContinuous
#define kCACornerCurveContinuous @"continuous"
#endif
#ifndef kCACornerCurveCircular
#define kCACornerCurveCircular @"circular"
#endif

#if __IPHONE_OS_VERSION_MAX_ALLOWED < 130000
@interface CALayer (LGIOS12CornerCurve)
@property (nonatomic, copy) NSString *cornerCurve;
@end

@interface UIColor (LGIOS12SystemColors)
@property (class, nonatomic, readonly) UIColor *systemBlueColor;
@property (class, nonatomic, readonly) UIColor *systemRedColor;
@property (class, nonatomic, readonly) UIColor *systemGreenColor;
@property (class, nonatomic, readonly) UIColor *systemGrayColor;
@property (class, nonatomic, readonly) UIColor *systemOrangeColor;
@property (class, nonatomic, readonly) UIColor *systemIndigoColor;
@property (class, nonatomic, readonly) UIColor *systemYellowColor;
@property (class, nonatomic, readonly) UIColor *systemPurpleColor;
@property (class, nonatomic, readonly) UIColor *systemGray5Color;
@property (class, nonatomic, readonly) UIColor *systemBackgroundColor;
@property (class, nonatomic, readonly) UIColor *systemGroupedBackgroundColor;
@property (class, nonatomic, readonly) UIColor *secondarySystemGroupedBackgroundColor;
@property (class, nonatomic, readonly) UIColor *tertiarySystemFillColor;
@property (class, nonatomic, readonly) UIColor *tertiaryLabelColor;
@property (class, nonatomic, readonly) UIColor *labelColor;
@property (class, nonatomic, readonly) UIColor *separatorColor;
@property (class, nonatomic, readonly) UIColor *secondaryLabelColor;
@end
#endif
