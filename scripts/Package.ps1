param(
    [string]$SptRoot = '',
    [string]$SainDirectory = '',
    [ValidateSet('4.1','5.0')][string]$SPTVersion = '4.1',
    [switch]$SkipBuild,
    [ValidatePattern('^[0-9a-fA-F]{64}$')][string]$RaidTestedSha256
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$buildArgs = @('-c', 'Release', '--nologo', "-p:SPTVersion=$SPTVersion")
if ($SptRoot) { $buildArgs += "-p:SptRoot=$SptRoot" }
if ($SainDirectory) { $buildArgs += "-p:SainDirectory=$SainDirectory" }
if (-not $SkipBuild) {
    & dotnet build (Join-Path $root 'SAINPersonalityMixer.csproj') @buildArgs
    if ($LASTEXITCODE -ne 0) { throw 'Release build failed.' }
}
$framework = if ($SPTVersion -eq '5.0') { 'net10.0' } else { 'netstandard2.1' }
$dll = Join-Path $root "bin\$SPTVersion\Release\$framework\SAINPersonalityMixer.dll"
$version = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($dll).ProductVersion.Split('+')[0]
$expectedVersion = ([xml](Get-Content (Join-Path $root 'Directory.Build.props') -Raw)).SelectSingleNode('/Project/PropertyGroup/Version').InnerText
if ($version -ne $expectedVersion) { throw "Unexpected release version: $version" }
$dist = Join-Path $root "dist\$SPTVersion"
New-Item -ItemType Directory -Path $dist -Force | Out-Null
$path = Join-Path $dist "SAINPersonalityMixer-$version-SPT-$SPTVersion.zip"
$stream = [System.IO.File]::Open($path, [System.IO.FileMode]::Create)
$zip = [System.IO.Compression.ZipArchive]::new($stream, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    $files = [ordered]@{
        'BepInEx/plugins/SAINPersonalityMixer/SAINPersonalityMixer.dll' = $dll
        'README-SAIN-Personality-Mixer.md' = (Join-Path $root 'README.md')
        'CHANGELOG-SAIN-Personality-Mixer.md' = (Join-Path $root 'CHANGELOG.md')
        'BepInEx/plugins/SAINPersonalityMixer/LICENSE.txt' = (Join-Path $root 'LICENSE')
    }
    foreach ($entry in $files.GetEnumerator()) {
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $entry.Value, $entry.Key, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
} finally { $zip.Dispose(); $stream.Dispose() }
$verify = [System.IO.Compression.ZipFile]::OpenRead($path)
try {
    $expected = @($files.Keys | Sort-Object)
    $actual = @($verify.Entries.FullName | Sort-Object)
    if (Compare-Object $expected $actual) { throw 'Unexpected archive contents.' }
    $dllEntry = $verify.GetEntry('BepInEx/plugins/SAINPersonalityMixer/SAINPersonalityMixer.dll')
    $entryStream = $dllEntry.Open()
    try {
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try { $zipDllHash = [Convert]::ToHexString($sha.ComputeHash($entryStream)) }
        finally { $sha.Dispose() }
    } finally { $entryStream.Dispose() }
    $dllHash = (Get-FileHash -LiteralPath $dll -Algorithm SHA256).Hash
    if ($dllHash -ne $zipDllHash) { throw 'Packaged DLL hash mismatch.' }
} finally { $verify.Dispose() }
if ($RaidTestedSha256 -and $RaidTestedSha256 -ne $dllHash) { throw 'The packaged DLL differs from the raid-tested build.' }
$manifest = [ordered]@{
    version = $version
    sptVersion = $SPTVersion
    createdUtc = [DateTime]::UtcNow.ToString('o')
    package = $path
    packageSha256 = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
    dllSha256 = $dllHash
    dependenciesBundled = $false
    liveRaidValidated = $dllHash -eq $RaidTestedSha256
}
$manifest | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $dist 'manifest.json') -Encoding utf8
$manifest | ConvertTo-Json
