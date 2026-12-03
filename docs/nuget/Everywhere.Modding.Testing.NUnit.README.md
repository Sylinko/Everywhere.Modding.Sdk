# Everywhere.Modding.Testing.NUnit

NUnit test adapter attribute (`[EverywhereModTest]`) for running mod integration and Avalonia headless UI tests inside an isolated `ModTestHost`.

## Quick Start

Reference `Everywhere.Modding.Testing.NUnit` alongside `NUnit` and decorate test methods with `[EverywhereModTest]`:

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

- `RunOnUIThread` (default `true`): Dispatches the test method onto Avalonia's headless UI thread.
- `OnlyDevMods` (default `true`): Loads only staged/dev mods instead of all built-in host mods.
- `AutoLoadStagedMods` (default `true`): Automatically loads staged or `DevModPaths` mods before test execution.
- `AllowModLoadFailure`: Allows the test body to run even when a dev mod intentionally fails activation.
- `DevModPaths`: Overrides assembly-metadata staged mod paths per test method.

## Related Packages

- [`Everywhere.Modding.Testing`](https://www.nuget.org/packages/Everywhere.Modding.Testing) — Core `ModTestHost` and `IModTestContext` harness.
- [`Everywhere.Modding.Sdk`](https://www.nuget.org/packages/Everywhere.Modding.Sdk) — MSBuild SDK for building and packaging `.emod` mods.

## Documentation & License

- SDK Packaging Repository: <https://github.com/Sylinko/Everywhere.Modding.Sdk>
- Upstream Everywhere Source: <https://github.com/Sylinko/Everywhere>
- License: Apache-2.0
