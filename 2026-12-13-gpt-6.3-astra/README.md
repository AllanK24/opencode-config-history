# GPT-6.3 Astra on JUPITER · 2026-12-13

First shared baseline, tested with **OpenCode v2.5.1** on Linux. For an existing installation, preview first: installation **replaces** the five matching files rather than merging personal settings. These are global defaults for your account, across projects.

## What changed from the earlier setup

| Role | Model selection | Purpose |
| --- | --- | --- |
| Parent (`build`) | `openai/gpt-6.3-astra#high` — **select in your session** | Own decisions, integrate results and verify consequential claims. |
| Discoverer | `opencode-go/deepseek-v4.1-flash#max` | Read-only investigation, selected inspection commands, evidence with source references. |
| Writer | `opencode-go/deepseek-v4.1-flash#max` | Implement scoped changes and test them. Use a project-local virtual environment for dependencies. |
| Reviewer | `opencode-go/glm-5.3#max` | Full GLM-5.3 replaces Flash. Check stable changes independently against requirements and look for counterexamples. |

- **Parent selection remains flexible.** The configuration does not pin the primary model, agent or reasoning effort. Existing sessions keep their selection. The specialists have explicit `max` variants.
- **Compaction:** Astra uses native OpenAI checkpoints. OpenCode triggers compaction using the effective input limit minus a 20,000-token buffer, with 25,000 tokens of recent history budget. The original account reported 272,000 input tokens (roughly 252,000 trigger); your connection may differ. The earlier Sol 270,000 input cap is retained.
- **Coordination:** delegate selectively; give each specialist a self-contained assignment. Reuse sessions for follow-ups. Reviewers receive the actual change and requirements, not a prescribed verdict. Prefer evidence over repeated work.
- **JUPITER:** only the parent should commit, push or manage computational jobs. Direct Git and Slurm command restrictions also cover built-in `general` and `explore`. Discoverer and Reviewer can consult relevant external directories. Writer has external-directory checks set to deny. Writer and Reviewer can run arbitrary scripts and lightweight tests without routine approval. Reviewer is instructed not to edit source. Shell commands run as your Linux user; path checks and command filters do not sandbox code executed inside scripts.

## Install or upgrade from an older configuration

Use your **own** OpenAI and OpenCode Go connections. Sign in with `/connect` if needed. Confirm that `/models` offers Astra, DeepSeek V4.1 Flash and full GLM-5.3. The snapshot contains no login, service password, account, session, usage data or saved approvals.

If you received the archive, run these in its download directory. Otherwise start directly in the dated project directory.

```bash
sha256sum -c 2026-12-13-gpt-6.3-astra.tar.gz.sha256
tar -xzf 2026-12-13-gpt-6.3-astra.tar.gz
cd 2026-12-13-gpt-6.3-astra
```

```bash
bash setup.sh preview
```

Preview verifies the checksums and reports `new`, `changed` or `identical` for each destination. It writes nothing. To inspect differences privately, compare a matching file, for example:

```bash
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
diff -u "$cfg/opencode.jsonc" config/opencode.jsonc.snapshot
```

The five files are `opencode.jsonc`, `AGENTS.md` and `agents/{discoverer,writer,reviewer}.md`. If you have personal overrides to retain or use `opencode.json` instead, merge the relevant sections manually. The helper does not follow symlinked targets. It leaves all unrelated files alone.

To adopt the entire snapshot, run:

```bash
bash setup.sh install
```

Save the **rollback command** it prints. The backup is private to your account. The helper copies files, so later shared releases do not change your settings automatically.

## Verify and roll back

1. Run `bash setup.sh preview` again: all five should be `identical`. From your actual project run `opencode debug config` and `opencode debug agents` to check loaded sources and agent definitions. Project settings can override global settings. Keep diagnostic output private.
2. In OpenCode select **Build**, **GPT-6.3 Astra** and **High** (`/models`, then `Ctrl+T` to cycle variants). Settings reload automatically; use `/reload` if needed.
3. Optional live check in a disposable session: ask Discoverer to trace a small function and cite its source. This uses your Go allowance. For native compaction, confirm a test session can continue after manual compaction before relying on it for long work. If your OpenAI connection rejects native checkpoints, change the Astra `compaction.type` in your **local** `opencode.jsonc` to `summary`.
4. To roll back, run the printed `bash …/setup.sh restore …` command. It restores the previous five-file state, removing files that were absent before installation. It refuses to overwrite subsequent edits. Preserve those edits separately and merge manually if needed.

**Validation on the originating account:** Astra checkpoint and recall succeeded. All three specialists ran at `max` on a synthetic metrics task; Writer passed four tests and Reviewer found a seeded regression in the caller. Real-project evaluation is still pending. Provider support and quotas belong to each account.

Reference: [OpenCode configuration](https://opencode.ai/docs/config) · [Agents](https://opencode.ai/docs/agents) · [Compaction](https://opencode.ai/docs/compaction) · [Permissions](https://opencode.ai/docs/permissions)
