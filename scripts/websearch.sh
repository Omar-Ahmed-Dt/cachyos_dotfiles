#!/bin/bash
browser="waterfox"
engines="DuckDuckGo
Startpage
Google
YouTube
AUR"
[ "$1" = "--list" ] && { echo "$engines"; exit; }
engine=${1:-$(echo "$engines" | fuzzel -d -p "Engine: ")}
[ -z "$engine" ] && exit
query=$(echo "" | fuzzel -d -p "Search: ")
[ -z "$query" ] && exit
query=${query// /+}
case $engine in
  Google) url="https://www.google.com/search?q=$query" ;;
  DuckDuckGo) url="https://duckduckgo.com/?q=$query" ;;
  Startpage) url="https://www.startpage.com/do/search?q=$query" ;;
  YouTube) url="https://www.youtube.com/results?search_query=$query" ;;
  AUR) url="https://aur.archlinux.org/packages?K=$query" ;;
esac
"$browser" "$url" >/dev/null 2>&1 &
