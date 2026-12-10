# Changelog

## 2026.3-4.0.29.4126-beta

### Changes
- Upgrading an older Fabric 1.20.1 workspace now refreshes its Gradle files and wrapper through the workspace-base migration.
- Mirror repositories are added before Loom's project repositories instead of using settings-only dependency resolution.

### Fixes
Fixed 3 bug(s).
- Existing workspaces could fail with `Could not find loom:mappings:layered+hash.2198` because Loom's project-local mappings repositories were hidden by `PREFER_SETTINGS`.
- Converted workspaces could keep the template value `actualmodid=potatoesAreBetterThanEggs`; the workspace template now renders the real mod id.
- Older workspaces could keep the pre-migration `settings.gradle` and `build.gradle` because the workspace-base version was unchanged.

## 2026.3-4.0.28.4098-beta

### New Content
- Generated Fabric workspaces use automatic Maven source switching: `auto` probes the official hosts and falls back to reachable regional mirrors, while `official`, `cn`, and `ru` remain explicit options.
- Workspace Gradle wrappers use Gradle 9.9.3 with longer network timeouts and retries.

### Changes
- The plugin supports the MCreator 2026.3 release line.
- Fabric workspaces default to `net.fabricmc.fabric-loom-remap` 1.17.21; Loom 1.19.7 can be selected with `-PloomVersion=1.19.7` and requires an online first build.
- Mirror selection caches the last profile for 30 minutes, logs one profile line, and falls back to the official hosts on failure.
- Mirror overrides are passed as Gradle properties; generated `gradle.properties` no longer contains mirror or probe-timeout keys.

## 2026.3-4.0.24.68-beta

### New Content
- Generated Fabric workspaces default to `mcreator.mavenMirror=auto`: the official Maven hosts are probed first, and regional mirrors are used only when the official hosts are unreachable.
- `mcreator.mavenMirror=china` and `mcreator.mavenMirror=russia` remain available as explicit overrides.

### Changes
- Workspace `settings.gradle` probes with bounded per-request timeouts and daemon threads, so an unreachable host cannot hang Gradle configuration.
- Workspace `build.gradle` places selected mirrors before Loom's official repositories.

## 2026.3-4.0.23.66-beta

### New Content
- Generated Fabric workspaces can opt into regional Maven mirrors with `mcreator.mavenMirror=china` or `mcreator.mavenMirror=russia`.
- The China profile adds Aliyun public and Gradle plugin mirrors, Tencent, Huawei, BMCLAPI, and Iced Loom.
- The Russia profile adds GitVerse Maven Central, BMCLAPI, Aliyun public and Gradle plugin mirrors, and Iced Loom.

### Changes
- Workspace `settings.gradle` applies the selected mirrors to `pluginManagement` before the official Fabric and Gradle Plugin Portal repositories.
- Workspace `build.gradle` applies the selected mirrors as project dependency fallbacks after Loom's official repositories.

## 2026.3-4.0.22.65-beta

### Changes
- The plugin targets MCreator 2026.3.48716.
- Generated workspaces use Gradle 9.9.2.
- Fabric API is `0.92.12+1.20.1`.

### Fixes
Fixed 3 bug(s).
- The plugin loader rejected the 2026.3 release build because `supportedversions` contained only the EAP build and a placeholder.
- Generated workspaces used Gradle 9.8.0 while the data standard requires 9.9.2.
- Generated code omitted Java imports and did not compile.

## 2026.3-4.0.21.61-beta

### Fixes
Fixed 1 bug(s).
- Generated workspaces referenced a local Gradle distribution path and could not resolve Gradle on another machine.

## 2026.3-4.0.20.59-beta

### Fixes
Fixed 1 bug(s).
- Stone, iron, diamond, and netherite tools reported the wood harvest level, so higher-tier correct-tool checks failed.

## 2026.3-4.0.19.57-beta

### New Content
- Multipart block states emit per-state `when` and `apply` entries, support custom blockstate properties and per-state models, and emit state-specific bounding boxes when configured.
- Loot table elements can use `lootTableToModify`; Fabric `LootTableEvents.REPLACE` merges the element's table into the target table through `LootTableHelper`.
- Raytrace procedure blocks support `ClipContext.Block.FALLDAMAGE_RESETTING`, `ClipContext.Fluid.WATER`, and the `entity_lookpos` template.
- `world_data_get_emitted_strong_redstone_power` supports direction and face input through `Level#getDirectSignal`.
- Armor with `maxDamage == 0` overrides `canBeDepleted()` and is unbreakable.

## 2026.3-4.0.18.55-beta

### New Content
- Enchantment `minecraft:armor_effectiveness` applies through a `LivingEntity#getArmorValue` mixin with slot filtering from the enchantment's supported slots.
- Enchantment effects cover armor effectiveness, mob and block experience, damage, knockback, attributes, prevention curses, and level-based linear, clamped, fraction, and squared values.

### Changes
- Armor effectiveness no longer counts as protection points.

## 2026.3-4.0.17.53-beta

### Fixes
Fixed 1 bug(s).
- Enchantment attribute modifiers appeared and applied on equipment slots that the enchantment did not support.

## 2026.3-4.0.16.51-beta

### Fixes
Fixed 2 bug(s).
- Enchantment attribute effect JSON was malformed, so attribute modifiers were never created.
- Enchantment effect JSON parse failures were silent.

## 2026.3-4.0.15.48-beta

### Fixes
Fixed 2 bug(s).
- Enchantments always used `BREAKABLE` instead of their supported-item category, so anvil and table applicability was wrong.
- `canEnchant` ignored the supported-item tag.

## 2026.3-4.0.14.46-beta

### New Content
- Full 2026.3 enchantment effect JSON generation for 1.20.1, including effect components, value effects, level-based values, lookups, and attribute effects.
- Runtime `EnchantmentEffects` engine with damage, knockback, armor effectiveness, item attributes, mob and block experience, and prevention curse hooks.
- `EnchantmentHelper` and `ItemStack` attribute mixins.

### Changes
- Enchantment classes embed their generated effect JSON and register it with the runtime engine.
- The 1.20.1 attribute effect template maps datalist keys to the 1.20.1 attribute registry IDs.

## 2026.3-4.0.13.43-beta

### New Content
- `entity_change_equipment` trigger through Fabric `ServerEntityEvents.EQUIPMENT_CHANGE`.
- Item and recipe remainder support through a `CraftingRemainders` registry and an `Item` mixin.

### Changes
- Item and tool constructors register their remainder at runtime.
- `Item#getCraftingRemainingItem` and `hasCraftingRemainingItem` are provided by the remainder mixin.

## 2026.3-4.0.12.41-beta

### Fixes
Fixed 1 bug(s).
- `bucket_filled` failed on server paths that replaced the hand before the bucket item's `use` returned.

### Changes
- The filled result stack is passed directly as the `itemstack` dependency.

## 2026.3-4.0.11.39-beta

### Fixes
Fixed 1 bug(s).
- `bucket_filled` read the hand state at RETURN and could miss or misreport the filled bucket.

### Changes
- The bucket mixin targets only the bucket item classes; the `ServerPlayerGameMode` bucket mixin and its redirect were removed.

## 2026.3-4.0.10.37-beta

### Fixes
Fixed 1 bug(s).
- `bucket_filled` depended on the player's hand state at RETURN and could supply the empty bucket instead of the filled bucket.

### Changes
- `bucket_filled` redirects the `ItemStack.use` call inside `ServerPlayerGameMode#useItem` and fires only for a successful empty-bucket fill.
- `entity_switch_hand` uses the `PlayerActionMixin` RETURN injection.

## 2026.3-4.0.9.35-beta

### Fixes
Fixed 2 bug(s).
- `entity_switch_hand` did not fire when `handlePlayerAction` returned early for the swap action.
- `bucket_filled` used the hand state after vanilla applied the filled result and could report the wrong stack.

### Changes
- The player-action mixin injects at RETURN and checks the swap action before the early return.
- The bucket event-delay implementation was replaced with a server game-mode mixin.
- Trigger mixins now include Explosion, BucketFilled, FurnaceResultSlot, SwitchHand, and PlayerAction.

## 2026.3-4.0.8.33-beta

### Fixes
Fixed 2 bug(s).
- `entity_switch_hand` did not fire for the player hotkey path because the server handles that path in `ServerGamePacketListenerImpl#handlePlayerAction`.
- `bucket_filled` did not fire with the filled stack.

### Changes
- `entity_switch_hand` supports the generic `LivingEntity#swapHandItems` path for non-player entities and the player path through `PlayerActionMixin`.
- `bucket_filled` no longer fires for empty-bucket air use or for emptying an already filled bucket.
- The unused bucket mixin was removed; the trigger mixin set is Explosion, FurnaceResultSlot, SwitchHand, and PlayerAction.

## 2026.3-4.0.7.31-beta

### Fixes
Fixed 2 bug(s).
- `entity_switch_hand` supplied the post-swap off-hand item for both dependencies.
- `bucket_filled` fired on every bucket use and supplied the original empty bucket.

### Changes
- `bucket_filled`, `entity_switch_hand`, and `explosion_occurs` fire server-side only.

## 2026.3-4.0.6.29-beta

### New Content
- `bucket_filled` global trigger through Fabric `UseItemCallback`.
- `explosion_occurs` global trigger with an `Explosion` mixin.
- `item_smelted` global trigger with a `FurnaceResultSlot` mixin.
- `entity_switch_hand` global trigger with a `LivingEntity#setItemInHand` mixin.
- A generated trigger registry and three global trigger mixins.

### Changes
- The trigger mixins are listed in the generated `mixins.json` and use `require = 0`, so a missing target does not crash startup.

## 2026.3-4.0.5.26-beta

### New Content
- 2026.3 procedure blocks for entity attack cooldown and reset, forced player attack, line of sight, invulnerable time, movement state, item can-be-hurt, repair, empty, piglin currency, vector dot and cross, and strong redstone power.
- Custom attack AI task with speed, range, interval, and optional can-use and can-continue conditions.
- Block force-redstone-conduction, creative tab title hiding, and void dimension generation.
- Custom Java armor models with client model registration, per-piece texture selection, and a `HumanoidArmorLayer` mixin.

### Changes
- Raytrace water and fall-damage-resetting modes, vector cross product, and armor durability zero use the 1.20.1 APIs.

## 2026.3-4.0.4.24-beta

### Changes
- Fluid bucket items register in every creative tab configured on the fluid element, including custom tabs.

### Fixes
Fixed 1 bug(s).
- Fluid buckets were registered but not added to their configured creative tabs, so they were invisible in the creative inventory.

## 2026.3-4.0.3.21-beta

### Changes
- Custom fluid buckets use the Fabric `item/generated` model and fall back to the vanilla bucket texture when no bucket texture is provided.
- Advancement item predicates use the 1.20.1 array form.

### Fixes
Fixed 2 bug(s).
- Fluid bucket models used the Forge fluid-container model, so the bucket item had no valid Fabric model.
- Advancement item predicates emitted a string instead of an item array and were rejected by the 1.20.1 advancement loader.

## 2026.3-4.0.0.20-beta

### Changes
- Fence and wall block tags are generated as base templates, so adjacent blocks of the same custom fence or wall connect correctly.
- Generated mixin callbacks no longer print `[MixinProbe]` lines to the game console.

### Fixes
Fixed 7 bug(s).
- Block inventory procedure blocks referenced the removed `customBlockIndex` template variable and failed to generate.
- Bone meal methods used pre-1.20.1 parameter types, so blocks implementing `BonemealableBlock` did not compile.
- The potion registry helper returned `Item` instead of `Potion`.
- Villager trade generation used the 1.21.x nested `tradeEntries` model instead of the 1.20.1 flat `trades` model.
- The `actionresulttype` local variable type had no local scope definition.
- Custom fence and wall blocks were not added to the vanilla `fences` and `walls` tags.
- Generated mixin callbacks spammed the console with probe messages.

## 2026.3-4.0.0.3-beta

### New Content
- The plugin ships the `datapack-1.20.1` and `forge-1.20.1` base layers under `fabric-1.20.1-base/`, so MCreator 2026.3 does not need to bundle a 1.20.1 generator.

### Changes
- Plugin metadata targets MCreator 2026.3 EAP build 202600344621 and uses plugin weight 10.
- Element definitions declare their provided base types, and the mod entrypoint uses the 2026.3 `types.base_*` collections.

### Fixes
Fixed 2 bug(s).
- The 2026.2 plugin metadata was rejected by the 2026.3 plugin loader.
- Generated registries were empty because 2026.3 no longer provides base types from the element classes.

## 2026.2-3.0.4-beta

### New Content
- Mixin infrastructure: `mixins.json` is generated for every workspace, `fabric.mod.json` references it, and per-procedure mixin classes are emitted next to their procedure.
- Mixin-based implementations for player ticks, experience change, experience level change, entity healed, entity fall damage, entity jump, entity item pickup, entity experience drop, item crafted, entity tamed, entity attack target change, entity struck by lightning, item dropped, and item expired.
- Mixin-based implementations for bone meal use, farmland trample, crop growth attempt, sapling tree growth, item use start/stop/finish, item destroyed, equipment change, experience orb pickup, totem use, critical hit, hoe use, multi-place, command execution, advancement completion, and fishing catch.
- Server-side player drop reporting, guarded mixin injection points, and `require = 0` so a missing target logs a warning instead of aborting startup.

### Changes
- Equipment change supports `Mob`, `Player`, and `ArmorStand` entities.
- Low-level triggers wait for the player connection before running procedures.
- Item destruction covers environmental destruction and durability loss; equipment changes ignore identical re-syncs; critical hits are detected from the attack call.
- Bone meal use is reported only for targets that accept bone meal, and sapling growth is reported once when a tree is generated.

### Fixes
Fixed 3 bug(s).
- Mixin configuration was generated but not referenced from `fabric.mod.json` in workspaces without item elements, so mixin-based triggers stayed inert.
- The mixin package covered the whole mod package, causing `IllegalClassLoadError` for the mod entrypoint and generated classes.
- Trigger procedures emitted no code when bound to events not covered by Fabric API.

## 2026.2-3.0.3-beta

### New Content
- Fluid element support for Fabric 1.20.1: source and flowing fluids, liquid block, bucket item, fluid render handler, blockstate and model generation, and replaceable block tag.
- Procedure arguments are passed correctly when one procedure calls another, including custom dependency values declared on the callee.
- Generated procedures receive helper code requested by procedure blocks, such as the command-result collector.

### Fixes
Fixed 6 bug(s).
- Opening the creative inventory crashed on worlds that contain blocks without an item form.
- Procedures that declare custom dependencies such as `text`, `start`, `end`, or `delay` received missing arguments.
- Procedures that read entity attributes imported `java.util.jar.Attributes` instead of `net.minecraft.world.entity.ai.attributes.Attributes`.
- Generated item classes contained the invalid nested enum expression `UseAnim.USEANIM.SPEAR`.
- The block right-click trigger passed block positions where a block state was expected.
- Fluid elements aborted generation with a missing template exception and left their blocks and buckets unregistered.

## 2026.2-3.0.2-beta

### New Content
- Generated block-state utility layer (`@JavaModNameUtils`) resolves block properties from the `BlockState` instance itself.
- Block editor state properties are registered on the generated block class, including vanilla properties such as `lit` and custom properties such as `type`.

### Fixes
Fixed 4 bug(s).
- Client startup crashed when the dynamic lightLevel procedure accessed an uninitialized StateDefinition.
- Blocks with multiple blockstate variants had missing block models.
- The entity attacked trigger for Fabric had compilation errors and invalid cancellation logic.
- Blockstate properties declared in the block editor were not registered, leaving their models and collision shapes unreachable at runtime.

## 2026.2-3.0.1-beta

### Fixes
Fixed 5 bug(s).
- Block luminance used a lambda parameter name that did not match the dependency name used by MCreator procedure code.
- Variable storage used the removed `ServerLevelAccessor#level()` accessor, breaking `@JavaModNameVariables` generation.
- Creative tab constants were derived from the registry name while item, block, and tool templates referenced the mod element name.
- Enchantments referenced fields that no longer exist, aborting generation and leaving the `*Enchantment` classes missing.
- Items and tools emitted `getRecipeRemainder(ItemStack)`, which does not exist in Minecraft 1.20.1.
