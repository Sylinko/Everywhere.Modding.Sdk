<div align="center">
  <img src="assets/icon.png" alt="Everywhere Modding SDK icon" width="128" height="128" />
  <h1>Everywhere Modding SDK</h1>
  <p>
    <a href="https://www.nuget.org/packages/Everywhere.Modding.Sdk"><img alt="Everywhere.Modding.Sdk on NuGet" src="https://img.shields.io/nuget/vpre/Everywhere.Modding.Sdk?label=Everywhere.Modding.Sdk&color=3D8EEA" /></a>
    <a href="https://www.nuget.org/packages/Everywhere.Modding.Testing"><img alt="Everywhere.Modding.Testing on NuGet" src="https://img.shields.io/nuget/vpre/Everywhere.Modding.Testing?label=Everywhere.Modding.Testing&color=3D8EEA" /></a>
    <a href="https://www.nuget.org/packages/Everywhere.Modding.Testing.NUnit"><img alt="Everywhere.Modding.Testing.NUnit on NuGet" src="https://img.shields.io/nuget/vpre/Everywhere.Modding.Testing.NUnit?label=Everywhere.Modding.Testing.NUnit&color=3D8EEA" /></a>
  </p>
</div>

Release packaging and NuGet distribution repository for the **Everywhere** modding SDK and in-process headless testing harness, mirrored from the upstream [`Sylinko/Everywhere`](https://github.com/Sylinko/Everywhere) submodule.

> **Upstream-first repository:** All SDK, testing harness, documentation, and feature code live in [`Sylinko/Everywhere`](https://github.com/Sylinko/Everywhere). Please file issues, feature requests, and pull requests upstream.

## Published Packages

Published directly to **[NuGet.org](https://www.nuget.org/)** (including prerelease and stable versions):

| Package ID | Kind | License | Description |
| --- | --- | --- | --- |
| [`Everywhere.Modding.Sdk`](https://www.nuget.org/packages/Everywhere.Modding.Sdk) | `MSBuildSdk` | Apache-2.0 | MSBuild project SDK, bundled analyzers/source generators, host import, manifest validation, `.zip` staging/packing, and `format: 2` repository index tooling |
| [`Everywhere.Modding.Testing`](https://www.nuget.org/packages/Everywhere.Modding.Testing) | Library | Apache-2.0 | In-process Avalonia headless test host (`ModTestHost`) for integration testing Everywhere mods |
| [`Everywhere.Modding.Testing.NUnit`](https://www.nuget.org/packages/Everywhere.Modding.Testing.NUnit) | Library | Apache-2.0 | NUnit integration (`[EverywhereModTest]`) built on `Everywhere.Modding.Testing` |

## Version Discovery & Autonomous Exploration (Developers & AI Agents)

To keep documentation evergreen across rapid releases, examples below use `<sdk-version>` rather than pinning fixed package versions. Developers and AI coding agents should always query live metadata and inspect installed artifacts directly instead of assuming cached versions or property names:

1. **Resolve the latest version dynamically from NuGet.org**:
   - **.NET CLI**:
     ```bash
     dotnet package search Everywhere.Modding.Sdk --source https://api.nuget.org/v3/index.json --prerelease --exact-match
     ```
   - **Machine-readable JSON** (for scripts and AI agents):
     `https://api.nuget.org/v3-flatcontainer/everywhere.modding.sdk/index.json`
   - **Library & test dependencies**: Prefer `dotnet add package <PackageId> --prerelease` (omit `--prerelease` when targeting stable releases only) so NuGet resolves compatible versions automatically.
2. **Leverage AI Tooling & Progressive References**:
   - **Built-in Mod Creator (`everywhere.creator`)**: In Everywhere, open **Mods → Discover**, install **Mod Creator**, and enable its tools (`manage_mod_dev_host` and `manage_mod`) to automatically discover the local `hostDirectory` / `mod-host.json` and hot-reload or unload mods inside an isolated `--dev-host` session.
   - **Official Agent Skill (`everywhere-mod`)**: Point external coding agents (Claude Code, Codex, Antigravity, Cursor, etc.) to [`Sylinko/skills/skills/everywhere-mod`](https://github.com/Sylinko/skills/tree/main/skills/everywhere-mod) for progressive-disclosure guides on MSBuild packaging, `ModResource` collectible hot-unload rules, host extension recipes, and policy boundaries.
3. **Inspect Restored Artifacts as the Ground Truth**:
   - **Host descriptor**: Read `<EverywhereHost>/mod-host.json` (`<EverywhereHost>/Contents/MonoBundle/mod-host.json` on macOS `.app` bundles) to verify the exact `hostVersion`, `modApiVersion`, target framework, and exported host assemblies.
   - **MSBuild properties, items & targets**: After `dotnet restore`, inspect `Sdk/Sdk.props`, `Sdk/Sdk.targets`, and `Sdk/ModTest.targets` inside your NuGet global-packages folder (`~/.nuget/packages/everywhere.modding.sdk/<sdk-version>/` or `%USERPROFILE%\.nuget\packages\everywhere.modding.sdk\<sdk-version>\`) to explore every supported `<EverywhereMod*>` setting and bundled generator toggle.
   - **CLI subcommands**: Run `dotnet <sdk-package-dir>/tools/<tfm>/Everywhere.Modding.Sdk.dll` without arguments to print the exact command synopsis (`import`, `resolve-deps`, `check`, `stage`, `pack`, `merge`, `keygen`, `build-index`).

## Quick Start

### 1. Minimal Mod Project (`MyMod.csproj`)

```xml
<Project Sdk="Everywhere.Modding.Sdk/<sdk-version>">
  <PropertyGroup>
    <Version>1.0.0</Version>
    <EverywhereModId>acme.my-mod</EverywhereModId>
    <EverywhereModCategory>general</EverywhereModCategory>
    <EverywhereModEntryType>MyMod.Entry</EverywhereModEntryType>
    <EverywhereModAuthor>Acme</EverywhereModAuthor>
    <EverywhereModLicense>MIT</EverywhereModLicense>
  </PropertyGroup>

  <ItemGroup>
    <EverywhereModLocalization Include="en">
      <Name>My Mod</Name>
      <Description>Short summary shown in the Everywhere mod catalog.</Description>
      <Readme>README.md</Readme>
    </EverywhereModLocalization>
  </ItemGroup>
</Project>
```

Pair with a gitignored `Everywhere.local.props` pointing `<EverywhereHost>` to a local Everywhere installation directory (or `.app` bundle on macOS; add `<EverywhereHostVersion>` when referencing host implementation assemblies beyond `Everywhere.Modding.Abstractions`), declare any cross-mod API dependencies deterministically with `<EverywhereModDependency Include="everywhere.api" />` (or explicit `Project` / `Package` paths; the SDK resolves assemblies plus bundled `.xml` docs automatically), then build and pack the `.zip` archive:

```bash
dotnet build -c Release -t:EverywherePack
```

### 2. Minimal Mod Test Project (`MyMod.Tests.csproj`)

Use `Everywhere.Modding.Sdk` with `<EverywhereModRole>Test</EverywhereModRole>` so MSBuild automatically imports host references, stages `<EverywhereTestedMod>` along with its transitive `<EverywhereModDependency>` targets in dependency-first order, preloads headless `ChatWindow` resources, and generates the headless `HostAssemblyBootstrap` initializer:

```xml
<Project Sdk="Everywhere.Modding.Sdk/<sdk-version>">
  <PropertyGroup>
    <EverywhereModRole>Test</EverywhereModRole>
    <EverywhereTestedMod>../MyMod/MyMod.csproj</EverywhereTestedMod>
  </PropertyGroup>

  <ItemGroup>
    <!-- Optional: enables white-box access to mod types inside the active collectible ALC -->
    <ProjectReference Include="../MyMod/MyMod.csproj" Private="false" />
  </ItemGroup>
</Project>
```

Add the NUnit adapter and standard test runner packages via the .NET CLI so NuGet resolves the latest compatible versions automatically:

```bash
dotnet add MyMod.Tests package Everywhere.Modding.Testing.NUnit --prerelease
dotnet add MyMod.Tests package Microsoft.NET.Test.Sdk
dotnet add MyMod.Tests package NUnit3TestAdapter
dotnet test
```

### 3. Documentation, Distribution & Badges

- **Architecture & Testing Docs**: [`Sylinko/Everywhere/docs/Modding`](https://github.com/Sylinko/Everywhere/tree/main/docs/Modding) (`Testing.md`, `RepositoryIndexV2.md`).
- **Publishing Channels**: Distribute independently via a self-hosted `format: 2` HTTPS feed, submit a `mod.json` PR to [`Sylinko/everywhere-mod-registry`](https://github.com/Sylinko/everywhere-mod-registry), or contribute source under `community-mods/` in [`Sylinko/everywhere-mods`](https://github.com/Sylinko/everywhere-mods).
- **One-Click Install & Source Badges**: Generate adaptive light/dark README badges and `sylinko-everywhere://` launch links at [everywhere.sylinko.com/mods/badges](https://everywhere.sylinko.com/mods/badges).

---

## Licensing, Mod Authorship, and Brand Guidelines

### Repository and Package Licenses

- This packaging repository (`LICENSE`, workflows, scripts, and docs) and the three published NuGet packages are licensed under **Apache License, Version 2.0** ([`LICENSE`](LICENSE), [`NOTICE`](NOTICE)).
- Third-party build tools and headless testing binaries bundled inside `Everywhere.Modding.Sdk` and `Everywhere.Modding.Testing` (`Avalonia`, `CommunityToolkit.Mvvm`) are MIT-licensed and documented in each package's `THIRD-PARTY-NOTICES.txt`.
- The full upstream desktop application inside [`Everywhere/`](Everywhere) is dual-licensed under **GNU AGPL-3.0-only** and a separate commercial license ([`Everywhere/LICENSE`](https://github.com/Sylinko/Everywhere/blob/main/LICENSE), [`Everywhere/LICENSE-COMMERCIAL.md`](https://github.com/Sylinko/Everywhere/blob/main/LICENSE-COMMERCIAL.md)).

### Independent Third-Party Mod Authorship Statement

Under the **Everywhere Mod Interface Additional Permission** ([GNU AGPLv3 Section 7 Exception](https://github.com/Sylinko/Everywhere/blob/main/EXCEPTIONS)), independent mod authors may compile, link, test, and distribute independent mods for Everywhere under **any open-source or proprietary license**, provided that:

1. **Independent Module Boundary**: Your mod interacts with Everywhere solely through documented mod loading mechanisms and public host/mod service interfaces, and does not modify, fork, or redistribute the Everywhere host application itself.
2. **Platform Integrity and Security Boundaries**: Your mod does not bypass, spoof, intercept, disable, replace, or obscure Everywhere's account/authentication subsystem, cloud sync, official model gateway, mod cryptographic verification/repository trust controls, or official links, copyright, and sponsorship notices.

### Brand and Identifier Rules

Under [`TRADEMARK.md`](https://github.com/Sylinko/Everywhere/blob/main/TRADEMARK.md):

- You may state factual compatibility with Everywhere (e.g., *"MyMod for Everywhere"* or *"Compatible with Everywhere"*).
- Do **not** use `everywhere` (or any `everywhere.`, `everywhere-`, or `everywhere_` prefix) or any identifier containing `sylinko` (in any position) for third-party mods, packages, source identifiers, or unofficial repositories.
- Do **not** reuse reserved Sylinko logos, icons, banners, or present third-party mods as official or endorsed by Sylinko Inc. without written permission.

### Contributions and Issues

- Please open all bug reports, feature discussions, and pull requests at **[`Sylinko/Everywhere`](https://github.com/Sylinko/Everywhere)**.
- External contributions to `Sylinko/Everywhere` are governed by the **Sylinko Contributor License Agreement (CLA)** at [everywhere.sylinko.com/policies/cla](https://everywhere.sylinko.com/policies/cla).

---

## Maintainer Release Guide (NuGet.org)

### One-Time Prerequisites (Trusted Publishing / OIDC)

This repository uses **NuGet.org Trusted Publishing** (`NuGet/login@v1` with GitHub OIDC) so no long-lived `NUGET_API_KEY` secret is required:

1. On **NuGet.org** (**Account / Organization → Trusted Publishing → Add Policy**), add a policy matching this repository:
   - **Repository Owner**: `Sylinko`
   - **Repository**: `Everywhere.Modding.Sdk`
   - **Workflow File**: `nuget-publish.yml` (filename only, without `.github/workflows/`)
   - **Environment**: `nuget`
2. On **GitHub** (`Sylinko/Everywhere.Modding.Sdk` → **Settings → Environments**), create the **`nuget`** environment (optionally configure required reviewers and limit deployment branches/tags to `main` and `v*.*.*`). Add **`NUGET_USER`** (as an Environment Secret) set to the NuGet.org **profile username** (not the login email address) associated with the Trusted Publishing policy.
3. Optionally reserve the `Everywhere.Modding.*` ID prefix under the **Sylinko** NuGet.org organization before the first push.

### Updating Submodule and Releasing

1. Update the `Everywhere` submodule pointer to the tested upstream `main` commit:

   ```bash
   git submodule update --remote Everywhere
   git add Everywhere
   git commit -m "chore(submodule): bump Everywhere to <sha>"
   ```

2. Publish a **GitHub Release** with a SemVer tag `v<version>` (such as `v<major>.<minor>.<patch>` or `v<major>.<minor>.<patch>-<prerelease>`). When the release transitions to `published`, [`.github/workflows/nuget-publish.yml`](.github/workflows/nuget-publish.yml) automatically:
   - Uses the release tag (without leading `v`) as the NuGet package version,
   - Injects the GitHub Release body as NuGet `PackageReleaseNotes` (falling back to the release URL if blank or over 35,000 characters),
   - Packs `Everywhere.Modding.Sdk`, `Everywhere.Modding.Testing`, and `Everywhere.Modding.Testing.NUnit` with `assets/icon.png`, per-package `docs/nuget/*.README.md`, and `.snupkg` symbol packages,
   - Runs `Everywhere.Modding.Tests`, then authenticates with `NuGet/login@v1` and pushes to NuGet.org.
   - A manual `workflow_dispatch` fallback is also available by providing `version` without a leading `v`.
3. NuGet.org packages are immutable once published: for subsequent fixes, increment the SemVer version (or prerelease suffix) and unlist superseded prereleases on NuGet.org once the corresponding stable release ships.
