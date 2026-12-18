# Everywhere.Modding.Testing

In-process headless **Everywhere** + Avalonia host testing harness for integration and UI testing of Everywhere mods without a running desktop window manager.

## Quick Start

Use `Everywhere.Modding.Sdk` with `<EverywhereModRole>Test</EverywhereModRole>` and `<EverywhereTestedMod>` in your test project (so MSBuild stages your mod and generates the `HostAssemblyBootstrap` module initializer), add `Everywhere.Modding.Testing`, and drive `ModTestHost`:

```csharp
using Everywhere.Modding.Testing;

await ModTestHost.RunAsync(async host =>
{
    // Access loaded mods, host services, isolated data directory, and UI thread helpers:
    var dataDir = host.GetModDataDirectory("acme.hello");
    await host.DrainUIAsync();
});
```

> **UI Dispatcher Tip**: Prefer `[EverywhereModTest]` (from `Everywhere.Modding.Testing.NUnit`) or `ModTestHost.RunAsync(...)` so `Avalonia.Headless` pumps `Dispatcher.UIThread` continuously throughout mod activation, UI interaction, and retirement. Use low-level `ModTestHost.CreateAsync(ModTestHostOptions?)` only when wrapping UI/lifecycle calls in `host.InvokeOnUIThreadAsync(...)`.

## Included Capabilities

- **`ModTestHost` & `IModTestContext`**: Launches an isolated `HeadlessUnitTestSession` (Avalonia Headless + Skia) with preloaded core settings and `ChatWindow` resources (enabling headless UI tests for `everywhere.api` extensions), an in-process `ModManager`, and per-test writable `DataDirectory`.
- **`ModTestHostOptions`**: Controls `HostDirectory`, `DevModPaths`, `IsOnlyDevMods`, `ShouldAutoLoadStagedMods`, `ConfigureServices`, and `EngineOptions`.
- **`HostAssemblyBootstrap`**: Automatically resolves host assemblies and native dependencies from the configured Everywhere installation (`<EverywhereHost>`).

## Related Packages & Documentation

- [`Everywhere.Modding.Testing.NUnit`](https://www.nuget.org/packages/Everywhere.Modding.Testing.NUnit) — `[EverywhereModTest]` attribute for NUnit test suites.
- [`Everywhere.Modding.Sdk`](https://www.nuget.org/packages/Everywhere.Modding.Sdk) — MSBuild SDK for building, testing, and packaging `.zip` mods.
- Mod Testing Architecture Guide: <https://github.com/Sylinko/Everywhere/blob/main/docs/Modding/Testing.md>
- AI Agent Guide (`everywhere-mod` skill): <https://github.com/Sylinko/skills/tree/main/skills/everywhere-mod>
- SDK Packaging Repository: <https://github.com/Sylinko/Everywhere.Modding.Sdk>
- License: Apache-2.0
