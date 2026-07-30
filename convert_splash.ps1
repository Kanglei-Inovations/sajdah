Add-Type -AssemblyName System.Drawing
$src = "C:\Users\PRINTONEX\.gemini\antigravity-cli\brain\08c47ebc-800b-4319-993e-02392e40b85f\native_splash_logo_1785405748650.jpg"
$img = [System.Drawing.Image]::FromFile($src)
$outPath = "C:\Users\PRINTONEX\AndroidStudioProjects\sajdah\assets\images\splash_logo.png"
New-Item -ItemType Directory -Path "C:\Users\PRINTONEX\AndroidStudioProjects\sajdah\assets\images" -Force
$img.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
$img.Dispose()
Write-Host "Splash logo converted to PNG successfully."
