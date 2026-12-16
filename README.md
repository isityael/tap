# isityael/tap

The canonical source, issues, pull requests, and releases are hosted on
[Forgejo](https://git.m0sh1.cc/isityael/tap). The
[GitHub repository](https://github.com/isityael/tap) is a public Git mirror and
Homebrew release-asset endpoint.

## Install formulae and casks

Add the tap with its explicit GitHub mirror URL:

```sh
brew tap isityael/tap https://github.com/isityael/tap.git
```

Install a formula or a macOS app with its full tap name:

```sh
brew install isityael/tap/apple-mail-mcp
brew install --cask isityael/tap/headlamp
brew install --cask isityael/tap/nicegram
```

### Ghostgram Desktop (Apple silicon)

Installation of `isityael/tap/ghostgram` is disabled. macOS blocked the
upstream 6.8.2 app as malware and its signing certificate is revoked.
Keep Gatekeeper enabled. A replacement requires reviewed source, a new
Developer ID signature, notarization and a successful Gatekeeper check.

### Zig with LLVM 23

Use the qualified names for Zig 0.17.1, Zigmod r108 and cargo-zigbuild 0.25.0.
Both Zigmod and cargo-zigbuild depend on the tap's Zig.

```sh
brew install isityael/tap/zig isityael/tap/zigmod isityael/tap/cargo-zigbuild
brew test isityael/tap/zig
brew test isityael/tap/zigmod
brew test isityael/tap/cargo-zigbuild
```

These formulae build from source. Zig uses upstream LLVM 23 backports and
links against Homebrew's `llvm@23` and `lld@23`. Homebrew reuses the installed
`llvm` and `lld` when those names resolve to version 23. Unqualified installs
select Homebrew Core. Run `zig cc --version` to check which compiler your
shell selects before running `cargo zigbuild`.

## Compatibility

Existing `yaelmoshi/tap` installations remain supported and continue to update
from the same GitHub mirror.

In a `brew bundle` `Brewfile`:

```ruby
tap "isityael/tap", "https://github.com/isityael/tap.git"
brew "isityael/tap/apple-mail-mcp"
cask "isityael/tap/headlamp"
```

## Check for updates

Run `brew livecheck --tap isityael/tap` to compare the tap against upstream.
The Apple Mail MCP formula follows the fork's v2 releases. The SecureCloud
casks use the vendor's rolling macOS downloads and read versions from its
download page.

From a checkout, run `brew style Formula Casks` to check package style.
Use `bash Scripts/update-checksums.sh --check <package-file.rb>` to verify
pinned checksums without rewriting the definition. Omit `--check` when
refreshing checksums after a version bump.

## Documentation

`brew help`, `man brew` or check [Homebrew's documentation](https://docs.brew.sh).
