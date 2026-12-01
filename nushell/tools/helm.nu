export alias hc = ^helm create

export alias hdepb = ^helm dependency build
export alias hdepl = ^helm dependency list
export alias hdepu = ^helm dependency update

export alias hga = ^helm get all
export alias hgh = ^helm get hooks
export alias hgm = ^helm get manifest
export alias hgn = ^helm get notes
export alias hgv = ^helm get values

export alias hh = ^helm history

export alias hi = ^helm install
export alias hidr = ^helm install --dry-run

export alias hl = ^helm lint

export alias hls = ^helm list
export alias hlsa = ^helm list --all-namespaces

export alias hp = ^helm package .
export alias hpb = ^helm package -d build .

export alias hpli = ^helm plugin install
export alias hplui = ^helm plugin uninstall
export alias hplu = ^helm plugin update
export alias hplls = ^helm plugin list

export alias hpll = ^helm pull

export alias hra = ^helm repo add
export alias hri = ^helm repo index
export alias hrls = ^helm repo list
export alias hrr = ^helm repo remove
export alias hru = ^helm repo update

export alias hrlb = ^helm rollback

export alias hsrh = ^helm search hub
export alias hsrr = ^helm search repo

export alias hsa = ^helm show all
export alias hsc = ^helm show chart
export alias hsr = ^helm show readme
export alias hsv = ^helm show values

export alias hs = ^helm status

export alias hdel = ^helm delete

export alias ht = ^helm template
export def htv [...args: string] {
  ^helm template ...$args | ^nvim -c 'set ft=yaml' -
}

export alias htt = ^helm test

export alias hui = ^helm uninstall

export alias hu = ^helm upgrade --install
export alias hudr = ^helm upgrade --dry-run
