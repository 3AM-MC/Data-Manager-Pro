/*
 * File Manager Pro - block loot table check.
 * Included by fmpro_is_block_loot_empty.java.ftl after fmpro_helpers.java.ftl.
 */

private static boolean fmproBlockLootEntryHasItems(com.google.gson.JsonElement entry) {
	if (entry == null || !entry.isJsonObject()) return false;
	com.google.gson.JsonObject object = entry.getAsJsonObject();
	if (!object.has("type") || !object.get("type").isJsonPrimitive()) return false;
	String type = object.get("type").getAsString();
	int colon = type.indexOf(':');
	if (colon >= 0) type = type.substring(colon + 1);
	if ("empty".equals(type)) return false;
	if ("alternatives".equals(type) || "group".equals(type) || "sequence".equals(type) || "composite".equals(type)) {
		if (!object.has("children") || !object.get("children").isJsonArray()) return false;
		for (com.google.gson.JsonElement child : object.getAsJsonArray("children")) {
			if (fmproBlockLootEntryHasItems(child)) return true;
		}
		return false;
	}
	return true;
}

private static boolean fmproBlockLootJsonHasItems(com.google.gson.JsonObject root) {
	if (root == null || !root.has("pools") || !root.get("pools").isJsonArray()) return false;
	for (com.google.gson.JsonElement pool : root.getAsJsonArray("pools")) {
		if (!pool.isJsonObject()) continue;
		com.google.gson.JsonObject poolObject = pool.getAsJsonObject();
		if (!poolObject.has("entries") || !poolObject.get("entries").isJsonArray()) continue;
		for (com.google.gson.JsonElement entry : poolObject.getAsJsonArray("entries")) {
			if (fmproBlockLootEntryHasItems(entry)) return true;
		}
	}
	return false;
}

private static boolean fmproBlockLootMissing(Throwable error) {
	Throwable current = error;
	while (current != null) {
		if (current instanceof java.io.FileNotFoundException) return true;
		if (current instanceof IllegalArgumentException && current.getMessage() != null && current.getMessage().startsWith("Datapack file not found:")) return true;
		current = current.getCause();
	}
	return false;
}

private static boolean fmproBlockLootEmpty(net.minecraft.world.level.block.state.BlockState block) {
	if (block == null) return true;
	java.util.Optional<net.minecraft.resources.ResourceKey<net.minecraft.world.level.storage.loot.LootTable>> table = block.getBlock().getLootTable();
	if (table == null || table.isEmpty()) return true;
	net.minecraft.resources.ResourceLocation id = table.get().location();
	if (id == null || "minecraft:empty".equals(id.toString())) return true;
	com.google.gson.JsonObject root;
	try {
		root = fmproReadDatapackJson(id.getNamespace() + ":loot_table/" + id.getPath() + ".json");
	} catch (RuntimeException e) {
		if (fmproBlockLootMissing(e)) return true;
		throw e;
	}
	return !fmproBlockLootJsonHasItems(root);
}
