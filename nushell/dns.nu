export def main [--reverse (-x), ...args: string] {
  mut positional = []
  mut server_args = []
  for arg in $args {
    if ($arg | str starts-with '@') {
      $server_args ++= [$arg]
    } else {
      $positional ++= [$arg]
    }
  }

  if ($positional | is-empty) {
    error make {msg: 'Usage: dig [TYPE] [@SERVER] DOMAIN'}
  }

  let query_type = if $reverse {
    'PTR'
  } else if ($positional | length) == 1 {
    'A'
  } else {
    $positional | first
  }
  let domain = if $reverse or ($positional | length) == 1 {
    $positional | first
  } else {
    $positional | get 1
  }
  let lookup_args = if $reverse { ['-x' $domain] } else { [$query_type $domain] }

  const colors = {
    TXT: yellow
    NS: red
    A: green
    AAAA: green
    CNAME: yellow
    MX: blue
  }

  let output = (^dig ...$lookup_args ...$server_args +noall +answer +authority +additional +comments +stats | complete)
  let lines = $output.stdout | lines

  let answer_lines = $lines
    | skip until {|line| $line | str contains ';; ANSWER SECTION:' }
    | skip 1
    | take until {|line| $line | str starts-with ';;' }
  let authority_lines = $lines
    | skip until {|line| $line | str contains ';; AUTHORITY SECTION:' }
    | skip 1
    | take until {|line| $line | str starts-with ';;' }
  let additional_lines = $lines
    | skip until {|line| $line | str contains ';; ADDITIONAL SECTION:' }
    | skip 1
    | take until {|line| $line | str starts-with ';;' }

  let format_records = {|records|
    $records
    | where {|line| $line | is-not-empty }
    | parse --regex '^(?<name>\S+)\s+(?<ttl>\d+)\s+(?<class>\S+)\s+(?<type>\S+)\s+(?<data>.+)$'
    | each {|item|
      let color = match ($item.type | str uppercase) {
        'TXT' => $colors.TXT
        'NS' => $colors.NS
        'A' => $colors.A
        'AAAA' => $colors.AAAA
        'CNAME' => $colors.CNAME
        _ => 'white'
      }
      {
        Name: ((ansi blue_bold) + $item.name + (ansi reset))
        TTL: ((ansi white) + ($item.ttl | into duration --unit sec | into string) + (ansi reset))
        Class: $item.class
        Type: ((ansi $color) + $item.type + (ansi reset))
        Data: ((ansi white) + $item.data + (ansi reset))
      }
    }
  }

  let entries = do $format_records $answer_lines
  let authority = do $format_records $authority_lines
  let additional = do $format_records $additional_lines

  let server_lines = $lines | where {|line| $line | str starts-with ';; SERVER:' }
  let server = if ($server_lines | is-empty) {
    ';; SERVER: unavailable'
  } else {
    $server_lines | first
  }
  let query_time_lines = $lines | where {|line| $line | str starts-with ';; Query time:' }
  let query_time = if ($query_time_lines | is-empty) {
    ';; Query time: unavailable'
  } else {
    $query_time_lines | first
  }

  let query_info = [
    {Info: 'DNS server', Value: ($server | str replace ';; SERVER: ' '')}
    {Info: 'Query time', Value: ($query_time | str replace ';; Query time: ' '')}
  ]

  mut sections = [
    {Section: 'DNS server and query time', Records: $query_info}
    {Section: 'Answer section', Records: $entries}
  ]
  if ($authority | is-not-empty) {
    $sections ++= [{Section: 'Authority section', Records: $authority}]
  }
  if ($additional | is-not-empty) {
    $sections ++= [{Section: 'Additional section', Records: $additional}]
  }

  print ($sections | table --expand --width 240)
}

export alias A = main A
export alias AAAA = main AAAA
export alias TXT = main TXT
export alias CNAME = main CNAME
export alias NS = main NS
export alias MX = main MX
