#!/bin/bash

outputs=$(swaymsg -r -t get_outputs | jq -r '.[].name')

resolve_output_no0() {
	echo "$outputs" | grep -E '^eDP-[0-9]$'
}

resolve_output_no() {
	local number=$1
	local output0=$2
	echo "$outputs" \
		| grep -E '^DP-[0-9]+$'\
		| awk "NR==$number{print; found=1} END{if (!found) print \"$output0\"}"
}

rearrange_workspaces() {
	local output1=$1
	local output2=$2

	visible1=$(swaymsg -t get_workspaces | jq -r '.[] | select(.visible).name' | grep -E '^[1-6]$')
	visible2=$(swaymsg -t get_workspaces | jq -r '.[] | select(.visible).name' | grep -E '^[7-9]$')

	swaymsg "
	  workspace 1; move workspace to output $output1;
	  workspace 2; move workspace to output $output1;
	  workspace 3; move workspace to output $output1;
	  workspace 4; move workspace to output $output1;
	  workspace 5; move workspace to output $output1;
	  workspace 6; move workspace to output $output2;
	  workspace 7; move workspace to output $output2;
	  workspace 8; move workspace to output $output2;
	  workspace 9; move workspace to output $output2;
	  workspace $visible2;
	  workspace $visible1
	"
}

output0=$(resolve_output_no0)
output1=$(resolve_output_no 1 "$output0")
output2=$(resolve_output_no 2 "$output1")

toggle_file=/tmp/should-flip-sway-workspaces
if [[ -f "$toggle_file" ]]; then
  tmp_output=$output1
  output1=$output2
  output2=$tmp_output
  rm "$toggle_file"
else
  touch "$toggle_file"
fi

rearrange_workspaces "$output1" "$output2"
notify-send "Rearranged workspaces: $output0 -> $output1 -> $output2"
