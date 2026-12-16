
## Working within a small context

You run on a local model with a context of about 64K tokens, and it fills quickly.

- Find code with `grep -rn` / `find` before opening files, then read only the lines you need (`sed -n 'START,ENDp' file`). Never read a whole large file.
- Never read lockfiles, `dist/`, `node_modules/`, generated files or migrations you are not changing.
- Pipe long command output through `tail -n 60` (tests, lint, typecheck). If something fails, read only the failing part.
- Make one change at a time and check it before the next.
- If the task needs a broad change across many files, stop with `FACTORY: BLOCKED too broad for this agent` instead of pushing through.
