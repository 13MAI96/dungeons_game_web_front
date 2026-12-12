@tool
extends EditorPlugin
## Registers the AdMob ID export plugin (DNG-22). Kept separate from the Poing Studios plugin
## (addons/admob) so that third-party code stays unmodified and can be updated by replacing it.

const IdsExportPlugin := preload("res://addons/dungeons_admob_ids/ids_export_plugin.gd")

var _export_plugin: EditorExportPlugin

## Adds the export plugin when the editor (or a command-line export) loads the addon.
func _enter_tree() -> void:
	_export_plugin = IdsExportPlugin.new()
	add_export_plugin(_export_plugin)

## Removes the export plugin when the addon is disabled or the editor quits.
func _exit_tree() -> void:
	if _export_plugin != null:
		remove_export_plugin(_export_plugin)
		_export_plugin = null
