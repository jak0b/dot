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

  mut git = ''

  try {
    let branch_result = ^git branch --show-current | complete
    let branch = $branch_result.stdout | str trim
    let git_ref = if $branch != '' {
      $branch
    } else {
      let tag_result = ^git describe --tags --exact-match HEAD | complete
      if $tag_result.exit_code == 0 {
        $tag_result.stdout | str trim
      } else {
        ''
      }
    }

    if $git_ref != '' {
      let upstream = if $branch != '' {
        let upstream_result = ^git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' | complete
        if $upstream_result.exit_code == 0 {
          ' -> ' + ($upstream_result.stdout | str trim)
        } else {
          ''
        }
      } else {
        ''
      }
      let with_chars = '{' + $git_ref + $upstream + '}'
      $git = do $color 'yellow' $with_chars
    }
  }

  $"($l)($user)($at)($hostname)($r) ($path) ($git) ($rc)\n"
}

$env.PROMPT_COMMAND_RIGHT = {''}
$env.PROMPT_INDICATOR = { (ansi white) + ">> " + (ansi reset) }
