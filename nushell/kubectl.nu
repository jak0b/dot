# This command is used a LOT both below and in daily life
export alias k = ^kubectl

# Execute a kubectl command against all namespaces
export def kca [...args] { ^kubectl ...$args --all-namespaces }

export alias kk = k kustomize

# Apply a YML file
export alias kaf = k apply -f
export def kkaf [...args] { kk ...$args | kaf - }

# Drop into an interactive terminal on a container
export alias keti = k exec -t -i

# General export aliases
export alias kdel = k delete
export alias kdelf = k delete -f
export def kkdelf [...args] { kk ...$args | kdelf - }

# Rollout general
export alias krs = k rollout status
export alias krr = k rollout restart

# Pod management.
export alias kgp = k get pods
export alias kgpa = k get pods --all-namespaces
export alias kgpw = kgp --watch
export alias kep = k edit pods
export alias kdp = k describe pods
export alias kdelp = k delete pods
export alias kgpl = kgp -l
export alias kgpn = kgp -n

# Service management.
export alias kgs = k get svc
export alias kgsa = k get svc --all-namespaces
export alias kgsw = kgs --watch
export alias kes = k edit svc
export alias kds = k describe svc
export alias kdels = k delete svc

# Service account management.
export alias kgsc = k get serviceaccount
export alias kgsca = k get serviceaccount --all-namespaces
export alias kgscw = kgsc --watch
export alias kesc = k edit serviceaccount
export alias kdsc = k describe serviceaccount
export alias kdelsc = k delete serviceaccount

# Ingress management
export alias kgi = k get ingress
export alias kgia = k get ingress --all-namespaces
export alias kei = k edit ingress
export alias kdi = k describe ingress
export alias kdeli = k delete ingress

# Namespace management
export alias kgns = k get namespaces
export alias kens = k edit namespace
export alias kdns = k describe namespace
export alias kdelns = k delete namespace

# ConfigMap management
export alias kgcm = k get configmaps
export alias kgcma = k get configmaps --all-namespaces
export alias kecm = k edit configmap
export alias kdcm = k describe configmap
export alias kdelcm = k delete configmap

# Secret management
export alias kgsec = k get secret
export alias kgseca = k get secret --all-namespaces
export alias kdsec = k describe secret
export alias kdelsec = k delete secret

# Deployment management.
export alias kgd = k get deployment
export alias kgda = k get deployment --all-namespaces
export alias kgdw = kgd --watch
export alias ked = k edit deployment
export alias kdd = k describe deployment
export alias kdeld = k delete deployment
export alias ksd = k scale deployment
export alias krsd = krs deployment
export alias krrd = krr deployment

export def kres [...args] {
  let refreshed_at = (date now | format date '%Y%m%d%H%M%S')
  ^kubectl set env ...$args $"REFRESHED_AT=($refreshed_at)"
}

# Rollout management.
export alias kgrs = k get replicaset
export alias kdrs = k describe replicaset
export alias kers = k edit replicaset
export alias krh = k rollout history
export alias kru = k rollout undo

# Statefulset management.
export alias kgss = k get statefulset
export alias kgssa = k get statefulset --all-namespaces
export alias kgssw = kgss --watch
export alias kess = k edit statefulset
export alias kdss = k describe statefulset
export alias kdelss = k delete statefulset
export alias ksss = k scale statefulset
export alias krsss = krs statefulset
export alias krrss = krr statefulset

# Port forwarding
export alias kpf = ^kubectl port-forward

# Tools for accessing all information
export alias kga = k get all
export alias kgaa = k get all --all-namespaces

# Logs
export alias kl = k logs
export alias kl1h = k logs --since 1h
export alias kl1m = k logs --since 1m
export alias kl1s = k logs --since 1s
export alias klf = k logs -f
export alias klf1h = k logs --since 1h -f
export alias klf1m = k logs --since 1m -f
export alias klf1s = k logs --since 1s -f

# File copy
export alias kcp = ^kubectl cp

# Node Management
export alias kgno = k get nodes
export alias keno = k edit node
export alias kdno = k describe node
export alias kdelno = k delete node

# PVC management.
export alias kgpvc = k get pvc
export alias kgpvca = k get pvc --all-namespaces
export alias kgpvcw = kgpvc --watch
export alias kepvc = k edit pvc
export alias kdpvc = k describe pvc
export alias kdelpvc = k delete pvc

# Service account management.
export alias kdsa = k describe sa
export alias kdelsa = k delete sa

# DaemonSet management.
export alias kgds = k get daemonset
export alias kgdsw = kgds --watch
export alias keds = k edit daemonset
export alias kdds = k describe daemonset
export alias kdelds = k delete daemonset
export alias krsds = krs daemonset
export alias krrds = krr daemonset

# CronJob management.
export alias kgcj = k get cronjob
export alias kecj = k edit cronjob
export alias kdcj = k describe cronjob
export alias kdelcj = k delete cronjob

# Job management.
export alias kgj = k get job
export alias kej = k edit job
export alias kdj = k describe job
export alias kdelj = k delete job

export def kc [context?: string] {
  let selected = if ($context | is-empty) {
    let current = (kcc)
    let contexts = (^kubectl config get-contexts -o name | lines)
    let contexts = if ($current in $contexts) {
      [$current] | append ($contexts | where {|item| $item != $current})
    } else { $contexts }
    let contexts = ($contexts | each {|item|
      {
        name: $item,
        current: (if $item == $current { "current" } else { "" })
      }
    })
    let selected_context = ($contexts | input list --fuzzy "Select K8s context")
    if ($selected_context | is-empty) {
      null
    } else {
      $selected_context.name
    }
  } else { $context }
  if not ($selected | is-empty) {
    ^kubectl config set current-context $selected | ignore
  }
}

export def kn [namespace?: string] {
  let selected = if ($namespace | is-empty) {
    let current = (knc)
    let namespaces = (^kubectl get namespaces -o json
      | from json
      | get items
      | each {|item|
        {
          name: $item.metadata.name,
          status: $item.status.phase,
          age: ($item.metadata.creationTimestamp | into datetime | date humanize),
          current: (if $item.metadata.name == $current { "current" } else { "" })
        }
      })
    let current_namespace = ($namespaces | where {|item| $item.name == $current})
    let namespaces = if ($current_namespace | is-empty) {
      $namespaces
    } else {
      $current_namespace | append ($namespaces | where {|item| $item.name != $current})
    }
    let selected_namespace = ($namespaces | input list --fuzzy "Select K8s namespace")
    if ($selected_namespace | is-empty) {
      null
    } else {
      $selected_namespace.name
    }
  } else { $namespace }
  if not ($selected | is-empty) {
    ^kubectl config set-context --current --namespace $selected | ignore
  }
}

export def kcc [] { ^kubectl config current-context | str trim }
export def knc [] {
  let namespace = (^kubectl config view --minify --output 'jsonpath={..namespace}' | str trim)
  if ($namespace | is-empty) { 'default' } else { $namespace }
}

export alias kg = k get
export alias kd = k describe
export alias ke = k edit
export alias kdel = k delete
export alias kt = k top

export alias kas = k autoscale
export alias kasd = kas deployment
export alias kasrs = kas replicaset
export alias kasrc = kas replicationcontroller

export alias kcns = k create namespace
export alias kdelns = k delete namespace

export alias ktp = k top pods
export alias ktpa = k top pods --all-namespaces
export alias ktn = k top nodes

export alias kgn = k get nodes
export alias ken = k edit nodes
export alias kdn = k describe nodes
export alias kdeln = k delete nodes

export alias kgpv = k get persistentvolumes
export alias kepv = k edit persistentvolumes
export alias kdpv = k describe persistentvolume
export alias kdelpv = k delete persistentvolume

export alias kgcer = k get certificates.cert-manager.io
export alias kgcera = k get certificates.cert-manager.io --all-namespaces
export alias kecer = k edit certificates.cert-manager.io
export alias kdcer = k describe certificates.cert-manager.io
export alias kdelcer = k delete certificates.cert-manager.io

export alias kgcerrq = k get certificaterequests.cert-manager.io
export alias kgcerrqa = k get certificaterequests.cert-manager.io --all-namespaces
export alias kecerrq = k edit certificaterequests.cert-manager.io
export alias kdcerrq = k describe certificaterequests.cert-manager.io
export alias kdelcerrq = k delete certificaterequests.cert-manager.io

export alias kgj = k get jobs.batch
export alias kgja = k get jobs.batch --all-namespaces
export alias kej = k edit jobs.batch
export alias kdj = k describe jobs.batch
export alias kdelj = k delete jobs.batch

export alias kgnp = k get networkpolicies.networking.k8s.io
export alias kgnpa = k get networkpolicies.networking.k8s.io --all-namespaces
export alias kenp = k edit networkpolicies.networking.k8s.io
export alias kdnp = k describe networkpolicies.networking.k8s.io
export alias kdelnp = k delete networkpolicies.networking.k8s.io

export alias kgvatt = k get volumeattachments.storage.k8s.io
export alias kgvatta = k get volumeattachments.storage.k8s.io --all-namespaces
export alias kevatt = k edit volumeattachments.storage.k8s.io

# Scale deployment
export alias ksd0 = ksd --replicas 0
export alias ksd1 = ksd --replicas 1
export alias ksd2 = ksd --replicas 2
export alias ksd3 = ksd --replicas 3
export alias ksd4 = ksd --replicas 4
export alias ksd5 = ksd --replicas 5
export alias ksd6 = ksd --replicas 6
export alias ksd7 = ksd --replicas 7
export alias ksd8 = ksd --replicas 8
export alias ksd9 = ksd --replicas 9

# Scale stateful set
export alias ksss0 = ksss --replicas 0
export alias ksss1 = ksss --replicas 1
export alias ksss2 = ksss --replicas 2
export alias ksss3 = ksss --replicas 3
export alias ksss4 = ksss --replicas 4
export alias ksss5 = ksss --replicas 5
export alias ksss6 = ksss --replicas 6
export alias ksss7 = ksss --replicas 7
export alias ksss8 = ksss --replicas 8
export alias ksss9 = ksss --replicas 9

export def kdockersec [secret_name?: string, docker_config?: string] {
  if ($secret_name | is-empty) {
    error make {msg: 'no secret name'}
  }
  let config = if ($docker_config | is-empty) { $'($env.HOME)/.docker/config.json' } else { $docker_config }
  if not ($config | path exists) {
    error make {msg: 'docker config does not exist'}
  }
  ^kubectl create secret generic $secret_name $'--from-file=.dockerconfigjson=($config)' --type=kubernetes.io/dockerconfigjson
}

export alias kdelpf = kdelp --field-selector=status.phase==Failed
export alias kdelpfa = kdelpf --all-namespaces
