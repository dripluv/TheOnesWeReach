# 从对白文件到地图角色

适用版本：GameMaker LTS 2026，Windows VM。打开项目 `.yyp`，使用工具栏 Run 运行。不要把 `.win` 当成 exe 双击。

## 1. 先看交付示例

项目内有一个完整角色 `test_npc`：

```text
datafiles/characters/
  manifest.json
  test_npc/
    character.json
    dialogue.dialogue
```

- `character.json`：这个人是谁、用什么图片、每次交谈选哪一段。
- `dialogue.dialogue`：正文、选项、节点跳转、剧情动作。
- `manifest.json`：需要加载哪些角色配置。
- `rm_gameplay` 中的 `obj_npc_placement`：这个人在地图哪里、朝向哪边。

世界中实际运行的是共享 `obj_npc`。不要直接把它拖进房间；它需要系统生成的状态记录。

## 2. 写对白：UTF-8 纯文本

```text
# 注释只放在独立行
:: intro
test_npc:
Hello. Would you like a field kit?
* Accept. -> accept
* Maybe later. -> CANCEL

:: accept
test_npc:
Thank you. Take this kit.
@give field_kit
@set test_npc_helped true
-> END
```

| 写法 | 含义 |
|---|---|
| `:: intro` | 节点 ID，同文件中不能重复；不是显示标题 |
| `test_npc:` | 已登记角色的 ID；系统查显示名和独立立绘 |
| 普通文字 | 正文，可连续写多行；空行被忽略 |
| `* Accept. -> accept` | 玩家选项，跳到同文件中的节点 |
| `-> other_node` | 点击 Continue 后进入下一个节点 |
| `-> END` 或选项 `-> END` | 正常结束并完成当前对话条目 |
| `-> CANCEL` 或选项 `-> CANCEL` | 暂时离开，不完成当前条目；下一次从条目的起点重新进入 |

`END` 和 `CANCEL` 是保留字，不能作为节点名字。一个节点有一个说话人；切换说话人就写新节点。一个文件可以使用多个已登记角色，即使说话人没有放进地图。

正文按每秒约 30 字逐字出现。空格、回车、点击正文或推进按钮先补全当前页，再按一次翻页或显示选项；选项只用鼠标点。每个节点最多写三个原始选项，超出会报错。没有选项的节点在最后一页推进后进入下一节点或结束。若节点本来有选项、但条件使选项全部隐藏，显示 Close；点击后退出，不算完成。

### 条件和动作

```text
* [has:field_kit] Ask about the kit. -> kit_info
* [flag:test_npc_helped] Talk about helping. -> helped
* [!flag:test_npc_helped] Offer help. -> accept
* [event:power_outage] Ask about the outage. -> outage
* [!event:power_outage] Ask about the lights. -> lights
* [done:intro] Continue our earlier talk. -> followup
* [!done:other_character/intro] Ask about someone new. -> question
* [stress>=50] Admit the pressure. -> support
```

单个选项最多一个条件。不支持 `&&`、任意表达式或 GML。压力比较支持 `<`、`<=`、`>`、`>=`。

动作包括 `@stress +5`、`@stress -5`、`@set name true/false`、`@give field_kit`、`@take field_kit`、`@event event_id`。物品 ID 必须事先由程序登记；flag/event 是语义名称，不访问实例变量。

**动作在每次进入节点时执行，在筛选选项之前执行。** 不要把接受奖励的动作写在询问节点里。CANCEL 不撤销已执行的动作；重复进入减压力/加压力节点会再次执行。避免重复奖励可用 `flag:reward_received` / `!flag:reward_received` 分支，并在授予节点设置该 flag。物品本身是唯一 ID，没有数量。

## 3. 配置这次应该说哪段

复制示例 `character.json` 保留 world 和 portrait，编辑其中 `dialogues`：

```json
"dialogues": [
  {"id": "intro", "start_node": "intro", "once": true, "conditions": []},
  {"id": "outage", "start_node": "outage", "once": true,
   "conditions": ["done:intro", "event:power_outage"]},
  {"id": "idle", "start_node": "idle", "once": false, "conditions": []}
]
```

这里是配置字段片段，放入完整 JSON；JSON 不支持注释或尾随逗号。三个入口节点都必须实际写在对白文件里。

系统从上往下，跳过已完成的一次性条目和条件不满足的条目，播放第一条可用的。`conditions` 数组里的条件必须全部成立。把可重复、无条件的闲聊放在最后，否则后面的对白会一直被挡住。无可用条目时不打开对白框，F3 可看到提示。

三个 ID 的区别：

| ID | 示例 | 作用 |
|---|---|---|
| 角色 ID | `test_npc` | 查角色、作为对白库 ID、绑定地图放置对象 |
| 对话条目 ID | `intro` | 记录一整次交谈是否完成，历史键为 `test_npc/intro` |
| 节点 ID | `test_npc_intro` | 文件内部的一页对白；由 `start_node` 指向 |

`done:intro` 查询当前文件所属角色的条目；`done:lin/intro` 查询 lin 的条目。它不指节点，也不会随当前说话人切换。对话完成不等于玩家答应帮助，剧情结果请用独立 flag。

世界系统可调用 `State_TriggerEvent(global.game.state, "power_outage")`，文本可写 `@event power_outage`。记录后下次点击角色时生效，不会打断当前对白，不需要 NPC 当场接收广播。

## 4. 配置图片

角色资料的 `world.idle` 和 `world.walk` 各有 `down/up/left/right` 四个精灵名称；`portrait` 是独立立绘精灵名称。直接使用示例占位图即可，之后替换为在 GameMaker Sprite Editor 导入的实际资源名。

交付的八个 `spr_npc_<方向>_<idle/walk>_placeholder` 为 48×64；站立 1 帧，行走 4 帧，脚底原点 (24,58)。替换世界图时统一脚底原点和尺寸；立绘按 UI 区域等比适配，可与小人尺寸不同。名字拼错或缺图会输出 warning 并显示占位图。

NPC 当前站立不动。共享绘制行为已支持朝向和位置变化时的移动动画，不包含 NPC AI 或寻路。地图放置对象一直使用通用编辑器预览图，不会在编辑器内自动变成每个人的自定义外观。

## 5. 复制模板新增角色

1. 在文件管理器中复制 `test_npc` 文件夹，例如命名 `lin`。
2. 修改 `character.json` 的 `id` 为 `lin`，`display_name` 为 `Lin`。
3. 将新对白文件中属于本人的 `test_npc:` 改为 `lin:`；示例的 `test_npc_helped` 建议改为 `lin_helped`，避免两人误用同一剧情 flag。
4. 编辑对白和有序条目列表；节点 ID 只需在本文件中唯一。
5. 在 `manifest.json` 数组中追加 `"characters/lin/character.json"`。
6. 在 GameMaker Included Files 中登记新角色目录里的两个文件，保持路径 `characters/lin/`。manifest 已经登记，不需再次添加。检查 Included Files 列表中确实存在新增文件；仅把文件复制到磁盘不足以保证打包。
7. 新导入的精灵在 Sprite Editor 命名，再把名称填进 JSON。修改外部内容后重新运行，运行中不热重载。

这一流程不需要改共享 GML，不需要为每个角色创建新的 NPC class/object。

## 6. 放进地图

1. 打开 `rm_gameplay`，选择世界实例层 `Instances`，不是 UI Layer。
2. 从资源树 Actors 拖入 `obj_npc_placement`。
3. 双击房间中的放置实例，打开实例属性里的 Variables/变量覆盖。
4. 设置 `character_id` 为角色配置 ID；设置 `facing` 为 `down/up/left/right`；`initial_enabled` 控制初始能否交互。
5. 拖到出生位置，保存工程，运行。方向值输入不带额外引号。

每个角色 ID 在该房间只放一次。重复/未知 ID 会输出 PLACEMENT ERROR 并拒绝这组出生配置，避免随机取其中一个。没有放置的角色不会生成。禁用角色仍可见，只是不能点击交互。

新一局读取地图出生点，运行期间的位置/朝向/启用状态以 GameState 为准。F9 恢复时使用快照坐标，不会被编辑器出生点覆盖。地图/UI 分开：Dialogue、Settings、HUD 都仍是覆盖层，游戏时间持续前进。

## 7. 运行与排错

- WASD 移动，走近后左键 NPC。Tab 展开物品栏，Escape 打开设置。
- F3 查看诊断，F5 稳定交互边界捕获，F9 恢复；新一局清空快照和对话历史。DEBUG_MODE 对应 `config.debug_mode`，关闭后这些入口不可用。
- 对话报错看 Output：文件、节点、行号；配置报错看文件、角色字段或对话条目。JSON 语法错误会附带解析器信息。
- `Missing Included File`：检查文件在磁盘和 Included Files 登记是否都存在。
- 不出现后续：检查前置条件、once 历史、列表顺序，尤其是是否把无条件重复条目放在前面。
- 立绘或世界图是占位图：检查精灵名称；中文游戏文字另需中文字体。教程是中文，演示对白为英文。
- 计时到零不能发起新对话；已经开始的对话可继续操作。END 记录完成后进结尾，CANCEL 不记录完成但同样进结尾。

详细验收和实现接口见 ARCHITECTURE.md 与 CHARACTER_VERIFICATION.md；对白快速参考见 DIALOGUE_FORMAT.md。
