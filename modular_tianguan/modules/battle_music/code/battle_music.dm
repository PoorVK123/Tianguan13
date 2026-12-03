/**
 * 战斗 BGM（管理员指定）
 *
 * 管理员通过「管理面板 → 趣味 → 设置战斗BGM」给任意一个 mob 挂上这个组件：
 * 该单位自己出手打人（左键点 mob）或者挨打（被武器/动物/basic mob/异形攻击）时，
 * 播放选定的曲子。
 *
 * 谁能听见：以单位为圆心的 15 格 3D 声源——音量随距离衰减，走进来会从当前播放位置接上，
 * 走出去就断；距离每变化 2 格左右会按新音量重发一次。单位自己也在范围内。
 *
 * 停止：最后一次战斗事件之后 10 秒自动停；战斗模式开着时循环不停；死亡立刻停。
 * 摘除：在曲目列表里选「无（移除）」，或者用「移除战斗BGM」动词。
 *
 * 曲子列表在 GLOBAL_LIST_INIT(battle_music_tracks) 里，加新曲子往那里加一行。
 */

GLOBAL_LIST_INIT(battle_music_tracks, list(
	"血矿工 (bdm_boss)" = 'sound/music/boss/bdm_boss.ogg',
	"希罗芬特 (hiero_boss)" = 'sound/music/boss/hiero_boss.ogg',
	"无（移除）" = null,
))

/datum/component/battle_music
	/// 播放的曲子
	var/track
	/// 最后一次战斗事件后多久停下来
	var/combat_timeout = 10 SECONDS
	/// 声音范围（格）：15 格内可听，音量随距离衰减
	var/hear_range = 15
	/// 当前正在听的人（mob = 上次发送时的距离档位）
	var/list/mob/listening = list()
	/// 当前这一遍曲子从什么时候开始放的（给后来走进来的人衔接播放位置）
	var/music_started_at = 0
	/// 当前这一遍曲子应该在什么时候放完
	var/music_until = 0
	/// 停止计时器
	var/stop_timer
	/// 是否正在播放
	var/playing = FALSE
	/// 曲长（用来做循环）
	var/track_duration = 30 SECONDS
	/// 循环计时器
	var/loop_timer
	/// 进出范围检测的计时器
	var/sync_timer
	/// 刚点过、正在等"是否真的造成伤害"的目标
	var/datum/weakref/watched_target
	/// 伤害确认窗口的计时器
	var/watch_timer

/datum/component/battle_music/Initialize(track)
	. = ..()
	if(!ismob(parent) || isnull(track))
		return COMPONENT_INCOMPATIBLE
	src.track = track
	src.track_duration = SSsounds.get_sound_length(track) || 30 SECONDS

/datum/component/battle_music/RegisterWithParent()
	. = ..()
	// 自己出手：左键点到一个 mob 就算进战斗（近战/远程都走 ClickOn）
	RegisterSignal(parent, COMSIG_MOB_CLICKON, PROC_REF(on_click))
	// 自己挨打：手/拳脚、武器、投掷物、远程弹道、动物、basic mob、异形
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_attacked))
	RegisterSignal(parent, COMSIG_ATOM_TAKE_DAMAGE, PROC_REF(on_attacked))
	RegisterSignal(parent, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(on_attacked))
	RegisterSignal(parent, COMSIG_ATOM_ATTACKBY, PROC_REF(on_attacked))
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_ANIMAL, PROC_REF(on_attacked))
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_BASIC_MOB, PROC_REF(on_attacked))
	RegisterSignal(parent, COMSIG_MOB_ATTACK_ALIEN, PROC_REF(on_attacked))
	// 死了立刻停
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	// 战斗模式开关
	RegisterSignal(parent, COMSIG_COMBAT_MODE_TOGGLED, PROC_REF(on_combat_mode_toggled))

/datum/component/battle_music/UnregisterFromParent()
	UnregisterSignal(parent, list(
		COMSIG_MOB_CLICKON,
		COMSIG_ATOM_ATTACK_HAND,
		COMSIG_ATOM_TAKE_DAMAGE,
		COMSIG_MOB_APPLY_DAMAGE,
		COMSIG_ATOM_ATTACKBY,
		COMSIG_ATOM_ATTACK_ANIMAL,
		COMSIG_ATOM_ATTACK_BASIC_MOB,
		COMSIG_MOB_ATTACK_ALIEN,
		COMSIG_LIVING_DEATH,
		COMSIG_COMBAT_MODE_TOGGLED,
	))
	return ..()

/datum/component/battle_music/Destroy(force)
	clear_watch()
	if(sync_timer)
		deltimer(sync_timer)
		sync_timer = null
	if(loop_timer)
		deltimer(loop_timer)
		loop_timer = null
	if(stop_timer)
		deltimer(stop_timer)
		stop_timer = null
	stop_music()
	return ..()

/datum/component/battle_music/proc/on_click(datum/source, atom/target)
	SIGNAL_HANDLER
	if(!ismob(target))
		return
	watch_damage(target)

/// 点到一个 mob 之后，要等它真的掉血才触发；打空/被闪避/只是社交交互都不算。
/// 窗口 5 秒，覆盖远程弹道飞行时间。
/datum/component/battle_music/proc/watch_damage(mob/target)
	clear_watch()
	watched_target = WEAKREF(target)
	RegisterSignal(target, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(on_damage_dealt))
	RegisterSignal(target, COMSIG_ATOM_TAKE_DAMAGE, PROC_REF(on_damage_dealt))
	watch_timer = addtimer(CALLBACK(src, PROC_REF(clear_watch)), 5 SECONDS, TIMER_STOPPABLE)

/datum/component/battle_music/proc/clear_watch()
	if(watch_timer)
		deltimer(watch_timer)
		watch_timer = null
	var/mob/target = watched_target?.resolve()
	if(target)
		UnregisterSignal(target, list(COMSIG_MOB_APPLY_DAMAGE, COMSIG_ATOM_TAKE_DAMAGE))
	watched_target = null

/datum/component/battle_music/proc/on_damage_dealt(datum/source, damage_amount)
	SIGNAL_HANDLER
	if(!isnum(damage_amount) || damage_amount <= 0)
		return
	clear_watch()
	start_combat()

/datum/component/battle_music/proc/on_attacked(datum/source)
	SIGNAL_HANDLER
	start_combat()

/datum/component/battle_music/proc/on_death(datum/source)
	SIGNAL_HANDLER
	stop_music()

/datum/component/battle_music/proc/start_combat()
	if(!playing)
		playing = TRUE
		music_started_at = world.time
		music_until = world.time + track_duration
		sync_listeners()
		if(sync_timer)
			deltimer(sync_timer)
		sync_timer = addtimer(CALLBACK(src, PROC_REF(sync_listeners)), 5, TIMER_LOOP | TIMER_STOPPABLE)
		if(loop_timer)
			deltimer(loop_timer)
		loop_timer = addtimer(CALLBACK(src, PROC_REF(on_track_end)), track_duration, TIMER_STOPPABLE)
	// 每来一次战斗事件就把 10 秒的收尾计时器重置一次
	if(stop_timer)
		deltimer(stop_timer)
	stop_timer = addtimer(CALLBACK(src, PROC_REF(after_combat_pause)), combat_timeout, TIMER_STOPPABLE)

/// 曲子放完了：战斗模式开着就从头再放一遍（循环），否则让它自然结束
/datum/component/battle_music/proc/on_track_end()
	loop_timer = null
	if(!playing || !is_in_combat_mode())
		return
	music_started_at = world.time
	music_until = world.time + track_duration
	sync_listeners()
	play_music()
	loop_timer = addtimer(CALLBACK(src, PROC_REF(on_track_end)), track_duration, TIMER_STOPPABLE)

/// 最后一次战斗事件过去 10 秒：战斗模式还开着就不停，继续等；关了才真的停
/datum/component/battle_music/proc/after_combat_pause()
	stop_timer = null
	if(is_in_combat_mode())
		stop_timer = addtimer(CALLBACK(src, PROC_REF(after_combat_pause)), combat_timeout, TIMER_STOPPABLE)
		return
	stop_music()

/datum/component/battle_music/proc/is_in_combat_mode()
	if(!isliving(parent))
		return FALSE
	var/mob/living/owner = parent
	return owner.combat_mode

/// 玩家开/关战斗模式
/datum/component/battle_music/proc/on_combat_mode_toggled(datum/source)
	SIGNAL_HANDLER
	if(!playing)
		return
	if(is_in_combat_mode())
		// 开战斗模式：确保曲子会循环（如果前面已经自然放完，就重开一轨）
		if(loop_timer)
			deltimer(loop_timer)
			loop_timer = null
		play_music()
		loop_timer = addtimer(CALLBACK(src, PROC_REF(on_track_end)), track_duration, TIMER_STOPPABLE)
	else
		// 关战斗模式：没在打架就 10 秒后停
		if(stop_timer)
			deltimer(stop_timer)
		stop_timer = addtimer(CALLBACK(src, PROC_REF(after_combat_pause)), combat_timeout, TIMER_STOPPABLE)

/// 让 15 格内的玩家跟上当前这一遍曲子：新进来的从当前播放位置接上，走出去的立刻停；
/// 距离变化超过 2 格档位就重发一次，让音量跟着距离变
/datum/component/battle_music/proc/sync_listeners()
	if(!playing || world.time >= music_until)
		return
	if(!ismob(parent))
		return
	var/mob/owner = parent
	var/turf/source_turf = get_turf(owner)
	if(!source_turf)
		return
	// 只遍历有客户端的玩家（GLOB.player_list），不扫整片 range(15) 的地块，
	// 否则每次同步都要枚举几千个 atom，开局那一帧会卡。
	var/list/mob/nearby = list()
	for(var/mob/near in GLOB.player_list)
		if(QDELETED(near) || !near.client)
			continue
		if(get_dist(owner, near) > hear_range)
			continue
		nearby += near
	// 新走进范围的 / 距离档位变了的
	for(var/mob/near in nearby)
		var/bucket = round(get_dist(owner, near) / 2)
		if(near in listening && listening[near] == bucket)
			continue
		listening[near] = bucket
		send_music(near, source_turf)
	// 走出范围 / 掉线 / 被删的
	for(var/mob/hearer in listening.Copy())
		if(QDELETED(hearer) || !(hearer in nearby))
			listening -= hearer
			if(!QDELETED(hearer))
				hearer.stop_sound_channel(CHANNEL_BOSS_MUSIC)

/// 给一个人发当前这一遍曲子：音量按距离手算，播放位置用 sound.offset 衔接
/datum/component/battle_music/proc/send_music(mob/hearer, turf/source_turf)
	if(!hearer || QDELETED(hearer) || !hearer.client)
		return
	var/dist = get_dist(hearer, parent)
	if(dist > hear_range)
		return
	var/sound/S = sound(track)
	S.channel = CHANNEL_BOSS_MUSIC
	// 15 格内从 100 线性降到 5，走出去就不发了
	S.volume = round(clamp(100 * (1 - dist / hear_range), 5, 100))
	var/off = get_music_offset()
	if(off > 0)
		S.offset = off
	hearer << S

/// 当前这一遍已经放到第几秒（BYOND 的 offset 单位是秒）
/datum/component/battle_music/proc/get_music_offset()
	var/elapsed = (world.time - music_started_at) / 10
	var/max_offset = max(0, (track_duration / 10) - 0.5)
	return clamp(elapsed, 0, max_offset)

/// 给当前在听的所有人从头再放一遍
/datum/component/battle_music/proc/play_music()
	var/mob/owner = parent
	var/turf/source_turf = get_turf(owner)
	if(!source_turf)
		return
	for(var/mob/hearer in listening)
		if(QDELETED(hearer))
			continue
		send_music(hearer, source_turf)

/datum/component/battle_music/proc/stop_music()
	if(loop_timer)
		deltimer(loop_timer)
		loop_timer = null
	if(sync_timer)
		deltimer(sync_timer)
		sync_timer = null
	playing = FALSE
	stop_timer = null
	for(var/mob/hearer in listening)
		if(!QDELETED(hearer))
			hearer.stop_sound_channel(CHANNEL_BOSS_MUSIC)
	listening = list()

/// 管理面板：设置 / 更改 / 移除一个单位的战斗 BGM
ADMIN_VERB(add_battle_music, R_FUN, "设置战斗BGM", "给一个单位设置战斗BGM；选「无」表示移除。", ADMIN_CATEGORY_FUN)
	VERB_ARG_TYPED(M, VERB_ARG_TYPE_MOB, VERB_ARG_SOURCE_WORLD, /mob)
	if(!M)
		return
	var/track_name = tgui_input_list(user, "选择要播放的曲子（选「无（移除）」表示摘掉）", "战斗BGM", GLOB.battle_music_tracks)
	if(!track_name)
		return
	var/had_music = M.GetComponent(/datum/component/battle_music)
	// 先摘掉旧的，选「无」就到此为止
	if(had_music)
		qdel(had_music)
	var/track = GLOB.battle_music_tracks[track_name]
	if(isnull(track))
		log_admin("[key_name(user)] 移除了 [key_name(M)] 的战斗BGM")
		message_admins("[key_name_admin(user)] 移除了 [ADMIN_FLW(M)] 的战斗BGM")
		to_chat(user, span_notice("已移除 [M] 的战斗BGM。"))
		BLACKBOX_LOG_ADMIN_VERB("Remove Battle Music")
		return
	M.AddComponent(/datum/component/battle_music, track)
	log_admin("[key_name(user)] 给 [key_name(M)] 设置了战斗BGM：[track_name]")
	message_admins("[key_name_admin(user)] 给 [ADMIN_FLW(M)] 设置了战斗BGM：[track_name]")
	to_chat(user, span_notice("已设置 [M] 的战斗BGM：[track_name]（15 格内有声，音量随距离衰减；脱战 10 秒后停）。"))
	BLACKBOX_LOG_ADMIN_VERB("Add Battle Music")

/// 管理面板：直接移除战斗 BGM
ADMIN_VERB(remove_battle_music, R_FUN, "移除战斗BGM", "移除一个单位身上的战斗BGM。", ADMIN_CATEGORY_FUN)
	VERB_ARG_TYPED(M, VERB_ARG_TYPE_MOB, VERB_ARG_SOURCE_WORLD, /mob)
	if(!M)
		return
	var/datum/component/battle_music/the_music = M.GetComponent(/datum/component/battle_music)
	if(!the_music)
		to_chat(user, span_warning("[M] 身上没有战斗BGM。"))
		return
	qdel(the_music)
	log_admin("[key_name(user)] 移除了 [key_name(M)] 的战斗BGM")
	message_admins("[key_name_admin(user)] 移除了 [ADMIN_FLW(M)] 的战斗BGM")
	BLACKBOX_LOG_ADMIN_VERB("Remove Battle Music")
