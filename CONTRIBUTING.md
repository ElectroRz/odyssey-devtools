# Contributing

Thanks for helping improve Odyssey DevTools.

- Open a GitHub issue describing the problem, expected behavior, and a minimal reproducible Studio setup. Avoid sharing private place files or confidential code.
- Keep audit rules read-only and make heuristics explicit. Prefer low-noise, actionable findings.
- Add automated tests for new or changed audit rules and validate the generated model.
- Test Studio UI or API changes in a blank place and describe the manual result in your pull request.
- Run `lua tests/test_audit.lua`, `python scripts/build.py`, and `python tests/test_build.py` before submitting.
- Submit contributions under the project's MIT license.

## Skill changes

Register each skill and its sorted file list in skills.json and update the [catalog](docs/SKILLS.md). Keep optional guides in references/ using lowercase hyphenated Markdown filenames. Link them directly from SKILL.md only where needed. Use synthetic, redistributable fixtures and identify missing tool or device coverage. Do not submit benchmark conclusions without paired evidence.

Edit only the canonical files under `.agents/skills`. Use a one-line double-quoted description with a concrete activation condition. Keep the three numbered steps, pitfalls, acceptance checks and official reference. Run `python scripts/skills.py --sync` to replace generated Claude copies. Review both trees and run the [automated checks](README.md#automated-tests). Include a sample request and a case where the skill should stay inactive.

Follow [SECURITY.md](SECURITY.md) for private reports.
