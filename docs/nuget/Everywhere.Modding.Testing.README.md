# Everywhere.Modding.Testing

In-process headless **Everywhere** + Avalonia host testing harness for integration and UI testing of Everywhere mods without a running desktop window manager.

## Quick Start

Add `Everywhere.Modding.Testing` (together with `Everywhere.Modding.Sdk` in your mod or test project) and drive `ModTestHost`:

```csharp
using Everywhere.Modding.Testing;

await ModTestHost.RunAsync(async host =>
{
    // Access loaded mods, host services, isolated data directory, and UI thread helpers:
    var dataDir = host.GetModDataDirectory("com.example.hello");
    await host.DrainUIAsync();
});
```

Or use `ModTestHost.CreateAsync(ModTestHostOptions?)` for custom fixture lifetimes across `NUnit`, `xUnit`, or `MSTest`.

## Included Capabilities

- **`ModTestHost` & `IModTestContext`**: Launches an isolated `HeadlessUnitTestSession` (Avalonia Headless + Skia) with an in-process `ModManager` and per-test writable `DataDirectory`.
- **`ModTestHostOptions`**: Controls `HostDirectory`, `DevModPaths`, `IsOnlyDevMods`, `ShouldRunOnUIThread`, and staged mod autoloading.
- **`HostAssemblyBootstrap`**: Automatically resolves host assemblies and native dependencies from the configured Everywhere installation.

## Related Packages

- [`Everywhere.Modding.Testing.NUnit`](https://www.nuget.org/packages/Everywhere.Modding.Testing.NUnit) — `[EverywhereModTest]` attribute for NUnit test suites.
- [`Everywhere.Modding.Sdk`](https://www.nuget.org/packages/Everywhere.Modding.Sdk) — MSBuild SDK for building and packaging `.emod` mods.

## Documentation & License

- SDK Packaging Repository: <https://github.com/Sylinko/Everywhere.Modding.Sdk>
- Upstream Everywhere Source: <https://github.com/Sylinko/Everywhere>
- License: Apache-2.0
