# 战斗 BGM（battle_music）

管理员可以给任意一个 mob 指定一首战斗曲目。被指定的单位**造成伤害**或**受到伤害**时，
以它为中心播放 15 格范围的 3D 声音；开启战斗模式时会循环，脱战 10 秒后停止。

## 用法

管理面板 → **Fun / 趣味** →

| 动词 | 作用 |
|---|---|
| **设置战斗BGM** | 选单位 → 选曲目；选「无（移除）」等于摘掉；已有会先摘再换 |
| **移除战斗BGM** | 直接摘掉 |

## 行为

- **触发（自己出手）**：左键点 mob 后，给目标挂 5 秒伤害监听，真的掉血才触发；打空、被闪避、推搡不算。
- **触发（挨打）**：拳头、武器、投掷物、子弹/弹道、动物、basic mob、异形。
- **播放对象**：以单位为圆心的 15 格 3D 声源，音量从 100 线性降到 5；走进范围会从当前播放位置接上，走出去立刻断。
- **停止**：最后一次战斗事件后 10 秒；死亡立刻停止。
- **战斗模式**：`combat_mode` 开启时，收尾计时器不会停掉音乐，曲子放完自动从头再放；关闭后 10 秒停。
- **频道**：`CHANNEL_BOSS_MUSIC`（与血矿工共用，不抢点唱机/电台频道）。

## 添加曲目

曲目列表在 `battle_music.dm` 顶部的 `GLOBAL_LIST_INIT(battle_music_tracks, ...)`：

```dm
"显示名" = 'sound/music/boss/xxx.ogg',
```

- 音频放 `sound/music/boss/`，文件名用英文/数字
- 只添加**你有权使用**的音频（仓库默认 CC BY-SA 3.0 素材；第三方商业音乐不要提交）
- 改完重新编译

## 依赖

- `/tg/` DCS 信号（`COMSIG_MOB_CLICKON`、`COMSIG_ATOM_TAKE_DAMAGE`、`COMSIG_MOB_APPLY_DAMAGE`、`COMSIG_COMBAT_MODE_TOGGLED` 等）
- `SSsounds.get_sound_length()`、`playsound_local()`、`CHANNEL_BOSS_MUSIC`
- 现代管理框架（`ADMIN_VERB` / `VERB_ARG_TYPED` / `tgui_input_list`）

## 文件

- `code/battle_music.dm`：组件 `/datum/component/battle_music` + 两个管理动词
