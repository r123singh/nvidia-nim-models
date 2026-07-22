<#
.SYNOPSIS
    Generate an image with NVIDIA NIM - Black Forest Labs FLUX.1 [schnell].
    Fast variant: needs only a few steps.
.EXAMPLE
    .\flux1-schnell.ps1 -ApiKey "nvapi-xxxx" -Prompt "a cozy cabin in a snowy forest"
#>
[CmdletBinding()]
param(
    [string]$ApiKey = $env:NVIDIA_API_KEY,
    [string]$Prompt = "a cozy cabin in a snowy forest, cinematic lighting",
    [string]$Out    = "flux1-schnell.png",
    [int]$Width     = 1024,
    [int]$Height    = 1024,
    [int]$Steps     = 4,
    [int]$Seed      = 0
)

# TLS 1.2 for Windows PowerShell 5.1
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if ([string]::IsNullOrWhiteSpace($ApiKey)) {
    Write-Error "No API key. Pass -ApiKey or set `$env:NVIDIA_API_KEY (get one at https://build.nvidia.com)."
    exit 1
}

$uri = "https://ai.api.nvidia.com/v1/genai/black-forest-labs/flux.1-schnell"

$headers = @{
    "Authorization" = "Bearer $ApiKey"
    "Accept"        = "application/json"
}

$body = @{
    prompt = $Prompt
    width  = $Width
    height = $Height
    steps  = $Steps
    seed   = $Seed
} | ConvertTo-Json -Depth 5

try {
    $response = Invoke-RestMethod -Uri $uri -Method Post -Headers $headers `
        -ContentType "application/json" -Body $body
}
catch {
    Write-Error "Request failed: $($_.Exception.Message)"
    if ($_.ErrorDetails.Message) { Write-Host $_.ErrorDetails.Message }
    exit 1
}

$b64 = $response.artifacts[0].base64
if ([string]::IsNullOrWhiteSpace($b64)) {
    Write-Error "No image data in response. Raw response:"
    $response | ConvertTo-Json -Depth 8
    exit 1
}

$outPath = [IO.Path]::GetFullPath((Join-Path (Get-Location) $Out))
[IO.File]::WriteAllBytes($outPath, [Convert]::FromBase64String($b64))
Write-Host "Saved to $outPath"
