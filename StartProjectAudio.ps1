$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
$mainPath = Join-Path $root 'Web\projects\main.json'

$main = Get-Content $mainPath -Raw | ConvertFrom-Json
$projectPath = Join-Path $root "Web\projects\$($main.mainProject).json"
$project = Get-Content $projectPath -Raw | ConvertFrom-Json

$audio = $project.streams.audio

if (-not $audio.inputPath) {
    throw "Audio inputPath is missing from $projectPath"
}

if (-not $audio.path) {
    throw "Audio output path is missing from $projectPath"
}

Write-Host "Active project: $($project.project.name)"
Write-Host "Audio input:   $($audio.inputPath)"
Write-Host "Audio output:  $($audio.path)"
Write-Host "Audio enabled: $($audio.enabled)"
Write-Host

while ($true) {
    Write-Host "Starting audio cleanup..."
    Write-Host

    & ffmpeg `
        -rtsp_transport tcp `
        -i "rtsp://127.0.0.1:8554/$($audio.inputPath)" `
        -map 0:v:0 `
        -map 0:a:0 `
        -c:v libx264 `
        -preset veryfast `
        -tune zerolatency `
        -pix_fmt yuv420p `
        -bf 0 `
        -g 48 `
        -keyint_min 48 `
        -sc_threshold 0 `
        -r 24 `
        -c:a aac `
        -ar 48000 `
        -ac 2 `
        -b:a 128k `
        -f rtsp `
        -rtsp_transport tcp `
        "rtsp://127.0.0.1:8554/$($audio.path)"

    Write-Host
    Write-Host "FFmpeg exited. Restarting in 2 seconds..."
    Start-Sleep -Seconds 2
}