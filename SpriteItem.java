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
