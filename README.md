# prgym

Practice for the AI-assisted coding round where you act as the new maintainer of an unfamiliar open-source library: review four pull requests from outside contributors, decide each one, and get one into mergeable shape, using Claude Code.

`prgym` generates a fresh scenario you have not seen, records you working through it, and scores the run with evidence.

## The loop

```
prgym new                 # builds a scenario without showing it to you (20 to 30 min; start it and walk away)
prgym start               # starts the clock, the voice recording and a local review site
cd work/001-<name> && claude
...                       # do the round; talk out loud
prgym stop                # stops recording, collects your Claude Code session and the repo state
prgym score               # scores it and opens the feedback report
```

`prgym history` shows scores over time. `prgym doctor` checks the setup.

## What a scenario is

An invented library in `work/<id>-<name>/` with real history, tests, a CONTRIBUTING file, and four pull request branches by invented contributors. Each scenario draws four kinds of pull request from a catalogue (`prgym catalog` lists them; reading it is studying, not cheating). Which four, and what is wrong with each, is sealed in `.keys/` until you score.

Before a scenario is handed to you it has to pass `verify`: the suite is green on main, every listed fix has a hidden test that fails on the contributor's branch and passes with a reference fix, and nothing in the code, history or PR text gives the exercise away.

Options: `prgym new --lang python|javascript|ruby|go|rust --difficulty 1|2|3 --minutes 60 --topics ai|general`. `--topics ai` (the default) builds the library around applied-AI plumbing (messages APIs, streaming and latency, agent loops, tool use, permissions, prompt caching, MCP-style servers) and draws its flaws from those areas' failure modes (hallucinated tool calls, prompt injection, refusals, unintended actions). `general` uses any small library.

## During a run

- **Pull requests** are at the review site `prgym start` opens (it prints the address): description, conversation, commits, diff. Click a line number to attach a comment; submit a review to approve, request changes or close.
- The same thing from the terminal, for you or for Claude: `prgym pr list | view N | diff N | checkout N | comment N --body ... | review N --approve|--request-changes|--close --body ...`. The repo's `.pulls/README.md` explains this, so Claude can find it.
- **Voice** is recorded with ffmpeg and transcribed locally with whisper.cpp. `prgym mics` lists microphones; `prgym start --mic N` picks one; `--no-voice` skips it.
- You get a notification at ten minutes left and at time.
- `claude --safe-mode` runs Claude Code without your own plugins, skills, hooks and CLAUDE.md, which is closer to a stock interview machine. It also skips the repo's own agent config, so read that by hand.

To retry a scenario: `prgym start 001 --reset`.

## What gets scored

`prgym stop` builds one timeline from three sources: what you said, what you typed to Claude Code and what it did (from the session log in `~/.claude/projects/`), and what you posted and committed. It also runs the suite and the hidden test against any branch you changed.

`prgym score` gives that, plus the answer key, to Claude and gets back seven scores from 0 to 4:

| Dimension | Weight | Looks at |
|---|---|---|
| Orientation and setup | 10 | Fast, accurate picture of the repo; green baseline; checked the agent environment |
| Triage accuracy | 20 | Right decision per PR; issues found by severity; no invented problems |
| Verification and evidence | 20 | Reproduced, ran branches, checked Claude's claims, caught its mistakes |
| Directing Claude | 15 | Prompts with intent, context, constraints and a check; sensible delegation; steering |
| Fix-up quality | 15 | Good choice of PR; hidden test and suite pass; minimal, in the contributor's direction |
| Maintainer communication | 10 | Specific, kind, prioritised comments; a clear decision; restraint |
| Narration and time | 10 | Thinking aloud; every PR decided; finished inside the limit |

The report has the evidence per dimension, a per-PR table of what you found and missed, time-stamped moments, rewrites of your weakest prompts, the objective checks, your trend, and the answer key.

## Honest limits

- The format follows what you were told about this round and one public candidate report. Details such as the time limit are a guess; set `--minutes` to what you are told.
- The rubric and the score bands are this tool's own. Anthropic's rubric is not public. Trust the evidence and the trend more than the number.
- Scenarios are written by Claude and reviewed with Claude, so the reviewing agent may find the planted issues more easily than it would in a human-written repo. Difficulty 3 leans against that.

## What runs on your machine

- `prgym new` and `prgym score` run Claude Code headless (`claude -p`) on your account. Generation is allowed to run shell commands and edit files, and works inside this folder. Scoring can only read and write files in the run folder.
- Audio, transcripts and session copies stay in `runs/`. Scoring sends the timeline (which includes your transcribed narration) to Claude through Claude Code.
- The review site listens on 127.0.0.1 only.

## Setup

Needs Python 3.9+, git and Claude Code. For voice: `brew install ffmpeg whisper-cpp` and a whisper model file; put its path in `config.json` (copy `config.example.json`). Give your terminal Microphone access when macOS asks.
