export-env {
  $env.PASSWORD_STORE_DIR = ($env.HOME | path join '.local/share/pass')
  $env.PASSWORD_STORE_EXTENSIONS_DIR = ($env.HOME | path join '.local/lib/pass')
  $env.PASSWORD_STORE_ENABLE_EXTENSIONS = 'true'
}

export alias pass-fetch = ^git clone git@github.com:jak0b/pass.git $env.PASSWORD_STORE_DIR

export def "pass fetch" [] {
  pass-fetch
}
