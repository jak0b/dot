export def default-route []: nothing -> string {
  ^ip route show default
  | lines
  | parse --regex '^default via (?<gateway>\S+)'
  | get gateway
  | first
}

export def locip [ifc?: string, type?: string = ipv4]: nothing -> string {
  let interface = if ($ifc | is-empty) {
    ^ip route get 1.1.1.1
    | parse --regex '.*\bdev (?<interface>\S+)'
    | get interface
    | first
  } else {
    $ifc
  }
  let protocol = if $type == ipv6 { 'inet6' } else { 'inet' }

  ^ip -o address show dev $interface
  | lines
  | parse --regex '^\d+:\s+\S+\s+(?<protocol>inet6?)\s+(?<address>\S+)'
  | where protocol == $protocol
  | get address
  | first
  | split row '/'
  | first
}

export def arch-remove-orphans [] {
  let package_manager = if (which yay | is-not-empty) {
    'yay'
  } else if (which pacman | is-not-empty) {
    'pacman'
  } else {
    error make {msg: 'no package manager'}
  }

  let result = (do { ^$package_manager -Qtdq } | complete)
  let packages = $result.stdout | lines | where {|package| $package | is-not-empty}
  if ($packages | is-empty) {
    error make {msg: 'found no orphans'}
  }

  ^$package_manager -Rs ...$packages
}

export def findusb [id: string, product?: string] {
  let ids = if ($product | is-empty) {
    if ($id | str contains ':') {
      $id | split row ':'
    } else {
      error make {msg: 'Usage: findusb {idVendor}:{idProduct}'}
    }
  } else {
    [$id $product]
  }
  let vendor = $ids | first
  let product_id = $ids | last

  glob '/sys/bus/usb/devices/*'
  | each {|device|
    let vendor_path = $device | path join 'idVendor'
    let product_path = $device | path join 'idProduct'
    if (($vendor_path | path exists) and ($product_path | path exists)) {
      if ((open $vendor_path | str trim) == $vendor and (open $product_path | str trim) == $product_id) {
        $device
      }
    }
  }
  | first
}

export def iwctl-reconnect [device: string = wlan0] {
  let network = (
    ^iwctl station $device get-networks
    | lines
    | where {|line| $line | str contains '>'}
    | first
    | parse --regex '^\s*>\s*(?<network>\S+)'
    | get network
    | first
  )
  ^iwctl station $device disconnect
  ^iwctl station $device connect $network
}

export def hrdwid [] {
  ^sha384sum /etc/machine-id | lines | first | split row ' ' | first
}

export alias c = wl-copy
export alias p = wl-paste
export alias hx = helix

export use ./linux/systemd.nu *
