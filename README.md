# OpenCode configuration history

Versioned [OpenCode](https://opencode.ai/docs/) configurations for research and software engineering on JUPITER, a shared Linux supercomputer. Each snapshot is self-contained, so you can try one, compare versions, or roll back without installing earlier releases.

The first setup pairs **GPT-6.3 Astra** with three specialists. The parent decides when to delegate, checks the evidence and integrates changes. Small tasks stay with the parent.

| Agent | Model · effort | Role |
| --- | --- | --- |
| Parent (Build) | GPT-6.3 Astra · High | Architecture, scientific judgment, integration, Git commits, pushes and compute jobs |
| Discoverer | DeepSeek V4.1 Flash · Max | Read-only investigation and dependency tracing |
| Writer | DeepSeek V4.1 Flash · Max | Scoped implementation, project-local dependencies and tests |
| Reviewer | GLM-5.3 · Max | Independent verification and regression checks |

## Quick start

Tested with OpenCode v2.5.1 on Linux. Use your own OpenAI and OpenCode Go connections. The helper uses Bash and GNU coreutils.

```bash
git clone https://github.com/AllanK24/opencode-config-history.git
cd opencode-config-history/2026-12-13-gpt-6.3-astra
bash setup.sh preview
```

Already on a shared filesystem? Start in the dated directory and run the same preview. You can also download the archive and checksum below.

Review the [release notes and permissions](2026-12-13-gpt-6.3-astra/README.md) first. Writer and Reviewer can run scripts as your Linux user. If you have custom settings to keep, merge the relevant files manually. To back up and replace the five matching **global** files:

```bash
bash setup.sh install
```

Save the rollback command it prints. Select Build, GPT-6.3 Astra and High in OpenCode; the parent model is deliberately not pinned. The `.snapshot` suffix keeps OpenCode from loading archived instructions just because you opened the repository.

## Releases

| Date (UTC) | Release | Changes |
| --- | --- | --- |
| 2026-12-13 | [GPT-6.3 Astra](2026-12-13-gpt-6.3-astra/README.md) · [archive](https://raw.githubusercontent.com/AllanK24/opencode-config-history/main/2026-12-13-gpt-6.3-astra.tar.gz) · [checksum](https://raw.githubusercontent.com/AllanK24/opencode-config-history/main/2026-12-13-gpt-6.3-astra.tar.gz.sha256) | First shared baseline. Native Astra compaction, specialist roles, JUPITER permissions and coordination. |

## Record a new release

Keep published releases intact. Use `YYYY-MM-DD-model` (UTC); append `-r2`, `-r3`, etc. for further changes on the same day. The date describes the snapshot, not the model launch. Update the release notes for the new version before publishing.

From this directory, set `previous` to the last release and choose a new `next` name:

```bash
previous=2026-12-13-gpt-6.3-astra
next="$(date -u +%F)-gpt-6.3-astra-r2"  # choose an unused name
(
  set -eu
  umask 077
  src="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
  mkdir "$next"
  mkdir -p "$next/config/agents"
  cp "$previous"/{README.md,setup.sh} "$next/"
  for f in AGENTS.md opencode.jsonc agents/{discoverer,writer,reviewer}.md; do
    test -f "$src/$f" && test ! -L "$src/$f" || exit 1
    cp "$src/$f" "$next/config/$f.snapshot"
  done
)
diff -ru "$previous/config" "$next/config"  # exit 1 means differences
```

1. Review the five staged files for secrets, provider headers, personal paths and project-specific instructions. Never copy the whole live directory. `.snapshot` prevents accidental discovery of archived settings and instructions.
2. Edit the new `README.md`: record date, OpenCode version, models and variants, what changed and why, migration steps, validation and known limitations. Adapt the file lists in **both** scripts if the portable set changes.
3. Run `bash pack.sh "$next"` to checksum and package the reviewed files. This creates local files only. Add a row at the top of the table above. Inspect the files you have staged before committing. Distribute the archive and checksum together.

For comparison, use `diff -ru OLD/config NEW/config`. A personal rollback should use the backup printed by `setup.sh`; installing an earlier shared release restores that release's defaults, not your personal changes.
