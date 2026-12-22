private static String fmproLootCachePath;
private static com.google.gson.JsonObject fmproLootCacheJson;

private static void fmproLootWarn(String message) {
	System.err.println("[File Manager Pro] " + message);
}

private static com.google.gson.JsonObject fmproLootLoad(String path) {
	if (!java.util.Objects.equals(path, fmproLootCachePath)) {
		fmproLootCacheJson = fmproReadDatapackJson(path);
		fmproLootCachePath = path;
	}
	return fmproLootCacheJson;
}

private static com.google.gson.JsonObject fmproLootCacheRoot(com.google.gson.JsonObject cache,
		${package}.util.MCBlockState block, String expectedType) {
	if (cache == null) {
		fmproLootWarn("Loot cache is null");
		return null;
	}
	if (!cache.has("__fmpro_type") || !cache.get("__fmpro_type").isJsonPrimitive()
			|| !cache.get("__fmpro_type").getAsString().equals(expectedType)) {
		fmproLootWarn("Loot cache was not loaded for type: " + expectedType);
		return null;
	}
	if (!cache.has("entries") || !cache.get("entries").isJsonObject()) {
		fmproLootWarn("Loot cache has no entries; run the loader block first");
		return null;
	}
	if (block == null) {
		fmproLootWarn("Loot cache block is null");
		return null;
	}
	String actualBlock = String.valueOf(net.minecraft.block.Block.blockRegistry.getNameForObject(block.getBlock()));
	com.google.gson.JsonObject root = cache.getAsJsonObject("entries").getAsJsonObject(expectedType + "|" + actualBlock);
	if (root == null) {
		fmproLootWarn("No cached loot for block " + actualBlock + " and type " + expectedType);
		return null;
	}
	if (!root.has("target_block") || !root.get("target_block").isJsonPrimitive()
			|| !root.get("target_block").getAsString().equals(actualBlock)) {
		fmproLootWarn("Cached loot target_block does not match: " + actualBlock);
		return null;
	}
	if (!root.has("conditions") || !root.get("conditions").isJsonArray()) {
		fmproLootWarn("Cached loot has no conditions array: " + actualBlock);
		return null;
	}
	return root;
}

private static void fmproLootCacheLoad(com.google.gson.JsonObject cache, String folder, String type, boolean force) {
	if (cache == null) {
		fmproLootWarn("Loot cache is null");
		return;
	}
	String clean = folder == null ? "" : folder.replace('\\', '/').trim();
	while (clean.startsWith("/")) clean = clean.substring(1);
	while (clean.endsWith("/")) clean = clean.substring(0, clean.length() - 1);
	if (clean.isEmpty() || type == null || type.trim().isEmpty()) {
		fmproLootWarn("Loot cache folder and type are required");
		return;
	}
	type = type.trim();
	String namespace = "minecraft";
	String path = clean;
	boolean fromData = clean.startsWith("data/");
	if (fromData) clean = clean.substring(5);
	path = clean;
	int colon = clean.indexOf(':');
	if (colon >= 0) {
		namespace = clean.substring(0, colon);
		path = clean.substring(colon + 1);
	} else if (fromData) {
		int slash = clean.indexOf('/');
		if (slash > 0) {
			namespace = clean.substring(0, slash);
			path = clean.substring(slash + 1);
		}
	}
	while (path.startsWith("/")) path = path.substring(1);
	while (path.endsWith("/")) path = path.substring(0, path.length() - 1);
	if (namespace.isEmpty() || path.isEmpty()) {
		fmproLootWarn("Loot cache folder path is invalid: " + folder);
		return;
	}
	String folderKey = namespace + ":" + path;
	String loadedType = cache.has("__fmpro_type") && cache.get("__fmpro_type").isJsonPrimitive()
			? cache.get("__fmpro_type").getAsString() : null;
	String loadedFolder = cache.has("__fmpro_folder") && cache.get("__fmpro_folder").isJsonPrimitive()
			? cache.get("__fmpro_folder").getAsString() : null;
	if (!force && cache.has("entries") && loadedType != null && loadedFolder != null) {
		if (loadedType.equals(type) && loadedFolder.equals(folderKey)) return;
		fmproLootWarn("Loot cache already contains " + loadedFolder + " (" + loadedType
				+ "); call the loader with force=true to replace it");
		return;
	}
	try {
		java.util.Map<String, byte[]> found = fmproReadDatapackFolder(namespace, path);
		com.google.gson.JsonObject entries = new com.google.gson.JsonObject();
		for (java.util.Map.Entry<String, byte[]> entry : found.entrySet()) {
			String location = entry.getKey();
			try {
				com.google.gson.JsonElement parsed = new com.google.gson.Gson().fromJson(
						new java.io.InputStreamReader(new java.io.ByteArrayInputStream(entry.getValue()),
								java.nio.charset.StandardCharsets.UTF_8), com.google.gson.JsonElement.class);
				if (parsed == null || !parsed.isJsonObject()) {
					fmproLootWarn("Skipping malformed loot file: " + location);
					continue;
				}
				com.google.gson.JsonObject root = parsed.getAsJsonObject();
				if (!root.has("type") || !root.get("type").isJsonPrimitive()
						|| !root.get("type").getAsString().equals(type)) continue;
				if (!root.has("target_block") || !root.get("target_block").isJsonPrimitive()) {
					fmproLootWarn("Skipping loot file without target_block: " + location);
					continue;
				}
				String entryKey = type + "|" + root.get("target_block").getAsString();
				if (entries.has(entryKey)) {
					fmproLootWarn("Duplicate cached loot target_block " + root.get("target_block").getAsString()
							+ " in " + location);
					continue;
				}
				entries.add(entryKey, root);
			} catch (Exception e) {
				fmproLootWarn("Failed to read cached loot file " + location + ": " + e.getMessage());
			}
		}
		if (entries.entrySet().isEmpty()) {
			fmproLootWarn("No loot files found in " + folderKey + " for type " + type);
			if (!force) return;
		}
		cache.addProperty("__fmpro_version", 1);
		cache.addProperty("__fmpro_folder", folderKey);
		cache.addProperty("__fmpro_type", type);
		cache.add("entries", entries);
	} catch (Exception e) {
		fmproLootWarn("Failed to load loot cache from " + folderKey + ": " + e.getMessage());
	}
}

private static com.google.gson.JsonObject fmproLootRoot(${package}.util.MCBlockState block,
		String expectedType, String path) {
	if (block == null) {
		fmproLootWarn("Loot block is null: " + path);
		return null;
	}
	com.google.gson.JsonObject root = fmproLootLoad(path);
	if (root == null || !root.has("type") || !root.get("type").isJsonPrimitive()
			|| !root.get("type").getAsString().equals(expectedType)) {
		fmproLootWarn("Loot file type does not match: " + path);
		return null;
	}
	if (!root.has("target_block") || !root.get("target_block").isJsonPrimitive()) {
		fmproLootWarn("Loot file has no target_block: " + path);
		return null;
	}
	String actualBlock = String.valueOf(net.minecraft.block.Block.blockRegistry.getNameForObject(block.getBlock()));
	if (!root.get("target_block").getAsString().equals(actualBlock)) {
		fmproLootWarn("Loot file target_block does not match: " + path + " (" + actualBlock + ")");
		return null;
	}
	if (!root.has("conditions") || !root.get("conditions").isJsonArray()) {
		fmproLootWarn("Loot file has no conditions array: " + path);
		return null;
	}
	return root;
}

private static boolean fmproLootCompare(double actual, String op, double expected) {
	if (op == null) return false;
	switch (op) {
		case "==" : return actual == expected;
		case "!=" : return actual != expected;
		case ">" : return actual > expected;
		case "<" : return actual < expected;
		case ">=" : return actual >= expected;
		case "<=" : return actual <= expected;
		default : return false;
	}
}

private static boolean fmproLootCompareText(String actual, String op, String expected) {
	if (op == null) return false;
	switch (op) {
		case "==" : return actual.equals(expected);
		case "!=" : return !actual.equals(expected);
		default : return false;
	}
}

private static boolean fmproLootServerReady(net.minecraft.entity.Entity entity) {
	return entity != null && entity.worldObj instanceof net.minecraft.world.WorldServer;
}

private static net.minecraft.enchantment.Enchantment fmproLootVanillaEnchantment(String path) {
	int id;
	if ("protection".equals(path)) id = 0;
	else if ("fire_protection".equals(path)) id = 1;
	else if ("feather_falling".equals(path)) id = 2;
	else if ("blast_protection".equals(path)) id = 3;
	else if ("projectile_protection".equals(path)) id = 4;
	else if ("respiration".equals(path)) id = 5;
	else if ("aqua_affinity".equals(path)) id = 6;
	else if ("thorns".equals(path)) id = 7;
	else if ("sharpness".equals(path)) id = 16;
	else if ("smite".equals(path)) id = 17;
	else if ("bane_of_arthropods".equals(path)) id = 18;
	else if ("knockback".equals(path)) id = 19;
	else if ("fire_aspect".equals(path)) id = 20;
	else if ("looting".equals(path)) id = 21;
	else if ("efficiency".equals(path)) id = 32;
	else if ("silk_touch".equals(path)) id = 33;
	else if ("unbreaking".equals(path)) id = 34;
	else if ("fortune".equals(path)) id = 35;
	else if ("power".equals(path)) id = 48;
	else if ("punch".equals(path)) id = 49;
	else if ("flame".equals(path)) id = 50;
	else if ("infinity".equals(path)) id = 51;
	else if ("luck_of_the_sea".equals(path)) id = 61;
	else if ("lure".equals(path)) id = 62;
	else return null;
	net.minecraft.enchantment.Enchantment[] list = net.minecraft.enchantment.Enchantment.enchantmentsList;
	return id >= 0 && id < list.length ? list[id] : null;
}

private static net.minecraft.enchantment.Enchantment fmproLootEnchantment(String id) {
	if (id == null) return null;
	String value = id.trim();
	if (value.isEmpty()) return null;
	int colon = value.indexOf(':');
	String namespace = colon >= 0 ? value.substring(0, colon) : "minecraft";
	String path = colon >= 0 ? value.substring(colon + 1) : value;
	if (path.isEmpty()) return null;
	if ("minecraft".equals(namespace)) {
		net.minecraft.enchantment.Enchantment vanilla = fmproLootVanillaEnchantment(path);
		if (vanilla != null) return vanilla;
	}
	for (net.minecraft.enchantment.Enchantment enchantment : net.minecraft.enchantment.Enchantment.enchantmentsList) {
		if (enchantment == null) continue;
		String name = enchantment.getName();
		if (name == null) continue;
		if (name.equalsIgnoreCase(value) || name.equalsIgnoreCase("enchantment." + path)
				|| name.equalsIgnoreCase("enchantment." + namespace + "." + path)) return enchantment;
	}
	return null;
}

private static int fmproLootEnchant(net.minecraft.item.ItemStack stack, String id) {
	if (stack == null || stack.getItem() == null || stack.stackSize <= 0 || id == null) return 0;
	net.minecraft.enchantment.Enchantment enchantment = fmproLootEnchantment(id);
	return enchantment == null ? 0 : net.minecraft.enchantment.EnchantmentHelper.getEnchantmentLevel(enchantment.effectId, stack);
}

private static String fmproLootHandId(net.minecraft.entity.Entity entity, boolean mainHand) {
	if (!mainHand) return "minecraft:air";
	if (!(entity instanceof net.minecraft.entity.EntityLivingBase)) return "minecraft:air";
	net.minecraft.entity.EntityLivingBase living = (net.minecraft.entity.EntityLivingBase) entity;
	net.minecraft.item.ItemStack stack = living.getHeldItem();
	if (stack == null || stack.getItem() == null || stack.stackSize <= 0) return "minecraft:air";
	String key = net.minecraft.item.Item.itemRegistry.getNameForObject(stack.getItem());
	return key == null ? "minecraft:air" : key;
}

private static net.minecraft.potion.Potion fmproLootPotion(String id) {
	if (id == null) return null;
	String value = id.trim();
	if (value.isEmpty()) return null;
	int colon = value.indexOf(':');
	String namespace = colon >= 0 ? value.substring(0, colon) : "minecraft";
	String path = colon >= 0 ? value.substring(colon + 1) : value;
	if (path.isEmpty()) return null;
	String alias = null;
	if ("minecraft".equals(namespace)) {
		if ("speed".equals(path)) alias = "potion.moveSpeed";
		else if ("slowness".equals(path)) alias = "potion.moveSlowdown";
		else if ("haste".equals(path)) alias = "potion.digSpeed";
		else if ("mining_fatigue".equals(path)) alias = "potion.digSlowDown";
		else if ("strength".equals(path)) alias = "potion.damageBoost";
		else if ("instant_health".equals(path)) alias = "potion.heal";
		else if ("instant_damage".equals(path)) alias = "potion.harm";
		else if ("jump_boost".equals(path)) alias = "potion.jump";
		else if ("nausea".equals(path)) alias = "potion.confusion";
		else if ("regeneration".equals(path)) alias = "potion.regeneration";
		else if ("resistance".equals(path)) alias = "potion.resistance";
		else if ("fire_resistance".equals(path)) alias = "potion.fireResistance";
		else if ("water_breathing".equals(path)) alias = "potion.waterBreathing";
		else if ("invisibility".equals(path)) alias = "potion.invisibility";
		else if ("blindness".equals(path)) alias = "potion.blindness";
		else if ("night_vision".equals(path)) alias = "potion.nightVision";
		else if ("hunger".equals(path)) alias = "potion.hunger";
		else if ("weakness".equals(path)) alias = "potion.weakness";
		else if ("poison".equals(path)) alias = "potion.poison";
		else if ("wither".equals(path)) alias = "potion.wither";
		else if ("health_boost".equals(path)) alias = "potion.healthBoost";
		else if ("absorption".equals(path)) alias = "potion.absorption";
		else if ("saturation".equals(path)) alias = "potion.saturation";
	}
	for (net.minecraft.potion.Potion potion : net.minecraft.potion.Potion.potionTypes) {
		if (potion == null) continue;
		String name = potion.getName();
		if (name == null) continue;
		if (name.equalsIgnoreCase(value) || name.equalsIgnoreCase("potion." + path)
				|| name.equalsIgnoreCase("potion." + namespace + "." + path)) return potion;
		if (alias != null && name.equalsIgnoreCase(alias)) return potion;
	}
	return null;
}

private static double fmproLootEffect(net.minecraft.entity.Entity entity, String id, boolean amplifier) {
	if (!(entity instanceof net.minecraft.entity.EntityLivingBase) || id == null) return amplifier ? -1 : 0;
	net.minecraft.entity.EntityLivingBase living = (net.minecraft.entity.EntityLivingBase) entity;
	net.minecraft.potion.Potion effect = fmproLootPotion(id);
	if (effect == null) return amplifier ? -1 : 0;
	if (!living.isPotionActive(effect)) return amplifier ? -1 : 0;
	return amplifier ? living.getActivePotionEffect(effect).getAmplifier() : living.getActivePotionEffect(effect).getDuration();
}

private static boolean fmproLootPredicate(com.google.gson.JsonObject condition, net.minecraft.entity.Entity entity) {
	if (condition == null || !condition.has("predicate") || !condition.get("predicate").isJsonObject()) return false;
	com.google.gson.JsonObject predicate = condition.getAsJsonObject("predicate");
	boolean and = !predicate.has("logic") || "AND".equalsIgnoreCase(predicate.get("logic").getAsString());
	java.util.List<Boolean> checks = new java.util.ArrayList<>();
	net.minecraft.entity.EntityLivingBase living = entity instanceof net.minecraft.entity.EntityLivingBase
			? (net.minecraft.entity.EntityLivingBase) entity : null;
	if (predicate.has("enchantment_level")) {
		com.google.gson.JsonObject check = predicate.getAsJsonObject("enchantment_level");
		String enchant = check.has("enchant") ? check.get("enchant").getAsString() : "";
		int level = living == null ? 0 : fmproLootEnchant(living.getHeldItem(), enchant);
		checks.add(fmproLootCompare(level, check.has("op") ? check.get("op").getAsString() : "==",
				check.has("value") ? check.get("value").getAsDouble() : 0));
	}
	if (predicate.has("potion_effect_remaining")) {
		com.google.gson.JsonObject check = predicate.getAsJsonObject("potion_effect_remaining");
		String effect = check.has("effect") ? check.get("effect").getAsString() : "";
		double value = fmproLootEffect(entity, effect, false);
		checks.add(fmproLootCompare(value, check.has("op") ? check.get("op").getAsString() : "==",
				check.has("value") ? check.get("value").getAsDouble() : 0));
	}
	if (predicate.has("potion_effect_amplifier")) {
		com.google.gson.JsonObject check = predicate.getAsJsonObject("potion_effect_amplifier");
		String effect = check.has("effect") ? check.get("effect").getAsString() : "";
		double value = fmproLootEffect(entity, effect, true);
		checks.add(fmproLootCompare(value, check.has("op") ? check.get("op").getAsString() : "==",
				check.has("value") ? check.get("value").getAsDouble() : 0));
	}
	if (predicate.has("mainhand_item")) {
		com.google.gson.JsonObject check = predicate.getAsJsonObject("mainhand_item");
		checks.add(fmproLootCompareText(fmproLootHandId(entity, true),
				check.has("op") ? check.get("op").getAsString() : "==",
				check.has("value") ? check.get("value").getAsString() : "minecraft:air"));
	}
	if (predicate.has("offhand_item")) {
		com.google.gson.JsonObject check = predicate.getAsJsonObject("offhand_item");
		checks.add(fmproLootCompareText(fmproLootHandId(entity, false),
				check.has("op") ? check.get("op").getAsString() : "==",
				check.has("value") ? check.get("value").getAsString() : "minecraft:air"));
	}
	if (checks.isEmpty()) return true;
	boolean result = and;
	for (boolean check : checks) result = and ? result && check : result || check;
	return result;
}

private static double fmproLootValue(com.google.gson.JsonElement element, net.minecraft.entity.Entity entity) {
	if (element == null || element.isJsonNull()) return 0;
	if (element.isJsonPrimitive() && element.getAsJsonPrimitive().isNumber()) return element.getAsDouble();
	if (element.isJsonObject()) {
		com.google.gson.JsonObject value = element.getAsJsonObject();
		if (value.has("type") && "enchant_level".equals(value.get("type").getAsString())) {
			String enchant = value.has("enchant") ? value.get("enchant").getAsString() : "";
			boolean offhand = value.has("hand") && "offhand".equalsIgnoreCase(value.get("hand").getAsString());
			if (!(entity instanceof net.minecraft.entity.EntityLivingBase)) return 0;
			net.minecraft.entity.EntityLivingBase living = (net.minecraft.entity.EntityLivingBase) entity;
			return fmproLootEnchant(offhand ? null : living.getHeldItem(), enchant);
		}
	}
	return 0;
}

private static void fmproLootApplyNbt(net.minecraft.item.ItemStack stack, com.google.gson.JsonObject nbt) {
	if (nbt == null || nbt.entrySet().isEmpty()) return;
	net.minecraft.nbt.NBTBase tag = fmproLootTag(nbt);
	if (tag instanceof net.minecraft.nbt.NBTTagCompound) stack.setTagCompound((net.minecraft.nbt.NBTTagCompound) tag);
}

private static net.minecraft.nbt.NBTBase fmproLootTag(com.google.gson.JsonElement element) {
	if (element == null || element.isJsonNull()) return null;
	if (element.isJsonObject()) {
		net.minecraft.nbt.NBTTagCompound tag = new net.minecraft.nbt.NBTTagCompound();
		for (java.util.Map.Entry<String, com.google.gson.JsonElement> entry : element.getAsJsonObject().entrySet()) {
			net.minecraft.nbt.NBTBase child = fmproLootTag(entry.getValue());
			if (child != null) tag.setTag(entry.getKey(), child);
		}
		return tag;
	}
	if (element.isJsonArray()) {
		net.minecraft.nbt.NBTTagList tag = new net.minecraft.nbt.NBTTagList();
		for (com.google.gson.JsonElement child : element.getAsJsonArray()) {
			net.minecraft.nbt.NBTBase value = fmproLootTag(child);
			if (value != null) tag.appendTag(value);
		}
		return tag;
	}
	com.google.gson.JsonPrimitive primitive = element.getAsJsonPrimitive();
	if (primitive.isBoolean()) return new net.minecraft.nbt.NBTTagByte((byte) (primitive.getAsBoolean() ? 1 : 0));
	if (primitive.isNumber()) {
		String raw = primitive.getAsString();
		if (raw.contains(".") || raw.contains("e") || raw.contains("E"))
			return new net.minecraft.nbt.NBTTagDouble(primitive.getAsDouble());
		return new net.minecraft.nbt.NBTTagInt(primitive.getAsInt());
	}
	return new net.minecraft.nbt.NBTTagString(primitive.getAsString());
}

private static net.minecraft.item.ItemStack fmproLootDrop(com.google.gson.JsonObject condition,
		net.minecraft.entity.Entity entity) {
	if (condition == null || !condition.has("drop") || !condition.get("drop").isJsonObject()) return null;
	com.google.gson.JsonObject drop = condition.getAsJsonObject("drop");
	if (!drop.has("id") || !drop.get("id").isJsonPrimitive()) {
		fmproLootWarn("Loot drop has no id");
		return null;
	}
	int count = 1;
	if (drop.has("count") && drop.get("count").isJsonPrimitive()) {
		try {
			count = drop.get("count").getAsInt();
		} catch (RuntimeException ignored) {
			count = 1;
		}
	}
	if (drop.has("modifiers") && drop.get("modifiers").isJsonArray()) {
		for (com.google.gson.JsonElement modifier : drop.getAsJsonArray("modifiers")) {
			if (!modifier.isJsonObject()) continue;
			com.google.gson.JsonObject value = modifier.getAsJsonObject();
			String mode = value.has("mode") ? value.get("mode").getAsString() : "add";
			String function = value.has("function") ? value.get("function").getAsString() : "uniform";
			double amount;
			if ("looting".equalsIgnoreCase(function)) {
				String enchant = value.has("enchant") ? value.get("enchant").getAsString() : "";
				boolean includeOffhand = value.has("include_offhand") && value.get("include_offhand").getAsBoolean();
				int level = 0;
				if (entity instanceof net.minecraft.entity.EntityLivingBase) {
					net.minecraft.entity.EntityLivingBase living = (net.minecraft.entity.EntityLivingBase) entity;
					level = fmproLootEnchant(living.getHeldItem(), enchant);
				}
				amount = level <= 0 ? 0 : java.util.concurrent.ThreadLocalRandom.current().nextInt(level + 1);
			} else {
				double min = fmproLootValue(value.get("min"), entity);
				double max = fmproLootValue(value.get("max"), entity);
				amount = max < min ? 0 : min + java.util.concurrent.ThreadLocalRandom.current().nextDouble() * (max - min);
			}
			if ("set".equalsIgnoreCase(mode)) count = (int) amount;
			else count += (int) amount;
		}
	}
	count = Math.max(0, count);
	if (count == 0) return null;
	net.minecraft.item.Item item = fmproLootItem(drop.get("id").getAsString());
	if (item == null || item == net.minecraft.item.Item.getItemById(0)) {
		fmproLootWarn("Unknown loot item: " + drop.get("id").getAsString());
		return null;
	}
	net.minecraft.item.ItemStack stack = new net.minecraft.item.ItemStack(item);
	stack.stackSize = count;
	if (drop.has("nbt") && drop.get("nbt").isJsonObject()) fmproLootApplyNbt(stack, drop.getAsJsonObject("nbt"));
	return stack;
}

private static net.minecraft.item.Item fmproLootItem(String id) {
	if (id == null) return null;
	String value = id.trim();
	if (value.isEmpty()) return null;
	if (value.indexOf(':') < 0) value = "minecraft:" + value;
	Object found;
	try {
		found = net.minecraft.item.Item.itemRegistry.getObject(value);
	} catch (RuntimeException e) {
		return null;
	}
	return found instanceof net.minecraft.item.Item ? (net.minecraft.item.Item) found : null;
}

private static int fmproLootStackCount(net.minecraft.item.ItemStack stack) {
	return stack == null ? 0 : stack.stackSize;
}

private static net.minecraft.item.ItemStack fmproLootItemFromRoot(com.google.gson.JsonObject root,
		net.minecraft.entity.Entity entity, int index, String label) {
	if (root == null) return null;
	if (!root.has("conditions") || !root.get("conditions").isJsonArray()) {
		fmproLootWarn("Loot file has no conditions array: " + label);
		return null;
	}
	com.google.gson.JsonArray conditions = root.getAsJsonArray("conditions");
	int realIndex = index - 1;
	if (realIndex < 0 || realIndex >= conditions.size()) {
		fmproLootWarn("Loot condition index out of range: " + index + " in " + label);
		return null;
	}
	if (!conditions.get(realIndex).isJsonObject()) {
		fmproLootWarn("Loot condition is not an object: " + index + " in " + label);
		return null;
	}
	com.google.gson.JsonObject condition = conditions.get(realIndex).getAsJsonObject();
	return fmproLootPredicate(condition, entity) ? fmproLootDrop(condition, entity) : null;
}

private static net.minecraft.item.ItemStack fmproLootItem(${package}.util.MCBlockState block,
		net.minecraft.entity.Entity entity, String type, String path, int index) {
	if (!fmproLootServerReady(entity)) return null;
	try {
		return fmproLootItemFromRoot(fmproLootRoot(block, type, path), entity, index, path);
	} catch (Exception e) {
		fmproLootWarn("Failed to read custom loot: " + path + " (" + e.getMessage() + ")");
		return null;
	}
}

private static net.minecraft.item.ItemStack fmproLootItemFirstFromRoot(com.google.gson.JsonObject root,
		net.minecraft.entity.Entity entity, String label) {
	if (root == null) return null;
	if (!root.has("conditions") || !root.get("conditions").isJsonArray()) {
		fmproLootWarn("Loot file has no conditions array: " + label);
		return null;
	}
	for (com.google.gson.JsonElement element : root.getAsJsonArray("conditions")) {
		if (!element.isJsonObject()) continue;
		com.google.gson.JsonObject condition = element.getAsJsonObject();
		if (fmproLootPredicate(condition, entity)) return fmproLootDrop(condition, entity);
	}
	return null;
}

private static net.minecraft.item.ItemStack fmproLootItemFirst(${package}.util.MCBlockState block,
		net.minecraft.entity.Entity entity, String type, String path) {
	if (!fmproLootServerReady(entity)) return null;
	try {
		return fmproLootItemFirstFromRoot(fmproLootRoot(block, type, path), entity, path);
	} catch (Exception e) {
		fmproLootWarn("Failed to read custom loot by first match: " + path + " (" + e.getMessage() + ")");
		return null;
	}
}

private static double fmproLootCountFromRoot(com.google.gson.JsonObject root,
		net.minecraft.entity.Entity entity, String label) {
	if (root == null) return 0;
	if (!root.has("conditions") || !root.get("conditions").isJsonArray()) {
		fmproLootWarn("Loot file has no conditions array: " + label);
		return 0;
	}
	for (com.google.gson.JsonElement element : root.getAsJsonArray("conditions")) {
		if (!element.isJsonObject()) continue;
		com.google.gson.JsonObject condition = element.getAsJsonObject();
		if (fmproLootPredicate(condition, entity))
			return fmproLootStackCount(fmproLootDrop(condition, entity));
	}
	return 0;
}

private static double fmproLootCount(${package}.util.MCBlockState block,
		net.minecraft.entity.Entity entity, String type, String path) {
	if (!fmproLootServerReady(entity)) return 0;
	try {
		return fmproLootCountFromRoot(fmproLootRoot(block, type, path), entity, path);
	} catch (Exception e) {
		fmproLootWarn("Failed to count custom loot conditions: " + path + " (" + e.getMessage() + ")");
		return 0;
	}
}

private static net.minecraft.item.ItemStack fmproLootItemByIdFromRoot(com.google.gson.JsonObject root,
		net.minecraft.entity.Entity entity, String conditionId, String label) {
	if (root == null) return null;
	if (!root.has("conditions") || !root.get("conditions").isJsonArray()) {
		fmproLootWarn("Loot file has no conditions array: " + label);
		return null;
	}
	for (com.google.gson.JsonElement element : root.getAsJsonArray("conditions")) {
		if (!element.isJsonObject()) continue;
		com.google.gson.JsonObject condition = element.getAsJsonObject();
		if (condition.has("condition_id") && condition.get("condition_id").isJsonPrimitive()
				&& condition.get("condition_id").getAsString().equals(conditionId)) {
			return fmproLootPredicate(condition, entity) ? fmproLootDrop(condition, entity) : null;
		}
	}
	fmproLootWarn("Loot condition ID not found: " + conditionId + " in " + label);
	return null;
}

private static net.minecraft.item.ItemStack fmproLootItemById(${package}.util.MCBlockState block,
		net.minecraft.entity.Entity entity, String type, String path, String conditionId) {
	if (!fmproLootServerReady(entity)) return null;
	try {
		return fmproLootItemByIdFromRoot(fmproLootRoot(block, type, path), entity, conditionId, path);
	} catch (Exception e) {
		fmproLootWarn("Failed to read custom loot by ID: " + path + " (" + e.getMessage() + ")");
		return null;
	}
}

private static net.minecraft.item.ItemStack fmproLootItemCached(com.google.gson.JsonObject cache,
		${package}.util.MCBlockState block, net.minecraft.entity.Entity entity,
		String type, int index) {
	if (!fmproLootServerReady(entity)) return null;
	try {
		return fmproLootItemFromRoot(fmproLootCacheRoot(cache, block, type), entity, index, "cache:" + type);
	} catch (Exception e) {
		fmproLootWarn("Failed to read cached custom loot: " + type + " (" + e.getMessage() + ")");
		return null;
	}
}

private static double fmproLootCountCached(com.google.gson.JsonObject cache,
		${package}.util.MCBlockState block, net.minecraft.entity.Entity entity, String type) {
	if (!fmproLootServerReady(entity)) return 0;
	try {
		return fmproLootCountFromRoot(fmproLootCacheRoot(cache, block, type), entity, "cache:" + type);
	} catch (Exception e) {
		fmproLootWarn("Failed to count cached custom loot: " + type + " (" + e.getMessage() + ")");
		return 0;
	}
}

private static net.minecraft.item.ItemStack fmproLootItemByIdCached(com.google.gson.JsonObject cache,
		${package}.util.MCBlockState block, net.minecraft.entity.Entity entity,
		String type, String conditionId) {
	if (!fmproLootServerReady(entity)) return null;
	try {
		return fmproLootItemByIdFromRoot(fmproLootCacheRoot(cache, block, type), entity, conditionId, "cache:" + type);
	} catch (Exception e) {
		fmproLootWarn("Failed to read cached custom loot by ID: " + type + " (" + e.getMessage() + ")");
		return null;
	}
}

private static net.minecraft.item.ItemStack fmproLootItemFirstCached(com.google.gson.JsonObject cache,
		${package}.util.MCBlockState block, net.minecraft.entity.Entity entity,
		String type) {
	if (!fmproLootServerReady(entity)) return null;
	try {
		return fmproLootItemFirstFromRoot(fmproLootCacheRoot(cache, block, type), entity, "cache:" + type);
	} catch (Exception e) {
		fmproLootWarn("Failed to read cached custom loot by first match: " + type + " (" + e.getMessage() + ")");
		return null;
	}
}
