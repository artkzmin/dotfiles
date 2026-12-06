#!/bin/sh

non_empty_workspaces="$(aerospace list-workspaces --monitor all --empty no --format '%{workspace}' 2>/dev/null)"
all_workspaces="$(aerospace list-workspaces --all --format '%{workspace}' 2>/dev/null)"

if [ "$SENDER" = "aerospace_workspace_change" ] && [ -n "$FOCUSED_WORKSPACE" ]; then
  focused_workspace="$FOCUSED_WORKSPACE"
else
  focused_workspace="$(aerospace list-workspaces --focused --format '%{workspace}' 2>/dev/null)"
fi

[ -n "$all_workspaces" ] || exit 0

display_workspaces="$non_empty_workspaces"

if [ -n "$focused_workspace" ] && ! printf '%s\n' "$display_workspaces" | grep -Fxq "$focused_workspace"; then
  if [ -n "$display_workspaces" ]; then
    display_workspaces="$display_workspaces
$focused_workspace"
  else
    display_workspaces="$focused_workspace"
  fi
fi

printf '%s\n' "$all_workspaces" | while IFS= read -r workspace
do
  [ -n "$workspace" ] || continue

  drawing=off
  background_image="$CONFIG_DIR/assets/workspace_inactive.png"

  if printf '%s\n' "$display_workspaces" | grep -Fxq "$workspace"; then
    drawing=on
  fi

  if [ "$workspace" = "$focused_workspace" ]; then
    background_image="$CONFIG_DIR/assets/workspace_active.png"
  fi

  workspace_app_names="$(aerospace list-windows --workspace "$workspace" --format '%{app-name}' 2>/dev/null)"
  first_app="$(printf '%s\n' "$workspace_app_names" | awk 'NF { print; exit }')"

  if [ -n "$first_app" ]; then
    sketchybar --set "space.$workspace" \
               drawing="$drawing" \
               background.drawing=on \
               background.color=0x00000000 \
               background.image="$background_image" \
               background.image.drawing=on \
               icon.drawing=on \
               icon="$workspace" \
               icon.width=11 \
               icon.padding_left=3 \
               icon.padding_right=-3 \
               icon.background.drawing=off \
               label.drawing=on \
               label=" " \
               label.width=29 \
               label.padding_left=0 \
               label.padding_right=0 \
               label.background.drawing=on \
               label.background.image.padding_left=3 \
               label.background.image.padding_right=-3 \
               label.background.image="app.$first_app"
  else
    sketchybar --set "space.$workspace" \
               drawing="$drawing" \
               background.drawing=on \
               background.color=0x00000000 \
               background.image="$background_image" \
               background.image.drawing=on \
               icon.drawing=on \
               icon="$workspace" \
               icon.width=48 \
               icon.padding_left=0 \
               icon.padding_right=0 \
               icon.background.drawing=off \
               label.drawing=off \
               label="" \
               label.padding_left=0 \
               label.padding_right=0 \
               label.background.drawing=off
  fi
done
