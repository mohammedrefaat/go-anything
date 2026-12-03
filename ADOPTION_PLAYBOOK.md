# Go Anything — Open Source Adoption Playbook (v1.1.4)

This playbook outlines how first-time users discover, evaluate, adopt, and contribute to `go-anything` without mandatory telemetry or invasive tracking.

---

## 1. First-Time User Journey

1. **Discover (0–60s):** Visitor reads `README.md` ("Don't just generate code. Prove that it works."), sees the terminal workflow demo, and understands the 7-step strangler lifecycle.
2. **Install (1–2m):** Runs `packaging/install.sh` (Linux/macOS), `packaging/install.ps1` (Windows), or `go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest`, followed by `go-anything version && go-anything doctor`.
3. **Try Without Setup (2–5m):** Runs `bash demo/quickstart/run_quickstart.sh` against the self-contained Python pricing service (`demo/quickstart/`) and observes 5/5 recorded happy + trap cases passing replay and diff.
4. **Choose Workflow:**
   - **Manual:** Engineer ports units incrementally, runs `replay`, `diff`, `gate`, and CLI cutovers.
   - **AI-Assisted:** Runs `go-anything setup` to register the 14-tool `stdio` MCP server, letting an AI agent iterate on `verify_diff` while keeping `approve`, `promote`, and `lift` strictly human-only.

---

## 2. Manual GitHub Community Activation Steps

Repository-level settings are not modified automatically by scripts. Before announcing `v1.1.4`, a maintainer should verify:

1. **Enable GitHub Discussions:**
   - Go to **Settings → General → Features → Discussions** and check **Discussions**.
   - Configure the following 5 categories (with recommended discussion format):
     - **Announcements** (*Announcement* — maintainer-only releases, security notices & roadmap updates)
     - **Q&amp;A** (*Question / Answer* — troubleshooting, installation, and usage questions with accepted answers)
     - **Ideas** (*Open-ended discussion* — feature proposals & new source/target adapter ideas)
     - **Show and Tell** (*Open-ended discussion* — community migrations, case studies & benchmarks)
     - **Migration Experiences** (*Open-ended discussion* — lessons learned, edge cases & Go semantic traps)
   - Pin a brief welcome thread in **Announcements** linking to `README.md`, `docs/quickstart.md`, and `SECURITY.md`.
2. **Verify Repository Metadata:**
   - Homepage URL: set to GitHub Pages URL if `docs/` Pages deployment is enabled.
   - Topics: `golang`, `go`, `software-migration`, `legacy-modernization`, `ai-agents`, `mcp`, `differential-testing`, `strangler-pattern`, `developer-tools`.
3. **Enable GitHub Pages (optional):**
   - **Settings → Pages → Deploy from branch `main` (`/docs`)** to serve `docs/index.html`.

---

## 3. Early Adopter Onboarding

- Point early adopters to [`docs/quickstart.md`](docs/quickstart.md) and [`demo/quickstart/`](demo/quickstart/).
- Encourage them to start with **one low-risk read-only unit** (e.g., `/health` or a pure calculation worker) using `--profile=replay`, then graduate to `--profile=full` and shadow mode.
- Ask adopters to share reproduction fixtures or semantic traps in **Migration Experiences** or via the **Source Adapter Request** issue template.

---

## 4. Privacy-Conscious Adoption Measurement

`go-anything` enforces **zero telemetry** by design. Measure adoption exclusively through public, opt-in, privacy-preserving signals:

- **GitHub Traffic & Referrers** (aggregated clones, unique visitors, referring sites)
- **Release Download Counts** (via GitHub Releases API per asset/OS/arch)
- **Issues & Discussions Velocity** (time-to-first-response, Q&A resolution rate, adapter requests)
- **Contributor Activity** (PRs merged, first-time contributors, documentation fixes)
- **Opt-In Case Studies** (voluntary user-submitted benchmarks or `RESULTS.md` PRs)
