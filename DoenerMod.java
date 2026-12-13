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
