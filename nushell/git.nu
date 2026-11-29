# Git prompt helpers
export def git_current_branch [] {
  let ref = (^git symbolic-ref --quiet HEAD | complete)
  if $ref.exit_code == 0 {
    $ref.stdout | str trim | str replace --regex '^refs/heads/' ''
  } else if $ref.exit_code == 128 {
    return
  } else {
    ^git rev-parse --short HEAD
  }
}

export def git_prompt_info [] {
  let git_dir = (^git rev-parse --git-dir | complete)
  if $git_dir.exit_code != 0 {
    return ''
  }

  let hidden = (^git config --get oh-my-zsh.hide-info | complete)
  if $hidden.exit_code == 0 and ($hidden.stdout | str trim) == '1' {
    return ''
  }

  let symbolic_ref = (^git symbolic-ref --short HEAD | complete)
  let ref = if $symbolic_ref.exit_code == 0 {
    $symbolic_ref.stdout | str trim
  } else {
    let short_ref = (^git rev-parse --short HEAD | complete)
    if $short_ref.exit_code != 0 {
      return ''
    }
    $short_ref.stdout | str trim
  }

  let show_upstream = ($env.ZSH_THEME_GIT_SHOW_UPSTREAM? | default '')
  let upstream = if ($show_upstream | is-empty) {
    ''
  } else {
    let value = (^git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' | complete)
    if $value.exit_code == 0 {
      $" -> (($value.stdout | str trim))"
    } else {
      ''
    }
  }

  let prefix = ($env.GIT_INFO_PREFIX? | default '')
  let suffix = ($env.GIT_INFO_SUFFIX? | default '')
  let escaped_ref = ($ref | str replace --all '%' '%%')
  let escaped_upstream = ($upstream | str replace --all '%' '%%')
  $"($prefix)($escaped_ref)($escaped_upstream)($suffix) "
}

export def git_short_sha [] {
  ^git rev-parse --short HEAD
}

export def git_long_sha [] {
  ^git rev-parse HEAD
}

# Add
export alias g = git
export alias ga = git add
export alias gaa = git add --all
export alias gapa = git add --patch
export alias gau = git add --update
export alias gav = git add --verbose
export alias gap = git apply
export alias gapt = git apply --3way

# Branches and bisect
export alias gb = git branch
export alias gba = git branch -a
export alias gbd = git branch -d
export alias gbD = git branch -D
export alias gbl = git blame -b -w
export alias gbnm = git branch --no-merged
export alias gbr = git branch --remote
export alias gbu = git branch --set-upstream-to
export alias gbU = git branch --unset-upstream
export alias gbs = git bisect
export alias gbsb = git bisect bad
export alias gbsg = git bisect good
export alias gbsr = git bisect reset
export alias gbss = git bisect start

# Commit
export alias gc = git commit -v
export alias gc! = git commit -v --amend
export alias gcn! = git commit -v --no-edit --amend
export alias gca = git commit -v -a
export alias gca! = git commit -v -a --amend
export alias gcan! = git commit -v -a --no-edit --amend
export alias gcans! = git commit -v -a -s --no-edit --amend
export alias gcam = git commit -a -m
export alias gcsm = git commit -s -m
export alias gcas = git commit -a -s
export alias gcasm = git commit -a -s -m
export alias gcb = git checkout -b
export alias gcf = git config --list

# Clone and checkout
export def --env gccd [...args: string] {
  let result = (^git clone --recurse-submodules ...$args | complete)
  if $result.exit_code != 0 {
    return
  }

  if ($args | length) == 0 {
    return
  }

  let destination = if ($args | length) > 1 {
    $args | last
  } else {
    $args
    | first
    | str replace --regex '/+$' ''
    | str replace --regex '^.*/' ''
    | str replace --regex '^.*:' ''
    | str replace --regex '\.git$' ''
  }
  if ($destination | path exists) {
    cd $destination
  }
}

export alias gcl = git clone --recurse-submodules
export alias gclean = git clean -id
export def gpristine [] {
  let reset = (^git reset --hard | complete)
  if $reset.exit_code == 0 {
    ^git clean -dffx
  }
}
export alias gcmsg = git commit -m
export alias gco = git checkout
export alias gcor = git checkout --recurse-submodules
export alias gcount = git shortlog -sn
export alias gcp = git cherry-pick
export alias gcpa = git cherry-pick --abort
export alias gcpc = git cherry-pick --continue
export alias gcs = git commit -S
export alias gcss = git commit -S -s
export alias gcssm = git commit -S -s -m

# Diff
export alias gd = git diff
export alias gdca = git diff --cached
export alias gdcw = git diff --cached --word-diff
export def gdct [] {
  let commit = (^git rev-list --tags --max-count=1 | str trim)
  ^git describe --tags $commit
}
export alias gds = git diff --staged
export alias gdt = git diff-tree --no-commit-id --name-only -r
export alias gdup = git diff '@{upstream}'
export alias gdw = git diff --word-diff
export def gdnolock [...args: string] {
  ^git diff ...$args ':(exclude)package-lock.json' ':(exclude)*.lock'
}
export def gdv [...args: string] {
  ^git diff -w ...$args | ^view -
}

# Fetch, grep, and GUI
export alias gf = git fetch
export alias gfa = git fetch --all --prune --jobs=10
export alias gfo = git fetch origin
export def gfg [...args: string] {
  ^git ls-files | ^grep ...$args
}
export alias gg = git gui citool
export alias gga = git gui citool --amend
export alias ghh = git help
export alias gignore = git update-index --assume-unchanged
export def gignored [] {
  ^git ls-files -v | ^grep '^[[:lower:]]'
}
export alias gk = ^gitk --all --branches
export def gke [] {
  let commits = (^git log -g --pretty=%h | lines)
  ^gitk --all ...$commits
}

# Log
export alias gl = git pull
export alias glg = git log --stat
export alias glgp = git log --stat -p
export alias glgg = git log --graph
export alias glgga = git log --graph --decorate --all
export alias glgm = git log --graph --max-count=10
export alias glo = git log --oneline --decorate
export alias glol = git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset'
export alias glols = git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset' --stat
export alias glod = git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset'
export alias glods = git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset' --date=short
export alias glola = git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset' --all
export alias glog = git log --oneline --decorate --graph
export alias gloga = git log --oneline --decorate --graph --all
export def glp [format?: string] {
  if $format == null {
    ^git log --pretty=oneline --abbrev-commit
  } else {
    ^git log $"--pretty=($format)"
  }
}

# Merge
export alias gm = git merge
export alias gmtl = git mergetool --no-prompt
export alias gmtlvim = git mergetool --no-prompt --tool=vimdiff
export alias gma = git merge --abort

# Push and pull
export alias gp = git push
export alias gp! = git push --force
export alias gpd = git push --dry-run
export alias gpf = git push --force-with-lease
export alias gpf! = git push --force
export def gpoat [] {
  let branches = (^git push origin --all | complete)
  if $branches.exit_code == 0 {
    ^git push origin --tags
  }
}
export alias gpr = git pull --rebase
export alias gpu = git push upstream
export alias gpv = git push -v

# Remotes, rebase, reset, restore, and remove
export alias gr = git remote
export alias gra = git remote add
export alias grb = git rebase
export alias grba = git rebase --abort
export alias grbc = git rebase --continue
export alias grbi = git rebase -i
export alias grbo = git rebase --onto
export alias grbs = git rebase --skip
export alias grev = git revert
export alias grh = git reset
export alias grhh = git reset --hard
export alias grm = git rm
export alias grmc = git rm --cached
export alias grmv = git remote rename
export alias grrm = git remote remove
export alias grs = git restore
export alias grset = git remote set-url
export alias grss = git restore --source
export alias grst = git restore --staged
export def --env grt [] {
  let root = (^git rev-parse --show-toplevel | complete)
  if $root.exit_code == 0 {
    cd ($root.stdout | str trim)
  }
}
export alias gru = git reset --
export alias grup = git remote update
export alias grv = git remote -v

# Status, show, submodules, and stash
export alias gsb = git status -sb
export alias gsd = git svn dcommit
export alias gsh = git show
export alias gsi = git submodule init
export alias gsps = git show --pretty=short --show-signature
export alias gsr = git svn rebase
export alias gss = git status -s
export alias gst = git status
export alias gsta = git stash push
export alias gstaa = git stash apply
export alias gstc = git stash clear
export alias gstd = git stash drop
export alias gstl = git stash list
export alias gstp = git stash pop
export alias gsts = git stash show --text
export alias gstu = git stash push --include-untracked
export alias gstall = git stash --all
export alias gsu = git submodule update
export alias gsw = git switch
export alias gswc = git switch -c

# Tags
export alias gts = git tag -s
export def gtv [] {
  ^git tag | ^sort -V
}
export def gtl [prefix?: string] {
  let pattern = if $prefix == null { '*' } else { $"($prefix)*" }
  ^git tag --sort=-v:refname -n -l $pattern
}

# Miscellaneous helpers
export alias gunignore = git update-index --no-assume-unchanged
export def gunwip [] {
  let latest = (^git log -n 1 | complete)
  if $latest.exit_code == 0 and ($latest.stdout | str contains '--wip--') {
    ^git reset HEAD~1
  }
}
export alias gup = git pull --rebase
export alias gupv = git pull --rebase -v
export alias gupa = git pull --rebase --autostash
export alias gupav = git pull --rebase --autostash -v
export alias gwch = git whatchanged -p --abbrev-commit --pretty=medium
export def gwip [] {
  let add = (^git add -A | complete)
  if $add.exit_code == 0 {
    ^git commit --no-verify --no-gpg-sign -m '--wip-- [skip ci]'
  }
}

# git am
export alias gam = git am
export alias gamc = git am --continue
export alias gams = git am --skip
export alias gama = git am --abort
export alias gamscp = git am --show-current-patch

export def grename [old_branch?: string, new_branch?: string] {
  if $old_branch == null or $new_branch == null {
    print 'Usage: grename old_branch new_branch'
    return
  }

  let rename = (^git branch -m $old_branch $new_branch | complete)
  if $rename.exit_code != 0 {
    return
  }

  let remote_ref = $":($old_branch)"
  let delete_remote = (^git push origin $remote_ref | complete)
  if $delete_remote.exit_code == 0 {
    ^git push --set-upstream origin $new_branch
  }
}

# Retain Nushell's existing spelling for hard reset.
export alias grsth = git reset --hard
