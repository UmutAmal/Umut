# Merge Meme Market

## Public Title

- `Merge Meme Market`

## Working Directory Note

The repository folder keeps the historical slug `merge-shitpost-market`, but the shipping and store-safe game name is `Merge Meme Market`.

## Concept

Mission-based merge game with low-input progression and strong collectible payoff.
The retention model is a campaign of `360` goals rather than a tiny endless sandbox.

## V1 Structure

- `18` districts
- `20` missions per district
- `360` total missions
- `5x5` merge board
- `180` planned original item icons across item tiers and branches
- Goal templates: target item, move limit, locked cells, rush order, economy push

## First Vertical Slice

- Main menu
- Stage select
- First `5` playable missions
- Local progress save
- Goal-aware merge loop with distinct mission rules
- Authored bonus cash and mission-specific clear checks
- Locked-cell unlocking, rush-order progress, and economy-push cash targets
- District reward loop with board skin + badge unlocks
- Menu-side progress summary, preview detail, and next reward target
- Runtime language toggle: `English` / `Turkish`

## Data Model

- `godot/data/game_config.json`
- `godot/data/stages.json`
- `godot/data/localization.json`
- `godot/data/content_catalog.json`
- `godot/data/asset_manifest.json`
- `godot/scripts/main.gd`

Mission metadata is now generated through repo scripts and includes per-mission authored fields such as:
- `spawn_cap`
- `reserve_moves_required`
- `cash_target`
- `unlock_merge_goal`
- `bonus_cash_reward`
- `theme_id`
- `shelf_style`
- `poster_motif`
- `counter_prop`
- `music_cue`

## Localization

- Runtime languages: `English`, `Turkish`
- Shared strings: `godot/addons/umuty_core/resources/localization/common.json`
- Game strings: `godot/data/localization.json`

## Current Visual and Audio Pass

- District palettes now style the menu, board frame, posters, and cell cards
- Merge cells now present like badge-heavy collectible products rather than plain text tiles
- Merge cells now derive atlas-backed item family, rarity, and discovery stamp metadata from stage/district/slot state
- Live merges now create collection album stamps, trigger a receipt-stamp style burst, and persist those stamps into saved album pages on stage clear
- Successful merge moments now trigger a six-family celebration layer with receipt rain, snack pops, coupon chains, cart surges, gem sparks, and crate fireworks tied to stage goal, district, combo, tier, and board cell
- The live order queue now draws customer avatar/order mood profiles with archetype-specific portrait treatment, target item badges, progress pips, and fulfilled-state sparkle
- The scene now draws storefront dressing and six-family district market shelf ambience behind the board for better screenshot quality
- The scene now adds a six-family order fulfillment counter with checkout scan, rush bag lane, delivery scooter, VIP counter, recipe spotlight, and district reward counter props tied to mission goals and district progress
- The board now draws a six-family item-chain showcase layer with receipt starter chains, snack upgrade paths, coupon combo ladders, cart delivery routes, premium gem tracks, and crate unlock stacks tied to mission goals, district, target tier, and restoration progress
- The board now draws a six-family item evolution showroom with receipt upgrade walls, snack taste towers, coupon prism paths, cart showroom lanes, gem vault displays, and crate reveal stages tied to mission goals, target tier, rush pressure, unlock pressure, and district restoration
- The board frame now draws a six-family district event megabooth layer with coupon popup stages, rush flash queues, premium case auctions, restock crate fairs, combo tasting tables, and district billboard festivals tied to mission goals, target tier, district restoration, and live progress
- The header scene now draws a six-family customer reaction vignette with patient pickers, rush stacks, combo cheers, premium inspectors, restock waves, and district fanfare beats tied to mission goals and district pressure
- The board frame now draws a six-family district delivery parade with checkout runners, scooter drops, coupon batons, gem guards, restock loaders, and district floats tied to goal type, order pressure, target tier, district restoration, and live progress
- Procedural loop music and merge feedback SFX now run from per-game files under `godot/audio`
- `merge_event_booth` now adds three internal-original megabooth stingers; `91` generated stages use this cue at stage start, and shop upgrades, rush-order completions, and high combo reward beats route through it without double-triggering in the same merge frame

## Premium Visual Upgrade Status

- Uses the shared `premium_canvas.gd` helper.
- Market view now has gradient lighting, storefront glass panels, shelf products, poster panels, soft glows, and stronger board framing.
- Merge cells keep the existing button system but now receive stronger shadow and border treatment so the board feels more like a product display.
- Album shelf cards now show saved pages plus live run discoveries, so the board has a visible collection loop instead of only momentary merge feedback.
- Customer order cards now use deterministic stage/district/order profiles; gameplay smoke verifies `customer_order_profile_sample` with `5` profiles, `5` archetypes, `4` moods, and atlas-backed avatar cells.
- Merge celebration profiles are now smoke-verified through `merge_celebration_profile_sample`; the latest pass covered `144` profiles, all `6` celebration families, `2511` particles, `789` ribbons, and `max_spotlights: 6`.
- Market shelf ambience profiles now derive six district storefront families from goal type, shelf style, poster motif, counter prop, district, target tier, and restoration progress: receipt wall, snack stack, coupon carousel, cart lane, gem case, and crate loading.
- Gameplay smoke now verifies `market_shelf_ambience_sample`; the latest pass covered `144` stage profiles, all `6` families, `2641` props, `513` signs, `429` premium cases, `8` districts, all `5` goal types, and all `6` shelf styles.
- Order fulfillment counter profiles now derive six service-lane families from stage position, goal type, rush orders, target tier, district, and storefront restoration: checkout scan, rush bag lane, delivery scooter, VIP counter, recipe spotlight, and district reward counter.
- Gameplay smoke now verifies `order_fulfillment_counter_sample`; the latest pass covered `144` stage profiles, all `6` families, `2084` props, `634` tickets, `max_badges: 7`, `144` rush profiles, `7` reward profiles, `95` recipe profiles, all `5` goal types, and all `8` districts.
- Item-chain showcase profiles now derive six board-route families from goal type, district, target tier, stage position, and restoration progress: receipt starter chain, snack upgrade path, coupon combo ladder, cart delivery route, premium gem track, and crate unlock stack.
- Gameplay smoke now verifies `item_chain_showcase_sample`; the latest pass covered `144` stage profiles, all `6` families, `2369` chain nodes, `2225` links, `max_badges: 8`, `97` premium profiles, `29` rush profiles, `29` unlock profiles, all `5` goal types, and all `8` districts.
- Item evolution showroom profiles now derive six collectible display families from goal type, rush orders, target tier, district, stage position, restoration progress, and live goal progress: receipt upgrade wall, snack taste tower, coupon prism path, cart showroom lane, gem vault display, and crate reveal stage.
- Gameplay smoke now verifies `item_evolution_showroom_sample`; the latest pass covered `144` stage profiles, all `6` families, `6495` showroom nodes, `1193` badges, `max_spotlights: 8`, `115` premium profiles, `144` rush profiles, `42` reward profiles, `87` vault profiles, `36` crate profiles, `36` coupon profiles, all `5` goal types, and all `8` districts.
- District event megabooth profiles now derive six board-frame shop event families from goal type, rush orders, target tier, district, stage position, restoration progress, live goal progress, and combo state: coupon popup stage, rush flash queue, premium case auction, restock crate fair, combo tasting table, and district billboard festival.
- Gameplay smoke now verifies `district_event_megabooth_sample`; the latest pass covered `144` stage profiles, all `6` families, `7181` event nodes, `951` booths, `3059` shoppers, `max_sign_count: 11`, `max_spotlights: 9`, `144` rush profiles, `85` premium profiles, `57` restock profiles, `36` combo profiles, `54` coupon profiles, `42` district profiles, all `5` goal types, and all `8` districts.
- The district event megabooth now also draws `merge_event_booth` audio-visual signatures: board-frame chime waves, speaker panels, meter bars, and booth cue arcs tied to stage audio metadata.
- Customer reaction vignette profiles now derive six stage-reaction families from goal type, rush orders, target tier, district, stage position, and restoration progress: patient picker, rush stack, combo cheer, premium inspector, restock wave, and district fanfare.
- Gameplay smoke now verifies `customer_reaction_vignette_sample`; the latest pass covered `144` stage profiles, all `6` families, `5228` reaction nodes, `1322` bubbles, `max_spotlights: 10`, `144` rush profiles, `85` premium profiles, `57` combo profiles, `29` restock profiles, `75` district profiles, all `5` goal types, and all `8` districts.
- District delivery parade profiles now derive six moving board-frame service families from goal type, rush orders, target tier, district, stage position, restoration progress, and live goal progress: checkout runner, scooter drop, coupon baton, gem guard, restock loader, and district float.
- Gameplay smoke now verifies `district_delivery_parade_sample`; the latest pass covered `144` stage profiles, all `6` families, `10236` parade nodes, `2399` packages, `2439` route nodes, `max_couriers: 9`, `144` rush profiles, `85` premium profiles, `29` restock profiles, `30` reward profiles, `29` checkout profiles, all `5` goal types, and all `8` districts.
- Board objective beacons now add live goal rings, tier pips, objective cell badges, and ticket strips around the board so target-item, rush, move-limit, economy, and locked-slot goals read visually without depending on text-only HUD copy.
- Objective momentum now adds board-cell route arrows, a target ghost item, progress stamps, and a board-bottom rail driven by live goal progress.
- The latest objective-momentum gameplay smoke passed `18` Merge steps in `1.059s` as part of the four-game `objective_momentum_runtime_final` run.
- Objective interaction guidance now scans the actual board for adjacent merge pairs, prioritizes high-value pairs near the target tier, draws merge arcs/arrowheads/cell glows, and previews the resulting item as an in-board ghost.
- The latest objective-interaction gameplay smoke passed `18` Merge steps in `1.011s` as part of the four-game `objective_interaction_runtime` run.
- Item state badges now add a second board-readability layer: adjacent-pair link dots/arcs, target-tier crowns, selected grips, recent-merge shards, board-peak rings, and tier pips appear directly on item icons.
- The latest state-readability gameplay smoke passed `18` Merge steps in `1.028s` as part of the four-game `state_readability_runtime_v2` run.
- Item action choreography now computes real board cascade profiles from orthogonal neighbors and draws kinetic orbits, second-merge target links, cascade depth pips, goal-ready completion marks, and outcome atlas chips.
- The focused `action_choreography_runtime` gameplay smoke passed `18` Merge steps in `1.015s`.
- Merge consequences now stage input, transformation, and outcome around the real merged cell, route live second-cascade opportunities to their board targets, and carry qualifying combo/order energy into the customer reaction scene.
- Item identity now adds eight material families, tier/rarity seams and labels, family-specific transformation fragments, and mood-driven customer arm/hand poses with inspect, carry, receipt, and celebration props.
- The focused `articulated_identity_runtime` smoke passed `18` Merge gameplay steps in `1.033s`.
- World physicality now adds animated board conveyor slats, rollers and scan beams, deterministic district packaging, and live selected/merged-item parcel transfer into the fulfillment chute.
- The focused `world_physicality_runtime_final` smoke passed `18` Merge gameplay steps in `1.026s`.
- Expressive follow-through now unwraps the last merged item in-place, turns completed-order progress into visible shelf stock, and carries animated receipt chains from fulfillment to the active customer slot.
- The focused `expressive_followthrough_runtime_final` smoke passed `18` Merge steps in `1.018s`.
- Market population now adds district-seeded vendor fixtures, tray-carrying staff, and order-scaled service carts moving through the live market floor.
- The focused `weather_population_faces_runtime_final` smoke passed `18` Merge steps in `1.047s`.
