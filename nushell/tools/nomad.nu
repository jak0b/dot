export-env {
  let env_dir = ($env.HOME | path join '.local/share/nomad/.env')

  let addr_file = ($env_dir | path join 'NOMAD_ADDR')
  if ($addr_file | path exists) {
    $env.NOMAD_ADDR = (open --raw $addr_file | decode utf-8 | str trim)
  }

  let token_file = ($env_dir | path join 'NOMAD_TOKEN')
  if ($token_file | path exists) {
    $env.NOMAD_TOKEN = (open --raw $token_file | decode utf-8 | str trim)
  }

  let namespace_file = ($env_dir | path join 'NOMAD_NAMESPACE')
  if ($namespace_file | path exists) {
    $env.NOMAD_NAMESPACE = (open --raw $namespace_file | decode utf-8 | str trim)
  }
}

def nomad-store [key: string, value: string] {
  let env_dir = ($env.HOME | path join '.local/share/nomad/.env')
  if not ($env_dir | path exists) {
    mkdir $env_dir
  }
  $value | save --force ($env_dir | path join $key)
}

export alias n = ^nomad
export alias nj = ^nomad job
export alias njr = ^nomad job run
export alias nv = ^nomad volume

export def --env nn [cluster?: string] {
  let config_path = ($env.HOME | path join '.local/share/nomad/config.json')
  if not ($config_path | path exists) {
    error make {msg: $"Nomad config not found: ($config_path)"}
  }

  let config = (open $config_path)
  let selected = if $cluster == null {
    $config.clusters | columns | input list --fuzzy 'Select Nomad cluster'
  } else {
    $cluster
  }
  if $selected == null {
    return
  }

  let selected_config = ($config.clusters | get $selected)
  let addr = ($selected_config | get addr)
  let token = ($selected_config | get token)

  $env.NOMAD_ADDR = $addr
  $env.NOMAD_TOKEN = $token
  nomad-store 'NOMAD_ADDR' $addr
  nomad-store 'NOMAD_TOKEN' $token
}

export def --env nns [namespace?: string] {
  let selected = if $namespace == null {
    ^nomad namespace list -json
      | from json
      | each { |item| $item.Name }
      | input list --fuzzy 'Select Nomad namespace'
  } else {
    $namespace
  }
  if $selected == null {
    return
  }

  $env.NOMAD_NAMESPACE = $selected
  nomad-store 'NOMAD_NAMESPACE' $selected
}

export def --env nnsa [] {
  $env.NOMAD_NAMESPACE = '*'
  nomad-store 'NOMAD_NAMESPACE' '*'
}
