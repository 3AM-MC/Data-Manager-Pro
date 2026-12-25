# File Manager Pro

File Manager Pro adds file, text, JSON, ZIP, URL, collection, custom-loot and utility procedures to MCreator 2026.1, 2026.2 and 2026.3. It is a resource-only plugin: no Java code is loaded into MCreator itself, and every procedure is generated into the target mod by the selected generator.

## Requirements

- MCreator 2026.1, 2026.2 or 2026.3 with resource plugin support
- Java 25 to build the plugin; Forge 1.7.10 and 1.12.2 generated projects use Java 8
- Gradle 9.9.3 when building the plugin from source

Supported generators:

- Forge 1.7.10, 1.12.2, 1.17.1, 1.18.2, 1.19.2, 1.19.4, 1.20.1, 1.20.4, 1.21.1, 26.3 and 26.4
- NeoForge 1.20.1, 1.20.4, 1.20.6, 1.21.1, 1.21.4, 1.21.8, 1.21.10, 1.21.11, 26.1.2, 26.2, 26.3 and 26.4
- Fabric 1.20.1, 1.20.4, 1.21.1, 1.21.8, 1.21.11, 26.1.2, 26.2, 26.3 and 26.4.1

MCreator 2026.1 supports Forge 1.17.1, 1.18.2, 1.19.2, 1.19.4 and 1.20.1, plus NeoForge 1.20.1, 1.20.4, 1.20.6, 1.21.1, 1.21.4 and 1.21.8. Fabric is not supported on MCreator 2026.1. Overlays for generators that a MCreator version does not load are simply not used.

Forge 1.7.10 and 1.12.2 have no data-pack merge step. The plugin scans the source of every loaded mod, whether that source is a jar or a directory, and combines the matching `data/<namespace>/<path>` files in mod-list order. The first mod in that order wins when two files provide the same loot target.

## Installation

Build the plugin archive from the plugin source tree:

```
gradlew.bat pluginZip
```

The archive is written to `build/distributions/file-manager-pro-2026.3.zip`. Place the archive in the MCreator plugins directory and restart MCreator.

The wrapper resolves Gradle from the public distribution server. Generated mod projects use the Gradle version required by the selected generator.

## Configuration and Network Behaviour

The plugin itself has no settings, no state outside the generated mod and no background threads. Global options are limited to the MCreator variables and procedure inputs listed below.

Network access happens only when a procedure built on `Download URL To File` runs. That procedure opens a single blocking HTTP or HTTPS connection on the calling thread, follows the server response as a stream and writes it to the target file without an explicit read timeout. No other procedure contacts the network, and the plugin does not send telemetry or usage data.

File access is limited to paths supplied by the user through procedure inputs or produced by the game-directory, config-directory and mods-directory procedures.

## Variable Types

The plugin registers `File`, `JsonObject`, `JsonArray`, `List`, `Map`, `JsonLootCache` and the internal `JsonElement` helper type. All types are available in local and global session variable scopes.

## Procedure Categories

All procedures are grouped under one top-level toolbox category, `File Manager Pro`. Its submenus are `Custom Loot`, `Files`, `JSON`, `Lists`, `Maps`, `Network`, `Utils` and `ZIP`. Existing procedures keep their original behaviour; only their category placement changed. MCreator orders submenus by their displayed names.

### Files

Game root, config folder and mods folder files; file creation from a path; name, parent and absolute path getters; folder creation, deletion and renaming; existence and folder checks; direct-child folder iteration.

### Text

Read a whole file, read a zero-based line, stream lines in a loop, overwrite, append and write a list of lines. All text is UTF-8.

### JSON

Read and write JSON objects and arrays from files, read an object from a data pack, typed object and array getters, object and array mutation, deep array copy, array iteration, emptiness checks and five value-type predicates.

### ZIP

Extract a ZIP archive with path-traversal protection, add a file to a new or existing archive, and download a URL to a file.

### Network

Download a URL to a file. This procedure is blocking and runs on the calling thread.

### Lists and Maps

Typed list and map getters, iteration, index lookup, insertion, removal, reversal, merging, splitting and map key iteration.

### Custom Loot

Exact-file procedures read one data-pack JSON file:

- `Custom Loot Item`: block, entity, type, path and one-based condition index.
- `Custom Loot Drop Count`: block, entity, type and path. Returns the final drop count of the first condition whose predicate matches the entity, or `0` when no condition matches.
- `Custom Loot Item By ID`: block, entity, type, path and condition ID. Returns air when the ID is absent or when the matching condition's predicate rejects the entity.
- `Custom Loot Item (First Match)`: block, entity, type and path. Returns the drop of the first condition whose predicate matches the entity, or air when no condition matches.

Folder-cache procedures avoid repeated data-pack scans:

- `Load Loot Folder Into Cache` scans the direct `.json` children of a folder such as `mymod:loot/crop`, indexes each root by `type` and `target_block`, and stores the result in a `JsonLootCache`.
- `Cached Loot Item`, `Cached Loot Drop Count`, `Cached Loot Item By ID` and `Cached Loot Item (First Match)` read that cache with the same condition semantics as the exact-file procedures.

Create one global session `JsonLootCache` variable per folder, for example `jsonLootCache`, and pass it to the loader and the cached procedures. Put the loader call in a procedure using the `Server Started (Integrated And Dedicated)` global trigger, then call it again after `/reload`. The built-in `Server Load` trigger is dedicated-server-only and does not run in singleplayer. The cache is not cleared automatically: leave the loader call out to keep the previous contents, or set its `force` input to true to rebuild.

All loot procedures take a block input of MCreator's `MCItemBlock` type and declare a `blockstate` dependency. They are intended for block-related procedures, where a provided block state connects directly; replace the default block with another `MCItemBlock` provider when the procedure already supplies the block you need.

Condition-ID procedures are predicate-checked. When the requested condition exists but the entity does not satisfy its predicate, the procedure returns air and does not fall through to another condition. First-match procedures scan in file order and return air when no condition matches; they stop at the first matching predicate even if its final drop count is zero.

Example data-pack file:

```json
{
  "type": "block_break",
  "target_block": "minecraft:stone",
  "conditions": [
    {
      "condition_id": "fortune_bonus",
      "predicate": {
        "logic": "AND",
        "mainhand_item": { "op": "==", "value": "minecraft:diamond_pickaxe" },
        "enchantment_level": { "op": ">=", "enchant": "minecraft:fortune", "value": 1 }
      },
      "drop": {
        "id": "minecraft:diamond",
        "count": 1,
        "modifiers": [
          {
            "mode": "add",
            "function": "looting",
            "enchant": "minecraft:fortune",
            "include_offhand": false
          }
        ]
      }
    }
  ]
}
```

Accepted path forms are `data/<namespace>/<path>.json`, `<namespace>:<path>.json` and a bare path that uses the `minecraft` namespace. The `.json` suffix is optional.

### Utils

Reusable helper procedures that are not tied to a single file format. Currently it contains one boolean procedure:

- `Is Block Loot Table Empty`: takes a block input of type `MCItemBlock`. It looks up the vanilla loot table registered for that block, reads the table JSON from the server data pack and returns true when the table has no item entries. It does not read the plugin's custom loot files.

Only the structure of the loot table is inspected. A table counts as empty when the block has no loot table, its loot table is `minecraft:empty`, the JSON has no pools or entries, or the only entries are `empty` entries (including `empty` entries nested inside `alternatives`, `group` or `sequence` entries). A referenced table counts as having items; the referenced file is not followed. Conditions such as `random_chance: 0` are ignored, so an item entry with any condition still counts as content. A loot table JSON that cannot be found counts as empty; any other read or parse error propagates as an exception. The check is meant for the server side and needs a running server's data pack; when the block's table already is empty no data pack read is needed. On Forge 1.7.10 and Forge 1.12.2 this procedure always returns true, because those versions have no vanilla JSON loot tables.

## Behaviour Notes

- File and URL operations are blocking and run on the calling thread.
- Invalid files, missing permissions and JSON errors propagate as Java exceptions.
- Loot item procedures use MCreator's standard `MCItem` output type and connect directly to item slots and other item-stack inputs.
- A `looting` modifier adds a random integer from `0` through the effective enchantment level. With base count `1` and Looting III, the drop count is `1-4`.
- Custom loot falls back to an empty ItemStack or zero with a warning on standard error.
- The loot cache keeps its contents when a scan is skipped, fails or finds no matching files. Set the loader's `force` input to true to replace it, including with an empty result.
- Client-side custom loot calls return immediately without reading the data pack or the cache.
- Loot NBT is converted from JSON into legacy tag types. On 1.20.6 and newer the values are stored in the `CustomData` component.
- Fabric has no global current-server API. Server-dependent data-pack and loot lookups use a holder initialized by the server-start procedure; this requires at least one external-trigger procedure in the mod.
- Forge 1.12.2 cache contents are not connected to a data-pack reload event. Call `Load Loot Folder Into Cache` with `force` enabled after changing a data file.
- Forge 1.12.2 server-start procedures are invoked from both the client and dedicated-server proxies. Do not add a server-only side annotation to a custom server-start procedure.
- Forge 1.7.10 cache contents are likewise read from loaded mod sources and are not connected to a data-pack reload event. Call the loader with `force` enabled after changing a data file.
- Forge 1.7.10 server-start procedures are invoked from an `FMLServerStartedEvent` handler on the generated `@Mod` class for both client and dedicated-server runs.
- Forge 1.7.10 has no off-hand slot. Item, block, enchantment and potion inputs are resolved through the 1.7.10 registries; vanilla enchantments and potions also accept the modern names as aliases. Loot items are returned as a null `ItemStack` when no drop applies, and NBT is stored as legacy tag data on the stack.
- Forge 1.7.10 generated procedures keep Java 8 source compatibility; the list splitting procedure uses `Arrays.asList` instead of the newer `List.of`.
- Forge 1.7.10 generated code targets the Gson 2.2.4 API shipped with the game; JSON array mutation, element removal, array deep copy and JSON object emptiness checks avoid newer Gson methods.
- Forge 1.17.1 through 1.19.4 and NeoForge 1.20.1 through 1.20.6 register the server-start trigger on the loader event bus; it runs for both singleplayer integrated servers and dedicated servers. Their loot code resolves items, blocks, enchantments and potion effects through the registries of those versions.
- On Forge 1.17.1 through 1.19.4 and NeoForge 1.20.1 through 1.20.6, loot NBT is stored as the item stack tag. On NeoForge 1.20.6 it is stored in the `CustomData` component, as on newer versions.
- `Is Block Loot Table Empty` ignores conditions, weights and rolls and inspects only whether at least one loot pool contains a non-empty entry tree. The input is a static block state, so block-entity contents are not inspected. Run it on the server side; on a client, a block with a non-empty table fails because no server data pack is available. Forge 1.7.10 and Forge 1.12.2 have no vanilla JSON loot tables, so there the procedure always returns true.

## License and Source

This project is licensed under the custom license LicenseRef-3AML-1.0, not an OSI-approved open source license. Anthropic PBC, its related companies and organizations, and Anthropic's large language models are strictly prohibited from using this project or any derivative work in any way.

The complete license text, in English, is in the `LICENSE` file at the repository root and at the root of the plugin archive.

The plugin source is the resource tree of this plugin: generator definitions under `mappings/`, `procedures/`, `triggers/` and `variables/`, shared text in `lang/`, and the plugin metadata in `plugin.json`. No compiled artifact is shipped.
