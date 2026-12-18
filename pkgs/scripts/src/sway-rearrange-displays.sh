#!/bin/bash

outputs=$(swaymsg -r -t get_outputs | jq -r '.[].name')

resolve_output0() {
	echo "$outputs" | grep -E '^eDP-[0-9]$'
}

resolve_output_no() {
	local number=$1
	local output0=$2
	echo "$outputs" \
		| grep -E '^DP-[0-9]+$'\
		| awk "NR==$number{print; found=1} END{if (!found) print \"$output0\"}"
}

resolve_output_width() {
  local output=$1
  swaymsg -r -t get_outputs \
    | jq ".[] | select(.name == \"$output\") | .current_mode.width"
}

output0=$(resolve_output0)
output1=$(resolve_output_no 1 "$output0")
output2=$(resolve_output_no 2 "$output1")

toggle_file=/tmp/should-flip-sway-displays
if [[ -f "$toggle_file" ]]; then
  tmp_output=$output1
  output1=$output2
  output2=$tmp_output
  rm "$toggle_file"
else
  touch "$toggle_file"
fi

output0_position_x=0
swaymsg output $output0 pos $output0_position_x 0
displayOrderMsg="Rearranged displays: $output0"

if [[ -n "$output1" ]]; then
  output0_width=$(resolve_output_width "$output0")
  output1_position_x=$output0_width
  swaymsg output $output1 pos $output1_position_x 0
  displayOrderMsg="$displayOrderMsg -> $output1"
fi

if [[ "$output1" != "$output2" ]]; then
  output0_width=$(resolve_output_width "$output0")
  output1_width=$(resolve_output_width "$output1")
  output2_position_x=$(($output0_width + $output1_width))
  swaymsg output $output2 pos $output2_position_x 0
  displayOrderMsg="$displayOrderMsg -> $output2"
fi

notify-send "$displayOrderMsg"
