# Review findings

- **[P2] Existing Nushell config directories won’t be linked correctly** — `scripts/setup-links:34`
  If `~/.config/nushell` already exists as a real directory—which Nushell may create on first launch—`point` doesn’t replace or migrate it. The symlink command can create a nested link instead, leaving the new config unused.

- **[P2] `pubip` always selects IPv6** — `config.nu:34–37`
  `is-empty` returns `false` for both boolean flag values, so the condition is never true. The function therefore always builds the IPv6 URL, including when called with `-4`.

- **[P2] Don’t include the generated command history** — `history.txt`
  This is a 6,165-line personal shell history file, not configuration. Exclude it from the changes; it may contain sensitive commands or paths.

- **[P2] Password-store paths are hard-coded to one home directory** — `config.nu:306–308`
  These settings won’t work on another machine or under a different home path. Use `$env.HOME` to construct them, or keep host-specific settings out of the shared config.

## Zsh/Nushell feature parity

- **[P1] The checked-in Kubernetes helpers aren’t loaded by default** — `config.nu:303`
  The helpers live in `nushell/kubectl.nu`, but the config loads `~/Library/Application Support/nushell/kubectl.nu` instead. On a fresh setup, or outside macOS, the checked-in helpers won’t be available. The helper names otherwise closely match `zsh/tools/kubectl.zsh`.

- **[P2] Git shortcut coverage is much smaller in Nushell** — `config.nu:283–300`; `../zsh/tools/git.zsh:47–248`
  Nushell defines a small core set of Git aliases. Zsh also has extensive shortcuts for branches, diffs, logs, remotes, stash, rebase, tags, and other workflows, so those commands are unavailable when switching to Nushell.

- **[P2] AWS and Helm integrations have no Nushell counterparts** — `../zsh/tools/{aws,helm}.zsh`
  Zsh provides AWS profile/region selection and S3 helpers plus Helm aliases. The Nushell config has no equivalent integrations.
