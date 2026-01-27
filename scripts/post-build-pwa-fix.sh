#!/bin/bash
# Post-build script to fix PWA icon file names for case-sensitive servers
# Run this after: flutter build web --release

BUILD_WEB_PATH="build/web"
ICONS_PATH="$BUILD_WEB_PATH/icons"

if [ -d "$ICONS_PATH" ]; then
    echo "Fixing icon file names to lowercase..."
    
    cd "$ICONS_PATH" || exit 1
    
    # Rename icons to lowercase
    [ -f "Icon-192.png" ] && mv "Icon-192.png" "icon-192.png" && echo "Renamed Icon-192.png -> icon-192.png"
    [ -f "Icon-512.png" ] && mv "Icon-512.png" "icon-512.png" && echo "Renamed Icon-512.png -> icon-512.png"
    [ -f "Icon-maskable-192.png" ] && mv "Icon-maskable-192.png" "icon-maskable-192.png" && echo "Renamed Icon-maskable-192.png -> icon-maskable-192.png"
    [ -f "Icon-maskable-512.png" ] && mv "Icon-maskable-512.png" "icon-maskable-512.png" && echo "Renamed Icon-maskable-512.png -> icon-maskable-512.png"
    
    echo "Icon file names fixed!"
else
    echo "Icons path not found: $ICONS_PATH"
    exit 1
fi
