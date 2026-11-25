# Chaos Street Arena Design Notes

## 1. Concept

`Chaos Street Arena` is a compact sandbox chaos game built around slapstick brawling, breakable props, reactive NPCs, and escalating missions inside small hand-authored maps.

The target feeling is:

- absurd
- clip-worthy
- replayable
- funny without depending on stolen memes

The humor comes from original archetypes, exaggerated reactions, dumb physics-style knockback, and chain-reaction systems. We do not use real meme faces, real brand mascots, real celebrities, or borrowed internet characters.

Core player actions:

- punch
- kick
- grab and throw props
- shove NPCs into objects
- trigger chaos events
- escape or survive after the situation gets out of control

Core world reactions:

- props break
- NPCs panic, fight back, cheer, flee, or call backup
- hazard systems turn on
- mission score rises with destruction and crowd chaos

## 2. Names

### Approved Store-Safe Main Name

- `Chaos Street Arena`

### Internal Alternate Names Kept For Future Use

- `Absurd City Brawl`
- `Panic Block Arena`
- `Trashfight Town`
- `Chaos Market Mayhem`

### Naming Direction

The shipping name should stay:

- store-safe
- funny but not vulgar
- easy to localize
- open to sequels, map packs, and event modes later

## 3. Map and Stage Structure

This is not planned as one giant open world.
It is planned as a modular sandbox campaign made from small dense maps.

### Mega Campaign Structure

- `18` sandbox maps
- `20` missions per map
- `360` total missions

### Example Map Themes

- Corner market
- Food court
- Apartment lobby
- Rooftop party
- Tiny gym
- Parking lot
- Arcade hall
- Back alley block
- Chaotic office floor
- Night street strip

### Mission Formula

Each mission happens in the same map family but changes one or more rule layers:

- destruction target
- NPC faction mix
- time pressure
- boss NPC
- escape condition
- combo score condition
- survive-wave condition

### Replay Structure

- first clear unlocks next mission
- medal score system encourages replay
- hidden prop interactions reward discovery
- later missions remix the same map with more hazards and denser NPC logic

## 4. Feasible MVP

The first playable vertical slice should be intentionally smaller than the full plan but fully representative.

### MVP Slice

- `1` map
- `5` missions
- `1` player character
- `4` NPC behavior types
- `8-10` breakable prop types
- `1` simple boss NPC
- local score and mission unlock save

### Minimum Gameplay Systems

- move, dash, punch, kick
- simple interact/grab/throw
- breakable prop health
- NPC state machine:
- idle
- panic
- hostile
- flee
- mission goal tracker
- chaos score
- retry and mission select flow

### Production-Safe Technical Direction

- top-down or slight angled 2.5D presentation
- fake ragdoll through knockback and squash/stretch, not full expensive physics ragdoll
- small maps with dense interactions instead of large empty environments
- vector-first art style with bold silhouettes and readable props

## 5. Long-Term Growth Plan

This project should be expandable without redoing the core systems.

### Expansion Paths

- new maps
- new NPC archetypes
- new boss encounters
- new prop families
- new hazard systems
- costume unlocks
- challenge mutators
- special event missions

### System Growth Targets

- faction relationships between NPC groups
- better combo scoring
- more environmental chain reactions
- more advanced crowd behavior
- optional sandbox free-play mode after campaign unlock

### Scope Guardrails

To keep this project finishable:

- no giant open world
- no online multiplayer
- no user-generated content
- no realistic destruction sim
- no dependency on licensed meme material

### Final Product Shape

The ideal finished shape is:

- short-session chaos
- deep replay value
- expandable mission packs
- highly clipable moments
- low legal risk because all content remains original and in-repo

## Localization Target

The project should ship with:

- `English`
- `Turkish`

All mission names, UI text, prop labels, NPC archetype names, and tutorial prompts should be routed through the same bilingual localization pipeline used by the other Umuty games.
