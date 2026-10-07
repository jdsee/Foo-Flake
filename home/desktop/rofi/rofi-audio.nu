#! /usr/bin/env nu

def main [direction: string] {
  let ctx = match ($direction | str lowercase ) {
    input  => {
      prompt: "Audio Input: ",
      options: (list-inputs),
      cmd: set-default-source,
    }
    output => {
      prompt: "Audio Output: ",
      options: (list-outputs),
      cmd: set-default-sink,
    }
    _ => {
      print $"Unknown direction '($direction)'. Choose one of: [ INPUT, OUTPUT ]"
      exit 1
    }
  }

  alias choose = rofi -dmenu -i -p $ctx.prompt

  let chosen_description = $ctx.options
    | each { |opt|
        let state_indicator = if $opt.active { 'x' } else { ' ' }
        $"[($state_indicator)] ($opt.description)"
      }
    | to text
    | choose
    | str replace -r '^\[.\] ' ''
    | str trim

  if $chosen_description != "" {
    let chosen_name = $ctx.options
      | where description == $chosen_description
      | get name
      | first

    echo $"Setting default ($direction) to: ($chosen_name)"
    pactl $ctx.cmd $chosen_name
  } else {
    echo "No selection made."
  }
}

# Descriptions matching a regex float to the top, in listed order (first = most important).
def priorities [direction: string] {
  match $direction {
    output => [
      "Raptor Lake"      # laptop builtin
      "Razer BlackShark"
      "PhilipsBT"
    ]
    input => [
      "Raptor Lake"      # laptop builtin
      "Razer BlackShark"
      "HD Pro Webcam"
    ]
    _ => []
  }
}

def rank-by-priority [direction: string] {
  let rules = (priorities $direction)
  $in
  | insert rank { |row|
      $rules
        | enumerate
        | where { |r| $row.description =~ $r.item }
        | get index
        | append ($rules | length)
        | first
    }
  | sort-by { |row| [$row.rank $row.description] }
}

def list-outputs [] {
  let default = (pactl get-default-sink | str trim)
  pactl -f json list sinks
    | from json
    | select name description
    | insert active { |row| $row.name == $default }
    | rank-by-priority output
}

def list-inputs [] {
  let default = (pactl get-default-source | str trim)
  pactl -f json list sources
    | from json
    | select name description
    | where  { |source|
      not ($source.name | str ends-with ".monitor")
    }
    | insert active { |row| $row.name == $default }
    | rank-by-priority input
}
