# Liquid (Gl)ass — iOS 12 port

This repository contains an iOS 12 compatibility port of Liquid (Gl)ass. The port
targets **iOS 12.0–12.x**, **arm64**, and uses the latest available Theos
iPhoneOS SDK while retaining an iOS 12 deployment target.

## Backboardd scope

This port does **not** build, package, or inject a tweak into `backboardd`.
The main `liquidass.plist` filter targets SpringBoard only. No backboardd
dylib or backboardd injection plist is part of this source archive. Some shared
source retains process-detection and diagnostic-path names for compatibility;
those references do not install or inject code into backboardd.

## Building

Set `THEOS` to your Theos directory. The project Makefiles select the latest
available iPhoneOS SDK, set the deployment target to iOS 12.0, and build arm64.

Build the main SpringBoard tweak:

```sh
./release.sh
```

The repository also contains separate Makefiles for `LiquidAssPrefs`,
`LiquidAssSettings`, and `LiquidAssRWB`. They are **not aggregated into the
main `liquidass` package by the current root Makefile or release script**.
Their package-control/staging integration needs to be handled separately
before distributing them as installable packages. `LiquidAssRWB` contains
newer widget-host hooks and is not required for the core iOS 12 SpringBoard
tweak.

The Metal shader sources are staged with the main tweak. The Metal renderer
uses a captured backdrop image and falls back to a translucent view if Metal
or pipeline creation is unavailable. It is a separate renderer path; the
existing SpringBoard dock hook is not automatically switched to this renderer.

## Validation

The project includes localization validation:

```sh
ruby tools/localizations.rb validate
```

A successful static audit or CI compile does not replace testing on an iOS 12
device. Private SpringBoard APIs and rendering behavior still require device
testing.
