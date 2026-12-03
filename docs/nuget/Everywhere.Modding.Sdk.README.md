# Everywhere.Modding.Sdk

MSBuild SDK and packaging toolchain for building, validating, staging, and signing **Everywhere** mods (`.emod`).

## Quick Start

Create a mod project referencing `Everywhere.Modding.Sdk` (set `EverywhereHostDirectory` in `Everywhere.local.props` or via `-p:EverywhereHostDirectory=...` to point at an Everywhere host build):

```xml
<Project Sdk="Everywhere.Modding.Sdk/1.0.0-beta.1">
  <PropertyGroup>
    <EverywhereModId>com.example.hello</EverywhereModId>
    <EverywhereModDisplayName>Hello Everywhere</EverywhereModDisplayName>
    <EverywhereModVersion>1.0.0</EverywhereModVersion>
    <EverywhereModAuthor>Example Author</EverywhereModAuthor>
  </PropertyGroup>
</Project>
```

Build and package the `.emod` archive:

```bash
dotnet build -c Release
```

## Included Capabilities

- **MSBuild SDK (`Sdk.props` / `Sdk.targets`)**: Resolves Everywhere host assemblies, configures Avalonia/MVVM/i18n bundling targets, stages mod outputs, and creates `.emod` packages.
- **Test Integration (`ModTest.targets`)**: Discovers host directories and staged mod outputs for `Everywhere.Modding.Testing`.
- **CLI Tooling (`tools/net11.0/Everywhere.Modding.Sdk.dll`)**: Supports `import`, `check`, `stage`, `pack`, `keygen`, and `build-index` (including signed repository indexes).

## Related Packages

- [`Everywhere.Modding.Testing`](https://www.nuget.org/packages/Everywhere.Modding.Testing) — In-process headless Everywhere + Avalonia host harness for mod integration tests.
- [`Everywhere.Modding.Testing.NUnit`](https://www.nuget.org/packages/Everywhere.Modding.Testing.NUnit) — `[EverywhereModTest]` NUnit attribute integrating `ModTestHost`.

## Documentation & License

- SDK Packaging Repository: <https://github.com/Sylinko/Everywhere.Modding.Sdk>
- Upstream Everywhere Source: <https://github.com/Sylinko/Everywhere>
- License: Apache-2.0
