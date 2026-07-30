Add-Type -AssemblyName System.Drawing
$src = "C:\Users\PRINTONEX\.gemini\antigravity-cli\brain\08c47ebc-800b-4319-993e-02392e40b85f\sajdah_app_logo_1785403942775.jpg"
$img = [System.Drawing.Image]::FromFile($src)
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
Write-Host "Successfully converted app icon image to PNG format."
