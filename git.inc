[init]
    defaultBranch = main
[diff]
    algorithm = histogram
    colorMoved = default
[fetch]
    parallel = 4
[status]
    showStash = true
[alias]
    st = status --short --branch
    graph = log --graph --oneline --decorate -30
    staged = diff --cached
    last = log -1 --stat
[pager]
    diff = delta
    log = delta
    show = delta
[delta]
    navigate = true
    line-numbers = true
