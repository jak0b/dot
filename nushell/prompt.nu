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
