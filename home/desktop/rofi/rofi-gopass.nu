#! /usr/bin/env nu

const prompt = 'Passwords: '

alias choose = rofi -dmenu -i -p $prompt

def main [] {
  if ($env.WAYLAND_DISPLAY | is-empty) {
    print "You don't seem to be running on Wayland. Make sure '\$WAYLAND_DISPLAY' is set properly."
    exit 1
  }

  wl-copy --clear

  let pws = gopass ls -f
  let sel = $pws | choose | str trim

  if ($sel | is-empty) {
    print "selection is empty"
    exit 0
  }

  let content = gopass show $sel | lines | where { |line| $line | is-not-empty }
  let entries = $content
    | where $it =~ '^\s*\w+:'
    | each { |line|
          $line
          | parse '{key}:{val}'
          | each { |x| $x | str trim }
        }
    | flatten
  let pw = { key: password, val: ($content | first) }
  let fields = $pw | append $entries

  let field_keys = $fields | get key
  let sel = [ autotype ] | append $field_keys | to text | choose | str trim

  match $sel {
    autotype => {
      let user = $fields | where ($it.key | str lowercase) in [ user username login ] | first
      ($user.val | to text) | wtype -
      wtype -k 'Tab'
      ($pw.val | to text) | wtype -
      wl-copy ($pw | to text)
    },
    _ => {
      let field = $fields | where $it.key == $sel | get val
      copy-paste $field
      defer-clear-clipboard
    }
  }
}

def copy-paste (val) {
  wl-copy ($val | to text)
  wtype -s 50 -M ctrl -k v -m ctrl
}

def defer-clear-clipboard () {
  job spawn {
    sleep 10sec
    wl-copy --clear
    notify-send "Clipboard has been cleared"
  }
}
