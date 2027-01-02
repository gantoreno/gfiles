<p align="center">
  <img src=".github/icon.png" width="150" alt="Gfiles icon" />
</p>

# Gfiles

[![Issues](https://img.shields.io/github/issues/gantoreno/gfiles)](https://github.com/gantoreno/gfiles/issues)
[![Forks](https://img.shields.io/github/forks/gantoreno/gfiles)](https://github.com/gantoreno/gfiles/network/members)
[![Stars](https://img.shields.io/github/stars/gantoreno/gfiles)](https://github.com/gantoreno/gfiles/stargazers)
[![License](https://img.shields.io/github/license/gantoreno/gfiles)](LICENSE.md)

My personal macOS and Linux dotfiles for a small, terminal-first development environment. The repository is intentionally focused on the configuration I actively use, with Git as the source of truth and [mise](https://mise.jdx.dev/) installing tools and linking configuration into my home directory.

> [!NOTE]
>
> This is a personal setup, not a universal installer. The bootstrap targets Apple Silicon macOS and glibc-based Linux on x86_64 or arm64. The examples use a clone at `~/Developer/gantoreno/gfiles`, but the repository can live elsewhere. Review the files before using them on another machine.

## Setup

- **Terminal:** [Ghostty](https://ghostty.org/) with Tokyo Night
- **Shell:** [Zsh](https://www.zsh.org/) with [Oh My Zsh](https://ohmyz.sh/) and the [Starship](https://starship.rs/) prompt
- **Editor:** [Neovim](https://neovim.io/) with [LazyVim](https://www.lazyvim.org/), Tokyo Night, and Sidekick
- **AI tooling:** Codex CLI, Grok CLI, Claude Code, [OpenCode](https://opencode.ai/), [Antigravity CLI](https://github.com/google-antigravity/antigravity-cli), and [Ollama](https://ollama.com/)

The shell activates mise, through the Oh My Zsh plugin, and zoxide. Every host uses the Starship prompt; the hosts named `forge` and `atlas` also run Fastfetch at startup. Mise selects the Node, Python, Go, Rust, Java, Bun, and pnpm versions; fnm, SDKMAN activation, and direnv hooks are no longer needed.

## Tracked configuration

The repository mirrors the home directory: each path below is the same here and under `~`.

| Path | Purpose |
| --- | --- |
| `.zshenv` | Mise shims for non-interactive shells |
| `.zshrc` | Interactive shell, PATH, plugins, and aliases |
| `.config/ghostty` | Terminal appearance and window defaults |
| `.config/nvim` | LazyVim configuration and plugin lockfile |
| `.config/opencode` | OpenCode CLI/TUI settings |
| `.config/mise/config.toml` | Personal tool versions and mise settings |
| `.claude/settings.json.tera` | Template for Claude Code settings and enabled plugins |

## Installation

Install **mise 2026.10.17 or newer** and Git first; it bundles updated root certificates. Use the standalone installer rather than a package manager, so `mise self-update` can update it:

```sh
curl https://mise.run | sh
```

It puts the executable in `~/.local/bin`; add that directory to `PATH` before continuing. On macOS, Git ships with the Xcode Command Line Tools (`xcode-select --install`). On Linux, install Git and the native build prerequisites for your distribution; see the [mise installation instructions](https://mise.jdx.dev/installing-mise.html) for other methods.

Node's prebuilt Linux binaries also load `libatomic.so.1`, which minimal Debian and Ubuntu installs omit. Without it, Node fails to install, mise skips the npm-based tools that depend on it (such as Vercel CLI), and bootstrap stops before its hooks run. Install it first; other distributions package it as `libatomic`:

```sh
sudo apt install libatomic1
```

Then clone the repository and bootstrap:

```sh
git clone https://github.com/gantoreno/gfiles.git \
  "$HOME/Developer/gantoreno/gfiles"
cd "$HOME/Developer/gantoreno/gfiles"

mise trust mise.toml
mise trust .config/mise/config.toml
mise bootstrap --dry-run
mise bootstrap
```

Bootstrap installs the declared native packages, clones Oh My Zsh, creates the dotfile links, and installs the development tools. It then runs the `skills` task, which installs the global agent skills listed in `mise.toml`. On Linux, a hook after the native packages also generates the `en_US.UTF-8` locale for Homebrew's glibc. Open a new Zsh shell afterward.

On Linux, bootstrap does not change your login shell, and the Zsh it installs lives under the Linuxbrew prefix, outside the default `PATH`. Until Zsh is the login shell, `.zshrc` never runs: mise is not activated, so installed tools such as `codex` are not on `PATH`. Register Zsh as a login shell, select it, and log in again:

```sh
echo /home/linuxbrew/.linuxbrew/bin/zsh | sudo tee -a /etc/shells
chsh -s /home/linuxbrew/.linuxbrew/bin/zsh
```

`mise.toml` declares native packages, cloned repositories, dotfile destinations, and setup hooks. `.config/mise/config.toml` declares personal tool defaults and is linked into `~/.config/mise/config.toml`, making them available from any directory. Project-specific mise configurations can override those defaults.

The native `brew:` package installer is built into mise and supports both target platforms; a separate Homebrew CLI is not required on Linux. Existing Homebrew packages count as installed. Bootstrap installs missing packages without upgrading existing ones. Prefix creation on Linux may require sudo. Native packages follow their package source's available versions.

Homebrew's Linux bottles are built on Ubuntu 24.04 and can require glibc up to 2.39. On older hosts, such as Ubuntu 22.04 (glibc 2.35), they fail with ``version `GLIBC_2.38' not found``. Homebrew adds its own glibc in that case, but mise's installer does not, so `mise.toml` declares `brew:glibc` on every Linux host. Brewed programs then load Homebrew's glibc through `/home/linuxbrew/.linuxbrew/lib/ld.so`. Mise skips glibc's locale setup step, so the hook generates `en_US.UTF-8` for brewed programs.

## Tools and updates

The declared tools cover the terminal environment in this repository: language runtimes, pnpm, Yarn (classic), uv, Starship, Fastfetch, lazygit, zoxide, ripgrep, fd, fzf, GitHub CLI, flyctl, mkcert, Caddy, Vercel CLI, 1Password CLI, aws-mfa, Codex CLI, Grok CLI, Claude Code, OpenCode, and Antigravity CLI (`agy`), plus Git, GCC, Zsh, Neovim, and Ollama as native packages. Neovim is installed by `mise bootstrap` through `brew:neovim`, and its configuration is linked to `~/.config/nvim`. Existing Neovim installations, including Homebrew HEAD builds, are preserved. aws-mfa is installed with the pipx backend, which uses the declared uv. This is a curated tool list, not a snapshot of every application installed on the Mac.

The `brew:gcc` package uses versioned executables on both macOS and Linux, such as `gcc-16` and `g++-16`. It does not provide an unversioned `gcc` command. Check with `gcc-16 --version` (adjust the suffix for the installed major version), and select it for builds with `CC=gcc-16 CXX=g++-16`. On macOS, `/usr/bin/gcc` is Apple Clang.

If the versioned command is also missing, open a new Zsh shell and run `mise bootstrap packages status` from this repository to check whether `brew:gcc` was installed. Run `mise bootstrap` to install missing packages; `mise install` only installs the development tools.

From the repository root:

```sh
mise install                      # Install missing development tools
mise bootstrap packages status    # Inspect native package state
mise bootstrap repos update       # Pull Oh My Zsh
mise outdated                     # See available development-tool updates
mise upgrade                      # Install them; old versions are pruned later
mise self-update                  # Update mise itself
mise run check                    # Check shell syntax
```

Rust uses mise's built-in rustup integration and includes Cargo, rustfmt, and Clippy. `rust = "latest"` selects the newest installed stable release; run `mise upgrade rust` to install updates. Project `rust-toolchain` and `rust-toolchain.toml` files are enabled and can override that personal default. Downloading toolchains or uncached Cargo dependencies requires internet access; installed toolchains and cached dependencies work offline.

Development tools track `latest`, except Node (`lts`), Java (the `jetbrains-jcef-21` runtime), and Yarn (`1`, classic). Mise resolves these to the newest installed match, so a machine stays on its current versions until `mise upgrade` runs; a fresh machine gets the newest releases available at install time, so two machines can differ. To add a tool, run `mise use --path .config/mise/config.toml TOOL@latest`, then review the config diff. Add system packages to `[bootstrap.packages]` in `mise.toml`.

## Dotfiles

Mise creates explicit file and directory symlinks from the `[dotfiles]` table in `mise.toml`; only listed paths are managed. `~/.claude/settings.json` is the exception: it is rendered from a template, so it is a regular file. Whole-directory links mean files an application creates in `~/.config/nvim`, `~/.config/ghostty`, or `~/.config/opencode` land in this repository. In `~/.config/opencode`, the local `service.json` credential and Orca-managed `plugins/orca-*` files are ignored by Git.

```sh
mise bootstrap dotfiles apply --dry-run
mise bootstrap dotfiles apply
mise bootstrap dotfiles status
```

Existing real files or directories at a target cause a conflict. Back them up outside the target path before applying; the normal setup does not force replacements. Existing links pointing elsewhere are replaced. To remove a link while preserving its source, use `mise bootstrap dotfiles unapply '~/.config/nvim'` from the repository root. Keep the checkout in place while its links are in use.

## Machine-specific setup

- On macOS, `mise bootstrap` installs Ghostty through `brew-cask:ghostty` and leaves updates to Ghostty. On Linux, the same command installs the [community AppImage](https://github.com/pkgforge-dev/ghostty-appimage) for x86_64 or ARM64. Run `ghostty` from a new Zsh shell and update it with `mise upgrade github:pkgforge-dev/ghostty-appimage`. The AppImage does not install a desktop launcher.
- Install VS Code and other desktop applications separately on both platforms. The shell uses Neovim as its editor when `code` is unavailable.
- LazyVim installs its plugins when Neovim starts.
- Orca registers its status plugins in OpenCode's `cli.json` and `tui.json` with absolute paths under the current home directory, and writes the plugin files into `~/.config/opencode/plugins` on startup. The tracked JSON files keep those entries; Orca updates them on another machine.
- Ollama's service and models are separate from its CLI installation.
- Claude Code uses Amazon Bedrock. Its token lives in an untracked `~/.zshrc.local`, which `.zshrc` sources. Create it before bootstrapping, then open a new shell:

  ```sh
  (umask 077; echo 'export AWS_BEARER_TOKEN_BEDROCK=...' > ~/.zshrc.local)
  ```

  Bootstrap renders `~/.claude/settings.json` from the template with the token filled in, so Claude Code authenticates however it starts, including from desktop apps such as T3 Code that don't pass shell variables through. Bootstrap stops if the variable is unset; `mise bootstrap --prompt-secrets` asks for it instead.
- The rendered settings file is a copy, not a link. Settings Claude Code changes itself, such as toggled plugins, stay local until you copy them into the template, and the next apply warns before overwriting them. The rest of `~/.claude` (history, sessions, project memory, and app-installed skills) is not tracked.
- Emil Kowalski's agent skills are listed in the `skills` task in `mise.toml`, not copied into this repository. The task installs them into `~/.agents/skills` and links them into `~/.claude/skills`. To add one, run `npx skills add emilkowalski/skills --skill NAME -g`, then add the name to the task. `mise run skills` reinstalls them all at their latest versions. Skills that apps install for themselves, such as Ardia's, are left to those apps.
- Existing fnm, SDKMAN, and direnv installations are left on disk, but the shell no longer activates them. Language packages installed globally under old runtimes may need reinstalling for mise's runtimes.

## License

Licensed under the [GNU GPLv3](LICENSE.md).
