#!/bin/bash

repo=$(checkupdates 2>/dev/null | wc -l)
aur=$(yay -Qua 2>/dev/null | wc -l)
echo "<span color='#a7c080'></span> $((repo + aur))"
