# Fabric 1.20.1 Generator — MCreator 2026.3 迁移报告

- 目标 MCreator：正式版 2026.3.48716（构建号 `202600348716`）
- 当前版本：`2026.3-4.0.22.65-beta`
- 目标 Minecraft / Fabric：1.20.1 / Fabric Loader 0.20.1 / Fabric API `0.92.12+1.20.1`
- 构建工具链：插件工程 Java 25 / Gradle 9.9.2；输出模组 Java 17
- 源码目录：`plugin-branch-2026.3/`

## 2026.3 正式版对齐（2026.3-4.0.22.65-beta）

2026-11-30，插件从 2026.3 EAP 升级到正式版 2026.3.48716（构建号 `202600348716`）。

- **兼容性元数据**：`plugin.json` 的 `supportedversions` 为 `[202600348716, 2026003]`。前者匹配正式版精确构建，后者匹配 2026.3 主版本；旧 EAP 构建号与 `202600399999` 占位已移除。
- **API 差异**：EAP 与正式版的 1934 个 app class 文件哈希完全一致；core 插件的 3425 个文件中仅 `blockly/toolboxes/toolbox_procedure.xml` 的 `</block>b` 修正为 `</block>`。本插件未依赖该文件。
- **工具链**：插件工程及三套 workspacebase 的 Gradle wrapper 均为 9.9.2 公共地址；插件工程 Java 25，输出模组 Java 17。
- **构建**：`2026.3-4.0.22.65-beta`，产物 `generator-fabric-1.20.1.zip`，1,181,531 字节，SHA256 `0A46A4B3B8152BF57432855EA6123CCF9D8C062D5AA5B06DFAB6D8249460A64A`，已复制到 `apps/MCreator20263/plugins` 与 2026.3 QA 归档目录。
- **Smoke**：`GenHarness` 以 2026.3.48716 加载插件，输出 `plugins: 5`、`generators: 1`，`generateBase`、工具元素生成和最终 `generateBase` 均通过。
- **编译**：p9 工作区 17 个 Java 源文件，`javac --release 17` 0 错误，24 个 class。
- **新工作区 wrapper**：Gradle 9.9.2 公共 URL；wrapper JAR 49154 字节，SHA256 `621008AFC4F5D59357FCF06FFA644DD5AADE5E091BDC363742710445F73CDAF8`；新工作区扫描无本机绝对路径。
- **数据标准冲突**：`data_table-fabric1.20.1.md` 写 Fabric API `0.116.18+1.21.1`，该版本面向 Minecraft 1.21.1，无法在 1.20.1 工作区解析。插件继续使用 1.20.1 对应的 `0.92.12+1.20.1`，与 `fabric-api-1.20.1` 源码及 `fabric-example-mod-1.20.1` 一致。

## P0：2026.3 基线兼容

### 已完成

1. **内嵌基础层**
   - `src/main/resources/fabric-1.20.1-base/datapack/`：来自 2026.2 的 `datapack-1.20.1`。
   - `src/main/resources/fabric-1.20.1-base/forge/`：来自 2026.2 的 `forge-1.20.1`。
   - 两层的 `generator.yaml` 已删除；ZIP 中只保留主生成器的 `fabric-1.20.1/generator.yaml`。
   - 主 `generator.yaml` 改为：
     ```yaml
     import:
       - fabric-1.20.1-base/datapack
       - fabric-1.20.1-base/forge
     ```
   - 保留 forge base 的 `procedures` / `triggers` 继承，不采用 1.21.8 参考的 `exclude`，因为当前主生成器只覆盖了 451 个 procedure，forge base 仍有约 80 个可达 template。

2. **2026.3 基础类型模型**
   - 为 `block`、`plant`、`fluid`、`item`、`armor`、`tool`、`livingentity`、`feature`、`projectile` 增加 `base_types`。
   - `dimension` 暂不声明 block/item base type：当前 1.20.1 的 portal 字段仍被隐藏，避免生成不存在的 portal 类。
   - `itemextension` 继续使用自身的 `itemextensions.java.ftl`，不引入 `dispensebehavior` base type。
   - `mod.java.ftl` 的 `types["base:*"]??` 改为 `types.base_*?has_content`。

3. **插件元数据与构建**
   - `plugin.json`：`supportedversions: [202600348716, 2026003]`（正式版对齐后；P0 阶段曾为 `[202600344621, 202600399999]`）、`weight: 10`、当前版本 `2026.3-4.0.22.65-beta`。
   - `gradle.properties`：构建序号持久化；`tools/build-plugin.ps1` 在每次构建后递增（失败也递增）。
   - ZIP 固定为 `generator-fabric-1.20.1.zip`，不携带版本号。
   - `build.gradle` 将 `LICENSE` 打入 ZIP。
   - Gradle wrapper 使用标准公共发行地址；Gradle 缓存重定向到 `caches/gradle`。

4. **内嵌式检查**
   - ZIP 根：`plugin.json`、`LICENSE`、`fabric-1.20.1/`、`fabric-1.20.1-base/`。
   - 只有一个 `generator.yaml`。
   - 不包含旧的 `datapack-1.20.1/`、`forge-1.20.1/` 路径。

## P0 验证证据

- 构建：`tools/build-plugin.ps1` → `BUILD SUCCESSFUL`，产物 `build/generator-fabric-1.20.1.zip`。
- 2026.3 插件加载：`GenHarness` 输出 `[HARNESS] plugins: 15`，并成功加载 `generator-fabric-1.20.1`。
- 测试工作区（item + block）：
  - `[HARNESS] generateBase OK`
  - 两个元素均 `OK`
  - `javac`：7 个源文件，`exit=0`，7 个 class。
- `all` 工作区（item、block、livingentity、plant、tool、armor、recipe、procedure、tab、achievement、loottable、command、structure、painting、gamerule、potioneffect、particle、keybind、gui）：
  - `[HARNESS] final generateBase OK`
  - `javac`：36 个源文件，`exit=0`，46 个 class。
- Forge 污染审计：继承 265 文件，命中 19（全部白名单），`-FailOnHit` 通过。
- 生成的 `mod.java` 已正确调用 Blocks / Items / Entities / BlockEntities 的 `load()`，说明 `base_types` 迁移生效。

## P0 修复回归（2026.3-4.0.0.20-beta）

用户真机测试暴露了三个工作区问题，本轮修复并回归如下：

- **测试工作区（P0 回归）**：`StonecutterFunction` 的 `block_inv_clear_slot` 模板使用已移除的 `customBlockIndex`，导致整个 procedure 不生成，进而出现 3 处 `cannot find symbol`。模板改为 2026.3 的 `${cbi}`。
  - 由于完整工作区依赖 `forge-config-api-port` 的 `config` 元素/API，headless harness 的 `verifyPluginRequirements` 无法在隔离目录中满足该组合；用最小 `block_inv_clear_slot` fixture 验证：`generateElement OK`，`javac` 6 源文件 / 0 错误。
- **测试工作区**：自定义 fence/wall 未加入 `minecraft:fences` / `minecraft:walls` 标签，导致同方块不连接。改为在 `generator.yaml` 的 `base_templates` 生成 `data/minecraft/tags/blocks/fences.json` 与 `walls.json`。
  - 回归：两个标签均生成，并包含测试工作区的自定义 fence/wall。
- **测试工作区**：
  - `villagertrades.java.ftl` 使用 1.21.x 的 `trade.tradeEntries` 嵌套模型；1.20.1 模型是扁平的 `trade.trades`，已改写。
  - `actionresulttype` 变量类型缺少 `local` scope，导致 `procedure.java.ftl` 渲染失败；已补 `local` scope。
  - `BonemealableBlock` 方法使用旧类型 `BlockGetter`/`Random`，已改为 `LevelReader`/`RandomSource`。
  - 药水注册 helper 返回 `Item`，已改为 `Potion`。
  - 回归：`generateBase OK` + 全部元素生成成功；`javac` 458 源文件 / 0 错误 / 405 class。
- **MixinProbe**：`procedure_mixin.java.ftl` 中 30 处 `[MixinProbe]` 控制台输出已全部移除；生成的 mixin 中不再出现该字符串。

> **测试隔离教训**：插件安装目录中残留的旧 `generator-fabric-1.20.1.zip`（`.3`）会先于 `MCREATOR_PLUGINS_FOLDER` 被加载，导致 harness 实际测试旧插件。`tools/smoke-test.ps1` 已改为在隔离 smoke 测试目录中只放 `mcreator-core`、localization、themes、link、forge-config-api-port 和被测插件，避免旧插件或其他生成器（尤其是 1.21.x 的 `common.*.yaml`）污染测试。

## 2026.3-4.0.4.24-beta 追加修复

- **版本号规则**：上一轮交付的 `.21` 包按规范应为 `2026.3-4.0.3.21-beta`；本轮作为下一轮交付，使用 `2026.3-4.0.4.24-beta`。`tools/build-plugin.ps1 -NewDelivery` 会在新交付时把补丁号 +1，构建号继续递增。
- **自定义流体桶未出现在创造模式物品栏**：
  - 根因：bucket item 已经生成并注册，但 `fabric_fluidbucket.java.ftl` 没有把它加入流体配置的创造模式标签页；`tabMap` 的元素名匹配对 fluid bucket 也不可靠。
  - 修复：模板直接遍历 `data.creativeTabs`，对 `CUSTOM:` 标签页注册 `ItemGroupEvents.modifyEntriesEvent(${JavaModName}Tabs.TAB_...)`，对原版标签页注册对应的 `CreativeModeTabs` 项。
  - 回归：测试工作区生成自定义 Tab 物品并注册到对应 Tab；`javac` 10 源文件 / 0 错误 / 12 class。
- **P1 范围更新**：自定义 Java armor 模型纳入 P1。

## 2026.3-4.0.3.21-beta 追加修复

- **自定义流体桶**：
  - 根因：主生成器没有覆盖 `json/bucket.json.ftl`，1.20.1 的 fluid bucket 继续使用 Forge 的 `forge:fluid_container` / `forge:item/bucket_drip` 模型，Fabric 无法解析。
  - 修复：新增 Fabric 版 `templates/json/bucket.json.ftl`，使用 `item/generated`；有 `textureBucket` 时用指定纹理，留空时回退到 `minecraft:item/bucket`。
  - 回归：新建 2026.3 fluid fixture（`generateBucket=true`、`textureBucket` 为空）生成测试流体桶物品和合法 Fabric `item/generated` 模型。
- **Advancement item predicate**：
  - 根因：`jsontriggers/_mcitem.json.ftl` 输出 `"items": "id"`；1.20.1 需要 `"items": ["id"]`。
  - 修复：改为数组形式。
  - 回归：测试工作区的 advancement 已输出测试物品数组；`javac` 458 源文件 / 0 错误 / 405 class。
- **运行时日志评估**：
  - `Couldn't load tag ... deleted_mod_element`：工作区问题。工作区里仍有已删除元素的旧 tag 引用，需要清理对应 tag 或重新生成 tag。
  - `Ignoring unknown attribute 'forge:entity_gravity'` / `forge:step_height_addition`：生成代码中没有这些字符串；属于运行环境/其他 mod 的 Forge 属性注册，不是本生成器输出。
  - `Parsing error loading custom advancement ... Expected items to be a JsonArray`：生成器问题，已在 `.21` 修复。
  - 自定义 Java 模型头盔：**生成器能力缺口**，已在 P1（`2026.3-4.0.5.26-beta`）补上 client 模型注册、纹理选择和 `HumanoidArmorLayer` mixin；真机渲染仍需验证。
- **Forge Config API**：`config` 元素依赖外部 API；MCreator 要求用户在 Workspace Settings 的 External APIs 页面勾选 `forgeconfigapiport`，否则构建失败。这是插件/工作区的使用要求，不是生成器模板错误；已记录到 Known Limitations。

## P1 完成（2026.3-4.0.5.26-beta）

- **13 个 2026.3 procedure block**：`entity_attackcooldown`、`entity_attackcooldown_reset`、`entity_forceplayerattack`、`entity_has_line_of_sight`、`entity_invulnerabletime`、`entity_is_moving`、`entity_set_invulnerabletime`、`item_can_be_hurt_by`、`item_can_repair`、`item_is_empty`、`item_is_piglin_currency`、`vector_dot`、`world_data_get_emitted_strong_redstone_power`。
  - 1.20.1 API 适配：`item_can_be_hurt_by` 使用 `Item.canBeHurtBy`，`item_can_repair` 使用 `Item.isValidRepairItem`，Piglin 货币使用 `ItemTags.PIGLIN_LOVED`。
- **`vector_dual_ops`**：新增 `add` / `subtract` / `multiply` / `cross` 模板，覆盖 2026.3 的 cross product。
- **`attack_with_procedure` AI task**：新增 `aitasks/attack_with_procedure.java.ftl`；fixture 生成的实体 AI 代码可调用 procedure，`javac` 通过。
- **Block / Tab / Dimension**：
  - `forceRedstoneConductor` → `.isRedstoneConductor((bs, br, bp) -> true)`。
  - `hideTitle` → `FabricItemGroup.builder().hideTitle()`。
  - `Void gen` → `dimension_void.json.ftl` + `void_noise_router.json.ftl`。
- **Raytrace / armor durability**：1.20.1 `ClipContext.Block.FALLDAMAGE_RESETTING` 和 `ClipContext.Fluid.WATER` 已生成；`maxDamage=0` 时 `getDurabilityForType` 返回 0，物品不可损坏。
- **自定义 Java armor 模型**：
  - `armor_client.java.ftl` 生成每件 armor 的 `HumanoidModel` 注册；支持 helmet/body/leggings/boots 的自定义模型部件、`textures/entities/...` 自定义纹理，以及 `From armor` 回退。
  - `elementinits/armormodels.java.ftl` 生成 `ARMOR_MODELS` 映射；`client.java.ftl` 调用 clientLoad。
  - `armorlayermixin.java.ftl` 注入 `HumanoidArmorLayer#renderArmorPiece`（模型替换）和 `getArmorLocation`（纹理替换）；已用 `javap` 核对 1.20.1 目标签名。
- **验证**：
  - 测试工作区：18 个元素生成成功，`javac` 43 源文件 / 0 错误 / 42 class。
  - 测试工作区：469 源文件 / 0 错误 / 426 class；自定义盔甲模型已注册。
  - 审计：无未豁免 Forge API 残留。

## P2 完成（2026.3-4.0.12.41-beta）

- **`bucket_filled`**：
  - `BucketFilledMixin` 直接注入 `BucketItem#use` / `MilkBucketItem#use` 的 RETURN。
  - 触发条件只基于返回的 `InteractionResultHolder`：结果成功、结果栈非空、结果栈不是空桶。
  - 不再检查 `player.getItemInHand(hand)`；部分服务端路径会在 `BucketItem#use` 返回前替换手持槽，这个检查会导致漏触发。
  - `itemstack` 依赖是返回的结果栈（水/岩浆/奶桶）；空桶右键空气、已装满桶倒出流体不会触发；服务端触发。
- **`explosion_occurs`**：
  - `ExplosionMixin` 注入 `Explosion#explode` 的 HEAD，使用 `@Shadow` 读取 `level/x/y/z` 并触发；服务端触发。
- **`item_smelted`**：
  - `FurnaceResultSlotMixin` 注入 `FurnaceResultSlot#onTake` 的 RETURN，携带 `player` 与结果 `ItemStack`。
- **`entity_switch_hand`**：
  - 真机已确认通过。
  - 玩家路径由 `PlayerActionMixin` 注入 `ServerGamePacketListenerImpl#handlePlayerAction` 的 RETURN，读取交换后的主手/副手。
  - 非玩家实体由 `SwitchHandMixin` 注入 `LivingEntity#swapHandItems` 的 RETURN。
- **注册与生成**：
  - `modbase/triggersupport.java.ftl` 生成 `ITEM_SMELTED` / `BUCKET_FILLED` / `SWITCH_HAND` / `EXPLOSION` listener 列表和 fire 方法。
  - 五个 mixin（Explosion、BucketFilled、FurnaceResultSlot、SwitchHand、PlayerAction）加入 `mixins.json`，使用 `require = 0`。
- **验证**：
  - 测试工作区：4 个 trigger procedure、`Triggers`、5 个 mixin 生成成功。
  - `javac`：18 源文件 / 0 错误 / 19 class。
  - 生成物包含四个 trigger procedure 和五个 trigger mixin。
- **待真机确认**：
  - `bucket_filled` 的实际装填结果。

## P3 限定批次（2026.3-4.0.13.43-beta）

按用户要求，本轮只实现两个 P3 项，其他 P3 内容不开发。

- **`entity_change_equipment`**：
  - 使用 Fabric `ServerEntityEvents.EQUIPMENT_CHANGE`；该事件在 1.20.1 Fabric API 0.92.12 中可用。
  - 依赖映射：`entity` / `world` / `x` / `y` / `z` / `equipmentslot`（`slot.getFilterFlag()`）/ `olditemstack` / `newitemstack`。
  - 生成 procedure 构造器中注册事件；不新增 mixin。
- **物品/工具 craftRemainder**：
  - 新增 `CraftingRemainders` 注册表（`Map<Item, Item>`）和 `CraftingRemainderMixin`。
  - Mixin 桥接 1.20.1 的 `Item#getCraftingRemainingItem()` 与 `hasCraftingRemainingItem()`。
  - Item：`recipeRemainder` 非空时返回该物品；`stayInGridWhenCrafting` 且无 remainder 时返回自身。
  - Tool：`stayInGridWhenCrafting` 时返回自身。
  - 现有 1.20.1 Fabric 无 `ItemStack` 级 remainder 钩子；`damageOnCrafting` 的耐久扣减本轮不实现，物品仍留在合成格。
- **验证**：
  - 测试工作区：equipment procedure、带 `recipeRemainder` 的 item、带 `stayInGrid` 的 tool 生成成功。
  - `javac`：18 源文件 / 0 错误 / 23 class。
  - 生成 `CraftingRemainders`、`CraftingRemainderMixin`，item 注册 `Items.BUCKET`，tool 注册自身。
- **待真机确认**：
  - `entity_change_equipment` 的触发时机与依赖值。
  - 物品 `recipeRemainder` 与工具 `stayInGrid` 的合成结果。

## P4：2026.3 附魔效果引擎（2026.3-4.0.14.46-beta）

- **生成基础**：
  - 将 2026.3 的完整 `enchantmenteffects` JSON 模板引入 1.20.1 base datapack。
  - `Enchantment` 模板生成 `EFFECTS_JSON` 并注册到运行时引擎。
- **运行时引擎**：
  - `EnchantmentEffects` 解析 effect JSON。
  - 支持 `minecraft:damage`、`minecraft:knockback`、`minecraft:armor_effectiveness`、`minecraft:attributes`、`minecraft:mob_experience`、`minecraft:block_experience`、`minecraft:prevent_armor_change`、`minecraft:prevent_equipment_drop`。
  - 支持 `add` / `multiply` / `set` / `all_of`，以及 `linear` / `clamped` / `fraction` / `levels_squared` / `lookup`。
- **Mixin 桥接**：
  - `EnchantmentHelperMixin`：伤害、击退、护甲有效性、绑定诅咒、消失诅咒。
  - `ItemStackAttributeMixin`：把附魔属性效果加入物品属性。
  - 经验效果通过 `ServerLivingEntityEvents.AFTER_DEATH` 和 `PlayerBlockBreakEvents.AFTER` 发放。
- **1.20.1 属性映射**：
  - `ARMOR` → `minecraft:generic.armor`，`MAX_HEALTH` → `minecraft:generic.max_health` 等；特殊项 `SPAWN_REINFORCEMENTS_CHANCE` / `JUMP_STRENGTH` 单独映射。
- **验证**：
  - 测试工作区：带 damage/knockback/armor/attributes/curse 的 enchantment 生成成功。
  - effect JSON 已生成，属性为 `minecraft:generic.armor`。
  - `javac`：15 源文件 / 0 错误 / 20 class。
- **待真机确认**：
  - 伤害/击退/护甲减伤/属性/经验/诅咒的实际数值与触发。

## 修复：工作区 Gradle wrapper 可移植性（2026.3-4.0.21.61-beta）

- 根因：`workspacebase` 的 `gradle-wrapper.properties` 使用了本机绝对文件 URL。
  其他人创建/构建工作区时该文件不存在。
- 修复：三套 workspacebase（Fabric、datapack、forge）统一改为：
  `https://services.gradle.org/distributions/gradle-9.9.2-bin.zip`
  （正式版对齐后由 9.8.0 升到 9.9.2。）
- 验证：
  - 新生成工作区的 wrapper 只包含公共 URL；
  - 新工作区顶层 build/config 文件扫描无本机绝对路径；
  - 测试工作区 `javac` 17 源文件 / 24 class。

## 修复：工具挖掘等级（2026.3-4.0.20.59-beta）

- 根因：tool 模板的匿名 `Tier#getLevel()` 固定返回 `1`（木级），忽略了元素的 `blockDropsTier`。
- 修复：按 `blockDropsTier` 映射 Tier level：
  - WOOD/GOLD → 0
  - STONE → 1
  - IRON → 2
  - DIAMOND → 3
  - NETHERITE/其他 → 4
- 验证：测试工具（NETHERITE）生成的 `getLevel()` 为 `4`；测试工作区 `javac` 17 源文件 / 24 class。

## P5：剩余 2026.3 功能（2026.3-4.0.19.57-beta）

- **multipart block states**：
  - `block_states.json.ftl` 支持 `multipart` 输出；
  - 每个 defined state 生成 `when` + `apply`；
  - 支持自定义 blockstate property；
  - block Java 对带自定义形状的状态生成 `getShape` 分支。
- **loot modifiers**：
  - `lootTableToModify` 字段开放；
  - 通过 Fabric `LootTableEvents.REPLACE` 合并目标表与元素表；
  - `LootTableHelper` 保留目标表的 param set/random sequence/functions，并合并 pools；
  - mod 初始化时调用 `LootModifiers.init()`。
- **raytrace water / fall damage resetting**：
  - 1.20.1 的 `ClipContext.Block.FALLDAMAGE_RESETTING` 与 `ClipContext.Fluid.WATER` 已支持；
  - 补齐 `entity_lookpos` 模板。
- **strong power emission**：
  - `world_data_get_emitted_strong_redstone_power` 使用方向/面输入和 `Level#getDirectSignal`。
- **armor unbreakable durability 0**：
  - `maxDamage == 0` 时覆盖 `canBeDepleted()` 返回 false。
- **验证**：
  - multipart fixture 生成 `"multipart": [...]`，模型为 `_0`/`_1`；
  - loot modifier、WATER + FALLDAMAGE_RESETTING raytrace、strong power、unbreakable armor 全部生成；
  - 测试工作区 `javac`：30 源文件 / 0 错误 / 46 class。
- **待真机确认**：
  - multipart 实际渲染与碰撞；
  - loot modifier 对目标掉落表的合并；
  - 护甲是否完全不掉耐久；
  - raytrace 新模式的命中行为。

## P4 完成：护甲有效性与全效果覆盖（2026.3-4.0.18.55-beta）

- `minecraft:armor_effectiveness` 改为通过 `LivingEntity#getArmorValue` mixin 应用，按附魔支持槽位过滤，不再混入 `getDamageProtection`。
- 全效果 fixture 覆盖：
  - `armor_effectiveness`
  - `mob_experience` / `block_experience`
  - `damage` / `knockback`
  - `attributes`
  - `prevent_armor_change` / `prevent_equipment_drop`
  - `linear` / `clamped` / `fraction` / `squared` 等级数值
- 验证：
  - 完整 effect JSON 通过解析；
  - `LivingEntityMixin`、`EnchantmentHelperMixin` 正常生成；
  - 测试工作区 `javac`：16 源文件 / 0 错误 / 22 class。
- 待真机验证：护甲有效性、mob/block experience。

## P4 修复：附魔属性限定部位（2026.3-4.0.17.53-beta）

- 根因：`ItemStackAttributeMixin` 在 `getAttributeModifiers(slot)` 中不检查 `slot`，把附魔属性加到所有装备槽的查询结果里；因此武器/胸甲/靴子附魔的属性会在所有部位显示或生效。
- 修复：
  - enchantment 模板生成共享 `SUPPORTED_SLOTS` 并传给 `Enchantment` 与 `EnchantmentEffects.register`。
  - `EnchantmentEffects` 为每个附魔保存 `Set<EquipmentSlot>`。
  - `attributes(enchantment, level, slot)` 对不匹配的槽位返回空。
  - `ItemStackAttributeMixin` 使用当前查询的 `slot`。
- 生成结果：
  - Weapon / Pickaxe → `MAINHAND`
  - Chest → `CHEST`
  - Foot → `FEET`
- 验证：测试工作区 `javac` 17 源文件 / 0 错误 / 23 class。

## P4 修复：附魔属性 JSON（2026.3-4.0.16.51-beta）

- 根因：`attribute_effect.json.ftl` 缺少开头的 `{`，多个 `attribute_effect` 之间也缺少逗号。
  - 单属性附魔生成的对象不完整；
  - 多属性附魔的 `minecraft:attributes` 数组非法；
  - `EnchantmentEffects.register` 捕获 JSON 解析异常后静默跳过，导致属性修饰符完全没有注册。
- 修复：
  - `attribute_effect` 现在输出完整对象 `{ ... }`；
  - 每个 `attribute_effect` 以 `},` 结束，`ench_component_attributes` 最后去掉多余逗号；
  - `register` 解析失败时输出 enchantment id 和异常信息。
- 验证：
  - 三个用户 enchantment 的 `EFFECTS_JSON` 全部通过 JSON 解析；
  - Chest/Foot 的多属性数组结构正确；
  - `javac` 17 源文件 / 0 错误 / 22 class。

## P4 修复：附魔适用部位（2026.3-4.0.15.48-beta）

- 根因：1.20.1 的附魔台使用 `Enchantment.category.canEnchant(item)`，不会调用 `Enchantment#canEnchant`；之前所有附魔都固定为 `EnchantmentCategory.BREAKABLE`。
- 修复：根据单一 `minecraft:enchantable/*` supported-item 标签选择正确的 vanilla 类别：
  - `sword` / `weapon` → `WEAPON`
  - `chest_armor` / `foot_armor` / `head_armor` / `leg_armor` / `armor` → 对应 armor 类别
  - `mining` / `bow` / `crossbow` / `fishing` / `trident` / `durability` / `equippable` / `vanishing` → 对应类别
- `canEnchant` 同时检查类别与标签，覆盖附魔台、铁砧和 `/enchant` 路径。
- 验证：
  - 用户的三个 enchantment fixture 生成成功；
  - 主手附魔为 `WEAPON`，胸甲附魔为 `ARMOR_CHEST`，靴子附魔为 `ARMOR_FEET`；
  - `javac`：17 源文件 / 0 错误 / 22 class。

## Known Limitations

- **旧工作区转换**：旧测试工作区的 fluid 元素是旧 schema，2026.3 读取时报 `Field type of mod element DefaultFluid is null`。这不是生成器 YAML 问题，需要新建 2026.3 fluid fixture 或在后续阶段补 converter 兼容验证。
- **Fabric Loom 版本**：`data_table-fabric1.20.1.md` 未固定 Loom 版本，保留 `fabric-loom 1.15.5`。参考 `fabric-example-mod-1.20.1` 使用 `fabric-loom-remap 1.19-SNAPSHOT` + Gradle 9.8.2，2026.1 生成器使用 `fabric-loom 1.15-SNAPSHOT`；1.15.5 仍需真机 `build` / `runClient` 验证。
- **Smoke 警告**：headless 导入树对 `fabric-api-0.92.12+1.20.1.jar` 与 `fabric-transitive-access-wideners-v1-4.3.2+1802ada577.jar` 报 `Unsupported library format: net.mcreator.java.SafeJarLibraryInfo`。导入树仍生成，p9 工作区 javac 通过，但警告尚未消除。
- **数据标准冲突**：Fabric API `0.116.18+1.21.1` 面向 Minecraft 1.21.1，不能用于 1.20.1；当前保留 `0.92.12+1.20.1`。若数据标准后续改为 1.20.1 可用版本，应同步更新 `generator.yaml` 的 `buildfileversion` 与 workspacebase 依赖。
- **真机验证**：插件加载、元素创建/保存/重载、工作区 Gradle 构建仍需用户在 MCreator 2026.3.48716 中确认；本轮通过构建、headless 生成和 javac 三层验证。
- **动画**：本轮明确不实现实体/物品动画；`animations` 与 synced data 条件后续按用户决定隐藏或排除。
- **附魔引擎**：2026.3 的附魔效果 JSON 引擎已在 P4 实现；仍需真机验证伤害/击退/护甲/属性/经验/诅咒。
- **其余触发器 / 2026.3 新功能**：按 P5 及后续批次推进，每批 `javac`/生成通过后停止等待真机验证。
- 测试 harness 仍位于工作区测试目录；P5 起逐步把必要的 smoke-test/verify 脚本迁入 `tools/`，重依赖继续使用 MCreator/Gradle 缓存。

## 下一步（真机验证 / P5）

1. **真机验证 P3 限定批次**：`entity_change_equipment`、item `recipeRemainder`、tool `stayInGridWhenCrafting`。
2. **真机验证 P4**：damage / knockback / armor effectiveness / attributes / mob/block experience / binding/vanishing curses。
3. **P5**：处理剩余 2026.3 功能与 deferred 项；其他 P3 内容按用户要求不开发，动画与 synced data 动画/图层条件继续隐藏或排除。
