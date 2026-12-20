my dotfiles.

## Debian/Ubuntu (bash)
Works on WSL, desktop and servers. Run `bash setup_linux.sh` and open a new terminal. It adds:
- Grey fish-style suggestions and syntax highlighting (ble.sh). Right arrow accepts.
- Case-insensitive Tab completion that lists matches on the first Tab (`.inputrc`).
- Up/Down search history for what you've typed so far.
- fzf: Ctrl+R history, Ctrl+T files, Alt+C cd, `**<Tab>` fuzzy paths.
- Julia via juliaup (`julia`, `juliaup update`).
- Completions for gh, uv, uvx, fnm, rg, juliaup, fd and bat. Re-run the script after updating them.
- A single-line starship prompt.
