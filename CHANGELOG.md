# Changelog

## 2026.3-1.2.7.4832-beta

### Fixes
Fixed 2 bug(s).
- The `Is Block Loot Table Empty` procedure and eight other boolean-valued procedures (file exists, file is folder, JSON array is empty and the five JSON value type checks) could not be used as true/false values in procedure conditions, because they declared the legacy `Logic` output type instead of the `Boolean` type expected by MCreator 2026.3.
- The JSON array element getter, current JSON array element, JSON object value getter, list element getter and map value getter could not connect to boolean-value inputs when their return type was set to a boolean value, because their list of possible output types named it `Logic`.

## 2026.3-1.2.6.4818-beta

### New Content

- A `Utils` procedure submenu with the `Is Block Loot Table Empty` boolean procedure. It takes a block, reads the vanilla loot table registered for that block from the server data pack and returns true when the table has no item entries. Conditions, weights and rolls are ignored, a missing loot table counts as empty, and a table referenced by another loot table counts as having items.

### Changes

- Procedures are grouped under a single `File Manager Pro` toolbox category with the submenus `Custom Loot`, `Files`, `JSON`, `Lists`, `Maps`, `Network`, `Utils` and `ZIP`.
- Submenu labels use their short names and are ordered by their displayed names.
- The block loot table check always returns true on Forge 1.7.10 and Forge 1.12.2, which have no vanilla JSON loot tables.

## 2026.3-1.2.5.4743-beta

### Changes

- The plugin now ships with the English version of the 3AML 1.0 Universal License.
- The custom-license declaration in the plugin metadata and readme is now in English.

## 2026.3-1.2.4.4742-beta

### New Content

- Compatibility with MCreator 2026.1 and 2026.2 in addition to 2026.3.
- Forge 1.17.1, 1.18.2, 1.19.2 and 1.19.4 generator support with the full file, text, JSON, ZIP, URL, collection and custom-loot procedure set.
- NeoForge 1.20.1, 1.20.4 and 1.20.6 generator support with the full file, text, JSON, ZIP, URL, collection and custom-loot procedure set.

### Changes

- Building the plugin from source now requires Java 25 and Gradle 9.9.3.
- The plugin is now distributed under the 3AML 1.0 Universal License.

## 2026.3-1.2.3.4019-beta

### Fixes
Fixed 2 bug(s).
- Forge 1.7.10 generated mods failed to compile when JSON array procedures assigned, removed or cleared elements or copied an array, because the bundled Gson 2.2.4 lacks those convenience methods.
- Forge 1.7.10 custom loot procedures failed to compile when cached loot loading or NBT drop writing checked JSON object size, because Gson 2.2.4 does not expose `JsonObject.size()`.

## 2026.3-1.2.2.4015-beta

### New Content
- Forge 1.7.10 support with the full file, text, JSON, ZIP, URL, collection and custom-loot procedure set.
- Cross-mod data aggregation for Forge 1.7.10 through the loaded mod list and each `ModContainer` source, supporting both jar and directory mods.

### Changes
- Fabric 26.4 support replaced with Fabric 26.4.1, matching the 26.4.1 generator and its fully qualified procedure initialization.
- Forge 1.7.10 server-start procedures run from an `FMLServerStartedEvent` handler on the generated mod class in single-player and on dedicated servers.
- Forge 1.7.10 helpers use the 1.7.10 loader directory APIs, legacy block-state wrappers, registries, enchantment and potion lookups and NBT tags, and stay source-compatible with Java 8.
- The plugin version in `plugin.json` is supplied from the Gradle build properties.

## 1.2.1.337-beta

### New Content
- Forge 26.4 support.
- NeoForge 26.4 support.
- Fabric 26.4 support.

### Changes
- Fabric 26.4 procedure initialization references generated procedure classes by their fully qualified name, as required by that generator's element-init contract.

## 1.2.0.24-beta

### New Content
- NeoForge 1.21.10 support using `ResourceLocation`, the level server accessor and the enchantment-component lookup.
- NeoForge 1.21.11 support using `Identifier`, the level server accessor and the enchantment-component lookup.
- Fabric 1.20.4 support using the 1.20.1 API family and the existing server-holder lifecycle integration.

## 1.2.0.23-beta

### Changes
- The plugin targets the formal MCreator 2026.3 build 2026.3.48716.

## 1.2.0.22-beta

### New Content
- Forge 1.12.2 support with the full file, text, JSON, ZIP, URL, collection and custom-loot procedure set.
- Cross-mod data aggregation for Forge 1.12.2 through the loaded mod list and each `ModContainer` source, supporting both jar and directory mods.

### Changes
- The Forge 1.12.2 server-start trigger is called from both the client and dedicated-server proxies, so custom loot loaders run in single-player and on servers.
- Forge 1.12.2 helpers use the legacy `ResourceLocation`, NBT, registry, potion, enchantment and item APIs and compile for Java 8.
- The Forge 1.12.2 loot cache records the first matching mod source in mod-list order and does not depend on a server instance.

## 1.2.0.21-beta

### Fixes
Fixed 1 bug(s).
- Generated Forge and NeoForge procedures failed to compile when the file ended after the server-start trigger body.

## 1.2.0.20-beta

### Fixes
Fixed 2 bug(s).
- Fabric custom loot returned air in mods that used the server-start trigger.
- Fabric server-start procedures registered their lifecycle listeners more than once when several procedures used the trigger.

## 1.2.0.19-beta

### Fixes
Fixed 2 bug(s).
- Fabric 1.21.1 server-start procedures failed to compile with a missing class declaration.
- Loot folder scans emitted an unrelated `com.ibm.icu.util.Output` import and failed to compile.

## 1.2.0.18-beta

### New Content
- MCreator 2026.3 support with Forge 1.20.1, 1.20.4, 1.21.1 and 26.3; NeoForge 1.21.1, 1.21.4, 1.21.8, 26.1.2, 26.2 and 26.3; Fabric 1.20.1, 1.21.1, 1.21.8, 1.21.11, 26.1.2, 26.2 and 26.3.
- Fabric support for the file, JSON, collection and custom-loot procedures.
- A generated Fabric server holder that captures the server through the Fabric lifecycle events.
- The 2026.3 server-start trigger uses the loader-specific event API on Forge, NeoForge and Fabric.

### Changes
- The archive and generator directories use the 2026.3 names and the `file-manager-pro-2026.3.zip` archive name.
- The 1.21.11 and 26.x templates use `Identifier` and `entity.level().getServer()` instead of the removed `ResourceLocation` and `Entity.getServer()` APIs.
- Fabric helper templates fully qualify the pack resource output, supplier and pack type names.
- Fabric enchantment checks use `EnchantmentHelper` on 1.20.1 and the enchantment-component map on 1.21.1 and newer.
- The obsolete 1.17.1, 1.18.2, 1.19.2, 1.19.4 and 1.20.6 generator directories were removed from the release.

### Fixes
Fixed 3 bug(s).
- Generated procedures failed to compile when a JSON object clear operation ran on a generator whose key set view is immutable.
- Fabric procedures failed to compile with unresolved `ResourceOutput`, `IoSupplier` and `PackType` names.
- 1.21.11 and 26.x procedures failed to compile with `cannot find symbol: ResourceLocation`.

## 1.1.0.17-beta

### Fixes
Fixed 2 bug(s).
- Forge 1.18.2 procedures failed to compile against that version's resource API.
- Forge 1.17.1 data-pack reads and cached loot streams failed to compile against the pre-1.19 resource contract.

## 1.1.0.16-beta

### Fixes
Fixed 1 bug(s).
- Forge 1.19.2 loot folder scans failed to compile because that version's `PackResources` has no `ResourceOutput` callback type.

## 1.1.0.15-beta

### Fixes
Fixed 3 bug(s).
- NeoForge 1.20.6 potion effect lookups failed to compile after the effect registry moved to `Holder<MobEffect>`.
- Forge 1.18.2 data-pack reads failed to compile against the optional-based resource API.
- Forge 1.17.1 loot folder scans failed to compile against that version's `ResourceManager.listResources` contract.

## 1.1.0.14-beta

### Fixes
Fixed 1 bug(s).
- Assigning a loot result to an `MCItem` variable emitted `new ItemStack(ItemStack)` and failed to compile on NeoForge 1.21.8.

## 1.1.0.13-beta

### Fixes
Fixed 1 bug(s).
- Loot item outputs accepted only other loot sockets and could not connect to item slots.

## 1.1.0.12-beta

### Fixes
Fixed 1 bug(s).
- A looting modifier added the full enchantment level instead of rolling a bonus from zero through the level, so drops were higher than the vanilla distribution.

## 1.1.0.11-beta

### New Content
- `Server Started (Integrated And Dedicated)` global trigger for running server-side setup on both singleplayer and dedicated servers.

### Changes
- The cache-loading workflow uses the new trigger instead of the dedicated-server-only `Server Load` trigger.

### Fixes
Fixed 1 bug(s).
- Loot folder caches stayed empty in singleplayer.

## 1.1.0.10-beta

### Fixes
Fixed 1 bug(s).
- Generated procedures failed to compile with `unreported exception IOException` on data-pack reads.

## 1.1.0.9-beta

### Changes
- The NeoForge 1.21.4 and 1.21.8 branches resolve potion effects through `Registry#get(ResourceLocation)`. The NeoForge 1.21.1 branch keeps `Registry#getHolder(ResourceKey)`.

### Fixes
Fixed 1 bug(s).
- NeoForge 1.21.4 and 1.21.8 procedures failed to compile with `cannot find symbol` on potion effect lookups.

## 1.1.0.8-beta

### New Content
- `Custom Loot Item (First Match)` and `Cached Loot Item (First Match)` procedures that take an entity and a block but no condition ID, return the drop of the first condition whose predicate matches, and return air when nothing matches.

### Changes
- `Custom Loot Drop Count` and `Cached Loot Drop Count` use the blue number-block colour.

## 1.1.0.7-beta

### Changes
- `Custom Loot Drop Count` and `Cached Loot Drop Count` take an entity, evaluate condition predicates in file order, and return the final drop count of the first matching condition.

### Fixes
Fixed 1 bug(s).
- Generated loader and cached loot procedures failed to compile with unresolved `fmproReadDatapackJson` and `fmproRl` names.

## 1.1.0.6-beta

### New Content
- `JsonLootCache` variable type for one loaded loot folder, available in local and global session scopes.
- `Load Loot Folder Into Cache` procedure that scans direct `.json` children of a data-pack folder, indexes roots by `type` and `target_block`, and keeps the first path when several files share a target.
- `Cached Loot Item`, `Cached Loot Condition Count` and `Cached Loot Item By ID` procedures that read the loaded cache instead of a file path.

### Changes
- Custom loot block inputs use the `MCItemBlock` type, so provided block states and block selectors connect directly.
- Custom loot procedures declare a `blockstate` dependency and are offered in block-related procedures, matching the provided-block-state default.
- Exact-file loot procedures pass their block input through the standard block-state conversion.

### Fixes
Fixed 1 bug(s).
- Loot block inputs requested a `BlockState` socket that no built-in provider offers.

## 1.0.0.4-beta

### Fixes
Fixed 1 bug(s).
- Adding a file to a ZIP archive with a very short name failed.

## 1.0.0.3-beta

### New Content
- Custom loot procedures `Custom Loot Item`, `Custom Loot Condition Count`, and `Custom Loot Item By ID` that read JSON conditions from the server data pack, validate `type` and `target_block`, evaluate enchantment, potion and held-item predicates, and build the resulting ItemStack with count modifiers and NBT data.
- File, JSON object, JSON array, list and map variable types for local, global and session scopes.
- File and folder procedures for the game root, config folder, mods folder, arbitrary paths, names, parent paths, existence checks, folder creation, deletion, renaming, folder iteration and the current folder-loop file.
- UTF-8 text procedures for reading, line reading, streaming line iteration, overwriting, appending and writing lists of lines.
- JSON procedures for reading and writing objects and arrays, data-pack object reads, typed object and array getters, object and array mutation, deep array copy, array iteration, emptiness and value-type predicates.
- ZIP procedures for extracting archives and adding files to an existing or new archive.
- URL download procedure with a blocking download to a target file.
- Collection procedures for lists and maps, including typed getters, iteration, index lookup, mutation, sorting helpers and map key iteration.

### Changes
- The custom loot condition index is one-based, matching the documented `index - 1` lookup algorithm.
- The custom loot reader caches parsed files until the server resource manager is replaced by a data-pack reload.
- Collection block identifiers, variable types and toolbox categories use the `fmpro_` prefix to avoid collisions with the official File Manager and Collection plugins.

### Fixes
Fixed 6 bug(s).
- Map insertion converted MCItem values incorrectly.
- Folder iteration exposed no visible current-file block.
- Appending to a ZIP archive could produce an invalid central directory.
- Data-pack paths were rejected unless they used one specific form.
- Client-side custom loot calls parsed files instead of returning an empty result.
- JSON array and object clear operations failed on generators whose map views are immutable.
