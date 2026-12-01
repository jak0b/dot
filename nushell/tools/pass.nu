export-env {
  $env.PASSWORD_STORE_DIR = ($env.HOME | path join '.local/share/pass')
  $env.PASSWORD_STORE_EXTENSIONS_DIR = ($env.HOME | path join '.local/lib/pass')
  $env.PASSWORD_STORE_ENABLE_EXTENSIONS = 'true'
}

export alias pass-fetch = ^git clone git@github.com:jak0b/pass.git $env.PASSWORD_STORE_DIR

export def "pass fetch" [] {
  pass-fetch
}

export def "pass find" [] {
  ls -a $"($env.PASSWORD_STORE_DIR)/**/*.gpg"
  | get name
  | str replace -r $"($env.PASSWORD_STORE_DIR)/\(.+\).gpg" '$1'
  | input list --fuzzy
}

export def "pick chars" [] {
  let characters = ($in | lines | first | split chars)
  let positions = (
    $characters
    | enumerate
    | each {|entry| $entry.index + 1}
    | input list --multi "Select character positions"
  )

  let row = (
    $positions
    | reduce --fold {} {|position, row|
      $row
      | insert ($position | into string) ($characters | get ($position - 1))
    }
  )

  [$row]
}
