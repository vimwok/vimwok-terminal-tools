# vimwok-terminal-tools

Native terminal windows and tasks with per-project reuse. The floating terminal uses the modal layout from vimwok-editor-core.

```lua
require("nvim_terminal_tools").setup()
```

Use `toggle("float")`, `toggle("horizontal")` or `toggle("vertical")`. Configure `new_shell = true` for a fresh shell each time. A `python` function can select the interpreter for `run("python")` and Django tasks.

<!-- package-keys -->
## Developer profile shortcuts

`<leader>` is Space.

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>rf` | n | Floating terminal |
| `<leader>rh` | n | Horizontal terminal |
| `<leader>rv` | n | Vertical terminal |
| `<leader>rp` | n | Python REPL |
| `<leader>rn` | n | Node REPL |
| `<leader>rd` | n | Django shell |
| `<leader>rr` | n | Django development server |

#### Terminal buffers

| Key | Mode | Action |
| --- | --- | --- |
| `<C-\><C-n>` | t | Return to Normal mode; native window commands then work |
<!-- /package-keys -->
