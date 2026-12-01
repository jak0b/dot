$env.config.show_banner = false

$env.VISUAL = 'hx'
$env.EDITOR = 'hx'

$env.config.history.max_size = 1000000
$env.config.history.sync_on_enter = true
$env.config.history.isolation = false
$env.config.completions.case_sensitive = false

alias la = ls -a
alias ll = ls -l -a
alias hx = helix
alias sshconf = hx ~/.ssh/config
alias hxconf = hx ~/.config/helix
alias oc = opencode

overlay use (if $nu.os-info.name == 'macos' {
  ($nu.default-config-dir | path join 'darwin.nu')
} else if $nu.os-info.name == 'linux' {
  ($nu.default-config-dir | path join 'linux.nu')
} else {
  null
})

def pubip [
  --ipv6 (-6) # Get public IPv6
  --ipv4 (-4) # Get public IPv4
] {
  if $ipv4 and $ipv6 {
    error make {msg: 'choose either --ipv4 or --ipv6'}
  }

  let type = if $ipv4 {
    '4'
  } else {
    '6'
  }
  http $"https://api($type).ipify.org"
}

$env.config.keybindings ++= [{
	name: commandline_copy
	modifier: control
	keycode: char_l
	mode: [emacs vi_insert]
	event: {
		send: ExecuteHostCommand
		cmd: "(use std/clip; commandline | clip copy52)"
	}
}]

$env.config.keybindings ++= [{
	name: unfreeze_job
	modifier: control
	keycode: char_f
	mode: [emacs vi_insert]
	event: {
		send: ExecuteHostCommand
		cmd: "job unfreeze"
	}
}]

source ($nu.default-config-dir | path join 'prompt.nu')

def host-is-reachable [host?: string] {
  let host = match $in {
    null => $host,
    _ => $in
  }
  not (^ping -c1 $host | complete | get exit_code | into bool)
}

overlay use ($nu.default-config-dir | path join 'dns.nu')
overlay use ($nu.default-config-dir | path join 'git.nu')
overlay use ($nu.default-config-dir | path join 'kubectl.nu')
overlay use ($nu.default-config-dir | path join 'nomad.nu')
overlay use ($nu.default-config-dir | path join 'aws-tools.nu')
overlay use ($nu.default-config-dir | path join 'helm.nu')

$env.PASSWORD_STORE_DIR = ($env.HOME | path join '.local/share/pass')
$env.PASSWORD_STORE_EXTENSIONS_DIR = ($env.HOME | path join '.local/lib/pass')
$env.PASSWORD_STORE_ENABLE_EXTENSIONS = 'true'

# disable automatic parsing of .md files when used with `open`
hide 'from md'
