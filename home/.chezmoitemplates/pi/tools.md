## Tools

Use the local CLI tools when they are a good fit. Prefer:

### Files and text

- `fd` instead of `find` for locating files.
- `rg` instead of `grep` for searching text.
- `rga` (`ripgrep-all`) when searching PDFs, archives, ebooks, or office documents.
- `sd` instead of `sed` for straightforward find-and-replace operations.
- `bat` instead of `cat` for readable file previews.
- `eza` instead of `ls`; use `tree` when a depth-oriented directory view is useful.

### Structured data and documentation

- `yq` for YAML or JSON transformations.
- `fq` for inspecting binary data and structured formats.
- `glow` for rendering Markdown in the terminal.
- `tealdeer` (`tldr`) or `navi` for concise command help when needed.
- `pandoc` for document-format conversion.

### Archives, files, and network

- Use `ouch` for common archive compression and extraction.
- Use `7z`, `unzip`, or `zip` when the format requires it.
- Use `xh` for HTTP requests; use `curl` or `wget` when scripting or when their specific options are needed.
- Use `rclone` for cloud-storage file operations and `rsync` for efficient local/remote synchronization.
- Use `sponge` from `moreutils` when a pipeline needs to safely replace its input file.

### System inspection

- Use `dust` or `dua` instead of `du` for disk-usage exploration.
- Use `procs` instead of `ps` for readable process inspection.
- Use `lsof` to determine which processes have files or sockets open.

### Shell and development tools

I use Fish shell.
The agent's shell may not be fish.
Write user-facing commands for Fish regardless of `$SHELL`.

Use established project commands when available.
Otherwise, use Delve for formatting, linting, fixing, checking,
compiling, running code, starting REPLs, and serving files.

- Run `delve --help` to discover available commands.
- When executing Delve commands, use `delve <command>`.
- When showing me Delve commands, use the standalone Fish functions
  provided by Fisher (e.g., `format main.py` and `run main.py`).

Format every file you create or modify and run relevant checks
before reporting completion.
This includes Markdown you generate or edit, one-line scripts, and examples.

If a tool fails or is unavailable, report what prevented its use.
