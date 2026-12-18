# 测试目录

从工程根目录运行下列命令。查询某次运行的环境、失败和通过范围，见[修改记录](../docs/修改记录.md)。

## 运行方式

| 目的 | 入口 | 检查范围 |
| --- | --- | --- |
| 只核对配置 | `python3 tools/check_config.py` | 静态检查 ID、剧情与战斗引用、资源路径 |
| 运行核心回归 | `python3 tools/run_core_qa.py` | 检查配置和检查器本身，在复制工程与独立用户目录中导入并顺序运行音效、剧情、战斗套件 |
| 只跑核心回归中的某组 | `python3 tools/run_core_qa.py --suite combat` | 可选 `audio`、`story`、`combat`，可重复传入 `--suite`。用 `--godot` 指定引擎，用 `--output` 指定新的证据目录 |
| 打开增强战斗测试台 | 在 Godot 中打开场景，按 **F6** | 手动预览地图、卡牌、敌人姿势、目标位置及完整演出。[使用说明](combat/workbench/README.md) · [测试台场景](combat/workbench/battle_background_preview.tscn) |

核心回归使用 headless 和 Dummy 音频，默认将每个进程的日志、结果和总报告保存在 `artifacts/qa/core-*/`。需要检查画面时使用渲染窗口，需要判断听感时使用实际音频输出。入口与参数见[核心回归脚本](../tools/run_core_qa.py)和[开发工作流](../docs/开发工具与工作流.md)。

## 按功能选择专项

| 要检查的行为 | 可直接打开的场景 |
| --- | --- |
| 出牌、形态、Buff 与伤害顺序 | [战斗模型](combat/rules/combat_tests.tscn) · [诺伦牌组](combat/cards/noren_cards_tests.tscn) · [只读预览](combat/cards/combat_preview_tests.tscn) · [Buff 库](combat/rules/buff_library_tests.tscn) |
| 卡牌内容与奖励 | [46—51 号新卡](combat/cards/noren_expansion_tests.tscn) · [防御卡](combat/cards/defense_cards_tests.tscn) · [零费资源卡](combat/cards/resource_cards_tests.tscn) · [奖励品级](combat/cards/card_reward_rates_tests.tscn) · [信用点范围](combat/cards/reward_credit_range_tests.tscn) · [领取后刷新](combat/cards/reward_refresh_tests.tscn) |
| 选牌、拖拽、牌堆与数字键 | [指针输入](combat/interaction/interaction_visual.tscn) · [拖牌](combat/interaction/drag_visual.tscn) · [浏览牌堆](combat/interaction/pile_visual.tscn) · [战斗快捷键](combat/interaction/battle_shortcut_input_tests.tscn) |
| 卡面、字体与控制台 | [卡面绑定](fixed_card_face_tests.tscn) · [悬停字体](rendering/card_hover_font_tests.tscn) · [牌库筛选](card_library_filters.tscn) · [战斗命令](combat/cards/console_battle_tests.tscn) |
| 主角与科技 | [主角配置](characters/player_character_tests.tscn) · [携带与卸下](technology_loadout_tests.tscn) · [主动与被动效果](combat/technology/technology_expansion_tests.tscn) · [科技分页](technology_expansion_ui_tests.tscn) · [科技图标](technology_icons_tests.tscn) |
| 地点、任务和服务 | [地图状态](map/map_model_tests.tscn) · [任务入口](map/task_entry_tests.tscn) · [诊所付费](map/clinic_payment_tests.tscn) · [黑市交易](market/black_market_tests.tscn) · [科技商场](market/technology_shop_tests.tscn) |
| 开幕、回礼与周次 | [开幕支援](story/opening_support_tests.tscn) · [酒馆回礼](story/commission_return_tests.tscn) · [事件刷新](story/event_refresh_tests.tscn) · [周结算](story/week_end_tests.tscn) · [第二周委托](story/week2_commissions_tests.tscn) |
| 敌人意图、Boss 与演练 | [舞者机制](combat/rules/dancer_mechanics_tests.tscn) · [第二周意图](combat/enemies/week2_intents_tests.tscn) · [诺斯流程](story/noss_boss_tests.tscn) · [演练阵容](combat/enemies/published_training_tests.tscn) |
| 存档与异常恢复 | [固定开局](battle_restart_tests.tscn) · [跨页面恢复](battle_restart_integration.tscn) · [保存失败](save_failure_flow_tests.tscn) · [退役事件迁移](story/removed_events_tests.tscn) · [战败终局](defeat_tests.tscn) |
| 主菜单与教学 | [设置](menu/settings_tests.tscn) · [难度选择](menu/difficulty_tests.tscn) · [新手教程](menu/tutorial_tests.tscn) · [菜单表现](menu/menu_visual.tscn) |
| 音频、纹理与退出 | [正式音效](audio/formal_audio_tests.tscn) · [音效观察清理](audio/sfx_hooks_cleanup_tests.tscn) · [战斗音乐](audio/normal_battle_music_tests.tscn) · [纹理生命周期](resource_memory_tests.tscn) · [mipmap](rendering/mipmap_tests.tscn) |

## 完整场景目录

每个场景与同名脚本位于同一目录。点开目录可查阅上表以外的全部专项，也可在工程根目录用 `rg --files tests -g '*.tscn'` 列出场景路径。

| 目录 | 内容 |
| --- | --- |
| [战斗规则](combat/rules/) · [卡牌](combat/cards/) · [科技](combat/technology/) | 模型、牌库、奖励、预览与科技结算 |
| [敌人](combat/enemies/) · [表现](combat/presentation/) · [输入](combat/interaction/) | 敌人阵容和意图、舞台与 HUD、鼠标及键盘行为 |
| [主角](characters/) · [地图](map/) · [交易](market/) · [剧情](story/) · [菜单](menu/) | 配置和分支、页面交互与冒险流程 |
| [音频](audio/) · [渲染](rendering/) · [集成](integration/) · [根目录场景](./) | 跨页面、存档、资源清理与图形检查 |
| [测试夹具](fixtures/) · [增强战斗测试台](combat/workbench/) · [敌人制作台测试](../enemy_asset_pipeline/test/) | 专用输入、开发预览、动作模板与发布检查 |

## 存档隔离与证据

核心回归脚本自动设置独立的 Godot 用户目录。单独运行专项时，先准备工程副本，将副本的 `application/config/custom_user_dir_name` 设为任务专用名称（含 `QA`），并确认启用 `config/use_custom_user_dir`。使用绝对路径设置 `QA_OUT_DIR` 时，指向本次输出目录；部分场景有自己的输出参数，以同名脚本为准。正式冒险的检查点、备份和局外档案均保留在原用户目录。

在**已隔离的工程副本**中，逻辑检查可运行 `godot --headless --audio-driver Dummy --path . res://tests/story/run.tscn`。图形输入示例为 `godot --path . --resolution 1280x800 res://tests/map/map_input_stability.tscn`。需要焦点或移动光标的场景逐个运行；记录结果时区分无窗口断言、窗口截图、合成输入与实际操作。

诺斯流程专项要求复制工程、专用用户目录和绝对 `QA_OUT_DIR`，`QA_CAPTURE=1` 可保存转阶段与战场截图。[诺斯攻击表现](combat/presentation/noss_visual_tests.tscn)使用 `NOSS_VISUAL_QA_OUT` 和 `-- --capture`。敌人编排动作可用[攻击模板专项](../enemy_asset_pipeline/test/attack_templates_qa.tscn)核对姿势、回调与归位。保留失败日志及其运行环境，复测结果另行记录。
