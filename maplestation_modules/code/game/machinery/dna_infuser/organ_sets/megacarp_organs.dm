#define CARP_ORGAN_COLOR "#4caee7"
#define CARP_SCLERA_COLOR "#ffffff"
#define CARP_PUPIL_COLOR "#00b1b1"
#define CARP_COLORS CARP_ORGAN_COLOR + CARP_SCLERA_COLOR + CARP_PUPIL_COLOR

///bonus of the carp: you can swim through space!
/datum/status_effect/organ_set_bonus/megacarp
	id = "organ_set_bonus_megacarp"
	organs_needed = 4
	bonus_activate_text = span_notice("Mega Carp DNA is deeply infused with you! You've learned how to propel yourself through space, tear open rifts as the carps do, and the toxins of other carps have no hold on you!")
	bonus_deactivate_text = span_notice("Your DNA is once again mostly yours, and so fades your ability to space-swim, your riftwalking, as well as your resilience against the toxins of carp...")
	bonus_traits = list(TRAIT_SPACEWALK, TRAIT_CARPOTOXIN_IMMUNE)
	limb_overlay = /datum/bodypart_overlay/texture/carpskin
	var/datum/action/cooldown/mob_cooldown/lesser_carp_rift/teleport_action

/datum/status_effect/organ_set_bonus/megacarp/enable_bonus(obj/item/organ/inserted_organ)
    . = ..()
    teleport_action = new()
    teleport_action.Grant(owner)

/datum/status_effect/organ_set_bonus/megacarp/disable_bonus(obj/item/organ/removed_organ)
    . = ..()
    QDEL_NULL(teleport_action)

///Carp lungs! You can breathe in space! Oh... you can't breathe on the station, you need low oxygen environments.
/// Inverts behavior of lungs. Bypasses suffocation due to space / lack of gas, but also allows Oxygen to suffocate.
/obj/item/organ/lungs/megacarp
	name = "mutated megacarp-lungs"
	desc = "Megacarp DNA infused into what was once some normal lungs."
	// Oxygen causes suffocation.
	safe_oxygen_min = 0
	safe_oxygen_max = 15

	icon = 'icons/map_icons/items/_item.dmi'
	icon_state = "/obj/item/organ/lungs/carp"
	post_init_icon_state = "lungs"
	greyscale_config = /datum/greyscale_config/mutant_organ
	greyscale_colors = CARP_COLORS

	low_pressure_threshold = 0
	high_pressure_threshold = ONE_ATMOSPHERE * 1.2

/obj/item/organ/lungs/megacarp/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/noticable_organ, "neck has odd gills.", BODY_ZONE_HEAD)
	AddElement(/datum/element/organ_set_bonus, /datum/status_effect/organ_set_bonus/megacarp)

/obj/item/organ/lungs/megacarp/pre_breath_gas_handling(mob/living/carbon/human/breather, datum/gas_mixture/breath)
	// 0 mol breaths function as "successful breaths" and thus heal us
	if(breath.total_moles() <= 0)
		heal_oxyloss_on_breath(breather, breath)

///occasionally sheds carp teeth, stronger melee (bite) attacks, but you can't cover your mouth anymore.
/obj/item/organ/tongue/megacarp
	name = "mutated megacarp-jaws"
	desc = "Megacarp DNA infused into what was once some normal teeth."

	say_mod = "gnashes"

	icon = 'icons/map_icons/items/_item.dmi'
	icon_state = "/obj/item/organ/tongue/carp"
	post_init_icon_state = "tongue"
	greyscale_config = /datum/greyscale_config/mutant_organ
	greyscale_colors = CARP_COLORS
	liked_foodtypes = GORE | MEAT | SEAFOOD | BUGS | RAW | EGG
	disliked_foodtypes = VEGETABLES | JUNKFOOD | GRAIN | FRUIT | DAIRY | SUGAR | PINEAPPLE | CLOTH

/obj/item/organ/tongue/megacarp/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/noticable_organ, "teeth are big and sharp.", BODY_ZONE_PRECISE_MOUTH)
	AddElement(/datum/element/organ_set_bonus, /datum/status_effect/organ_set_bonus/megacarp)

/obj/item/organ/tongue/megacarp/on_mob_insert(mob/living/carbon/tongue_owner, special, movement_flags)
	. = ..()
	if(!ishuman(tongue_owner))
		return
	var/mob/living/carbon/human/human_receiver = tongue_owner
	if(!human_receiver.can_mutate())
		return
	var/datum/species/rec_species = human_receiver.dna.species
	rec_species.update_no_equip_flags(tongue_owner, rec_species.no_equip_flags | ITEM_SLOT_MASK)

/obj/item/organ/tongue/megacarp/on_bodypart_insert(obj/item/bodypart/limb)
	. = ..()
	limb.unarmed_damage_low = 15
	limb.unarmed_damage_high = 20
	limb.unarmed_effectiveness = 20

/obj/item/organ/tongue/megacarp/on_mob_remove(mob/living/carbon/tongue_owner)
	. = ..()
	if(!ishuman(tongue_owner))
		return
	var/mob/living/carbon/human/human_receiver = tongue_owner
	if(!human_receiver.can_mutate())
		return
	var/datum/species/rec_species = human_receiver.dna.species
	rec_species.update_no_equip_flags(tongue_owner, initial(rec_species.no_equip_flags))

/obj/item/organ/tongue/megacarp/on_bodypart_remove(obj/item/bodypart/head)
	. = ..()

	head.unarmed_damage_low = initial(head.unarmed_damage_low)
	head.unarmed_damage_high = initial(head.unarmed_damage_high)
	head.unarmed_effectiveness = initial(head.unarmed_effectiveness)

/obj/item/organ/tongue/megacarp/on_life(seconds_per_tick, times_fired)
	. = ..()
	if(owner.stat != CONSCIOUS || !prob(0.1))
		return
	owner.emote("cough")
	var/turf/tooth_fairy = get_turf(owner)
	if(tooth_fairy)
		new /obj/item/knife/carp(tooth_fairy)

/obj/item/knife/carp
	name = "carp tooth"
	desc = "Looks sharp. Sharp enough to poke someone's eye out. Holy fuck it's big."
	icon_state = "carptooth"

///carp brain. you need to occasionally go to a new zlevel. think of it as... walking your dog!
/obj/item/organ/brain/megacarp
	name = "mutated megacarp-brain"
	desc = "Megacarp DNA infused into what was once a normal brain."

	icon = 'icons/map_icons/items/_item.dmi'
	icon_state = "/obj/item/organ/brain/carp"
	post_init_icon_state = "brain"
	greyscale_config = /datum/greyscale_config/mutant_organ
	greyscale_colors = CARP_COLORS

	///Timer counting down. When finished, the owner gets a bad moodlet.
	var/cooldown_timer
	///how much time the timer is given
	var/cooldown_time = 10 MINUTES

/obj/item/organ/brain/megacarp/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/organ_set_bonus, /datum/status_effect/organ_set_bonus/megacarp)
	AddElement(/datum/element/noticable_organ, "seem%PRONOUN_S unable to stay still.")

/obj/item/organ/brain/megacarp/on_mob_insert(mob/living/carbon/brain_owner)
	. = ..()
	cooldown_timer = addtimer(CALLBACK(src, PROC_REF(unsatisfied_nomad)), cooldown_time, TIMER_STOPPABLE|TIMER_OVERRIDE|TIMER_UNIQUE)
	RegisterSignal(brain_owner, COMSIG_MOVABLE_Z_CHANGED, PROC_REF(satisfied_nomad))

//technically you could get around the mood issue by extracting and reimplanting the brain but it will be far easier to just go one z there and back
/obj/item/organ/brain/megacarp/on_mob_remove(mob/living/carbon/brain_owner)
	. = ..()
	UnregisterSignal(brain_owner, COMSIG_MOVABLE_Z_CHANGED)
	deltimer(cooldown_timer)

/obj/item/organ/brain/megacarp/get_attacking_limb(mob/living/carbon/human/target)
	return owner.get_bodypart(BODY_ZONE_HEAD)

/obj/item/organ/brain/megacarp/proc/unsatisfied_nomad()
	owner.add_mood_event("nomad", /datum/mood_event/unsatisfied_nomad)

/obj/item/organ/brain/megacarp/proc/satisfied_nomad()
	SIGNAL_HANDLER
	owner.clear_mood_event("nomad")
	cooldown_timer = addtimer(CALLBACK(src, PROC_REF(unsatisfied_nomad)), cooldown_time, TIMER_STOPPABLE|TIMER_OVERRIDE|TIMER_UNIQUE)

/// makes you cold resistant, but heat-weak.
/obj/item/organ/heart/megacarp
	name = "mutated megacarp-heart"
	desc = "Megacarp DNA infused into what was once a normal heart."

	icon = 'icons/map_icons/items/_item.dmi'
	icon_state = "/obj/item/organ/heart/carp"
	post_init_icon_state = "heart"
	greyscale_config = /datum/greyscale_config/mutant_organ
	greyscale_colors = CARP_COLORS

	organ_traits = list(TRAIT_RESISTCOLD, TRAIT_RESISTLOWPRESSURE)

/obj/item/organ/heart/megacarp/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/noticable_organ, "skin has small patches of scales growing on it.", BODY_ZONE_CHEST)
	AddElement(/datum/element/organ_set_bonus, /datum/status_effect/organ_set_bonus/megacarp)

#undef CARP_ORGAN_COLOR
#undef CARP_SCLERA_COLOR
#undef CARP_PUPIL_COLOR
#undef CARP_COLORS
