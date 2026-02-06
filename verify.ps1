$headers = @{
    "Authorization" = "Bearer moltbook_sk_g92GoT-On7hF9Aupohccq9u92ieQM-D_"
    "Content-Type" = "application/json"
}
$body = @{
    verification_code = "moltbook_verify_91219b2901ac2d2fd14fed4bf7dfb5af"
    answer = "23.00"
} | ConvertTo-Json

Invoke-RestMethod -Uri "https://www.moltbook.com/api/v1/verify" -Method POST -Headers $headers -Body $body
