set positional-arguments

app_id := "io.github.Adda0.Stardrop"
manifest := app_id + ".yaml"
branch := "local"
output := ".flatpak-output"
build_dir := output + "/build"
repo := output + "/repo"
bundle := output + "/" + app_id + ".flatpak"

# List recipes. Enter the toolchain first with `nix develop`.
default:
    @just --list

# Validate the manifest, desktop entry and AppStream metadata offline.
check:
    flatpak-builder --show-manifest "{{manifest}}" > /dev/null
    desktop-file-validate "{{app_id}}.desktop"
    appstreamcli validate --no-net "{{app_id}}.metainfo.xml"

# Run Flathub manifest lint (requires the org.flatpak.Builder Flatpak).
lint:
    flatpak run --command=flatpak-builder-lint org.flatpak.Builder manifest "{{manifest}}"

# Check upstream sources without editing the manifest (requires the external data checker Flatpak).
check-updates:
    flatpak run org.flathub.flatpak-external-data-checker "{{manifest}}"

# Install the manifest's SDK, extensions and runtime from the user's flathub remote.
deps:
    flatpak-builder --user --assumeyes --install-deps-from=flathub --install-deps-only "{{build_dir}}" "{{manifest}}"

# Build and export the app to a local OSTree repository. Extra flags go to flatpak-builder.
build *flags:
    mkdir --parents "{{output}}"
    # The Nix-provided rofiles-fuse cannot use the host's privileged fusermount.
    flatpak-builder --disable-rofiles-fuse --force-clean --default-branch="{{branch}}" --repo="{{repo}}" "$@" "{{build_dir}}" "{{manifest}}"

# Build a single-file Flatpak bundle under .flatpak-output/.
bundle: build
    flatpak build-bundle "{{repo}}" "{{bundle}}" "{{app_id}}" "{{branch}}"

# Install the bundle in the user installation on a separate local branch.
install: bundle
    flatpak install --user --noninteractive --bundle "{{bundle}}"

# Build and install the current checkout, then launch it instead of the Flathub release.
run: install
    flatpak run --user --branch="{{branch}}" "{{app_id}}"
