# PWA Build Guide for Kobac

## Quick Start

### Build the PWA
```bash
flutter build web --release
```

The output will be in `build/web/` directory, ready for static hosting.

## PWA Configuration Summary

### ✅ Manifest.json
- **start_url**: `/` (correct)
- **display**: `standalone` (app-like experience)
- **icons**: All PNG icons configured (192x192, 512x512, maskable variants)
- **theme_color**: `#0175C2`
- **background_color**: `#0175C2`

### ✅ Index.html
- Viewport meta tag configured for mobile
- Theme color meta tag added
- Manifest link present
- iOS meta tags configured
- Install prompt handler JavaScript added

### ✅ Service Worker
Flutter automatically generates `flutter_service_worker.js` during build. No manual configuration needed.

## Verification Checklist

After building, verify the PWA:

1. **Chrome DevTools → Application → Manifest**
   - Should show: "This web app is installable"
   - All icons should load correctly
   - No errors in manifest

2. **Chrome DevTools → Application → Service Workers**
   - Service worker should be registered
   - Should show "activated and running"

3. **Install Prompt**
   - Chrome/Edge: Should show "Install App" button in address bar
   - Android Chrome: Should show install banner
   - iOS Safari: Use "Add to Home Screen" from share menu

4. **Offline Functionality**
   - Disconnect internet
   - App should still load (cached by service worker)

## Deployment

The `build/web` folder can be deployed to:
- **Firebase Hosting**: `firebase deploy`
- **Netlify**: Drag & drop `build/web` folder
- **Render**: Point to `build/web` directory
- **GitHub Pages**: Deploy `build/web` contents
- **Any static hosting service**

## Testing Locally

```bash
# Build the app
flutter build web --release

# Serve locally (using Python)
cd build/web
python -m http.server 8000

# Or using Node.js http-server
npx http-server build/web -p 8000
```

Then visit `http://localhost:8000` and test PWA installation.

## Cross-Platform Support

✅ **Android Chrome**: Full PWA support with install prompt
✅ **iOS Safari**: Add to Home Screen works (manual)
✅ **Desktop Chrome/Edge**: Install button in address bar
✅ **Desktop Firefox**: Basic PWA support

## Troubleshooting

### App not installable?
1. Check Chrome DevTools → Application → Manifest for errors
2. Ensure HTTPS (or localhost) - PWAs require secure context
3. Verify service worker is registered
4. Check that all icons exist and are PNG format

### Service Worker Issues?
- Clear browser cache and reload
- Check DevTools → Application → Service Workers for errors
- Ensure `flutter build web` completed successfully

### Icons not showing?
- Verify icon paths in manifest.json match actual file locations
- Ensure icons are PNG format (not SVG)
- Check file sizes (192x192 and 512x512 pixels)
