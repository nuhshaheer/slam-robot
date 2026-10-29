# Session YYYY-MM-DD: TOPIC

**Date:** YYYY-MM-DD
**Session ID:** CLAUDE_SESSION_ID (or "unknown")
**Agent:** Claude Code, model name
**Log status:** draft or final. If /wrap runs again in the same session, it updates this file instead of creating a new one.

<!--
Rules for this log (keep these comments; they do not render):
- Record only what actually happened in this session. Mark anything uncertain as uncertain.
- Use the status words from CLAUDE.md: Verified, Implemented (unverified), In progress,
  Planned, Blocked, Tentative.
- Write "None" in a section that does not apply. Never delete a section; check_docs.sh
  requires every heading below, spelled exactly as shown.
- Never claim hardware was verified unless it was tested on the physical hardware.
-->

## Starting state and objective
<!-- What the project looked like at the start (link the previous session log if useful) and what this session set out to do. -->

## Work completed
<!-- Bullet list of what was actually done, each with its verification status. -->

## Files created or modified
<!-- Path, plus one line on what changed. Include renames and deletions. -->

## Technical details
<!-- Enough detail to reproduce or understand the implementation: design choices, data formats, pin numbers, dimensions, parameters. -->

## Commands and configuration changes
<!-- Commands that were run (and where), plus settings or configuration that changed. -->

## Tests and results
<!-- Exactly what was run and the outcome (pass/fail counts, measured values). Say what was not tested and why. -->

## Hardware experiments and measurements
<!-- Physical tests and measured values with units and method. "None" if no hardware was involved. -->

## Bugs and troubleshooting
<!-- Problems found, symptoms, what was tried, what fixed them (or that they are still open). -->

## Failed approaches
<!-- What was tried and abandoned, and why, so the next agent does not repeat it. -->

## Decisions
<!-- Decisions made or changed, with alternatives considered. Link the DECISIONS.md IDs (D-NNN). -->

## Open questions and blockers
<!-- Unanswered questions and anything blocking progress, including what the user must do. -->

## Remaining work
<!-- What is left from this session's objective. -->

## Recommended next task
<!-- The single most useful first task for the next agent, and how to verify it is done. -->

## Commit
<!-- Local commit hash(es) for this session's work, or "Not committed yet: changes left in the working tree for the user to review, commit and push." -->
