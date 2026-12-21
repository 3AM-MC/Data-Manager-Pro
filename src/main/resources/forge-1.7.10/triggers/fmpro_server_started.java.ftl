<#include "procedures.java.ftl">
public class ${name}Procedure {
	public static void register() {
	}

	public static void serverStarted(cpw.mods.fml.common.event.FMLServerStartedEvent event) {
		execute();
	}
