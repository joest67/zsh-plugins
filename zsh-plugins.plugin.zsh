# zsh-plugins - A collection of zsh plugins
# This file loads all plugins in the plugins directory

# Load all plugins
_plugin_dir="${0:A:h}/plugins"

# Load gi plugin
[[ -f "$_plugin_dir/gi/gi.plugin.zsh" ]] && source "$_plugin_dir/gi/gi.plugin.zsh"

# Add more plugins here as you create them
# [[ -f "$_plugin_dir/other/other.plugin.zsh" ]] && source "$_plugin_dir/other/other.plugin.zsh"

unset _plugin_dir