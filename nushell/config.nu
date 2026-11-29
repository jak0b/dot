$env.config.show_banner = false

$env.PATH ++= ['/usr/local/bin' '/opt/homebrew/bin']

$env.VISUAL = 'hx'
$env.EDITOR = 'hx'

$env.config.history.max_size = 1000000
$env.config.history.sync_on_enter = true
$env.config.history.isolation = false
$env.config.completions.case_sensitive = false

alias la = ls -a
alias ll = ls -l -a

module darwin {
  export def clamshell []: nothing -> bool {
      ioreg -r -k AppleClamshellState -d AppleClamshellState -d 4
      | lines
      | where $it =~ AppleClamshellState
      | first
      | str contains 'Yes'
  }

  export def update []: nothing -> nothing {
    try { brew update; brew upgrade }
  }

  export alias c = pbcopy
  export alias p = pbpaste
}

overlay use darwin

def pubip [
  --ipv6 (-6) # Get public IPv6
  --ipv4 (-4) # Get public IPv4
] {
  let type = if $ipv4 {
    '4'
  } else {
    '6'
  }
  curl -s $"https://api($type).ipify.org"
}

def locip [ifc?: string = en0, type?: string = ipv4]: nothing -> string {
  sys net
  | where name == $ifc
  | first
  | get ip
  | where protocol == $type
  | get address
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

def a [ app?: string ] {
  let appPaths = [
    $"($env.HOME)/Applications"
    '/Applications/'
    '/System/Applications/'
    '/System/Cryptexes/App/System/Applications/'
    '/System/Library/CoreServices/'
    '/System/Library/CoreServices/Finder.app/Contents/Applications/'
  ]

  let appsWithPaths = ls ...$appPaths | where type == dir | get name
  let apps = $appsWithPaths | each {|app| path parse | get stem} | uniq

  let selectedApp = match $app {
    null => ($apps | input list --fuzzy 'Select app to launch')
    _ => {
      let sel = $apps | find --ignore-case $app
      print $sel

      $sel
    }
  }

  if ($selectedApp | is-not-empty) {
    try { ^open -a $selectedApp }
  }
}

def dns [--reverse (-x), ...args: string] {
  mut positional = []
  mut server_args = []
  for arg in $args {
    if ($arg | str starts-with '@') {
      $server_args ++= [$arg]
    } else {
      $positional ++= [$arg]
    }
  }

  if ($positional | is-empty) {
    error make {msg: 'Usage: dig [TYPE] [@SERVER] DOMAIN'}
  }

  let query_type = if $reverse {
    'PTR'
  } else if ($positional | length) == 1 {
    'A'
  } else {
    $positional | first
  }
  let domain = if $reverse or ($positional | length) == 1 {
    $positional | first
  } else {
    $positional | get 1
  }
  let lookup_args = if $reverse { ['-x' $domain] } else { [$query_type $domain] }

  const colors = {
    TXT: yellow
    NS: red
    A: green
    AAAA: green
    CNAME: yellow
  }

  let output = (^dig ...$lookup_args ...$server_args +noall +answer +authority +additional +comments +stats | complete)
  let lines = $output.stdout | lines

  let answer_lines = $lines
    | skip until {|line| $line | str contains ';; ANSWER SECTION:' }
    | skip 1
    | take until {|line| $line | str starts-with ';;' }
  let authority_lines = $lines
    | skip until {|line| $line | str contains ';; AUTHORITY SECTION:' }
    | skip 1
    | take until {|line| $line | str starts-with ';;' }
  let additional_lines = $lines
    | skip until {|line| $line | str contains ';; ADDITIONAL SECTION:' }
    | skip 1
    | take until {|line| $line | str starts-with ';;' }

  let format_records = {|records|
    $records
    | where {|line| $line | is-not-empty }
    | parse --regex '^(?<name>\S+)\s+(?<ttl>\d+)\s+(?<class>\S+)\s+(?<type>\S+)\s+(?<data>.+)$'
    | each {|item|
      let color = match ($item.type | str uppercase) {
        'TXT' => $colors.TXT
        'NS' => $colors.NS
        'A' => $colors.A
        'AAAA' => $colors.AAAA
        'CNAME' => $colors.CNAME
        _ => 'white'
      }
      {
        Name: ((ansi blue_bold) + $item.name + (ansi reset))
        TTL: ((ansi white) + ($item.ttl | into duration --unit sec | into string) + (ansi reset))
        Class: $item.class
        Type: ((ansi $color) + $item.type + (ansi reset))
        Data: ((ansi white) + $item.data + (ansi reset))
      }
    }
  }

  let entries = do $format_records $answer_lines
  let authority = do $format_records $authority_lines
  let additional = do $format_records $additional_lines

  let server_lines = $lines | where {|line| $line | str starts-with ';; SERVER:' }
  let server = if ($server_lines | is-empty) {
    ';; SERVER: unavailable'
  } else {
    $server_lines | first
  }
  let query_time_lines = $lines | where {|line| $line | str starts-with ';; Query time:' }
  let query_time = if ($query_time_lines | is-empty) {
    ';; Query time: unavailable'
  } else {
    $query_time_lines | first
  }

  let query_info = [
    {Info: 'DNS server', Value: ($server | str replace ';; SERVER: ' '')}
    {Info: 'Query time', Value: ($query_time | str replace ';; Query time: ' '')}
  ]

  mut sections = [
    {Section: 'DNS server and query time', Records: $query_info}
    {Section: 'Answer section', Records: $entries}
  ]
  if ($authority | is-not-empty) {
    $sections ++= [{Section: 'Authority section', Records: $authority}]
  }
  if ($additional | is-not-empty) {
    $sections ++= [{Section: 'Additional section', Records: $additional}]
  }

  print ($sections | table --expand --width 240)
}

alias A = dns A
alias AAAA = dns AAAA
alias TXT = dns TXT
alias CNAME = dns CNAME
alias NS = dns NS

def pv [ ...args:any] {
  if $args == null {
    ^qlmanage -p . o> /dev/null
  } else {
    ^qlmanage -p ...$args o> /dev/null
  }
}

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


alias ga = git add
alias gc = git commit -v
alias gc! = git commit -v --amend
alias gaa = git add --all
alias gapa = git add --patch
alias gapt = git apply --3way
alias gau = git add --update
alias gav = git add --verbose
alias gco = git checkout
alias gl = git pull
alias glg = git log --stat
alias gst = git status
alias gp = git push
alias gp! = gp --force
alias gcb = git checkout -b
alias grst = git reset
alias grsth = git reset --hard

alias kgpa = kubectl get pod -A

overlay use `~/Library/Application Support/nushell/kubectl.nu`

$env.PASSWORD_STORE_DIR = ($env.HOME | path join '.local/share/pass')
$env.PASSWORD_STORE_EXTENSIONS_DIR = ($env.HOME | path join '.local/lib/pass')
$env.PASSWORD_STORE_ENABLE_EXTENSIONS = 'true'

# disable automatic parsing of .md files when used with `open`
hide 'from md'
