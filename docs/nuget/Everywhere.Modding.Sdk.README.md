# Everywhere.Modding.Sdk

MSBuild SDK and packaging toolchain for building, validating, staging, and indexing **Everywhere** mods (`.zip`).

## Version Discovery & Self-Inspection

Resolve the latest published `<sdk-version>` dynamically rather than relying on hardcoded version strings:

```bash
dotnet package search Everywhere.Modding.Sdk --source https://api.nuget.org/v3/index.json --prerelease --exact-match
```

- **Machine-readable version list**: `https://api.nuget.org/v3-flatcontainer/everywhere.modding.sdk/index.json`
- **AI Agent Guide (`everywhere-mod` skill)**: <https://github.com/Sylinko/skills/tree/main/skills/everywhere-mod>
- **On-disk ground truth**: After restore, inspect `Sdk/Sdk.props`, `Sdk/Sdk.targets`, and `Sdk/ModTest.targets` in your NuGet package cache for all `<EverywhereMod*>` properties/items, read `<EverywhereHost>/mod-host.json` for host/API versions, and run `dotnet <sdk-package-dir>/tools/<tfm>/Everywhere.Modding.Sdk.dll` without arguments to print the live CLI synopsis.

## Quick Start

Create a mod project referencing `Everywhere.Modding.Sdk` (point `<EverywhereHost>` in a gitignored `Everywhere.local.props` or via `-p:EverywhereHost=...` to an Everywhere installation directory or macOS `.app` bundle containing `mod-host.json`):

```xml
<Project Sdk="Everywhere.Modding.Sdk/<sdk-version>">
  <PropertyGroup>
    <Version>1.0.0</Version>
    <EverywhereModId>acme.hello</EverywhereModId>
    <EverywhereModCategory>general</EverywhereModCategory>
    <EverywhereModEntryType>Acme.Hello.HelloMod</EverywhereModEntryType>
    <EverywhereModAuthor>Acme</EverywhereModAuthor>
    <EverywhereModLicense>MIT</EverywhereModLicense>
  </PropertyGroup>

  <ItemGroup>
    <EverywhereModLocalization Include="en">
      <Name>Hello Everywhere</Name>
      <Description>Short summary shown in the Everywhere mod catalog.</Description>
      <Readme>README.md</Readme>
    </EverywhereModLocalization>
  </ItemGroup>
</Project>
```

Build and package the distributable `.zip` archive:

```bash
dotnet build -c Release -t:EverywherePack
```

## Included Capabilities

- **MSBuild SDK (`Sdk.props` / `Sdk.targets`)**: Imports Everywhere host assemblies (`Private="false"`), attaches bundled Avalonia/MVVM/Configuration/I18N build tasks, IDE XAML schemas (`AvaloniaItemSchema.xaml`, `AvaloniaRules.Project.xml`), and source generators, deterministically resolves `<EverywhereModDependency Include="..." />` across host built-in mods (`PEReader`) and explicit `Project` / `Package` paths (with `<EverywhereModIncludeXmlDocumentation>` support), validates manifests and assembly references, stages mod outputs (`EverywhereStage`), and creates `.zip` packages (`EverywherePack`).
- **Test Integration (`ModTest.targets`)**: Enabled via `<EverywhereModRole>Test</EverywhereModRole>` to stage `<EverywhereTestedMod>` projects alongside transitive `<EverywhereModDependency>` stages in dependency-first order and emit `HostAssemblyBootstrap` metadata for `Everywhere.Modding.Testing`.
- **CLI Tooling (`tools/<tfm>/Everywhere.Modding.Sdk.dll`)**: Supports `import`, `resolve-deps`, `check`, `stage`, `pack`, `merge`, `keygen`, and `format: 2` `build-index` (with cold version sharding, external icons up to 256 KiB, and ECDSA P-256 signing).

## Related Packages & Resources

- [`Everywhere.Modding.Testing`](https://www.nuget.org/packages/Everywhere.Modding.Testing) — In-process headless Everywhere + Avalonia host harness (`ModTestHost`).
- [`Everywhere.Modding.Testing.NUnit`](https://www.nuget.org/packages/Everywhere.Modding.Testing.NUnit) — `[EverywhereModTest]` NUnit attribute integrating `ModTestHost`.
- Official Registry & Self-Hosting Guide: <https://github.com/Sylinko/everywhere-mod-registry>
- README Badges & Deep-Link Generator: <https://everywhere.sylinko.com/mods/badges>
- SDK Packaging Repository: <https://github.com/Sylinko/Everywhere.Modding.Sdk>
- Upstream Everywhere Source: <https://github.com/Sylinko/Everywhere>
- License: Apache-2.0
