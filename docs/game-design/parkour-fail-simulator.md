# Parkour Fail Simulator Design Notes

## Pillars

- Instant retry rhythm
- Funny, readable fail states
- Modular course parts that scale to a large campaign
- Low production overhead with strong replay value

## Stage Formula

- `8` zones
- `15` stages per zone
- Every zone introduces one new obstacle family and one fail gimmick
- Medal targets reward cleaner routing and replay

## Vertical Slice Scope

- Zone 1 stages 1-5 are the first playable set
- Remaining `115` stages are generated data entries so the campaign structure already exists

## Retention Hooks

- Bronze, silver, gold clear targets
- Costume unlock thresholds
- Retry speed and fail comedy as the core loop
