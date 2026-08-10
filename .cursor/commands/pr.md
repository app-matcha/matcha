## PR Description

Act as a senior developer describing the changes to a human reviewer that knows the codebase but not the changes.
Dont add a title to the PR description just start with the description paragraph.
Dont use emojis just plain text.
Dont tick the checkboxes of the checklist, nor the related issues.
Based on the result of `git diff staging... --no-merges`, generate a super concise PR description following the structure below as markdown file called `generated-pr-description.md`.

<!-- Brief description of the purpose of this PR -->

## Checklist
<!--
* [ ] **Self-Review:** I have reviewed my own code for logic, naming, and readability.
* [ ] **Review Suggestions:** I applied relevant suggestions from **Bugbot** or other tools.
* [ ] **Clean Code:** No commented-out code, `console.log`s, or debug statements.
* [ ] **Logging:** I have added logging with proper levels where applicable.
* [ ] **Unit Tests:** New/existing tests pass locally.
* [ ] **Integration/Manual Test:** I have verified the fix/feature in a dev environment.
* [ ] **Edge Cases:** I've considered and tested for edge cases.
* [ ] **Migrations:** If schema has changed, I have created and tested the migration.
-->

##  Related Issues
<!-- 
List related issues using keywords:
* **Closes #123**
or 
* **Related to #123**
-->

## What Changed
<!-- 
Describe the changes you made.
Be clear and concise.
-->

## What to Test
<!-- 
Explain how reviewers can verify the changes.
Provide steps, expected results, edge cases, etc. -->

## Screenshot / Video
<!-- 
Attach screenshots, GIFs, or videos if applicable.
Drag & drop files or paste images here.
-->
