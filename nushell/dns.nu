export def main [
  --reverse (-x)
  --no-color (-t)
  --colors: record = {
    name: 'blue'
    ttl: 'white_italic'
    data: 'white'
    TXT: 'yellow'
    NS: 'red'
    A: 'green'
    AAAA: 'green'
    CNAME: 'yellow'
    MX: 'blue'
    default: 'white'
  }
  ...args: string
] {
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

  let output = (^dig ...$lookup_args ...$server_args +noall +answer +authority +comments +stats | complete)
  let lines = $output.stdout | lines
  let answer_lines = $lines
    | skip until {|line| $line | str contains ';; ANSWER SECTION:' }
    | skip 1
    | take until {|line| $line | str starts-with ';;' }
  let authority_lines = $lines
    | skip until {|line| $line | str contains ';; AUTHORITY SECTION:' }
    | skip 1
    | take until {|line| $line | str starts-with ';;' }
  let format_records = {|records|
    $records
    | where {|line| $line | is-not-empty }
    | parse --regex '^(?<name>\S+)\s+(?<ttl>\d+)\s+(?<class>\S+)\s+(?<type>\S+)\s+(?<data>.+)$'
    | each {|item|
      let type_style = $colors | get --optional $item.type | default $colors.default
      let name = if not $no_color {
        (ansi $colors.name) + $item.name + (ansi reset)
      } else {
        $item.name
      }
      let ttl = $item.ttl | into duration --unit sec | into string
      let ttl = if not $no_color { (ansi $colors.ttl) + $ttl + (ansi reset) } else { $ttl }
      let type = if not $no_color {
        (ansi $type_style) + $item.type + (ansi reset)
      } else {
        $item.type
      }
      let data = if not $no_color {
        (ansi $colors.data) + $item.data + (ansi reset)
      } else {
        $item.data
      }
      {
        Type: $type
        Name: $name
        TTL: $ttl
        Data: $data
      }
    }
  }

  let entries = do $format_records $answer_lines
  let authority = do $format_records $authority_lines
  let server_lines = $lines
    | where {|line| $line | str starts-with ';; SERVER:' }
  let server = if ($server_lines | is-empty) {
    'unavailable'
  } else {
    $server_lines | first | str replace ';; SERVER: ' ''
  }

  mut rows = [{
    Type: ''
    Name: $server
    TTL: ''
    Data: ''
    Section: 'DNS server'
  }]
  if ($entries | is-not-empty) {
    $rows ++= [{Type: '', Name: '', TTL: '', Data: '', Section: ''}]
    $rows ++= ($entries | each {|record|
      $record | insert Section 'Answer' | select Type Name TTL Data Section
    })
  } else {
    $rows ++= [{Type: '', Name: '', TTL: '', Data: '', Section: ''}]
    $rows ++= [{
      Type: ''
      Name: 'No records found.'
      TTL: ''
      Data: ''
      Section: 'Answer'
    }]
  }

  if ($authority | is-not-empty) {
    $rows ++= [{Type: '', Name: '', TTL: '', Data: '', Section: ''}]
    $rows ++= ($authority | each {|record|
      $record | insert Section 'Authority' | select Type Name TTL Data Section
    })
  }

  $rows
}

export alias A = main A
export alias AAAA = main AAAA
export alias TXT = main TXT
export alias CNAME = main CNAME
export alias NS = main NS
export alias MX = main MX
