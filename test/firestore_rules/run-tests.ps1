# Windows runner: avoids firebase-tools' lingering Java shutdown on this host.
# Only isolated demo fixtures are used. The started Java process is always stopped.
$ErrorActionPreference = 'Stop'
$scheduleRulesPath = (Resolve-Path (Join-Path $PSScriptRoot '../../firestore.rules')).Path
$scheduleEmulatorJar = Get-ChildItem -LiteralPath (Join-Path $env:USERPROFILE '.cache/firebase/emulators') -Filter 'cloud-firestore-emulator-*.jar' |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (!$scheduleEmulatorJar) { throw 'Install the Firestore emulator with firebase setup:emulators:firestore first.' }
$scheduleLogDirectory = (Resolve-Path (Join-Path $PSScriptRoot '../../.dart_tool')).Path
$scheduleProbe = [System.Net.Sockets.TcpClient]::new()
try {
    if ($scheduleProbe.ConnectAsync('127.0.0.1', 8186).Wait(300)) {
        throw 'Port 8186 is already in use. This runner will not stop another process.'
    }
} catch [System.AggregateException] {
    # Connection refused is the expected free-port result.
} finally { $scheduleProbe.Dispose() }
$scheduleJava = Start-Process -FilePath (Get-Command java).Source -WindowStyle Hidden -PassThru `
    -ArgumentList @('-jar', ('"' + $scheduleEmulatorJar.FullName + '"'), '--host', '127.0.0.1',
        '--port', '8186', '--project_id', 'demo-greenplan-recipes', '--rules', ('"' + $scheduleRulesPath + '"'), '--single_project_mode', 'true') `
    -RedirectStandardOutput (Join-Path $scheduleLogDirectory 'schedule-emulator-java.log') `
    -RedirectStandardError (Join-Path $scheduleLogDirectory 'schedule-emulator-java-error.log')
$scheduleTestExit = 1
try {
    $scheduleReady = $false
    for ($scheduleAttempt = 0; $scheduleAttempt -lt 50; $scheduleAttempt++) {
        if ($scheduleJava.HasExited) { throw 'The isolated Firestore emulator failed to start. See .dart_tool/schedule-emulator-java-error.log.' }
        $scheduleProbe = [System.Net.Sockets.TcpClient]::new()
        try { $scheduleReady = $scheduleProbe.ConnectAsync('127.0.0.1', 8186).Wait(200) } catch [System.AggregateException] {} finally { $scheduleProbe.Dispose() }
        if ($scheduleReady) { break }
        Start-Sleep -Milliseconds 200
    }
    if (!$scheduleReady) { throw 'The isolated Firestore emulator did not become ready.' }
    Push-Location $PSScriptRoot
    try {
        & node --test --test-concurrency=1 --test-force-exit recipes.test.cjs schedules.test.cjs inventory.test.cjs
        $scheduleTestExit = $LASTEXITCODE
        if ($scheduleTestExit -eq 0) {
            # Let gRPC clients close naturally; force-exit crashes Node 24 on Windows.
            & node --test --test-concurrency=1 harvests.test.cjs
            $scheduleTestExit = $LASTEXITCODE
        }
    } finally { Pop-Location }
} finally {
    if (!$scheduleJava.HasExited) { Stop-Process -Id $scheduleJava.Id }
    $scheduleJava.Dispose()
}
exit $scheduleTestExit
