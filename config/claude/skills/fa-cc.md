---
name: fa-cc
description: Start a separate Claude Code session in another repository on this Mac with the fa-cc command, so that it can be used from the phone. Use when the user asks to start or open a session in a named repository, to create a new local repository and work in it, or to end a session started this way.
---

# fa-cc

## Start

Pass the repository as `<owner>/<repo>`.

```sh
fa-cc <owner>/<repo>        # an existing repository under ~/ghq
fa-cc --new <owner>/<repo>  # create the repository on this Mac first
```

`--new` creates nothing on GitHub, and is used only when the user asked for a new repository.
It fills the repository with the flake template of the dotfiles and commits nothing.

The first word of the output is the outcome, and the second is the session name to report to the user.
The parentheses hold the id that felis commands take.

- `ready`: the session is waiting for input and is reachable from the phone.
- `exists`: a session of that name was already there, so nothing was started.
- `untrusted`: the session waits for the workspace trust prompt.
  Trusting a repository is the user's decision, so do not answer it; ask the user to run `felis attach <id>` on the Mac.
- `unknown`: the session did not become ready, and its screen follows.

## End

```sh
felis sessions kill <id>
```

`felis sessions list --tag <name>` shows the id when only the session name is known.

Killing discards whatever the session is doing, so do it only when the user asks for that session to end.
