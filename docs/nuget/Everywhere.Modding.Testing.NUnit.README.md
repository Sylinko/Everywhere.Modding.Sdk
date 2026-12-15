# Everywhere.Modding.Testing.NUnit

NUnit test adapter attribute (`[EverywhereModTest]`) for running mod integration and Avalonia headless UI tests inside an isolated `ModTestHost`.

## Quick Start

Configure your test `.csproj` with `Everywhere.Modding.Sdk` (`<EverywhereModRole>Test</EverywhereModRole>` and `<EverywhereTestedMod>`), add `Everywhere.Modding.Testing.NUnit` (`dotnet add package Everywhere.Modding.Testing.NUnit --prerelease`), and decorate test methods with `[EverywhereModTest]`:

```csharp
using Everywhere.Modding.Testing;
using NUnit.Framework;

public class HelloModTests
{
    [EverywhereModTest]
    public async Task Mod_LoadsAndInitializes()
    {
        var context = ModTestHost.Current;
        Assert.That(context.Mods, Is.Not.Null);
        await context.DrainUIAsync();
    }
}
```

## Attribute Options

- `RunOnUIThread` (default `true`): Dispatches the test method inside Avalonia's headless UI dispatcher pump.
- `OnlyDevMods` (default `true`): Loads only staged/dev mods instead of all built-in host mods.
- `AutoLoadStagedMods` (default `true`): Automatically loads staged or `DevModPaths` mods before test execution (set `false` to pre-seed `GetModDataDirectory(modId)` before importing).
- `AllowModLoadFailure` (default `false`): Allows the test body to inspect state when a dev mod intentionally fails activation.
- `DevModPaths`: Overrides assembly-metadata staged mod paths per test method.

## Related Packages & Documentation

- [`Everywhere.Modding.Testing`](https://www.nuget.org/packages/Everywhere.Modding.Testing) — Core `ModTestHost` and `IModTestContext` harness.
- [`Everywhere.Modding.Sdk`](https://www.nuget.org/packages/Everywhere.Modding.Sdk) — MSBuild SDK for building, testing, and packaging `.zip` mods.
- Mod Testing Architecture Guide: <https://github.com/Sylinko/Everywhere/blob/main/docs/Modding/Testing.md>
- AI Agent Guide (`everywhere-mod` skill): <https://github.com/Sylinko/skills/tree/main/skills/everywhere-mod>
- SDK Packaging Repository: <https://github.com/Sylinko/Everywhere.Modding.Sdk>
- License: Apache-2.0
