# Changelog

Notable changes to the `ghcr.io/kbase-infra/k8_ci_tools` image. The repo has no
release tags, so entries are dated and link the PR that made them. Add a line
under **Unreleased** in every PR that changes the image.

## Unreleased

### Changed
- kustomize 5.8.3 (built with Go 1.27.1; fixes CVE-2025-68121). (#2)
- pip 26.3 in the managed Python (its vendored certifi fixes CVE-2026-144304). (#2)
- `.trivyignore` skips CVE-2026-33186 in kube-linter until a fixed release ships. (#2)
- The build runs `apk upgrade` so base Alpine packages pick up security fixes. (#2)

### Added
- Claude Code 2.1.337, the native `linux-x64-musl` binary, verified by SHA256.
  Uses Alpine's `ripgrep` (`USE_BUILTIN_RIPGREP=0`); auto-updates are disabled. (#2)
- yq v4.54.3 (mikefarah), verified by SHA256. (#2)
- `libgcc`, `libstdc++` and `ripgrep` packages, needed by Claude Code. (#2)
- `CODEOWNERS`, which requests review from the repository admins on every PR. (#2)
- This changelog. (#2)

## 2026-10-13

### Added
- uv 0.12.17 and a uv-managed Python as `python3`. (#1)

### Changed
- Base image alpine 3.24.2; base and uv images pinned by digest. (#1)
- kube-linter v0.8.3, kustomize 5.8.1. (#1)
- The build fails if the kube-linter download fails. (#1)

## 2025-05-19

### Added
- Initial image on alpine 3.21.3 with curl, git, bash, kube-linter v0.7.2 and
  kustomize 5.6.0.
