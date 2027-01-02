# AI context provisioning

The Personal AI-Context Package Index identifies the core package to consume as Personal-Global Context. The investigation-specific context is tracked in [personal-repository](personal-repository/). Consult the [roadmap](planning/roadmap.md) and [status](planning/status.md) before choosing activities. These planning files are ordinary repository context with no separate package or release. The [provisional diagram package](stathub-diagram-branding/) supplies the adopted visual conventions.

## Selected source

- Index: https://github.com/Krul-dev/ai-context-personal
- Authoritative package: https://github.com/Krul-dev/ai-context-personal-core
- Registered release: [v0.2.2](https://github.com/Krul-dev/ai-context-personal-core/releases/tag/v0.2.2)
- Source commit: `f92a7a9b8f1f0dc2ada81a0086388d19289896fa`
- Source package directory: `ai-context/personal-repository/`
- Local destination: `ai-context/personal-global/`

The starter archive includes the complete ten-file package at this commit (two entry points, license, seven modules). Each file's Git blob hash was verified. The local copy is excluded from Git. Its presence does not establish AI-session initialization.

## Manual restoration or refresh

Obtain the registered release from the authoritative source. Copy the **contents** of its package directory (not the entire repository) into `ai-context/personal-global/`, preserving all files and directories, attribution and licensing. For example, with a local checkout of the registered commit:

```bash
mkdir -p ai-context/personal-global
cp -a /path/to/ai-context-personal-core/ai-context/personal-repository/. ai-context/personal-global/
```

Record the provisioned version and source commit in a local `ai-context/personal-global/PROVISIONING.md`. Review any existing local copy before replacing it. Refresh only when approved; do not modify installed copies as a substitute for maintaining the authoritative package.

Start a fresh AI session and follow the root AGENTS.md. No automatic provisioning, dependency resolution, or lockfile is introduced.
