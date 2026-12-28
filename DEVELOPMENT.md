# Build and validate

Use the .NET 10 SDK and a local game installation with SAIN installed. Start SPT 5 once so BepInEx can generate its IL2CPP interop assemblies. The SPT 4.1 plugin targets .NET Standard 2.1. The SPT 5 plugin targets .NET 10.

```powershell
./scripts/Package.ps1 -SPTVersion 5.0 -SptRoot 'D:\Games\SPT5'
./scripts/Package.ps1 -SPTVersion 4.1 -SptRoot 'D:\Games\SPT-4.1'
```

The two outputs are in `dist/5.0` and `dist/4.1`. The package script accepts `-SainDirectory` for custom SAIN paths and `-SkipBuild` for an existing release build. Building and packaging leave the game untouched.

## Validation

Run this from the repository root to verify weighted assignment, reloads, cache lifetime and the installed game and SAIN method signatures.

```powershell
foreach ($version in '5.0', '4.1') {
    $game = if ($version -eq '5.0') { 'D:\Games\SPT5' } else { 'D:\Games\SPT-4.1' }
    $tfm = if ($version -eq '5.0') { 'net10.0' } else { 'netstandard2.1' }
    $build = @('-c', 'Release', "-p:SPTVersion=$version", "-p:SptRoot=$game")
    dotnet build SAINPersonalityMixer.csproj @build
    if ($LASTEXITCODE) { throw 'Plugin build failed' }
    dotnet build tests/Regression/Regression.csproj @build
    if ($LASTEXITCODE) { throw 'Test build failed' }
    dotnet "tests/Regression/bin/$version/Release/net10.0/Regression.dll" `
        "bin/$version/Release/$tfm/SAINPersonalityMixer.dll" "$game/BepInEx/plugins/SAIN" $game
    if ($LASTEXITCODE) { throw 'Regression failed' }
}
```

Enable **SAIN Personality Mixer > Log assignments** in the configuration manager to record each newly mixed PMC in `BepInEx/LogOutput.log`. Configuration is stored in `BepInEx/config/com.chazut.sainpersonalitymixer.cfg`.

## Integration notes

The SPT 5.0.0 solo Customs checks used Twitch Players. With the normal mix, all nine PMCs kept their rolled personality. With ORBIT enabled and the eight Configuration Manager weights set to force Rat in the test session, all eleven PMCs used Rat. Neither run assigned a personality to any of the other 33 bots. These checks cover assignment and configuration, not the long-run frequency of each outcome. Pass the tested DLL's SHA-256 to `scripts/Package.ps1 -RaidTestedSha256` to mark that exact artifact as raid-tested.

- Only `pmcUSEC` and `pmcBEAR` roles use the mix.
- The mixer bypasses SAIN's level, equipment, nickname and forced-personality assignment rules, including assignment enable/chance settings. Behavior settings still come from the active SAIN preset.
- Preset reloads refresh behavior settings while preserving each bot's selected personality.
- Missing personalities are excluded and the remaining choices are reweighted, with a warning. If a cached personality disappears after a preset reload, SAIN handles that bot's assignment until it becomes available again.
- Other mods patching the same assignment method can affect the result. In Fika, the AI authority must run the plugin; multiplayer needs in-game validation.
- Assignment happens when SAIN configures bots. There is no per-frame scan, and no SAIN files or presets are replaced.

SAIN is a separate required download maintained by its respective authors. Its assemblies and the game's assemblies are not bundled.
