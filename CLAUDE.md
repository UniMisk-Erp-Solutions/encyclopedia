# Mandatory Documentation Rule

Whenever you complete a task, implement a feature, make a significant code change
or add a section to the project, follow this before finishing your response.
Do it without being reminded.

1. **Feature file.** Create a `.md` file named after the feature or change (for
   example `docs/feature-name.md`) with its purpose, technical details and
   implementation steps. Save it in the workspace. If a server path is
   accessible within the workspace environment, save a duplicate there too.
2. **Brief index.** In `docs/index.md`, add a bullet linking to the new file,
   with a 1-2 sentence summary of what it is about.
3. **Detailed index.** In `detailed_index.md`, add a full entry: what the file
   covers, how the feature works, its purpose and how it interacts with the rest
   of the system.
4. **Keep them in step.** Update `docs/index.md` and `detailed_index.md` together
   whenever any `.md` file is added or changed.

All paths are relative to this folder, `nal_sarovar_kiosk`.
