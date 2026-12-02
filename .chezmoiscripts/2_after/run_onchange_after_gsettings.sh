#!/usr/bin/env bash

echo "Applying gsettings..."

ORG_GNOME_DESKTOP_INTERFACE="org.gnome.desktop.interface"
gsettings set "$ORG_GNOME_DESKTOP_INTERFACE" clock-format '24h'

ORG_GNOME_NAUTILUS_LIST_VIEW="org.gnome.nautilus.list-view"
gsettings set "$ORG_GNOME_NAUTILUS_LIST_VIEW" default-column-order "['name', 'size', 'type', 'owner', 'group', 'permissions', 'date_modified', 'date_accessed', 'date_created', 'recency', 'detailed_type']"
gsettings set "$ORG_GNOME_NAUTILUS_LIST_VIEW" default-visible-columns "['name', 'size', 'date_modified']"
gsettings set "$ORG_GNOME_NAUTILUS_LIST_VIEW" default-zoom-level 'medium'
gsettings set "$ORG_GNOME_NAUTILUS_LIST_VIEW" use-tree-view true

ORG_GNOME_NAUTILUS_ICON_VIEW="org.gnome.nautilus.icon-view"
gsettings set "$ORG_GNOME_NAUTILUS_ICON_VIEW" captions "['none', 'none', 'none']"
gsettings set "$ORG_GNOME_NAUTILUS_ICON_VIEW" default-zoom-level 'medium'

ORG_GNOME_NAUTILUS_PREFERENCES="org.gnome.nautilus.preferences"
gsettings set "$ORG_GNOME_NAUTILUS_PREFERENCES" date-time-format 'detailed'
gsettings set "$ORG_GNOME_NAUTILUS_PREFERENCES" default-folder-viewer 'list-view'
gsettings set "$ORG_GNOME_NAUTILUS_PREFERENCES" show-create-link true
gsettings set "$ORG_GNOME_NAUTILUS_PREFERENCES" show-delete-permanently true
gsettings set "$ORG_GNOME_NAUTILUS_PREFERENCES" show-hidden-files true

for schema in org.gtk.gtk4.Settings.FileChooser org.gtk.Settings.FileChooser; do
  gsettings set "$schema" clock-format '24h'
  gsettings set "$schema" date-format 'with-time'
  gsettings set "$schema" location-mode 'path-bar'
  gsettings set "$schema" show-hidden true
  gsettings set "$schema" show-size-column true
  gsettings set "$schema" show-type-column true
  gsettings set "$schema" sidebar-width 175
  gsettings set "$schema" sort-column 'name'
  gsettings set "$schema" sort-directories-first true
  gsettings set "$schema" sort-order 'ascending'
  gsettings set "$schema" type-format 'category'
done

OGR_GNOME_DESKTOP_INPUT_SOURCES="org.gnome.desktop.input-sources"
gsettings set "$OGR_GNOME_DESKTOP_INPUT_SOURCES" sources "[('xkb', 'us'), ('xkb', 'ru')]"
