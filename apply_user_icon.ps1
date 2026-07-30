Add-Type -AssemblyName System.Drawing
$src = "C:\Users\PRINTONEX\AndroidStudioProjects\sajdah\assets\images\app_icon.png"
$img = [System.Drawing.Image]::FromFile($src)

# Update launcher icons across all mipmap densities
$paths = @(
    "C:\Users\PRINTONEX\AndroidStudioProjects\sajdah\android\app\src\main\res\mipmap-hdpi\ic_launcher.png",
    "C:\Users\PRINTONEX\AndroidStudioProjects\sajdah\android\app\src\main\res\mipmap-mdpi\ic_launcher.png",
    "C:\Users\PRINTONEX\AndroidStudioProjects\sajdah\android\app\src\main\res\mipmap-xhdpi\ic_launcher.png",
    "C:\Users\PRINTONEX\AndroidStudioProjects\sajdah\android\app\src\main\res\mipmap-xxhdpi\ic_launcher.png",
    "C:\Users\PRINTONEX\AndroidStudioProjects\sajdah\android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png"
)

foreach ($p in $paths) {
    $img.Save($p, [System.Drawing.Imaging.ImageFormat]::Png)
}

$img.Dispose()
Write-Host "Launcher icons updated successfully."
