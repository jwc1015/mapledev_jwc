/*
 * Tier two entries are unlocked after infusing someone/being infused and achieving a bonus, and are for dna mutants that are:
 * - harder to aquire (gondolas) but not *necessarily* requiring job help
 * - have a bonus for getting past a threshold
*/
/datum/infuser_entry/megacarp
	name = "Mega Carp"
	infuse_mob_name = "cartilaginous-space-cyprinidae"
	desc = "Mega-Carp-mutants are very well-prepared for long term deep space exploration. In fact, they can't stand not doing it!"
	threshold_desc = "you learn how to propel yourself through space. Like a fish! You also learn how to tear through space as the carp can, becoming able to teleport with lesser carp rifts."
	qualities = list(
		"big jaws, big teeth",
		"swim through space, no problem",
		"face every problem when you go back on station",
		"always wants to travel",
	)
	input_obj_or_mob = list(
		/mob/living/basic/carp/mega,
	)
	output_organs = list(
		/obj/item/organ/brain/megacarp,
		/obj/item/organ/heart/megacarp,
		/obj/item/organ/lungs/megacarp,
		/obj/item/organ/tongue/megacarp,
	)
	infusion_desc = "nomadic"
	tier = DNA_MUTANT_TIER_TWO
	status_effect_type = /datum/status_effect/organ_set_bonus/megacarp
