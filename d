plugins {
    id 'fabric-loom' version "${loom_version}"
    id 'maven-publish'
}

version = project.mod_version
group = project.maven_group

base { archivesName = project.archives_base_name }

repositories {}

dependencies {
    minecraft "com.mojang:minecraft:${project.minecraft_version}"
    mappings "net.fabricmc:yarn:${project.yarn_mappings}:v2"
    modImplementation "net.fabricmc:fabric-loader:${project.loader_version}"
    modImplementation "net.fabricmc.fabric-api:fabric-api:${project.fabric_api_version}"
}

processResources {
    inputs.property "version", project.version
    filesMatching("fabric.mod.json") { expand "version": inputs.properties.version }
}

tasks.withType(JavaCompile).configureEach {
    it.options.release = 21
}

java {
    withSourcesJar()
    sourceCompatibility = JavaVersion.VERSION_21
    targetCompatibility = JavaVersion.VERSION_21
}

package de.doenermod;

import net.fabricmc.api.ModInitializer;
import net.fabricmc.fabric.api.itemgroup.v1.ItemGroupEvents;
import net.minecraft.component.type.ConsumableComponent;
import net.minecraft.component.type.ConsumableComponents;
import net.minecraft.component.type.FoodComponent;
import net.minecraft.entity.effect.StatusEffectInstance;
import net.minecraft.entity.effect.StatusEffects;
import net.minecraft.item.Item;
import net.minecraft.item.Items;
import net.minecraft.item.ItemGroups;
import net.minecraft.item.consume.ApplyEffectsConsumeEffect;
import net.minecraft.registry.Registries;
import net.minecraft.registry.Registry;
import net.minecraft.registry.RegistryKey;
import net.minecraft.registry.RegistryKeys;
import net.minecraft.util.Identifier;

import java.util.List;
import java.util.function.Function;

public class DoenerMod implements ModInitializer {
    public static final String MOD_ID = "doenermod";

    // Döner: Geschwindigkeit II + Stärke I (30 Sek.)
    public static final Item DOENER = food("doener", 10, 0.9f,
            new StatusEffectInstance(StatusEffects.SPEED, 600, 1),
            new StatusEffectInstance(StatusEffects.STRENGTH, 600, 0));

    // Dürüm: Resistenz I + Regeneration I (20 Sek.)
    public static final Item DUERUEM = food("dueruem", 9, 0.8f,
            new StatusEffectInstance(StatusEffects.RESISTANCE, 400, 0),
            new StatusEffectInstance(StatusEffects.REGENERATION, 400, 0));

    // Pommes: Eile II + Geschwindigkeit I (45 Sek.)
    public static final Item POMMES = food("pommes", 6, 0.6f,
            new StatusEffectInstance(StatusEffects.HASTE, 900, 1),
            new StatusEffectInstance(StatusEffects.SPEED, 900, 0));

    // Falafel: Sprungkraft II + Langsames Fallen (20 Sek.)
    public static final Item FALAFEL = food("falafel", 5, 0.6f,
            new StatusEffectInstance(StatusEffects.JUMP_BOOST, 400, 1),
            new StatusEffectInstance(StatusEffects.SLOW_FALLING, 400, 0));

    // Baklava: Absorption II (2 Min.) + Glück I (3 Min.)
    public static final Item BAKLAVA = food("baklava", 4, 0.5f,
            new StatusEffectInstance(StatusEffects.ABSORPTION, 2400, 1),
            new StatusEffectInstance(StatusEffects.LUCK, 3600, 0));

    private static Item food(String name, int nutrition, float saturation, StatusEffectInstance... effects) {
        RegistryKey<Item> key = RegistryKey.of(RegistryKeys.ITEM, Identifier.of(MOD_ID, name));

        FoodComponent foodComponent = new FoodComponent.Builder()
                .nutrition(nutrition)
                .saturationModifier(saturation)
                .alwaysEdible() // auch mit vollem Hunger essbar, damit die Effekte immer nutzbar sind
                .build();

        ConsumableComponent consumable = ConsumableComponents.food()
                .consumeEffect(new ApplyEffectsConsumeEffect(List.of(effects), 1.0f))
                .build();

        Item.Settings settings = new Item.Settings()
                .registryKey(key)
                .food(foodComponent, consumable);

        return Registry.register(Registries.ITEM, key, new Item(settings));
    }

    // Cola: Eile II + Geschwindigkeit I (1 Min.) - Zuckerschock!
    public static final Item COLA = drink("cola",
            new StatusEffectInstance(StatusEffects.HASTE, 1200, 1),
            new StatusEffectInstance(StatusEffects.SPEED, 1200, 0));

    // Sprite: Nachtsicht (2 Min.) + Sprungkraft I (1 Min.) + 10 % Chance auf 1 Diamant!
    public static final Item SPRITE = drink("sprite", SpriteItem::new,
            new StatusEffectInstance(StatusEffects.NIGHT_VISION, 2400, 0),
            new StatusEffectInstance(StatusEffects.JUMP_BOOST, 1200, 0));

    // Fanta: Feuerresistenz (2 Min.) + Regeneration I (10 Sek.)
    public static final Item FANTA = drink("fanta",
            new StatusEffectInstance(StatusEffects.FIRE_RESISTANCE, 2400, 0),
            new StatusEffectInstance(StatusEffects.REGENERATION, 200, 0));

    private static Item drink(String name, StatusEffectInstance... effects) {
        return drink(name, Item::new, effects);
    }

    private static Item drink(String name, Function<Item.Settings, Item> factory, StatusEffectInstance... effects) {
        RegistryKey<Item> key = RegistryKey.of(RegistryKeys.ITEM, Identifier.of(MOD_ID, name));

        FoodComponent foodComponent = new FoodComponent.Builder()
                .nutrition(2)
                .saturationModifier(0.2f)
                .alwaysEdible()
                .build();

        ConsumableComponent consumable = ConsumableComponents.drink()
                .consumeEffect(new ApplyEffectsConsumeEffect(List.of(effects), 1.0f))
                .build();

        Item.Settings settings = new Item.Settings()
                .registryKey(key)
                .maxCount(16)
                .food(foodComponent, consumable)
                .useRemainder(Items.GLASS_BOTTLE); // leere Flasche bleibt übrig

        return Registry.register(Registries.ITEM, key, factory.apply(settings));
    }

    @Override
    public void onInitialize() {
        ItemGroupEvents.modifyEntriesEvent(ItemGroups.FOOD_AND_DRINK).register(entries -> {
            entries.add(DOENER);
            entries.add(DUERUEM);
            entries.add(POMMES);
            entries.add(FALAFEL);
            entries.add(BAKLAVA);
            entries.add(COLA);
            entries.add(SPRITE);
            entries.add(FANTA);
        });
    }
}

package de.doenermod;

import net.minecraft.entity.LivingEntity;
import net.minecraft.entity.player.PlayerEntity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.item.Items;
import net.minecraft.server.world.ServerWorld;
import net.minecraft.world.World;

public class SpriteItem extends Item {
    private static final float DIAMOND_CHANCE = 0.10f; // 10 %

    public SpriteItem(Settings settings) {
        super(settings);
    }

    @Override
    public ItemStack finishUsing(ItemStack stack, World world, LivingEntity user) {
        ItemStack result = super.finishUsing(stack, world, user);

        // Nach dem Trinken gibt es mit 10 % Chance einen Diamanten (nur auf dem Server)
        if (world instanceof ServerWorld && user instanceof PlayerEntity player
                && world.getRandom().nextFloat() < DIAMOND_CHANCE) {
            ItemStack diamond = new ItemStack(Items.DIAMOND);
            if (!player.getInventory().insertStack(diamond)) {
                player.dropItem(diamond, false); // Inventar voll -> vor die Füße fallen lassen
            }
        }
        return result;
    }
}

{
  "schemaVersion": 1,
  "id": "doenermod",
  "version": "${version}",
  "name": "Döner Mod",
  "description": "Neues Essen wie Döner, Dürüm, Pommes, Falafel und Baklava – mit besonderen Effekten!",
  "authors": ["Du"],
  "license": "MIT",
  "icon": "assets/doenermod/icon.png",
  "environment": "*",
  "entrypoints": { "main": ["de.doenermod.DoenerMod"] },
  "depends": {
    "fabricloader": ">=0.18.0",
    "minecraft": "~1.21.11",
    "java": ">=21",
    "fabric-api": "*"
  }
}

{ "model": { "type": "minecraft:model", "model": "doenermod:item/dueruem" } }

{ "model": { "type": "minecraft:model", "model": "doenermod:item/pommes" } }

{ "model": { "type": "minecraft:model", "model": "doenermod:item/doener" } }

{ "model": { "type": "minecraft:model", "model": "doenermod:item/falafel" } }

{ "model": { "type": "minecraft:model", "model": "doenermod:item/sprite" } }
{ "model": { "type": "minecraft:model", "model": "doenermod:item/cola" } }
{ "model": { "type": "minecraft:model", "model": "doenermod:item/fanta" } }
{ "model": { "type": "minecraft:model", "model": "doenermod:item/baklava" } }

{ "parent": "minecraft:item/generated", "textures": { "layer0": "doenermod:item/dueruem" } }

{ "parent": "minecraft:item/generated", "textures": { "layer0": "doenermod:item/pommes" } }

{ "parent": "minecraft:item/generated", "textures": { "layer0": "doenermod:item/doener" } }

{ "parent": "minecraft:item/generated", "textures": { "layer0": "doenermod:item/falafel" } }

{ "parent": "minecraft:item/generated", "textures": { "layer0": "doenermod:item/sprite" } }
{ "parent": "minecraft:item/generated", "textures": { "layer0": "doenermod:item/cola" } }
{ "parent": "minecraft:item/generated", "textures": { "layer0": "doenermod:item/fanta" } }
{ "parent": "minecraft:item/generated", "textures": { "layer0": "doenermod:item/baklava" } }

{
  "item.doenermod.doener": "Doner Kebab",
  "item.doenermod.dueruem": "Durum Wrap",
  "item.doenermod.pommes": "French Fries",
  "item.doenermod.falafel": "Falafel",
  "item.doenermod.baklava": "Baklava",
  "item.doenermod.cola": "Cola",
  "item.doenermod.sprite": "Sprite",
  "item.doenermod.fanta": "Fanta"
}
{
  "item.doenermod.doener": "Döner",
  "item.doenermod.dueruem": "Dürüm",
  "item.doenermod.pommes": "Pommes",
  "item.doenermod.falafel": "Falafel",
  "item.doenermod.baklava": "Baklava",
  "item.doenermod.cola": "Cola",
  "item.doenermod.sprite": "Sprite",
  "item.doenermod.fanta": "Fanta"
}
{ "type": "minecraft:crafting_shapeless", "category": "misc",
  "ingredients": ["minecraft:bread","minecraft:cooked_mutton","minecraft:carrot"],
  "result": { "id": "doenermod:dueruem", "count": 1 } }

{ "type": "minecraft:crafting_shapeless", "category": "misc",
  "ingredients": ["minecraft:baked_potato","minecraft:baked_potato","minecraft:sugar"],
  "result": { "id": "doenermod:pommes", "count": 2 } }

{ "type": "minecraft:crafting_shapeless", "category": "misc",
  "ingredients": ["minecraft:bread","minecraft:cooked_beef","minecraft:carrot","minecraft:beetroot"],
  "result": { "id": "doenermod:doener", "count": 1 } }

{ "type": "minecraft:crafting_shapeless", "category": "misc",
  "ingredients": ["minecraft:wheat_seeds","minecraft:wheat_seeds","minecraft:beetroot"],
  "result": { "id": "doenermod:falafel", "count": 2 } }

{
  "type": "minecraft:crafting_shapeless",
  "category": "misc",
  "ingredients": [
    "minecraft:glass_bottle",
    "minecraft:sugar",
    "minecraft:sugar",
    "minecraft:green_dye"
  ],
  "result": {
    "id": "doenermod:sprite",
    "count": 1
  }
}
{
  "type": "minecraft:crafting_shapeless",
  "category": "misc",
  "ingredients": [
    "minecraft:glass_bottle",
    "minecraft:sugar",
    "minecraft:sugar",
    "minecraft:cocoa_beans"
  ],
  "result": {
    "id": "doenermod:cola",
    "count": 1
  }
}
{
  "type": "minecraft:crafting_shapeless",
  "category": "misc",
  "ingredients": [
    "minecraft:glass_bottle",
    "minecraft:sugar",
    "minecraft:sugar",
    "minecraft:orange_dye"
  ],
  "result": {
    "id": "doenermod:fanta",
    "count": 1
  }
}
{ "type": "minecraft:crafting_shapeless", "category": "misc",
  "ingredients": ["minecraft:wheat","minecraft:honey_bottle","minecraft:sugar"],
  "result": { "id": "doenermod:baklava", "count": 2 } }

# Döner Mod (Fabric 1.21.11)
Build: `gradle wrapper` (einmalig, Gradle 9.x, Java 21), dann `./gradlew build` -> build/libs/doenermod-1.0.0.jar
Falls Versionen nicht passen: auf https://fabricmc.net/develop die aktuellen Werte für gradle.properties kopieren.

org.gradle.jvmargs=-Xmx2G
minecraft_version=1.21.11
yarn_mappings=1.21.11+build.3
loader_version=0.18.1
loom_version=1.14-SNAPSHOT
mod_version=1.0.0
maven_group=de.doenermod
archives_base_name=doenermod
fabric_api_version=0.139.4+1.21.11

pluginManagement {
    repositories {
        maven { url = 'https://maven.fabricmc.net/' }
        mavenCentral()
        gradlePluginPortal()
    }
}
