# Neovim cheatsheet

`q` closes this window. `<leader>` is Space. Press it and wait: which-key lists every
custom key. New to vim? Run `:Tutor` once (about 30 minutes, built in).

## The grammar

Commands are **operator + motion** or **operator + text object**, with an optional count:

| Keys  | Means                            |
| ----- | -------------------------------- |
| `dw`  | delete to the next word          |
| `c$`  | change to the end of the line    |
| `yip` | yank (copy) inside the paragraph |
| `ci"` | change inside the quotes         |
| `da(` | delete around the parentheses    |
| `3dd` | delete 3 lines                   |
| `.`   | repeat the last change           |

Operators: `d` delete, `c` change (delete and insert), `y` yank, `>` / `<` indent,
`=` auto-indent, `gU` / `gu` upper / lower case. Doubling one acts on the line: `dd`, `yy`, `>>`.

## Moving

| Keys            | Moves to                                             |
| --------------- | ---------------------------------------------------- |
| `h` `j` `k` `l` | left, down, up, right                                |
| `w` `b` `e`     | next word start, previous word start, word end       |
| `0` `^` `$`     | line start, first non-blank, line end                |
| `gg` `G` `42G`  | first line, last line, line 42                       |
| `f x` / `t x`   | onto / before the next `x` on the line (`;` repeats) |
| `%`             | matching bracket                                     |
| `{` `}`         | previous / next blank line (paragraph)               |
| `C-d` `C-u`     | half a page down / up                                |
| `zz`            | centre the screen on the cursor                      |
| `C-o` `C-i`     | jump back / forward (after `gd`, searches, `G`)      |

## Inserting

| Keys    | Starts inserting            |
| ------- | --------------------------- |
| `i` `a` | before / after the cursor   |
| `I` `A` | at the line start / end     |
| `o` `O` | on a new line below / above |
| `Esc`   | back to normal mode         |

Completion menu (blink.cmp): `C-n` / `C-p` select, `C-y` accept, `C-e` close, `C-Space` open.

## Editing

| Keys          | Does                                    |
| ------------- | --------------------------------------- |
| `x`           | delete the character                    |
| `r x`         | replace the character with `x`          |
| `p` `P`       | paste after / before                    |
| `u` `C-r`     | undo / redo                             |
| `J`           | join the next line onto this one        |
| `v` `V` `C-v` | visual select: characters, lines, block |
| `gv`          | reselect the last selection             |

## Multiple cursors

Place cursors, then edit as usual: inserts and normal commands happen at every cursor,
and `u` undoes them all at once.

| Keys            | Does                                               |
| --------------- | -------------------------------------------------- |
| `⌥↑` `⌥↓`       | add a cursor here, move up / down                  |
| `C-n`           | add a cursor here, jump to the next match of word  |
| `zq*`           | a cursor on every match of the word                |
| `V` … `Q`       | a cursor on each selected line                     |
| `Q`             | toggle a cursor at this spot                       |
| `C-l`           | clear all cursors (`gQ` brings them back)          |

## Search and replace

| Keys            | Does                                             |
| --------------- | ------------------------------------------------ |
| `/text` `?text` | search forward / backward, `n` `N` next / prev   |
| `*`             | search the word under the cursor                 |
| `Esc`           | clear the search highlight (custom)              |
| `:%s/old/new/g` | replace in the whole file (`/gc` asks each time) |

## Text objects (mini.ai)

Use them after an operator or `v`: `i` = inside, `a` = around.

| Object              | Selects                                  |
| ------------------- | ---------------------------------------- |
| `w` `p`             | word, paragraph                          |
| `(` `[` `{` `b`     | brackets (`b` = any kind)                |
| `"` `'` `` ` `` `q` | quotes (`q` = any kind)                  |
| `f`                 | function call: `daf` deletes `foo(a, b)` |
| `a`                 | argument: `cia` changes one argument     |
| `t`                 | HTML / XML tag                           |

Add `n` / `l` to target the next / last one: `cin"` changes inside the next quotes.

## Surround (mini.surround)

| Keys          | Does                             |
| ------------- | -------------------------------- |
| `saiw"`       | surround the word with `"`       |
| `sa` (visual) | surround the selection           |
| `sd"`         | delete the surrounding `"`       |
| `sr"'`        | replace surrounding `"` with `'` |

`)` adds tight brackets, `(` adds them with inner spaces. `s` on its own now waits for
the timeout before acting: use `cl` instead.

## Files and buffers

| Keys            | Does                                     |
| --------------- | ---------------------------------------- |
| `:w` `:q` `:wq` | save, quit, both (`!` forces)            |
| `<leader>space` | find files (smart)                       |
| `<leader>ff`    | find files                               |
| `<leader>fg`    | grep the project                         |
| `<leader>fb`    | open buffers                             |
| `<leader>fr`    | recent files                             |
| `<leader>e`     | mini.files explorer, on the current file |
| `<leader>t`     | Snacks file tree sidebar                 |

In a picker: type to filter, `C-n` / `C-p` move, `Enter` open, `Esc` close.

### mini.files

| Keys       | Does                                                     |
| ---------- | -------------------------------------------------------- |
| `l` / `h`  | open the file or folder / go up                          |
| `L` / `H`  | open a file and close / go up and hide the right columns |
| edit lines | rename, `dd` delete, `o` + `name/` new folder            |
| `=`        | show the pending changes and apply them                  |
| `q`        | close                                                    |
| `g?`       | help                                                     |

## Windows

| Keys            | Does                                        |
| --------------- | ------------------------------------------- |
| `C-w v` `C-w s` | split vertically / horizontally             |
| `C-w h/j/k/l`   | move to the window left / down / up / right |
| `C-w q`         | close the window                            |

## Code (LSP)

| Keys         | Does                                |
| ------------ | ----------------------------------- |
| `gd`         | go to definition (`C-o` comes back) |
| `gr`         | references                          |
| `K`          | hover docs                          |
| `<leader>ca` | code action                         |
| `<leader>rn` | rename the symbol                   |
| `[d` `]d`    | previous / next diagnostic          |

## Git

| Keys         | Does           |
| ------------ | -------------- |
| `<leader>gg` | lazygit        |
| `<leader>gd` | git diff hunks |

## Kubernetes

| Keys        | Does             |
| ----------- | ---------------- |
| `<leader>k` | lfk (k8s TUI)    |

## Claude Code

Run `/ide` in Claude first.

| Keys         | Does                                    |
| ------------ | --------------------------------------- |
| `<leader>as` | send the file (or the visual selection) |
| `<leader>aa` | accept Claude's diff                    |
| `<leader>ad` | reject Claude's diff                    |

## Other

| Keys        | Does                                          |
| ----------- | --------------------------------------------- |
| `<leader>n` | toggle relative line numbers                  |
| `<leader>?` | this cheatsheet                               |
| `qa` … `q`  | record a macro in register `a`, `@a` plays it |
