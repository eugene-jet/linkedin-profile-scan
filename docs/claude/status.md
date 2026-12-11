# LinkedIn profile scan — status

Updated: 2026-12-11. This is where the project stands and what comes next. The session-start hook prints the "Next steps" section below at the start of every Claude Code session, so whoever finishes a step updates this file in the same pull request.

## Next steps

Nothing is in progress: there are no open pull requests or issues, and `main` carries version 1.1.1. Since 2026-09-10 the only commits on `main` are the weekly snapshots that the "Traffic history" workflow writes to `traffic-history.csv` every Monday on its own.

A new task starts with the `task-kickoff` skill; once Eugene confirms its brief, its steps go into this section.

## Where things are

| What | Where |
| --- | --- |
| The skill | [skills/linkedin-profile-scan/SKILL.md](../../skills/linkedin-profile-scan/SKILL.md) |
| Scoring rubric, the source of truth for the band table | [references/profile-rubric.md](../../skills/linkedin-profile-scan/references/profile-rubric.md) |
| What each input route can see, the source of truth for the visibility matrix | [references/reading-a-profile.md](../../skills/linkedin-profile-scan/references/reading-a-profile.md) |
| Report template | [assets/report-template.html](../../skills/linkedin-profile-scan/assets/report-template.html) |
| Plugin and marketplace manifests, each with the version | [.claude-plugin/](../../.claude-plugin/) |
| What is duplicated on purpose, and the checks before pushing | [CLAUDE.md](../../CLAUDE.md) |

## Done

- 2026-09-03: the skill was packaged for public installation (#1).
- 2026-09-04: the Ukrainian README was renamed to `README.ua.md`, the contributor invariants were documented, recommendations and searchability became scored metrics, and the gaps a first-time user would hit were closed (#2–#8).
- 2026-09-07: the report shows every metric with its evidence and pairs before and after for Experience, and a weekly traffic snapshot workflow was added (#9–#11).
- 2026-09-10: a live sample report and its preview in both READMEs (#12).
