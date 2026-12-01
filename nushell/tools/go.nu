export-env {
  $env.GOPATH = ($env.HOME | path join 'Programming/go')
  $env.PATH = ($env.PATH | append ($env.GOPATH | path join 'bin'))
}
