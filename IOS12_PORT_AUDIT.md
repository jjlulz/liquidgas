# iOS 12 port audit

## Scope

Audited the source and build files in the supplied `liquidgas-main.zip` archive
(115 original files). The review covered the Theos Makefiles and CI workflow,
Objective-C / Objective-C++ / Logos sources, shared headers, Metal shader
sources, package and preference plists, and localization resources.

## Changes in this pass

- Added runtime-installed iOS 12 shims for `CALayer.cornerCurve` and the
  semantic `UIColor` class colors used by the tweak. The shims are installed
  only when the running OS does not already implement those selectors, so
  native iOS 13+ behavior is not replaced.
- Enabled the iOS 12 availability-warning compatibility flags in each target
  and included the compatibility source in the main tweak, preferences bundle,
  and Settings tweak.
- Added iOS 12 fallbacks for trait-style checks, search-field lookup, search
  icons, navigation-bar appearance, blur styles, monospaced fonts, activity
  indicators, table style, and the app-list keyboard layout.
- Guarded scene APIs, split-view width APIs, and dark-interface overrides where
  they are only available on newer iOS versions.
- Added a SpringBoard-side localization helper so the main tweak and its
  diagnostics do not depend on the preferences bundle's data-support
  implementation being linked into the SpringBoard dylib.
- Corrected the RWB shared-header include path and removed the unsupported
  explicit `rootful` package-scheme setting from `release.sh`.
- Updated the preferences bundle minimum OS metadata and clarified the
  backboardd and build scope in the README.

## Static checks completed

- All 6 property-list files parsed successfully.
- Localization validation passed: 242 English keys and 242 keys in each
  included translation, with no missing keys.
- All quoted local source includes/imports resolved.
- Basic delimiter-balance checks found no unmatched braces, brackets, or
  parentheses in the source files.
- `bash -n release.sh` passed.
- The GitHub Actions workflow YAML parsed successfully.

## Important limitations still to address

- **No actual Theos/Xcode compile or device test was run in this environment.**
  Treat this as a source audit and compatibility patch, not a verified build.
- The root Makefile and `release.sh` build only the main SpringBoard tweak.
  The `LiquidAssPrefs`, `LiquidAssSettings`, and `LiquidAssRWB` directories
  have separate Makefiles but are not aggregated into the main `.deb` by the
  current root Makefile. Their package-control/staging integration remains
  separate work.
- The Metal renderer is present and its shader source files are staged by the
  main Makefile, but it is a separate `LGLiquidGlassView` renderer path. The
  existing Dock hook is not automatically switched to it. Its backdrop is
  supplied as a captured image, so live-update behavior and A8 performance
  need device testing.
- Private SpringBoard classes and selectors can differ across iOS 12 builds.
  A successful compile will not establish that every hook is safe on an
  iPod touch 6th generation; test with a recovery path available.
- The package filter targets SpringBoard only. This port does not package or
  inject a dylib into `backboardd`.

