[.[] | select(.tag_name != null) | {
  tag: .tag_name,
  published: .published_at,
  install_dl: ([.assets[]? | select(.name == "install.sh") | .download_count] | add // 0)
}]
| sort_by(.published) | reverse | .[]
| "| \(.tag) | \(.published[0:10] // "-") | \(.install_dl) |"