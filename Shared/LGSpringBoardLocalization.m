#import <Foundation/Foundation.h>

// The SpringBoard tweak uses a small subset of the preferences localization
// strings for safe-mode and diagnostics alerts. Keep this independent from
// LGPrefsDataSupport.m, which belongs to the PreferenceBundle target.
static NSBundle *LGSpringBoardPrefsBundle(void) {
    static NSBundle *bundle;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        bundle = [NSBundle bundleWithPath:@"/Library/PreferenceBundles/LiquidAssPrefs.bundle"];
    });
    return bundle ?: NSBundle.mainBundle;
}

NSString *LGLocalized(NSString *key) {
    if (!key.length) return @"";
    NSBundle *base = LGSpringBoardPrefsBundle();
    NSString *language = [NSUserDefaults.standardUserDefaults stringForKey:@"LGPrefsLanguage"];
    if ([language isEqualToString:@"iw"]) language = @"he";
    if (language.length && ![language isEqualToString:@"en"]) {
        NSString *path = [base.bundlePath stringByAppendingPathComponent:
                          [language stringByAppendingPathExtension:@"lproj"]];
        NSBundle *localized = [NSBundle bundleWithPath:path];
        if (localized) {
            NSString *value = [localized localizedStringForKey:key value:nil table:nil];
            if (value.length && ![value isEqualToString:key]) return value;
        }
    }
    NSString *value = [base localizedStringForKey:key value:key table:nil];
    return value.length ? value : key;
}
