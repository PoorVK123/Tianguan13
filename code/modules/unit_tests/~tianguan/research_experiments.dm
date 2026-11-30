/datum/unit_test/tianguan_optional_research_experiments

/datum/unit_test/tianguan_optional_research_experiments/Run()
	var/datum/techweb/web = allocate(/datum/techweb)
	var/list/optional_experiments = list(
		/datum/techweb_node/fishing_equip_adv = /datum/experiment/scanning/fish,
		/datum/techweb_node/explosives = /datum/experiment/ordnance/explosive/lowyieldbomb,
		/datum/techweb_node/medbay_equip_adv = /datum/experiment/scanning/reagent/haloperidol,
		/datum/techweb_node/mech_combat = /datum/experiment/scanning/random/mecha_equipped_scan,
		/datum/techweb_node/selection = /datum/experiment/scanning/random/plants/wild,
	)
	for(var/node_path in optional_experiments)
		var/datum/techweb_node/node = SSresearch.techweb_nodes[node_path]
		TEST_ASSERT_NOTNULL(node, "Missing research node [node_path]")
		var/experiment_path = optional_experiments[node_path]
		TEST_ASSERT(web.have_experiments_for_node(node), "[node_path] should be unlocked without experiments once its other prerequisites are met.")
		var/list/regular_price = node.get_price(web)
		web.completed_experiments[experiment_path] = TRUE
		var/list/discounted_price = node.get_price(web)
		TEST_ASSERT(discounted_price[TECHWEB_POINT_TYPE_GENERIC] < regular_price[TECHWEB_POINT_TYPE_GENERIC], "[node_path] should still grant a discount for [experiment_path].")
		web.completed_experiments -= experiment_path

	var/datum/techweb_node/cybernetic_organs = SSresearch.techweb_nodes[/datum/techweb_node/cyber/cyber_organs_upgraded]
	TEST_ASSERT_NOTNULL(cybernetic_organs, "Missing upgraded cybernetic organs research node")
	TEST_ASSERT(!web.have_experiments_for_node(cybernetic_organs), "Experiments outside the optional list should still gate research.")
