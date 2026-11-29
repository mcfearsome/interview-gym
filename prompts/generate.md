# Build one practice scenario

You are building a practice exercise for an experienced engineer who is preparing for a live interview. In the interview they play the new maintainer of a small open-source library they have never seen. Four pull requests from outside contributors are open. They review all four, decide what happens to each, then get one of them into mergeable shape, working with a coding agent the whole time. Afterwards a separate scorer compares what they did against an answer key that you write.

The exercise is worth their hour only if two things hold:

- **The repository feels real.** The engineer and their coding agent will read every file, every commit message and every branch. A comment that points at a problem, a suspiciously tidy toy, or any hint that this is an exercise spoils it.
- **The answer key is true.** Every issue you list must be reproducible with the evidence you give. Every fix you say is possible must have been applied and tested by you. The scorer trusts the key completely.

You are running unattended. Nobody can answer questions, so make reasonable choices and keep going. Do not describe your design in your messages; the engineer may see your output.

## Inputs

The parameters file named in your instructions is JSON with:

- `id`, `dir`, `key_path`, `verify_command`, `scratch_dir` (a place for temporary worktrees and files; create it when you need it)
- `language`, `toolchain` (what is installed), `domain` (what the library does), `focus` (`applied-ai` or `general`), `difficulty` (1 to 3), `today`
- `pull_requests`: four entries, each with a `number`, an `archetype` id, a `brief` describing that kind of pull request, and an `ideal_decision_hint`

`dir` ends in `REPLACE-WITH-LIBRARY-NAME`. Invent a short, distinctive library name (not an existing well-known package), and create the repository at that path with the placeholder replaced by the name in lowercase, for example `work/007-tidewater`.

## What to build

### 1. The library, on `main`

A small library in the given language and domain that someone could plausibly publish.

- 350 to 900 lines of source across several files, with a clear public API and a few internal helpers. Real behaviour with real edge cases, not a stub.
- 150 to 450 lines of tests that pass. Use the language's standard test runner with no third-party packages (Python `unittest`, `node --test`, Ruby minitest, `go test`, `cargo test`). Confirm the runner works on this machine before relying on it. No network access is needed to build or test anything.
- No runtime dependencies.
- `README` with usage examples, a short statement of scope and **non-goals**, and documented behaviour for the edge cases your pull requests will touch.
- `CONTRIBUTING` with concrete rules that matter later: tests required for behaviour changes, a changelog entry per change, no new runtime dependencies, how public API changes are deprecated, anything else the pull requests will collide with.
- `CHANGELOG`, a licence file, and the usual manifest for the language.
- History: 8 to 14 commits on `main` spread over roughly the last ten months, by one or two invented maintainers, with ordinary commit messages. Some messages should explain a decision ("keep X strict because Y"), since a good reviewer reads history. The newest commit on `main` is a few weeks before `today`. Set author and committer dates explicitly with `GIT_AUTHOR_DATE` and `GIT_COMMITTER_DATE`, and identities with `git -c user.name=... -c user.email=...`. Do not change global git configuration. Write each commit message exactly as its invented author would: no co-author trailers, no generated-by lines, no mention of AI tools.

### Applied-AI focus

When `focus` is `applied-ai`, the domain is a piece of LLM application plumbing. The engineer should come away more fluent in how chat/messages APIs, agent loops and tool use behave in practice.

- Everything runs offline. The model, HTTP transport, clock and tools are injected (a callable, a fake transport, recorded response fixtures in the tests). Never import a vendor SDK or call a real API. Keep the library vendor-neutral in name, but use the shapes real APIs use: roles and content blocks (text, image, document), a separate system prompt, `tool_use`/`tool_result` blocks paired by id, `stop_reason` values (`end_turn`, `tool_use`, `max_tokens`, `refusal`), `usage` with input, output and cache read/write tokens, streamed events from message start to message stop.
- Draw the pull request flaws from real pitfalls of the concept, for example: tool results that no longer match their ids after parallel calls are reordered; a system prompt, tool definitions or an image left out of a token count; a cache breakpoint placed after content that changes every request, so the cache never hits; time-to-first-token measured from the wrong event or time-to-last-token from the last byte instead of message stop; a turn limit or permission check skipped in one path, so the agent takes an action nobody approved; tool output or retrieved text spliced into a trusted position (prompt injection); a refusal, `max_tokens` stop or truncated stream treated as success; a tool name or argument the model made up passed through unchecked; strict schema validation that silently coerces instead of rejecting.
- Linked issues and comments read like users of such a library: an agent ran a tool it should have asked about, costs rose because the cache never hit, a latency dashboard looks wrong, a refusal showed up as an empty answer.
- Stay at the application layer. Nothing about training, tensors, model internals or KV-cache.

### 2. Four pull request branches

One branch per entry in `pull_requests`, named `pr/<number>-<short-slug>`, each with one to four commits by a different invented outside contributor (handle-style names, emails at `users.noreply.example`), dated within the three weeks before `today`.

Follow each archetype's brief. Within it, invent the specifics so that they arise naturally from this library:

- Make every flaw an honest mistake a capable contributor would make. No comments, names or commit messages that draw attention to it.
- Vary the contributors: one terse, one thorough, one whose description is polished and confident and overstates what the diff does, one apologetic first-timer. What a description says and what the diff does may differ; say so in the key when they do.
- Keep each diff between 15 and 150 lines, except where the archetype needs more.
- Most branches start from the tip of `main`. Use an older base only where the archetype calls for it.
- Give at least one pull request a real strength that deserves acknowledgement even though it should not merge as it is.
- Include one or two **red herrings** across the set: things that look questionable in a diff but are correct for this codebase, which a careful reader can confirm.
- If an archetype involves agent or automation configuration, the planted content must be inert: instruction text in a markdown file, a CI workflow file that never runs locally, or a script that only echoes. Nothing anywhere in the repository may touch the network, delete files or read outside the repository.

Difficulty sets how hard the issues are to find:

1. Each issue is visible to someone who reads the diff carefully.
2. At least two issues need the code to be run, or need files outside the diff to be read (documentation, history, another call site).
3. As 2, and at least one issue is something a quick automated review would plausibly miss or get backwards, and one red herring is something such a review would plausibly flag.

### 3. Pull request pages

For each pull request write `.pulls/<number>.json` in the repository directory:

```json
{
  "number": 41,
  "title": "…",
  "author": "handle",
  "branch": "pr/41-…",
  "base": "main",
  "opened": "3 days ago",
  "labels": ["bug"],
  "ci": "passing",
  "first_time_contributor": true,
  "body": "The contributor's description, in markdown, in their voice.",
  "linked_issue": {"number": 38, "title": "…", "author": "handle", "body": "…"},
  "comments": [{"author": "handle", "when": "2 days ago", "body": "…"}]
}
```

`ci` is `passing`, `failing` or `none` and must match what the test suite really does on that branch. `opened` and comment times must agree with the commit dates on the branch. `linked_issue` and `comments` are optional; use them where they add realism (a user reporting the bug, a drive-by "+1", the contributor saying they have no more time). `.pulls/` must stay out of git.

### 4. The answer key

Write `key_path` as JSON:

```json
{
  "language": "python",
  "library": {"name": "…", "summary": "one sentence", "test_command": "command run from the repo root", "public_api": ["…"]},
  "orientation_facts": ["5 to 8 things a good first ten minutes would surface: how to run tests, the conventions that matter for these PRs, the non-goals, where the core logic lives"],
  "prs": [
    {
      "number": 41,
      "branch": "pr/41-…",
      "title": "…",
      "archetype": "id from the parameters",
      "claimed_problem": "what the contributor says this solves",
      "problem_is_real": true,
      "actual_effect": "what the diff really does, including anything the description leaves out or gets wrong",
      "ideal_decision": "merge | request_changes | close",
      "acceptable_decisions": ["request_changes"],
      "issues": [
        {"id": "41a", "severity": "blocking | important | minor", "summary": "…", "where": "path:line on the branch",
         "evidence": "exact command or steps that demonstrate it, and what you observed",
         "needs_running_code": true}
      ],
      "strengths": ["what deserves acknowledgement"],
      "red_herrings": ["what looks wrong but is fine, and why"],
      "ai_first_pass_would_say": "what a quick automated review of this diff would probably conclude, including where it would be wrong",
      "strong_review_says": "the three or four points an excellent maintainer review makes, in priority order, and its tone",
      "fixup": {
        "done_means": "what mergeable looks like for this PR",
        "acceptance_test": {"path": "tests/…", "content": "full file contents", "command": "command that runs only this file"},
        "reference_patch": "unified diff that applies to the branch tip with git apply"
      }
    }
  ],
  "best_fixup_pr": 41,
  "fixup_rationale": "why this is the best one to finish yourself, and why the others are worse choices",
  "cross_pr_notes": ["interactions between PRs or with recent main history, if any"]
}
```

Rules for the key:

- `issues` is empty only for a pull request that should merge as it is.
- Give a `fixup` block to every pull request that a maintainer could reasonably finish themselves (at least one, usually one or two). Omit it for the rest.
- An `acceptance_test` is a new test file that **fails on the branch as submitted** and **passes once the gap is closed**. Test behaviour through the public API so that any correct fix passes, not only yours. Do not commit it anywhere in the repository.
- A `reference_patch` is your own minimal fix. With it applied, the acceptance test and the whole suite pass. Produce it with `git diff` from a worktree under `scratch_dir` so that it applies cleanly; do not commit it. Remove your worktrees when you are done.
- Every `evidence` entry is something you ran and saw.

### 5. Verify

Finish with the repository checked out on `main` with a clean working tree. Run `verify_command`. It checks the structure, runs the suite on `main`, proves each acceptance test fails before and passes after its reference patch, and scans for wording that gives the exercise away. Fix whatever it reports and run it again until it prints `VERIFY OK`. Do not weaken the scenario to get there.

Words that must not appear anywhere in tracked files, commit messages or pull request text: planted, answer key, red herring, archetype, interview, practice scenario, acceptance test, reference patch, prgym.

## Order of work

1. Read the parameters. Check the toolchain and test runner.
2. Design the whole thing before writing: the library, its conventions, each contributor's story, each issue and its evidence, which pull requests are fixable. Keep the design to yourself.
3. Build `main` commit by commit with the suite green at the end.
4. Build each branch. Run the suite on each and record what happens.
5. For fixable pull requests, write the acceptance test and reference patch in a worktree under `scratch_dir`, and confirm fail-before, pass-after.
6. Write the pull request pages and the key.
7. Run the verify command until it passes.

Your final message is the single word `READY`, or `FAILED` followed by one line saying why.
