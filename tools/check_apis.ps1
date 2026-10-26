param([string]$ConfigPath = '.env', [string[]]$Models = @())
$ErrorActionPreference = 'Stop'
$config = @{}
Get-Content -LiteralPath $ConfigPath | ForEach-Object {
    if ($_ -match '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
        $config[$matches[1]] = $matches[2].Trim().Trim('"').Trim("'")
    }
}
function Test-Endpoint($Name, $Uri, $Body = $null, $Headers = @{}) {
    try {
        $argsMap = @{ Uri = $Uri; Headers = $Headers; TimeoutSec = 45 }
        if ($null -ne $Body) {
            $argsMap.Method = 'Post'
            $argsMap.ContentType = 'application/json'
            $argsMap.Body = $Body
        }
        $result = Invoke-RestMethod @argsMap
        if ($Name -like 'Gemini*' -and !$result.candidates[0].content.parts) {
            Write-Output "$Name : no generated content"
        } else {
            Write-Output "$Name : PASS"
        }
    } catch {
        $status = 'connection failed'
        if ($_.Exception.Response) { $status = [int]$_.Exception.Response.StatusCode }
        Write-Output "$Name : FAIL ($status)"
    }
}
$key = $config['GEMINI_API_KEY']
if (!$key) { $key = $config['API_KEY'] }
$body = @{ contents = @(@{ parts = @(@{ text = 'Reply with OK.' }) }) } | ConvertTo-Json -Depth 6 -Compress
if (!$Models.Count) { $Models = @($config['GEMINI_MODEL'], 'gemini-flash-latest') }
foreach ($model in $Models | Select-Object -Unique) {
    if ($model) {
        Test-Endpoint "Gemini $model" "https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent" $body @{ 'x-goog-api-key' = $key }
    }
}
Test-Endpoint 'Open-Meteo current and forecast' 'https://api.open-meteo.com/v1/forecast?latitude=6.9271&longitude=79.8612&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m&daily=temperature_2m_max,temperature_2m_min,weathercode&timezone=auto'
Test-Endpoint 'OpenWeather' "https://api.openweathermap.org/data/2.5/weather?lat=6.9271&lon=79.8612&units=metric&appid=$($config['OPENWEATHER_API_KEY'])"
Test-Endpoint 'Open-Elevation' 'https://api.open-elevation.com/api/v1/lookup' '{"locations":[{"latitude":6.9271,"longitude":79.8612}]}'
