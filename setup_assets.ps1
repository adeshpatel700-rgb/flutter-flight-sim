# Flight Simulator Asset Setup Script
Write-Host "=== Flight Simulator Asset Setup ===" -ForegroundColor Cyan

# Create asset directories
$dirs = @("assets\sounds", "assets\textures", "assets\models")
foreach ($dir in $dirs) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "Created: $dir" -ForegroundColor Green
    }
}

# Generate placeholder sound files (minimal valid MP3)
$sounds = @(
    "engine_idle.mp3", "engine_cruise.mp3", "engine_high.mp3",
    "wind_loop.mp3", "stall_horn.mp3", 
    "landing_gear_up.mp3", "landing_gear_down.mp3",
    "flaps_move.mp3", "landing_impact.mp3", "button_click.mp3"
)

Write-Host "`nGenerating placeholder audio files..." -ForegroundColor Yellow
foreach ($sound in $sounds) {
    $path = "assets\sounds\$sound"
    if (-not (Test-Path $path)) {
        # Create minimal valid MP3 file (ID3 tag + frame header)
        $bytes = @(
            0x49, 0x44, 0x33, 0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,  # ID3 header
            0xFF, 0xFB, 0x90, 0x00  # MP3 frame header (silence)
        ) * 50
        [System.IO.File]::WriteAllBytes($path, $bytes)
        Write-Host "  Created: $sound" -ForegroundColor Green
    } else {
        Write-Host "  Exists: $sound" -ForegroundColor Gray
    }
}

# Generate simple texture (BMP format - easiest to generate)
Write-Host "`nGenerating textures..." -ForegroundColor Yellow
$texturePath = "assets\textures\grass.bmp"
if (-not (Test-Path $texturePath)) {
    # Create 64x64 BMP (green grass color)
    $width = 64
    $height = 64
    $headerSize = 54
    $imageSize = $width * $height * 3
    $fileSize = $headerSize + $imageSize
    
    $bmp = New-Object byte[] $fileSize
    
    # BMP File Header
    $bmp[0] = 0x42; $bmp[1] = 0x4D  # "BM"
    [BitConverter]::GetBytes([int]$fileSize).CopyTo($bmp, 2)
    [BitConverter]::GetBytes([int]$headerSize).CopyTo($bmp, 10)
    
    # DIB Header
    [BitConverter]::GetBytes([int]40).CopyTo($bmp, 14)  # Header size
    [BitConverter]::GetBytes([int]$width).CopyTo($bmp, 18)
    [BitConverter]::GetBytes([int]$height).CopyTo($bmp, 22)
    $bmp[26] = 1  # Color planes
    $bmp[28] = 24  # Bits per pixel
    
    # Pixel data (BGR format - green grass)
    for ($i = $headerSize; $i -lt $fileSize; $i += 3) {
        $bmp[$i] = 90      # Blue
        $bmp[$i+1] = 130   # Green
        $bmp[$i+2] = 70    # Red
    }
    
    [System.IO.File]::WriteAllBytes($texturePath, $bmp)
    Write-Host "  Created: grass.bmp" -ForegroundColor Green
}

Write-Host "`n=== Setup Complete ===" -ForegroundColor Green
Write-Host "Assets created:" -ForegroundColor Cyan
Write-Host "  Sounds: $((@(Get-ChildItem assets\sounds -ErrorAction SilentlyContinue)).Count) files"
Write-Host "  Textures: $((@(Get-ChildItem assets\textures -ErrorAction SilentlyContinue)).Count) files"
