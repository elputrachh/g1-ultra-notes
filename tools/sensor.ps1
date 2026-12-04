Add-Type -AssemblyName System.Drawing

$BAR = [System.Drawing.Color]::FromArgb(255, 20, 20, 20)

function Redact {
    param($bmp, [int]$x, [int]$y, [int]$w, [int]$h)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $br = New-Object System.Drawing.SolidBrush($BAR)
    $g.FillRectangle($br, $x, $y, $w, $h)
    $br.Dispose()
    $g.Dispose()
}

function Load-Img($p) { return [System.Drawing.Image]::FromFile($p) }

function Save-Jpg($bmp, $out, $quality = 90) {
    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [int]$quality)
    $bmp.Save($out, $codec, $ep)
    $ep.Dispose()
}

$src = "C:\Users\user\AppData\Local\Temp\opencode"
$dst = "C:\p\g1-ultra-public\docs\img"
New-Item -ItemType Directory -Force -Path $dst | Out-Null

# --- 01 kasir tahap 2 ---
$img = Load-Img "$src\u2.jpg"; $bmp = New-Object System.Drawing.Bitmap($img); $img.Dispose()
Redact $bmp 232 192 610 62      # nama akun
Redact $bmp 955 42 100 100      # avatar
Redact $bmp 366 1468 110 54      # 4 digit GoPay
Save-Jpg $bmp "$dst\01-cashier-stage2.jpg"; $bmp.Dispose()

# --- 02 kasir tahap 3 ---
$img = Load-Img "$src\v1.jpg"; $bmp = New-Object System.Drawing.Bitmap($img); $img.Dispose()
Redact $bmp 232 192 610 62
Redact $bmp 955 42 100 100
Redact $bmp 366 1468 110 54
Save-Jpg $bmp "$dst\02-cashier-stage3.jpg"; $bmp.Dispose()

# --- 03 Play langganan : buang status bar ---
$img = Load-Img "$src\w3.jpg"
$crop = New-Object System.Drawing.Rectangle(0, 55, 1920, 1025)
$bmp = New-Object System.Drawing.Bitmap(1920, 1025)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.DrawImage($img, (New-Object System.Drawing.Rectangle 0, 0, 1920, 1025), $crop, [System.Drawing.GraphicsUnit]::Pixel)
$g.Dispose(); $img.Dispose()
Save-Jpg $bmp "$dst\03-play-subscriptions.jpg"; $bmp.Dispose()

# --- 05 app Google One ---
$img = Load-Img "$src\f1.jpg"; $bmp = New-Object System.Drawing.Bitmap($img); $img.Dispose()
Redact $bmp 472 186 590 62      # nama
Redact $bmp 1798 48 100 100     # avatar
Save-Jpg $bmp "$dst\05-google-one-app.jpg"; $bmp.Dispose()

Get-ChildItem $dst -File | Select-Object Name, @{n='KB';e={[math]::Round($_.Length/1KB)}} | Format-Table -AutoSize
