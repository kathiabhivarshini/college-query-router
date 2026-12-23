# Run in PowerShell. Replace YOUR_FUNCTION_URL with your Lambda Function URL.
$url = "YOUR_FUNCTION_URL"

Write-Host "1. Known question (expect matched = True)"
Invoke-RestMethod $url -Method Post -Body '{"query":"What is the last date to apply?"}'

Write-Host "2. Unknown question (expect matched = False, fallback message)"
Invoke-RestMethod $url -Method Post -Body '{"query":"Is there a swimming pool?"}'

Write-Host "3. Longer match wins (expect category = application_fee)"
Invoke-RestMethod $url -Method Post -Body '{"query":"How much is the application fee?"}'

Write-Host "4. Empty query (expect a 400 error)"
try { Invoke-RestMethod $url -Method Post -Body '{"query":""}' } catch { Write-Host $_.Exception.Message }
