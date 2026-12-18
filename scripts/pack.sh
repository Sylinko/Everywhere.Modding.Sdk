#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 3 ]]; then
  echo "Usage: $0 <version> [output-dir] [everywhere-root]" >&2
  exit 2
fi

version="$1"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output_dir="${2:-$repo_root/artifacts}"
everywhere_root="${3:-$repo_root/Everywhere}"

if command -v cygpath >/dev/null 2>&1; then
  output_dir="$(cygpath -u "$output_dir")"
  everywhere_root="$(cygpath -u "$everywhere_root")"
fi

case "$output_dir" in
  /*) ;;
  *) output_dir="$PWD/$output_dir" ;;
esac

case "$everywhere_root" in
  /*) ;;
  *) everywhere_root="$(cd "$everywhere_root" && pwd)" ;;
esac

# Convert MSYS/Git Bash drive paths (e.g. /d/...) for Windows native tools (dotnet/python3).
if command -v cygpath >/dev/null 2>&1; then
  repo_root_native="$(cygpath -m "$repo_root")"
  output_dir_native="$(cygpath -m "$output_dir")"
  everywhere_root_native="$(cygpath -m "$everywhere_root")"
else
  repo_root_native="$repo_root"
  output_dir_native="$output_dir"
  everywhere_root_native="$everywhere_root"
fi

# Strip optional prerelease/build metadata for 4-part AssemblyVersion/FileVersion.
core_version="${version%%[-+]*}"
if [[ ! "$core_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Invalid semantic version '$version': expected MAJOR.MINOR.PATCH[-prerelease]." >&2
  exit 2
fi
assembly_version="${core_version}.0"
copyright="${COPYRIGHT:-Copyright $(date -u +%Y) Sylinko}"
targets_file="$repo_root_native/scripts/PackageMetadata.targets"

mkdir -p "$output_dir"
rm -f "$output_dir"/*.nupkg "$output_dir"/*.snupkg

common_props=(
  -c Release
  --output "$output_dir_native"
  "-p:Version=$version"
  "-p:PackageVersion=$version"
  "-p:AssemblyVersion=$assembly_version"
  "-p:FileVersion=$assembly_version"
  "-p:InformationalVersion=$version"
  "-p:IncludeSourceRevisionInInformationalVersion=false"
  "-p:Copyright=$copyright"
  "-p:CustomAfterMicrosoftCommonTargets=$targets_file"
  "-p:EverywhereSdkRepoRoot=$repo_root_native"
)

echo "Packing Everywhere.Modding.Sdk ($version)..."
dotnet pack "$everywhere_root_native/src/Everywhere.Modding.Sdk/Everywhere.Modding.Sdk.csproj" \
  "${common_props[@]}"

for project in Everywhere.Modding.Testing Everywhere.Modding.Testing.NUnit; do
  echo "Packing $project ($version, with snupkg symbols)..."
  dotnet pack "$everywhere_root_native/src/$project/$project.csproj" \
    "${common_props[@]}" \
    -p:IncludeSymbols=true \
    -p:SymbolPackageFormat=snupkg
done

echo "Verifying generated packages in $output_dir..."
expect_release_notes=0
if [[ -n "${PackageReleaseNotes:-}" ]]; then
  expect_release_notes=1
fi

expected_nupkgs=(
  "Everywhere.Modding.Sdk.$version.nupkg"
  "Everywhere.Modding.Testing.$version.nupkg"
  "Everywhere.Modding.Testing.NUnit.$version.nupkg"
)
expected_snupkgs=(
  "Everywhere.Modding.Testing.$version.snupkg"
  "Everywhere.Modding.Testing.NUnit.$version.snupkg"
)

for pkg in "${expected_nupkgs[@]}" "${expected_snupkgs[@]}"; do
  if [[ ! -f "$output_dir/$pkg" ]]; then
    echo "Missing expected package artifact: $output_dir/$pkg" >&2
    exit 1
  fi
done

if command -v python3 >/dev/null 2>&1; then
  python3 - "$output_dir_native" "$version" "$expect_release_notes" <<'PYEOF'
import os
import sys
import xml.etree.ElementTree as ET
import zipfile

out_dir, version, expect_notes = sys.argv[1], sys.argv[2], sys.argv[3] == "1"

packages = [
    ("Everywhere.Modding.Sdk", True),
    ("Everywhere.Modding.Testing", False),
    ("Everywhere.Modding.Testing.NUnit", False),
]

for pkg_id, is_sdk in packages:
    nupkg_path = os.path.join(out_dir, f"{pkg_id}.{version}.nupkg")
    with zipfile.ZipFile(nupkg_path, "r") as zf:
        names = set(zf.namelist())
        for req in ("icon.png", "README.md", "LICENSE"):
            if req not in names:
                raise SystemExit(f"{nupkg_path}: missing required entry '{req}'")
        if is_sdk:
            for req in (
                "Sdk/Sdk.props",
                "Sdk/Sdk.targets",
                "Sdk/ModTest.targets",
                "Sdk/BundledAvalonia.targets",
                "Sdk/AvaloniaItemSchema.xaml",
                "Sdk/AvaloniaRules.Project.xml",
                "tools/net11.0/Everywhere.Modding.Sdk.dll",
                "tools/net11.0/bundled/avalonia/AvaloniaVersion.props",
            ):
                if req not in names:
                    raise SystemExit(f"{nupkg_path}: missing SDK entry '{req}'")

        nuspec_names = [n for n in names if n.endswith(".nuspec")]
        if len(nuspec_names) != 1:
            raise SystemExit(f"{nupkg_path}: expected 1 .nuspec, found {nuspec_names}")

        root = ET.fromstring(zf.read(nuspec_names[0]))
        ns = {"n": root.tag.split("}")[0].lstrip("{")} if "}" in root.tag else {"n": ""}
        prefix = "n:" if ns["n"] else ""
        md = root.find(f"{prefix}metadata", ns)
        if md is None:
            raise SystemExit(f"{nupkg_path}: missing <metadata>")

        def text_of(tag):
            el = md.find(f"{prefix}{tag}", ns)
            return el.text.strip() if el is not None and el.text else ""

        if text_of("icon") != "icon.png":
            raise SystemExit(f"{nupkg_path}: <icon> was {text_of('icon')!r}")
        if text_of("readme") != "README.md":
            raise SystemExit(f"{nupkg_path}: <readme> was {text_of('readme')!r}")
        if text_of("projectUrl") != "https://github.com/Sylinko/Everywhere.Modding.Sdk":
            raise SystemExit(f"{nupkg_path}: <projectUrl> was {text_of('projectUrl')!r}")
        if not text_of("copyright"):
            raise SystemExit(f"{nupkg_path}: missing <copyright>")
        if expect_notes and not text_of("releaseNotes"):
            raise SystemExit(f"{nupkg_path}: expected non-empty <releaseNotes>")

print("Verified all .nupkg/.snupkg metadata and archive contents.")
PYEOF
fi

ls -la "$output_dir"
