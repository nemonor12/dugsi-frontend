# Post-build script to ensure PWA icons have lowercase names
# This is needed for case-sensitive servers (Linux)

param(
    [string]$BuildWebPath = "build/web"
)

$iconsPath = Join-Path $BuildWebPath "icons"

if (Test-Path $iconsPath) {
    Write-Host "Fixing icon file names to lowercase..."
    
    # List of icon files to rename
    $iconsToRename = @(
        @{Old = "Icon-192.png"; New = "icon-192.png"},
        @{Old = "Icon-512.png"; New = "icon-512.png"},
        @{Old = "Icon-maskable-192.png"; New = "icon-maskable-192.png"},
        @{Old = "Icon-maskable-512.png"; New = "icon-maskable-512.png"}
    )
    
    foreach ($icon in $iconsToRename) {
        $oldPath = Join-Path $iconsPath $icon.Old
        $newPath = Join-Path $iconsPath $icon.New
        
        if (Test-Path $oldPath) {
            # Use git mv for case-sensitive rename on Windows
            Push-Location $iconsPath
            try {
                git mv $icon.Old $icon.New 2>$null
                Write-Host "Renamed $($icon.Old) -> $($icon.New)"
            } catch {
                # Fallback: copy and remove
                Copy-Item $oldPath $newPath -Force
                Remove-Item $oldPath -Force
                Write-Host "Copied $($icon.Old) -> $($icon.New)"
            }
            Pop-Location
        }
    }
    
    Write-Host "Icon file names fixed!"
} else {
    Write-Host "Icons path not found: $iconsPath"
}
