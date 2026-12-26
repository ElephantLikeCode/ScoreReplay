# ScoreReplay

An offline MoonBit library for checking the evidence behind a contest leaderboard. This repository is in the **pre-application prototype** stage. It is not affiliated with a judge or a contest platform.

The first task is to make input records trustworthy. A single submission can have several revisions, an unresolved result, or no numeric score at all. A timestamp records when the submission was sent, not when the judge finished.

## Quick check

Use a stable MoonBit toolchain and run `moon check --deny-warn` and `moon test` from the repository root. No package dependencies or contest accounts are needed. Examples and tests use synthetic data only.

## Scope and provenance

The motivating question came from comparing provisional standings with different score-selection rules in an earlier programming competition. A previous one-off Python analysis motivated the question. This is a new, independent MoonBit design. No judge data, contestant records, prior solution code, or personal information is distributed here.

The intended next stage is a reusable ranking and explanation engine for a single higher-is-better task. It should compare best-positive and last-positive standings, explain exclusions, handle ties and corrections, and report unresolved results. No leaderboard prediction is implied.

OpenAI Codex assists with implementation, documentation, and testing. The competition proposal is separate from this repository.
