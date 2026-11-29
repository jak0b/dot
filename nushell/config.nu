$env.config.show_banner = false

$env.VISUAL = 'hx'
$env.EDITOR = 'hx'

$env.config.history.max_size = 1000000
$env.config.history.sync_on_enter = true
$env.config.history.isolation = false
$env.config.completions.case_sensitive = false

alias la = ls -a
alias ll = ls -l -a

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


$env.PROMPT_COMMAND = {||
  let color = {|color, text| (ansi $color) + $text + (ansi reset)}

  let l = do $color 'white' '['
  let r = do $color 'white' ']'
  let at = do $color 'white' '@'

  let path = do $color 'blue_bold' ($env.PWD | str replace $env.HOME '~')

  let is_root = $env.USER == 'root'
  let is_ssh = ($env.SSH_CLIENT? | is-not-empty) or ($env.SSH_CONNECTION? | is-not-empty) or ($env.SSH_TTY? | is-not-empty) or ($env.SSH2_CLIENT? | is-not-empty)

  let user_color = if $is_root { 'red_italic' } else { 'cyan_italic' }

  let user = do $color $user_color $env.USER

  let hostname_color = if $is_ssh { 'red' } else { 'green' }
  let hostname = do $color $hostname_color (sys host).hostname

  mut rc = do $color 'red1' ($env.LAST_EXIT_CODE | into string)
  if $env.LAST_EXIT_CODE == 0 { $rc = '' }


  # if ('.git' | path type ) == dir {
  #   try {
  #     let head = open .git/HEAD
  #     try {
  #       let branch = $head | split row / | get 2
  #     } catch {
  #       let ref = 
  #     }
  #   }
  # }

  mut git = ''

  try {
    let git_ref = ^git symbolic-ref --short HEAD | ignore --stderr
    let upstream_result = ^git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' | complete
    let upstream = if $upstream_result.exit_code == 0 {
      ' -> ' + ($upstream_result.stdout | str trim)
    } else {
      ''
    }
    let with_chars = '{' + $git_ref + $upstream + '}'
    $git = do $color 'yellow' $with_chars
  }

  $"($l)($user)($at)($hostname)($r) ($path) ($git) ($rc)\n"
}

$env.PROMPT_COMMAND_RIGHT = {''}
$env.PROMPT_INDICATOR = { (ansi white) + ">> " + (ansi reset) }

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
