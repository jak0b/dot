export def sc [...args: string] {
  ^systemctl ...$args
}

export def scu [...args: string] {
  ^systemctl --user ...$args
}

export def jrn [...args: string] {
  ^journalctl ...$args
}

export def jrnf [unit: string, ...args: string] {
  ^journalctl --follow --unit $unit ...$args
}

export def jrnu [...args: string] {
  ^journalctl --user-unit ...$args
}

export def jrnuf [unit: string, ...args: string] {
  ^journalctl --follow --user-unit $unit ...$args
}
