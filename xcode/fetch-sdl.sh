#!/bin/bash

: ${PROJECT_DIR:?expecting PROJECT_DIR in environment}
: ${PROJECT_TEMP_DIR:?expecting PROJECT_TEMP_DIR in environment}

sdlver=3.4.22
sdldmg=SDL3-$sdlver.dmg
sdlframework=SDL3.xcframework
subframework=macos-arm64_x86_64/SDL3.framework
mountpoint=sdl3

# sdlver=2.32.10
# sdldmg=SDL2-$sdlver.dmg
# sdlframework=SDL2.framework
# subframework=.
# mountpoint=sdl2

if [ -d "$PROJECT_DIR/frameworks/$sdlframework" ]; then
    fwkver=$(plutil -extract CFBundleVersion raw "$PROJECT_DIR/frameworks/$sdlframework/$subframework/Resources/Info.plist")
    vercheck=$(perl -mversion=0.77 -e 'print version->parse("'$fwkver'") <=> version->parse("'$sdlver'")')
    if [ $vercheck -lt 0 ]; then
        echo "$sdlframework version $fwkver exists, which is older than desired $sdlver; updating"
        rm -rf "$PROJECT_DIR/frameworks/$sdlframework"
    else
        echo "$sdlframework version $sdlver exists; skipping"
        exit
    fi
fi

set -xe
cd "$PROJECT_TEMP_DIR"
mkdir -p "$PROJECT_TEMP_DIR/$mountpoint" $PROJECT_DIR/frameworks
curl -sfSOL https://github.com/libsdl-org/SDL/releases/download/release-$sdlver/$sdldmg
hdiutil attach $sdldmg -mountpoint "$PROJECT_TEMP_DIR/$mountpoint"
cp -R "$PROJECT_TEMP_DIR/$mountpoint/$sdlframework" "$PROJECT_DIR/frameworks/"
hdiutil eject "$PROJECT_TEMP_DIR/$mountpoint"
