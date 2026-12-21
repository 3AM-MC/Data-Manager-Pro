<#-- @formatter:off -->
<#--
  Forge 1.7.10 base mod class.

  This file is regenerated on each build. Every initializer is guarded by the
  element types it serves, so workspaces that do not use a type stay unchanged.
-->
package ${package};

import cpw.mods.fml.common.Mod;
import cpw.mods.fml.common.event.FMLPreInitializationEvent;
import cpw.mods.fml.common.event.FMLInitializationEvent;

@Mod(modid = "${modid}", name = "${JavaConventions.escapeStringForJava(settings.getModName())}", version = "${JavaConventions.escapeStringForJava(settings.getVersion())}")
public class ${JavaModName} {

    public static final String MODID = "${modid}";
    public static final String NAME = "${JavaConventions.escapeStringForJava(settings.getModName())}";
    public static final String VERSION = "${JavaConventions.escapeStringForJava(settings.getVersion())}";

    <#-- FML creates this instance before preInit; GUI registration and the
         block GUI hooks reach it through ${JavaModName}.instance, so the field
         must exist for every workspace (GUI support classes are always emitted). -->
    @Mod.Instance(MODID)
    public static ${JavaModName} instance;

    <#function renderTypeId(b)>
        <#if b.renderType??>
            <#return b.renderType()>
        </#if>
        <#return 0>
    </#function>
    <#assign hasCustomModelBlocks = false>
    <#list (types.blocks![]) as block>
        <#if renderTypeId(block) == 2><#assign hasCustomModelBlocks = true></#if>
    </#list>
    @Mod.EventHandler
    public void preInit(FMLPreInitializationEvent event) {
        <#if (types.tabs![])?has_content>
        ${package}.init.${JavaModName}Tabs.load();
        </#if>
        <#if (types.fluids![])?has_content>
        ${package}.init.${JavaModName}Fluids.init();
        </#if>
        <#if (types.items![])?has_content>
        ${package}.init.${JavaModName}Items.init();
        </#if>
        <#if (types.blocks![])?has_content>
        ${package}.init.${JavaModName}Blocks.init();
        </#if>
        <#if hasCustomModelBlocks>
        if (cpw.mods.fml.common.FMLCommonHandler.instance().getSide().isClient()) {
            ${package}.client.CustomModelRenderer.register();
        }
        </#if>
        <#if (types.guis![])?has_content>
        ${package}.init.${JavaModName}GUIs.init();
        </#if>
        <#if (types.plants![])?has_content>
        ${package}.init.${JavaModName}Plants.init();
        </#if>
        <#if (types.tools![])?has_content>
        ${package}.init.${JavaModName}Tools.init();
        </#if>
        <#if (types.armors![])?has_content>
        ${package}.init.${JavaModName}Armors.init();
        </#if>
        <#if (types.enchantments![])?has_content>
        ${package}.init.${JavaModName}Enchantments.init();
        </#if>
        <#if (types.potioneffects![])?has_content>
        ${package}.init.${JavaModName}PotionEffects.init();
        </#if>
        <#if (types.potions![])?has_content>
        ${package}.init.${JavaModName}Potions.init();
        </#if>
        <#if (types.itemextensions![])?has_content>
        ${package}.init.${JavaModName}ItemExtensions.load();
        </#if>
        <#if (types.itemextensions![])?has_content>
        ${package}.init.${JavaModName}Fuels.init();
        </#if>
        <#if (types.villagerprofessions![])?has_content>
        ${package}.init.${JavaModName}VillagerProfessions.load();
        </#if>
        <#if (types.villagertrades![])?has_content>
        ${package}.init.${JavaModName}VillagerTrades.load();
        </#if>
        <#if (types.achievements![])?has_content>
        ${package}.init.${JavaModName}Achievements.load();
        </#if>
        <#if (types.keybinds![])?has_content>
        ${package}.init.${JavaModName}KeyMappings.init();
        </#if>
        <#if (types.overlays![])?has_content>
        ${package}.init.${JavaModName}Overlays.init();
        </#if>
        <#if (types.particles![])?has_content>
        ${package}.init.${JavaModName}Particles.init();
        </#if>
        <#if (types.gamerules![])?has_content>
        ${package}.init.${JavaModName}GameRules.init();
        </#if>
        <#if (types.biomes![])?has_content>
        ${package}.init.${JavaModName}Biomes.init();
        </#if>
        <#if (types.dimensions![])?has_content>
        ${package}.init.${JavaModName}Dimensions.init();
        </#if>
        ${package}.init.${JavaModName}OreDictionary.init();
        <#if (types.recipes![])?has_content>
        ${package}.init.${JavaModName}Recipes.init();
        </#if>
        <#if (types.procedures![])?has_content>
        ${package}.init.${JavaModName}Procedures.register();
        ${package}.init.${JavaModName}ServerWork.register();
        </#if>
        <#if (types.structures![])?has_content || (types.features![])?has_content>
        ${package}.init.${JavaModName}WorldGen.register();
        </#if>
        ${package}.init.${JavaModName}LootTables.load();
        <#if (types.commands![])?has_content>
        ${package}.init.${JavaModName}Commands.load();
        </#if>
        <#if (types.codes![])?has_content>
        ${package}.init.${JavaModName}CustomCode.load();
        </#if>
        <#if (types.livingentities![])?has_content || (types.projectiles![])?has_content || (types.specialentities![])?has_content || (types.attributes![])?has_content>
        ${package}.init.${JavaModName}Entities.init();
        </#if>
    }

    <#assign hasModLoad = false>
    <#assign hasModClientLoad = false>
    <#list types.procedures![] as procedure>
        <#if procedure.procedurexml?contains('<field name="trigger">mod_load</field>')><#assign hasModLoad = true></#if>
        <#if procedure.procedurexml?contains('<field name="trigger">mod_clientload</field>')><#assign hasModClientLoad = true></#if>
    </#list>
    <#if hasModLoad || hasModClientLoad>
    @Mod.EventHandler
    public void init(FMLInitializationEvent event) {
        <#list types.procedures![] as procedure>
        <#if procedure.procedurexml?contains('<field name="trigger">mod_load</field>')>
        ${package}.procedures.${procedure.getModElement().getName()}Procedure.init(event);
        </#if>
        </#list>
        <#list types.procedures![] as procedure>
        <#if procedure.procedurexml?contains('<field name="trigger">mod_clientload</field>')>
        ${package}.procedures.${procedure.getModElement().getName()}Procedure.init(event);
        </#if>
        </#list>
    }
    </#if>

    <#assign hasServerStarting = (types.commands![])?has_content>
    <#list types.procedures![] as procedure>
        <#if procedure.procedurexml?contains('<field name="trigger">mod_serverload</field>')><#assign hasServerStarting = true></#if>
    </#list>
    <#if hasServerStarting>
    @Mod.EventHandler
    public void serverStarting(cpw.mods.fml.common.event.FMLServerStartingEvent event) {
        <#if (types.commands![])?has_content>
        ${package}.init.${JavaModName}Commands.registerServerCommands(event);
        </#if>
        <#list types.procedures![] as procedure>
        <#if procedure.procedurexml?contains('<field name="trigger">mod_serverload</field>')>
        ${package}.procedures.${procedure.getModElement().getName()}Procedure.serverStarting(event);
        </#if>
        </#list>
    }
    </#if>

    <#assign hasFmproServerStarted = false>
    <#list types.procedures![] as procedure>
        <#if procedure.procedurexml?contains('<field name="trigger">fmpro_server_started</field>')><#assign hasFmproServerStarted = true></#if>
    </#list>
    <#if hasFmproServerStarted>
    @Mod.EventHandler
    public void serverStarted(cpw.mods.fml.common.event.FMLServerStartedEvent event) {
        <#list types.procedures![] as procedure>
        <#if procedure.procedurexml?contains('<field name="trigger">fmpro_server_started</field>')>
        ${package}.procedures.${procedure.getModElement().getName()}Procedure.serverStarted(event);
        </#if>
        </#list>
    }
    </#if>
}
<#-- @formatter:on -->
