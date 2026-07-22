$apiKey = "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"   # from build.nvidia.com
$uri    = "https://ai.api.nvidia.com/v1/genai/black-forest-labs/flux.1-dev"

$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Accept"        = "application/json" 
}

$body = @{
    prompt = "a cozy cabin in a snowy forest, cinematic lighting"
    width  = 1024
    height = 1024
    steps  = 50
    seed   = 0
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri $uri -Method Post -Headers $headers `
    -ContentType "application/json" -Body $body

# Decode the base64 image to a PNG file
$b64 = $response.artifacts[0].base64
[IO.File]::WriteAllBytes("$PWD\out.png", [Convert]::FromBase64String($b64))

Write-Host "Saved to $PWD\out.png"