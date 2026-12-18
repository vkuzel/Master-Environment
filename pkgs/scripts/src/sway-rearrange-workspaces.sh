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

output0=$(resolve_output0)
output1=$(resolve_output_no 1 "$output0")
output2=$(resolve_output_no 2 "$output1")

workspaceOrderMsg="Rearranged workspaces: $output0"

toggle_file=/tmp/should-flip-sway-workspaces
if [[ -f "$toggle_file" ]]; then
	rearrange_workspaces "$output1" "$output2"
	rm "$toggle_file"
	workspaceOrderMsg="$workspaceOrderMsg -> $output1 -> $output2"
else
	rearrange_workspaces "$output2" "$output1"
	touch "$toggle_file"
	workspaceOrderMsg="$workspaceOrderMsg -> $output2 -> $output1"
fi

notify-send "$workspaceOrderMsg"
