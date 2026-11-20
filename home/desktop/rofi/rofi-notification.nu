#! /usr/bin/env nu

# Shows the full summary + body of a mako notification. With no id, shows the
# most recent one (for a keyboard shortcut); with an id (from mako's "$id"
# exec variable), shows that specific notification (for click-to-expand).
def main [id?: string] {
  let notifications = (makoctl list -j | from json)
  if ($notifications | is-empty) {
    exit 0
  }

  let matches = if ($id | is-empty) {
    $notifications
  } else {
    $notifications | where id == ($id | into int)
  }

  if ($matches | is-empty) {
    exit 0
  }

  let notification = $matches | first
  let text = if ($notification.body | is-empty) {
    $notification.summary
  } else {
    $"($notification.summary)\n\n($notification.body)"
  }

  rofi -e $text -markup
}
