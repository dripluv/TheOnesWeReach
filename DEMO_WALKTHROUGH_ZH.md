# 现场讲解：从写第一句话到把角色拖进地图

预计 8–10 分钟。提前打开 `.yyp`、`character.json`、`dialogue.dialogue` 和 `rm_gameplay`。只用交付的 test_npc，不临时新增最终剧情。

1. **文件分工（1 分钟）**：打开角色目录，说“对白文件负责说什么，角色配置负责什么时候说，房间负责站在哪里”。展示 manifest 与 Included Files，说明两者都要登记。
2. **写对白（2 分钟）**：展示 `:: test_npc_intro`、`test_npc:`、正文、三条 `*` 选项。顺着 Accept 跳到 receive_kit，解释 `@give`、`@set`。强调动作在进入节点时执行。
3. **规则（1 分钟）**：展示 JSON 的 intro → event_reaction → followup → idle。指出 once、conditions、列表顺序；最后的 idle 可重复。解释 END 完成、CANCEL 暂缓，完成历史不需要手动写 boolean。
4. **图片（1 分钟）**：展示 world 的 idle/walk 四方向、独立 portrait，以及一个四帧占位动画。说明目前 NPC 静止，动画规则可复用但没有 AI。
5. **地图（1 分钟）**：选择房间中的 obj_npc_placement，打开变量覆盖展示 character_id、facing、initial_enabled。移动它到较接近玩家的地方，保存；不要再放一个同 ID 实例。
6. **交互（2 分钟）**：运行 Start，走近 NPC。用空格、回车或点击正文补全文字，再按一次显示选项。先选 Maybe later，再点 NPC，证明 intro 仍可用。选 Ask how this works，推进后选 Accept，最后点 Close。物品栏获得 Field Kit。再次点击先出现 event_reaction，结束后进入 followup，选 Finish our conversation，之后反复点击都是 idle。
7. **状态（1 分钟）**：在 intro 前 F5，完成后 F9，再次点击回到 intro，说明快照恢复剧情与世界状态。打开设置/对白观察右上计时继续。说明重启也重置对话历史，但不保留快照。

如果只选 Accept 而没有先选 Ask，event_reaction 不会出现，因为它要求 prototype_conversation 事件。这是条件生效的预期结果。

结尾说明新增角色操作：复制文件夹 → 改 ID/文字/图片 → manifest 与 Included Files 登记 → 拖入放置对象并填 ID → 运行。共用行为代码不需要改。
