#!/usr/bin/env bash
set -euo pipefail

ORG_GNOME_DESKTOP_INTERFACE="/org/gnome/desktop/interface"
dconf write "$ORG_GNOME_DESKTOP_INTERFACE/clock-format" "'24h'"

ORG_GNOME_DESKTOP_INPUT_SOURCES="/org/gnome/desktop/input-sources"
dconf write "$ORG_GNOME_DESKTOP_INPUT_SOURCES/sources" "[('xkb', 'us'), ('xkb', 'ru')]"

ORG_GNOME_NAUTILUS_LIST_VIEW="/org/gnome/nautilus/list-view"
dconf write "$ORG_GNOME_NAUTILUS_LIST_VIEW/default-column-order" "['name', 'size', 'type', 'owner', 'group', 'permissions', 'date_modified', 'date_accessed', 'date_created', 'recency', 'detailed_type']"
dconf write "$ORG_GNOME_NAUTILUS_LIST_VIEW/default-visible-columns" "['name', 'size', 'date_modified']"
dconf write "$ORG_GNOME_NAUTILUS_LIST_VIEW/default-zoom-level" "'medium'"
dconf write "$ORG_GNOME_NAUTILUS_LIST_VIEW/use-tree-view" true

ORG_GNOME_NAUTILUS_ICON_VIEW="/org/gnome/nautilus/icon-view"
dconf write "$ORG_GNOME_NAUTILUS_ICON_VIEW/captions" "['none', 'none', 'none']"
dconf write "$ORG_GNOME_NAUTILUS_ICON_VIEW/default-zoom-level" "'small'"

ORG_GNOME_NAUTILUS_PREFERENCES="/org/gnome/nautilus/preferences"
dconf write "$ORG_GNOME_NAUTILUS_PREFERENCES/date-time-format" "'detailed'"
dconf write "$ORG_GNOME_NAUTILUS_PREFERENCES/default-folder-viewer" "'list-view'"
dconf write "$ORG_GNOME_NAUTILUS_PREFERENCES/show-create-link" true
dconf write "$ORG_GNOME_NAUTILUS_PREFERENCES/show-delete-permanently" true

ORG_GTK_GTK4_SETTINGS_FILE_CHOOSER="/org/gtk/gtk4/settings/file-chooser"
ORG_GTK_SETTINGS_FILE_CHOOSER="/org/gtk/settings/file-chooser"

for base in "$ORG_GTK_GTK4_SETTINGS_FILE_CHOOSER" "$ORG_GTK_SETTINGS_FILE_CHOOSER"; do
  dconf write "$base/date-format" "'with-time'"
  dconf write "$base/location-mode" "'path-bar'"
  dconf write "$base/show-hidden" true
  dconf write "$base/show-size-column" true
  dconf write "$base/show-type-column" true
  dconf write "$base/sidebar-width" 175
  dconf write "$base/sort-column" "'name'"
  dconf write "$base/sort-directories-first" true
  dconf write "$base/sort-order" "'ascending'"
  dconf write "$base/type-format" "'category'"
done
