// Clothing and greyscale layers from the former NovaSector loadout.
/obj/item/clothing/under/tarkon/crew_loadout
	abstract_type = /obj/item/clothing/under/tarkon/crew_loadout
	armor_type = /datum/armor/clothing_under
	flags_1 = NO_NEW_GAGS_PREVIEW_1
	icon = 'modular_tianguan/modules/nova_loadout/icons/previews.dmi'
	worn_icon = 'modular_tianguan/modules/nova_loadout/icons/worn.dmi'
	worn_icon_digi = 'modular_tianguan/modules/nova_loadout/icons/worn_digi.dmi'
	post_init_icon_state = "tarkon_recolor"
	greyscale_config = /datum/greyscale_config/tianguan_tarkon
	greyscale_config_worn = /datum/greyscale_config/tianguan_tarkon/worn
	greyscale_config_worn_digi = /datum/greyscale_config/tianguan_tarkon/worn/digi

/obj/item/clothing/under/tarkon/crew_loadout/cargo
	name = "tarkon cargo uniform"
	desc = "A uniform worn by cargo-ranked crew, provided by Tarkon Industries."
	icon_state = "/obj/item/clothing/under/tarkon/crew_loadout/cargo"
	greyscale_colors = "#B7793D"

/obj/item/clothing/under/tarkon/crew_loadout/com
	name = "tarkon command uniform"
	desc = "A uniform worn by command-ranked crew, provided by Tarkon Industries."
	icon_state = "/obj/item/clothing/under/tarkon/crew_loadout/com"
	greyscale_colors = "#3F6E9E"

/obj/item/clothing/under/tarkon/crew_loadout/eng
	name = "tarkon engineer uniform"
	desc = "An engineering uniform provided by Tarkon Industries."
	icon_state = "/obj/item/clothing/under/tarkon/crew_loadout/eng"
	greyscale_colors = "#FF9900"

/obj/item/clothing/under/tarkon/crew_loadout/med
	name = "tarkon medical uniform"
	desc = "A uniform worn by medical-ranked crew, provided by Tarkon Industries."
	icon_state = "/obj/item/clothing/under/tarkon/crew_loadout/med"
	greyscale_colors = "#85C1E6"

/obj/item/clothing/under/tarkon/crew_loadout/sci
	name = "tarkon research uniform"
	desc = "A uniform worn by research-ranked crew, provided by Tarkon Industries."
	icon_state = "/obj/item/clothing/under/tarkon/crew_loadout/sci"
	greyscale_colors = "#9E00EA"

/obj/item/clothing/under/tarkon/eng/crew_loadout
	armor_type = /datum/armor/clothing_under

/obj/item/clothing/neck/cloak/prophet_replica
	name = "cloak of the prophet replica"
	desc = "A replica of the Prophet's cloak, made from ordinary cloth."
	icon = 'icons/obj/mining_zones/elite_trophies.dmi'
	icon_state = "herald_cloak"
	body_parts_covered = CHEST|GROIN|ARMS

/obj/item/clothing/under/costume/tianguan_long_maid
	name = "long maid uniform"
	desc = "A simple maid uniform for housekeeping."
	icon = 'modular_tianguan/modules/nova_loadout/icons/previews.dmi'
	icon_state = "/obj/item/clothing/under/costume/tianguan_long_maid"
	post_init_icon_state = "maid_uniform"
	greyscale_config = /datum/greyscale_config/tianguan_long_maid
	greyscale_config_worn = /datum/greyscale_config/tianguan_long_maid/worn
	greyscale_config_worn_digi = /datum/greyscale_config/tianguan_long_maid/worn
	greyscale_colors = "#2B2B31#EEEEEE"
	female_sprite_flags = FEMALE_UNIFORM_TOP_ONLY
	alternate_worn_layer = UNDER_SUIT_LAYER
	supports_variations_flags = CLOTHING_DIGITIGRADE_VARIATION_NO_NEW_ICON
	can_adjust = FALSE
	flags_1 = IS_PLAYER_COLORABLE_1 | NO_NEW_GAGS_PREVIEW_1

/obj/item/clothing/suit/jacket/long_robe
	name = "long robe"
	desc = "A long robe."
	icon = 'modular_tianguan/modules/nova_loadout/icons/previews.dmi'
	icon_state = "/obj/item/clothing/suit/jacket/long_robe"
	post_init_icon_state = "long_robe"
	greyscale_config = /datum/greyscale_config/tianguan_long_robe
	greyscale_config_worn = /datum/greyscale_config/tianguan_long_robe/worn
	greyscale_colors = "#FFFFFF#B0C5FF"
	flags_1 = IS_PLAYER_COLORABLE_1 | NO_NEW_GAGS_PREVIEW_1
	body_parts_covered = CHEST|ARMS
	cold_protection = CHEST|ARMS

/obj/item/clothing/suit/jacket/long_robe/setup_reskins()
	AddComponent(/datum/component/reskinable_item, /datum/atom_skin/tianguan_long_robe)

/datum/atom_skin/tianguan_long_robe
	abstract_type = /datum/atom_skin/tianguan_long_robe
	greyscale_item_path = /obj/item/clothing/suit/jacket/long_robe

/datum/atom_skin/tianguan_long_robe/regular
	preview_name = "Regular"
	new_icon_state = "long_robe"

/datum/atom_skin/tianguan_long_robe/transparent
	preview_name = "Transparent"
	new_icon_state = "transparent_long_robe"

/datum/greyscale_config/tianguan_long_robe
	name = "Long Robe"
	icon_file = 'modular_tianguan/modules/nova_loadout/icons/items.dmi'
	json_config = 'code/datums/greyscale/json_configs/tianguan/nova_loadout/long_robe.json'

/datum/greyscale_config/tianguan_long_robe/worn
	name = "Long Robe (Worn)"
	icon_file = 'modular_tianguan/modules/nova_loadout/icons/worn.dmi'
	json_config = 'code/datums/greyscale/json_configs/tianguan/nova_loadout/long_robe_worn.json'

/datum/greyscale_config/tianguan_long_maid
	name = "Long Maid Uniform"
	icon_file = 'modular_tianguan/modules/nova_loadout/icons/items.dmi'
	json_config = 'code/datums/greyscale/json_configs/tianguan/nova_loadout/maid_uniform.json'

/datum/greyscale_config/tianguan_long_maid/worn
	name = "Long Maid Uniform (Worn)"
	icon_file = 'modular_tianguan/modules/nova_loadout/icons/worn.dmi'
	json_config = 'code/datums/greyscale/json_configs/tianguan/nova_loadout/maid_uniform_worn.json'

/datum/greyscale_config/tianguan_tarkon
	name = "Tarkon Uniform"
	icon_file = 'modular_tianguan/modules/nova_loadout/icons/items.dmi'
	json_config = 'code/datums/greyscale/json_configs/tianguan/nova_loadout/tarkonuniform.json'

/datum/greyscale_config/tianguan_tarkon/worn
	name = "Tarkon Uniform (Worn)"
	icon_file = 'modular_tianguan/modules/nova_loadout/icons/worn.dmi'
	json_config = 'code/datums/greyscale/json_configs/tianguan/nova_loadout/tarkonuniform_worn.json'

/datum/greyscale_config/tianguan_tarkon/worn/digi
	name = "Tarkon Uniform (Worn, Digi)"
	icon_file = 'modular_tianguan/modules/nova_loadout/icons/worn_digi.dmi'

// Preserve the old loadout's restrictions for command and security roles.
#define TARKON_LOADOUT_RESTRICTED_JOBS ALL_JOBS_SEC, JOB_CAPTAIN, JOB_HEAD_OF_PERSONNEL, JOB_CHIEF_ENGINEER, JOB_RESEARCH_DIRECTOR, JOB_CHIEF_MEDICAL_OFFICER, JOB_QUARTERMASTER, JOB_NT_REP, JOB_BRIDGE_ASSISTANT, JOB_BLUESHIELD, JOB_VETERAN_ADVISOR, JOB_SECURITY_OFFICER_MEDICAL, JOB_SECURITY_OFFICER_ENGINEERING, JOB_SECURITY_OFFICER_SCIENCE, JOB_SECURITY_OFFICER_SUPPLY

/datum/loadout_item/uniform/jumpsuit/tarkon
	abstract_type = /datum/loadout_item/uniform/jumpsuit/tarkon
	group = "Workwear"
	blacklisted_roles = list(TARKON_LOADOUT_RESTRICTED_JOBS)

/datum/loadout_item/uniform/jumpsuit/tarkon/maintenance
	name = "Tarkon Maintenance Jumpsuit"
	item_path = /obj/item/clothing/under/tarkon/eng/crew_loadout

/datum/loadout_item/uniform/jumpsuit/tarkon/engineer
	name = "Tarkon Engineer Jumpsuit"
	item_path = /obj/item/clothing/under/tarkon/crew_loadout/eng

/datum/loadout_item/uniform/jumpsuit/tarkon/cargo
	name = "Tarkon Cargo Jumpsuit"
	item_path = /obj/item/clothing/under/tarkon/crew_loadout/cargo

/datum/loadout_item/uniform/jumpsuit/tarkon/medical
	name = "Tarkon Medical Jumpsuit"
	item_path = /obj/item/clothing/under/tarkon/crew_loadout/med

/datum/loadout_item/uniform/jumpsuit/tarkon/science
	name = "Tarkon Science Jumpsuit"
	item_path = /obj/item/clothing/under/tarkon/crew_loadout/sci

/datum/loadout_item/uniform/jumpsuit/tarkon/command
	name = "Tarkon Command Jumpsuit"
	item_path = /obj/item/clothing/under/tarkon/crew_loadout/com

/datum/loadout_item/neck/tarkon_gauntlet
	name = "Tarkon Confidante Gauntlet"
	item_path = /obj/item/clothing/neck/security_cape/tarkon
	reskin_datum = /datum/atom_skin/tarkon_gauntlet
	blacklisted_roles = list(TARKON_LOADOUT_RESTRICTED_JOBS, JOB_PRISONER)

#undef TARKON_LOADOUT_RESTRICTED_JOBS

/datum/loadout_item/neck/prophet_replica
	name = "Cloak of the Prophet (Replica)"
	item_path = /obj/item/clothing/neck/cloak/prophet_replica

/datum/loadout_item/uniform/formal/tianguan_long_maid
	name = "Long Maid Uniform"
	item_path = /obj/item/clothing/under/costume/tianguan_long_maid
	group = "Costumes"

/datum/loadout_item/suit/tianguan_long_robe
	name = "Long Robe"
	item_path = /obj/item/clothing/suit/jacket/long_robe
	reskin_datum = /datum/atom_skin/tianguan_long_robe
	group = "Costumes"
