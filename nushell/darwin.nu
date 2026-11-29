export-env {
  $env.PATH ++= ['/usr/local/bin' '/opt/homebrew/bin']
}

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

export def locip [ifc?: string = en0, type?: string = ipv4]: nothing -> string {
  sys net
  | where name == $ifc
  | first
  | get ip
  | where protocol == $type
  | get address
}

export alias c = pbcopy
export alias p = pbpaste

export def a [app?: string] {
  let app_paths = [
    $"($env.HOME)/Applications"
    '/Applications/'
    '/System/Applications/'
    '/System/Cryptexes/App/System/Applications/'
    '/System/Library/CoreServices/'
    '/System/Library/CoreServices/Finder.app/Contents/Applications/'
  ]

  let apps_with_paths = ls ...$app_paths | where type == dir | get name
  let apps = $apps_with_paths | each {|app| path parse | get stem} | uniq

  let selected_app = match $app {
    null => ($apps | input list --fuzzy 'Select app to launch')
    _ => {
      let selected = $apps | find --ignore-case $app
      print $selected
      $selected
    }
  }

  if ($selected_app | is-not-empty) {
    try { ^open -a $selected_app }
  }
}

export def pv [...args: any] {
  if ($args | is-empty) {
    ^qlmanage -p . o> /dev/null
  } else {
    ^qlmanage -p ...$args o> /dev/null
  }
}
