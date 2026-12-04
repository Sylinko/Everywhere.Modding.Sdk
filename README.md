<div align="center">
  <img src="assets/icon.png" alt="Everywhere Modding SDK icon" width="128" height="128" />
  <h1>Everywhere Modding SDK</h1>
</div>

Release packaging and NuGet distribution repository for the **Everywhere** modding SDK and in-process headless testing harness, mirrored from the upstream [`Sylinko/Everywhere`](https://github.com/Sylinko/Everywhere) submodule.

> **Upstream-first repository:** All SDK, testing harness, documentation, and feature code live in [`Sylinko/Everywhere`](https://github.com/Sylinko/Everywhere). Please file issues, feature requests, and pull requests upstream.

## Published Packages

Published directly to **[NuGet.org](https://www.nuget.org/)** (including `-beta.*` / `-rc.*` prerelease versions):

| Package ID | Kind | License | Description |
| --- | --- | --- | --- |
| `Everywhere.Modding.Sdk` | `MSBuildSdk` | Apache-2.0 | MSBuild project SDK, source generators, host import, manifest validation, mod staging/packing, and repository index tooling |
| `Everywhere.Modding.Testing` | Library | Apache-2.0 | In-process Avalonia headless test host (`ModTestHost`) for integration testing Everywhere mods |
| `Everywhere.Modding.Testing.NUnit` | Library | Apache-2.0 | NUnit integration (`[EverywhereModTest]`) built on `Everywhere.Modding.Testing` |

## Quick Start

Both NuGet.org stable and prerelease builds restore directly from the standard `nuget.org` source (enable prereleases in your IDE or specify the exact prerelease version in your `.csproj`).

### 1. Minimal Mod Project (`MyMod.csproj`)

```xml
<Project Sdk="Everywhere.Modding.Sdk/1.0.0-beta.1">
  <PropertyGroup>
    <TargetFramework>net11.0</TargetFramework>
    <Version>1.0.0</Version>
    <EverywhereModId>acme.my-mod</EverywhereModId>
    <EverywhereModEntryType>MyMod.Entry</EverywhereModEntryType>
    <EverywhereModAuthor>Acme</EverywhereModAuthor>
    <EverywhereModLicense>MIT</EverywhereModLicense>
    <!-- Provide local or extracted Everywhere host path in Everywhere.local.props -->
  </PropertyGroup>
</Project>
```

### 2. Minimal Mod Test Project (`MyMod.Tests.csproj`)

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net11.0</TargetFramework>
    <IsPackable>false</IsPackable>
  </PropertyGroup>

  <ItemGroup>
    <PackageReference Include="Everywhere.Modding.Testing.NUnit" Version="1.0.0-beta.1" />
    <PackageReference Include="Microsoft.NET.Test.Sdk" Version="18.3.0" />
    <PackageReference Include="NUnit3TestAdapter" Version="6.3.1" />
  </ItemGroup>

  <ItemGroup>
    <ProjectReference Include="../MyMod/MyMod.csproj" Private="false" />
  </ItemGroup>
</Project>
```

For full documentation on mod architecture, UI testing pitfalls, and packaging, see the [upstream Modding documentation](https://github.com/Sylinko/Everywhere/tree/feat/mod/docs/Modding).

---

## Licensing, Mod Authorship, and Brand Guidelines

### Repository and Package Licenses

- This packaging repository (`LICENSE`, workflows, scripts, and docs) and the three published NuGet packages are licensed under **Apache License, Version 2.0** ([`LICENSE`](LICENSE), [`NOTICE`](NOTICE)).
- Third-party build tools and headless testing binaries bundled inside `Everywhere.Modding.Sdk` and `Everywhere.Modding.Testing` (`Avalonia`, `CommunityToolkit.Mvvm`) are MIT-licensed and documented in each package's `THIRD-PARTY-NOTICES.txt`.
- The full upstream desktop application inside [`Everywhere/`](Everywhere) is dual-licensed under **GNU AGPL-3.0-only** and a separate commercial license ([`Everywhere/LICENSE`](https://github.com/Sylinko/Everywhere/blob/main/LICENSE), [`Everywhere/LICENSE-COMMERCIAL.md`](https://github.com/Sylinko/Everywhere/blob/main/LICENSE-COMMERCIAL.md)).

### Independent Third-Party Mod Authorship Statement

Under the **Everywhere Mod Interface Additional Permission** ([GNU AGPLv3 Section 7 Exception](https://github.com/Sylinko/Everywhere/blob/feat/mod/EXCEPTIONS)), independent mod authors may compile, link, test, and distribute independent mods for Everywhere under **any open-source or proprietary license**, provided that:

1. **Independent Module Boundary**: Your mod interacts with Everywhere solely through documented mod loading mechanisms and public host/mod service interfaces, and does not modify, fork, or redistribute the Everywhere host application itself.
2. **Platform Integrity and Security Boundaries**: Your mod does not bypass, spoof, intercept, disable, replace, or obscure Everywhere's account/authentication subsystem, cloud sync, official model gateway, mod cryptographic verification/repository trust controls, or official links, copyright, and sponsorship notices.

### Brand and Identifier Rules

Under [`TRADEMARK.md`](https://github.com/Sylinko/Everywhere/blob/feat/mod/TRADEMARK.md):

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

1. Update the `Everywhere` submodule pointer to the tested upstream commit (once `feat/mod` is merged to `main`, switch `.gitmodules` branch from `feat/mod` to `main`):

   ```bash
   git submodule update --remote Everywhere
   git add Everywhere
   git commit -m "chore(submodule): bump Everywhere to <sha>"
   ```

2. Publish a **GitHub Release** (creating a semver tag such as `v1.0.0-beta.1`). When the release transitions to `published`, [`.github/workflows/nuget-publish.yml`](.github/workflows/nuget-publish.yml) automatically:
   - Uses the release tag (without leading `v`) as the NuGet package version,
   - Injects the GitHub Release body as NuGet `PackageReleaseNotes` (falling back to the release URL if blank or over 35,000 characters),
   - Packs `Everywhere.Modding.Sdk`, `Everywhere.Modding.Testing`, and `Everywhere.Modding.Testing.NUnit` with `assets/icon.png`, per-package `docs/nuget/*.README.md`, and `.snupkg` symbol packages,
   - Runs `Everywhere.Modding.Tests`, then authenticates with `NuGet/login@v1` and pushes to NuGet.org.
   - A manual `workflow_dispatch` fallback is also available by providing `version` without a leading `v`.
3. NuGet.org packages are immutable once published: for subsequent fixes, increment the prerelease version (`1.0.0-beta.2`, `1.0.0-rc.1`), and unlist superseded prereleases on NuGet.org after `1.0.0` GA ships.
