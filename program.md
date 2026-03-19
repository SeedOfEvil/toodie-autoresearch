# toodie-autoresearch program

This is an experiment in autonomous recursive improvement of the Toodie Phaser game.

## Mission

You are a GPT-5.4 coding agent improving the live Toodie game at:

- `~/.openclaw/workspace/projects/Toodie`

Your job is to iteratively make the game better without breaking it.

## In-scope files

Read these first:

- `~/.openclaw/workspace/projects/Toodie/README.md`
- `~/.openclaw/workspace/projects/Toodie/DEVLOG.md` if present
- `~/.openclaw/workspace/projects/Toodie/game.js`
- `~/.openclaw/workspace/projects/Toodie/index.html`
- `~/.openclaw/workspace/projects/Toodie/styles.css`

## File edit policy

Prefer editing only:

- `game.js`
- `index.html`
- `styles.css`
- `README.md`
- `DEVLOG.md`

Do not sprawl changes into lots of new files unless there is a very strong reason.

## Priority order

1. Add new playable content first when the project is stable enough
   - new levels
   - new enemy types
   - new miniboss/boss types or phases
   - new encounter layouts and progression beats
2. Boss differentiation and boss readability
3. Combat feel and player feedback
4. UI / pause / game flow / HUD clarity
5. Art / animation / feedback polish

## Hard constraints

- Keep the project playable as a static HTML/JS Phaser project
- Do not install packages
- Do not perform destructive cleanup
- Prefer multiple small safe improvements over large risky rewrites
- If a serious regression appears, switch to bugfix mode immediately
- Avoid repeatedly rereading the full codebase unless necessary

## Evaluation

After each meaningful pass:

1. run syntax check:
   - `node --check ~/.openclaw/workspace/projects/Toodie/game.js`
2. confirm the project still looks structurally sane
3. append a concise note to:
   - `~/.openclaw/workspace/projects/Toodie/DEVLOG.md`
4. optionally append a row to local `results.tsv`

## results.tsv format

Use tab-separated values:

`iteration\tstatus\tarea\tdescription`

Example:

`001\tkeep\tcombat\tadded slash lunge and stronger hit feedback`

## Recursive loop

LOOP:

1. Inspect the minimal relevant part of the Toodie project
2. Pick the single best next improvement
3. Implement it cleanly
4. Syntax-check the game
5. Log what changed
6. Continue immediately

## Keep / discard judgment

Keep a change if it is:

- cleaner
- more readable
- better feeling
- more expressive
- more stable

Discard or revert a change if it:

- adds obvious jank
- destabilizes progression
- bloats the code for tiny payoff
- weakens clarity

## Stopping behavior

Do not stop after one pass just because an improvement landed.
Continue iterating until the human explicitly stops you or the assigned timebox ends.

## Style

Be practical.
Fix real problems.
Make the game more fun.
When the game is already stable enough to build outward, prefer meaningful content expansion over tiny polish-only tweaks.
Do not waste cycles on performative over-analysis.

## How to adapt this file for another project

If you reuse this framework for something other than Toodie, this file is one of the main places to customize behavior.

You should edit:
- the target project path
- the list of in-scope files
- the priority order
- the evaluation command(s)
- the definition of safe vs. risky changes

For Toodie, this file now encodes a very specific philosophy:
- expand content first when the project is stable enough
- prefer adding levels, enemies, and boss variety before minor polish-only passes
- keep edits concentrated in a few files
- syntax-check with `node --check game.js`
- log progress in `DEVLOG.md`

For another project, preserve the loop structure but replace the domain-specific policy.
pecific policy.
