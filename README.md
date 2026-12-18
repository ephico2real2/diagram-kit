# diagram-kit

**Claude Code skills that take an app from an idea to a design you can build from.** You describe the app. Claude
then does four things:

- researches how the leading products of its kind work today;
- writes the contracts first: data model, API, events, roles, errors and settings;
- draws the mockups and the architecture;
- has another model review every round.

Each step leaves a document, a test or a page behind. The kit also holds the skills to deliver and test what was
designed: mobile apps, agile records, local CI, handovers between sessions. And it holds the commands those skills
use to render figures, dashboards, web pages and Word documents.

The name is from where it started: one renderer and one standard for the diagrams in our repositories. It now holds
37 skills.

**Contents**

- [Quick start](#quick-start)
- [What the kit does](#what-the-kit-does)
- [Design an app: a sample prompt](#design-an-app-a-sample-prompt)
- [Figures](#figures) and [Files in the kit](#files-in-the-kit)
- [Install and render](#install-and-render): the Python commands, pandoc, Mac and Linux requirements, CI
- [Dashboards](#dashboards), [Documents](#documents), [Document pages](#document-pages),
  [Delivery pages](#delivery-pages), [Mockups](#mockups)
- [Application architecture](#application-architecture), [Adversarial review](#adversarial-review)
- [Skills: the kit is the one copy](#skills-the-kit-is-the-one-copy), [Tests](#tests), [Licence](#licence)

## Quick start

You need [Claude Code](https://code.claude.com). Clone the kit, and link every skill into your personal skills
folder (an existing skill of the same name is left alone):

```sh
git clone https://github.com/ephico2real2/diagram-kit.git
cd diagram-kit
mkdir -p ~/.claude/skills
for d in skill/*/; do
  n=$(basename "$d")
  [ -e ~/.claude/skills/"$n" ] || ln -s "$PWD/skill/$n" ~/.claude/skills/"$n"
done
```

Start Claude Code in a new, empty project folder, and type the [sample prompt](#design-an-app-a-sample-prompt)
below with your own app in it. The skills that render figures, pages and Word files also need the Python commands:
see [Install and render](#install-and-render).

To update, run `git pull` in the clone. The links point at it, so every skill updates at once.

## What the kit does

Each skill is a directory under `skill/`, and you call it in Claude Code by its name, such as `/app-architect`. The
skills call each other: `/app-architect` asks `/decide` for each choice that is yours, `/mock-app` for each provider
with no sandbox, `/visual` for its figures and `/adversarial-review` for its review.

| Area | Skills and commands | What you get |
|---|---|---|
| Design an app | `/app-architect`, `/mock-app`, `/decide`, `/delivery-playbook` | Research of current practice, contracts first (OpenAPI, AsyncAPI, data model, roles, errors, settings), a reference architecture, a mock for each provider with no sandbox, decisions put to the owner with their sources, and the implementation plan with observability and APM |
| Review | `/adversarial-review`, `/codex-arbiter` | Reviewers from other model families read each claim; every finding carries its fix and a test that fails before it |
| Mockups and screens | `/build-mockup`, `/mobile-app-designer`, `/mockup-to-page`, `/mockup-to-page-react`, `/test-ui` | Interactive mockups tied to the API contract, phone screens after Apple's and Google's guidelines, the real page translated from the mockup, and UI tests against it |
| Mobile delivery and testing | `/mobile-app-delivery`, `/mobile-device-test` | A mobile app delivered end to end, and tested on simulators, emulators and real devices |
| Figures, dashboards and documents | `/visual`, `/dashboard`, `/document`, `/screenshot`; `diagram-render`, `doc-page`, `doc-docx`, `perses-dashboard` | Checked light PNG figures, Grafana and Perses dashboards, web pages and Word files made from Markdown, legible screenshots |
| Agile and delivery records | `/agile`, `/epic`, `/issue`, `/fix-defect`, `/pull-request`, `/build-tracker`, `/delivery-page` | GitHub milestones, epics, issues, defects and pull requests in one form, a tracker per topic, and a delivery page made from them |
| Long work across sessions | `/handover`, `/resume-work`, `/workbench`, `/agent-report` | The state kept on disk, so a new session or `/compact` loses nothing, and background agents that log and prove their work |
| Local CI and agent jobs | `/setup-local-ci` (`/act`, `/local-ci`), `/local-ci-web`, `/herdr-jobs`, `/sweep-stale`, `/houston-mayday`, `/envoy`, `/tokensave-fork` | GitHub Actions run locally with act and Podman, live job views, clean-up of stale agents, a low-token mode, and request tracing with Envoy |

## Design an app: a sample prompt

This is the method the kit was first used for: a two-sided delivery marketplace with phone apps for customers and
partners, a web portal for the owner, and a backend, designed from research to a running proof before any app code
was written. The prompt works for any app. Fill in the angle brackets, keep the steps that fit your kind of app (the
table after the prompt says which), and answer the questions Claude puts to you as it goes.

The skills it uses are `/app-architect`, `/decide`, `/mock-app`, `/build-mockup`, `/mobile-app-designer`, `/visual`,
`/delivery-playbook`, `/adversarial-review`, `/handover` and `/resume-work`. The [Quick start](#quick-start) links
them all.

```text
/app-architect Design a new app. Write no app code yet: this is the design phase.

The app: <what it does, for whom, and how it makes money>.
Kind of app: <self-contained | app with a backend | app that calls outside web services | a mix>.
Users and apps: <for example: customers on a phone app, staff on a tablet, the owner on a web portal>.
Where it launches first: <country, region or city>.

1. Research first. Search the web for how the leading products of this kind work today, and the rules that apply
   where we launch. Quote each source. List the gotchas you find, and what each one changes in the design.
2. Contracts first (section 0 of the skill), as the kind of app needs:
   - every app: the data model, and every price, rate, limit and timer as a setting, not a number in code;
   - with a backend: the database with access rules for each role, an OpenAPI contract for every operation,
     AsyncAPI events, roles and permissions, and the error catalogue;
   - with outside web services: the contract of each provider, and a /mock-app plan for each one with no sandbox;
   - and the checks that fail CI when code and contract drift apart.
3. A requirements document: an ID prefix per area, a legend of the prefixes, a status for each requirement, and a
   decision log. Put every product, money, privacy and security choice to me with /decide, with your
   recommendation and its sources. Do not decide those yourself.
4. Mockups with /build-mockup, and /mobile-app-designer for phone screens: one for each app above. Every action
   names the contract operation it calls, and a test fails when a mockup and the contract drift apart.
5. A reference architecture with /visual figures, and an implementation plan with /delivery-playbook: the stack,
   hosting, files, background jobs, error tracking and APM, and the build phases.
6. After each design round, an /adversarial-review by another model family. Fix what it finds, with a test for
   each fix, and record the decisions.
7. A proof: the smallest running version of the stack (for example Docker Compose) that shows the contract
   checks, the database rules and the main flow work.
8. A CLAUDE.md that makes every later build follow these documents in a fixed order, not memory, and stop at a gap.
9. Keep /handover up to date, so the work can resume in a new session with /resume-work.

Update the Markdown first, then render each document as a page, and give me the links.
```

| Kind of app | What changes in the design |
|---|---|
| Self-contained: everything runs on the device or in the browser, with no server of its own | Skip the API, events and server roles. The contracts are the data model and local storage, the settings, and any file formats. The proof is the app running with its data on the device |
| With a backend: its own API and database | All the steps. Contracts, row-level security, settings in the database, and an admin portal to change them. The proof runs the API, the database and the jobs together |
| Calls outside web services: payments, maps, messages, sign-in | The contract of each provider, how each call is authenticated, what happens when it fails or is slow, and a mock for each provider with no sandbox |
| A mix | Mark each part with its kind, and apply the rows above to each part |

**What one run produced.** For the marketplace, over several design rounds, the prompt led to:

- a requirements document of 134 requirements in 16 areas, with a legend of the ID prefixes and a log of 37
  decisions, each one approved by the owner;
- an OpenAPI contract, an AsyncAPI contract, roles and an error catalogue;
- 17 database migrations with row-level security, and a test for each rule;
- the prices, rates, limits and timers as settings an admin can change;
- four interactive mockups whose actions are checked against the contract;
- a reference architecture with its figures, and an implementation plan with error tracking and APM;
- 14 review records from other model families;
- a Docker Compose proof that passes 41 of 41 steps;
- a CLAUDE.md that makes the build follow the design;
- a handover to resume from;
- each document rendered as a page.

The method behind the prompt:

- research before design;
- contracts before code;
- every number a setting;
- choices put to the owner, with their sources;
- mockups tied to the contract;
- a review by another model family after every round;
- a proof before the build.

## Figures

Each diagram has a `source.html` page, started by `diagram-template` from the template the kit ships. `diagram-render`
turns every figure on it into a light PNG, and refuses the defects a review of the SVG text does not see:

- a fallback font;
- a label that runs past its box;
- a dashed arrow with no label beside it;
- text under 4.5:1 contrast with the box it sits in;
- a page that scrolls sideways on a phone.

Figures are light only: the renderer draws the light theme and writes no dark PNG, and a document embeds the light PNG
with one `<img>` (`STANDARD.md` §3 and §4).

## Files in the kit

| File | What it is |
|---|---|
| `diagram_kit/render.py` | the renderer (`diagram-render` once installed): PNGs plus the checks in `STANDARD.md` §5 |
| `diagram_kit/template.html` | the page every `source.html` starts from (`diagram-template <path>` writes it, never over an existing page): the palette, `.fig-scroll`, solid and dashed |
| `skill/visual/SKILL.md` | the `/visual` Claude Code skill that designs the pages; link `~/.claude/skills/visual` to this directory |
| `skill/dashboard/SKILL.md` | the `/dashboard` Claude Code skill: the dashboard standard, every rule with its source; link `~/.claude/skills/dashboard` to this directory |
| `skill/dashboard/COLLECTION.md` | how a workload's metrics get collected before any panel: an exporter of its own, ServiceMonitor or PodMonitor, a scrape over TLS |
| `diagram_kit/metrics.py` | `metrics-inventory`: every metric a workload emits, with the kind of data each is |
| `diagram_kit/perses.py` | `perses-dashboard`: the Perses form of a Grafana dashboard, and the checks the conversion needs |
| `diagram_kit/docx.py` | `doc-docx`: one Word document from Markdown files, with pandoc, the kit's palette, links kept inside the document, byte-reproducible |
| `skill/document/SKILL.md` | the `/document` Claude Code skill: when a Word file is made, from what, and how it is checked; link `~/.claude/skills/document` to this directory |
| `diagram_kit/delivery.py` | `delivery-page`: one page from a repository's tracker, handover and resume documents at one commit; it writes nothing when one of the three is missing, empty or still starter text |
| `skill/delivery-page/SKILL.md` | the `/delivery-page` Claude Code skill: the three required documents, the render, and how the page is checked and published; link `~/.claude/skills/delivery-page` to this directory |
| `diagram_kit/docpage.py` | `doc-page`: one light page on a white background from one Markdown document; each picture with its italic caption becomes a figure, and it writes nothing when a caption, the figure count, the title or the byline is missing |
| `skill/envoy/SKILL.md` | the `/envoy` Claude Code skill: what to learn about the app, one trace ID through every Envoy, two copies of each access line, the collector masks, and the read-back from VictoriaLogs and VictoriaTraces; link `~/.claude/skills/envoy` to this directory |
| `skill/build-mockup/SKILL.md` | the `/build-mockup` Claude Code skill: an app mockup built as the contract for its page (target, tokens, state, typed data, section types, checks); link `~/.claude/skills/build-mockup` to this directory |
| `skill/mobile-app-delivery/SKILL.md` | the `/mobile-app-delivery` Claude Code skill: a new mobile app from one round of questions to a build on the owner's phone, with research, decisions, diagrams, design, backlog, repositories, CI and device tests, each through a kit skill; link `~/.claude/skills/mobile-app-delivery` to this directory |
| `skill/mobile-device-test/SKILL.md` | the `/mobile-device-test` Claude Code skill: test a mobile app on Android emulators, real Android phones, iOS simulators and real iPhones and iPads with Maestro, maestro-runner, XCTest UI and the Android device tests; `check-mac.sh` checks the Mac for each tool and its version, the skill walks through the setup of the Mac and of each device, the scripts beside it find an emulator by its AVD name, make a simulator of the job, never type a person's PIN, and run no test that can change the app's data until its first screen shows that it holds none; link `~/.claude/skills/mobile-device-test` to this directory |
| `skill/mobile-app-designer/SKILL.md` | the `/mobile-app-designer` Claude Code skill: the screens of a mobile app after Apple's Human Interface Guidelines, with measured system colors, scripted contrast tests and a review page; link `~/.claude/skills/mobile-app-designer` to this directory |
| `skill/mockup-to-page/SKILL.md` | the `/mockup-to-page` Claude Code skill: that mockup translated one-to-one into React or Preact + TypeScript, and proven to match; link `~/.claude/skills/mockup-to-page` to this directory |
| `skill/mockup-to-page-react/SKILL.md` | the `/mockup-to-page-react` Claude Code skill: a mockup translated into React, TypeScript, Vite and PatternFly, with PatternFly's look and the mockup's content, data and behaviour, proven by parity tests; link `~/.claude/skills/mockup-to-page-react` to this directory |
| `skill/test-ui/SKILL.md` | the `/test-ui` Claude Code skill: a UI tested against its reference with canonical DOM and pixels, recorded walks, content checked in both directions, mutations that prove the checks fail, and the installed browser; link `~/.claude/skills/test-ui` to this directory |
| `skill/app-architect/SKILL.md` | the `/app-architect` Claude Code skill: an application reviewed in its own forked agent, from inventories and a twelve-factor scorecard to a phased roadmap with a runnable proof per step; link `~/.claude/skills/app-architect` to this directory |
| `skill/mock-app/SKILL.md` | the `/mock-app` Claude Code skill: a mock app planned from the public documents of each provider, in its own forked agent. To install it, link `~/.claude/skills/mock-app` to this directory |
| `skill/adversarial-review/SKILL.md` | the `/adversarial-review` Claude Code skill: a change attacked by two model families on a per-claim brief, every finding with its full fix and a failing-then-passing test, each decision written down; link `~/.claude/skills/adversarial-review` to this directory |
| `skill/adversarial-review/brief-template.md`, `record-template.md` | the skeletons of a review's brief and of its record |
| `skill/agent-report/SKILL.md` | the `/agent-report` Claude Code skill: how a background agent logs its research as it works, and an audit with planted claims that shows the work is real; link `~/.claude/skills/agent-report` to this directory |
| `skill/agent-report/brief-standard.md` | the text to paste into the brief of every agent, of any kind |
| `skill/agent-report/scripts/brief_check.py` | the check that refuses a brief without the current standard, with a placeholder left, without a stop point or the browser and env rules, or with planted answers that lack a verdict or sit in the job folder |
| `skill/codex-arbiter/SKILL.md` | the `/codex-arbiter` Claude Code skill: background Codex agents review pending patches in disposable clones, and Claude rules on each finding and tests it; link `~/.claude/skills/codex-arbiter` to this directory |
| `skill/fix-defect/SKILL.md` | the `/fix-defect` Claude Code skill: each defect logged at once as an issue under its parent, researched, reviewed and proven; link `~/.claude/skills/fix-defect` to this directory |
| `skill/decide/SKILL.md` | the `/decide` Claude Code skill: research then ask, for a decision that is the user's to make: primary sources quoted with URL and date, the project's own evidence, one recommendation, at most 4 self-contained questions with the recommended option first, and the answer recorded where the work lives; link `~/.claude/skills/decide` to this directory |
| `skill/issue/SKILL.md` | the `/issue` Claude Code skill: one GitHub issue in agile form, with a milestone and one status label, grounded in the code and the measurements; link `~/.claude/skills/issue` to this directory |
| `skill/epic/SKILL.md` | the `/epic` Claude Code skill: a body of work broken into child issues that each end in a demonstration, with risks and exit criteria; link `~/.claude/skills/epic` to this directory |
| `skill/handover/SKILL.md` | the `/handover` Claude Code skill: the working note `claude-resumes/HANDOVER-<topic>.md`, kept current by four Claude Code hooks (Stop, PreCompact, SessionStart, PostToolUse) and the self-check `scripts/handover.py`, so that /compact, auto-compact and /clear lose nothing; also the handover of a long stop; link `~/.claude/skills/handover` to this directory |
| `skill/build-tracker/SKILL.md` | the `/build-tracker` Claude Code skill: the progress of a topic in `claude-resumes/TRACKER-<topic>.md`, each unit with its SDLC phase, its status and its evidence, one unit in progress at a time; link `~/.claude/skills/build-tracker` to this directory |
| `skill/resume-work/SKILL.md` | the `/resume-work` Claude Code skill: the restart after a new session, /compact, auto-compact or /clear, from the note and the tracker, checked against git, CI, the jobs and the environment; link `~/.claude/skills/resume-work` to this directory |
| `skill/agile/SKILL.md` | the `/agile` Claude Code skill: how milestones, epics, features, stories, tasks, spikes, defects and owner actions relate, how to create each with its issue type and parent, and how each maps to the legend; link `~/.claude/skills/agile` to this directory |
| `skill/agile/LEGEND.md`, `skill/agile/templates/` | the standard legend (ID prefixes, the INV and TDT classes, severity, status, verdicts), the GitHub issue forms, the issue bodies and the milestone description |
| `skill/pull-request/SKILL.md` | the `/pull-request` Claude Code skill: a sample pull request template with the milestone, the issues, the class and a checklist for each target branch, and the rules to open and merge; link `~/.claude/skills/pull-request` to this directory |
| `skill/delivery-playbook/SKILL.md` | the `/delivery-playbook` Claude Code skill: the standard method of delivery as a page and a deck, with five figures and the legend, and how to make a client copy; link `~/.claude/skills/delivery-playbook` to this directory |
| `skill/herdr-jobs/SKILL.md` | the `/herdr-jobs` Claude Code skill: each background agent job (Codex, a test run, a local CI run) runs in its own tab of a Herdr session, so the person watches it live, and the caller still gets the exit code; `herdr_job.py` beside it starts the job, passes named variables through a self-deleting runner, and runs the job in the foreground when no Herdr server runs; link `~/.claude/skills/herdr-jobs` to this directory |
| `skill/houston-mayday/SKILL.md` | the `/houston-mayday` Claude Code skill: low-token mode, where Claude writes each mission and its definition of done, Codex builds (high, or extra-high across layers) and a second Codex job reviews, Opus rules last, and work built from scratch gets labels for a later deep review; `make_brief.py` and `run-pair.sh` beside it; link `~/.claude/skills/houston-mayday` to this directory |
| `skill/workbench/SKILL.md` | the `/workbench` Claude Code skill: the fixed place `$HOME/gitRepos/workbench/<project>/` for clones, worktrees and agent work that must outlive a session, never `/private/tmp` or a scratchpad; `move.sh` beside it moves folders in, skips a folder in use or mounted, and repairs each git worktree; link `~/.claude/skills/workbench` to this directory |
| `skill/tokensave-fork/SKILL.md` | the `/tokensave-fork` Claude Code skill: install the tokensave2 fork with its dependencies, connect Codex, Cursor and Copilot, put it on the shell PATH, remove the upstream copy, and prove it with a real query; link `~/.claude/skills/tokensave-fork` to this directory |
| `skill/tokensave-fork/cursor-allow.py` | adds the read tools of tokensave to the Cursor CLI allow list, and no tool that writes |
| `skill/tokensave-fork/cursor-job-config.py` | makes a second Cursor configuration folder, so that one job gets a shell and reads only its own folder, and the main configuration does not change |
| `skill/tokensave-fork/tool-use-audit.py` | reads the log of a Claude, Codex or Cursor agent, and shows whether the agent read through tokensave and whether it read a whole file |
| `skill/screenshot/SKILL.md` | the `/screenshot` Claude Code skill: a legible capture of a web page or console, zoomed to a region, cropped to content, in the theme of the UI, with the stage of the picture and its JSON file; link `~/.claude/skills/screenshot` to this directory |
| `skill/screenshot/verify.py` | checks a capture before it ships: its size, the flat border at each edge and the dead area |
| `skill/sweep-stale/SKILL.md` | the `/sweep-stale` Claude Code skill: watch for stale background agents and the processes a session leaves behind, and end them on request; link `~/.claude/skills/sweep-stale` to this directory |
| `skill/sweep-stale/sweep-stale.py` | reports stale background agents, Codex brokers, orphaned test and browser processes, zombies and leftover socket directories, as text or as a prompt hook; `--sweep` ends what it names |
| `skill/setup-local-ci/SKILL.md` | the `/setup-local-ci` Claude Code skill: set up local CI in a project, and run the jobs of a GitHub Actions workflow on a Mac with act and Podman, with the Homebrew tools, the Docker socket link, a runner image pinned by digest and the measured gotchas; link `~/.claude/skills/setup-local-ci` to this directory |
| `skill/setup-local-ci/act-ci.sh` | runs each job and each matrix entry of a workflow alone under act, cleans up after a failure, and runs a gitleaks job natively from the same release as its pin |
| `skill/setup-local-ci/Dockerfile.runner` | the act runner image, pinned by digest, with a relative `/var/run` link for Podman and the Yarn version of the GitHub runner |
| `skill/setup-local-ci/setup.sh` | copies `act-ci.sh` and `Dockerfile.runner` into `ci/local/` of a project, and keeps a project copy that differs |
| `skill/act/SKILL.md`, `skill/local-ci/SKILL.md` | the `/act` and `/local-ci` aliases of `/setup-local-ci`; link `~/.claude/skills/act` to this directory, and link `~/.claude/skills/local-ci` to this directory |
| `skill/local-ci-web/SKILL.md` | the `/local-ci-web` Claude Code skill: watch local CI runs in a browser; `local_ci_web.py` beside it finds each running `act-ci.sh`, reads its `status.txt` and job logs, ties the `act-*` containers to the run through the Podman API socket, and serves one page on 127.0.0.1 with the standard library only; link `~/.claude/skills/local-ci-web` to this directory |
| `STANDARD.md` | when to use a page and when Mermaid, the page contract, embedding, the checks, review |
| `TUTORIAL.md` | install, a first figure, render, look, embed, review |
| `RESEARCH.md` | the measurements behind every check, and the prior art |
| `examples/fan-out/` | the connector kinds of `STANDARD.md` §3 on one page (curved fan-out, labelled dashed arrows), with its PNGs |
| `examples/` | real pages and dashboards copied from the repositories they were made in, each with where it came from (`examples/README.md`): a rendered diagram page, and a Grafana dashboard with its Perses form |
| `tests/` | one test per check, offline: a stand-in browser for the exit paths, real Chromium on local pages |

## Install and render

```sh
python3 -m venv .venv
.venv/bin/pip install "diagram-kit @ git+https://github.com/ephico2real2/diagram-kit@v0.2.6"
.venv/bin/playwright install chromium
.venv/bin/diagram-template docs/diagrams/<slug>/source.html
.venv/bin/diagram-render docs/diagrams/<slug>/source.html docs/diagrams/<slug> <name-1>,<name-2>
```

The repository is not published yet. Until it is, install from a local clone in place of the second line:
`.venv/bin/pip install <path-to-clone>`.
`TUTORIAL.md` walks the whole path.

### Prerequisite for documents: pandoc 3.12.1

`doc-docx`, `delivery-page` and the decks need pandoc. `diagram-render` does not. A document's bytes depend on pandoc's version, so
install the version that `ci.yml` pins, and check it against the digest that GitHub publishes for the file.
`brew install pandoc` and `apt-get install pandoc` give another version, and the byte test then skips.

On macOS, without `sudo`, for an Intel Mac or Apple Silicon. A Homebrew pandoc can stay installed:

```sh
case "$(uname -m)" in
  arm64)  ARCH=arm64;  DIGEST=c2146cf33a583f3ac93eccddf1bb662371d5cfcce1aad1c87ad860cca1435d46 ;;
  x86_64) ARCH=x86_64; DIGEST=81ed3e2cfecf096df15d407152f89a684fd65221082b919963f738e977fad3bc ;;
esac
curl -fsSL -o pandoc.zip "https://github.com/jgm/pandoc/releases/download/3.12.1/pandoc-3.12.1-$ARCH-macOS.zip"
echo "$DIGEST  pandoc.zip" | shasum -a 256 -c -
mkdir -p ~/.local/opt ~/.local/bin
unzip -q pandoc.zip -d ~/.local/opt
ln -s "$HOME/.local/opt/pandoc-3.12.1-$ARCH/bin/pandoc" ~/.local/bin/pandoc
rm pandoc.zip
```

`~/.local/bin` must come before Homebrew on your `PATH`. In a new terminal, `which pandoc` prints
`~/.local/bin/pandoc`, and `pandoc --version` prints `pandoc 3.12.1`.

On Ubuntu or Debian, as `ci.yml` does it:

```sh
case "$(dpkg --print-architecture)" in
  amd64) ARCH=amd64; DIGEST=b4217ac7c54067c442f9d4cd38bcd0c184a43f3e7053431a12263a6f92a33ba2 ;;
  arm64) ARCH=arm64; DIGEST=38f44718c0cb15cb81fc31026bd68c33e8628ca5f7ab15ca86494a7f24f7b8e4 ;;
esac
curl -fsSL -o pandoc.deb "https://github.com/jgm/pandoc/releases/download/3.12.1/pandoc-3.12.1-1-$ARCH.deb"
echo "$DIGEST  pandoc.deb" | sha256sum -c -
sudo dpkg -i pandoc.deb
rm pandoc.deb
```

### Intel Mac requirements

The kit needs no extra package on an Intel Mac. These items differ from Apple Silicon. Measured on 2026-11-06 on an
Intel Core i9-9980HK with macOS 15.8.1, Python 3.14.7 and Playwright 1.63.0 (`RESEARCH.md`, section 5).

| Item | On an Intel Mac |
| --- | --- |
| Homebrew | The prefix is `/usr/local`, not `/opt/homebrew`. A command that names a Homebrew path takes it from `brew --prefix` |
| The kit's venv | The commands in "Install and render" do not change, and they give a `x86_64` Python |
| Chromium | `playwright install chromium` fetches the `chrome-mac-x64` build. `diagram-render` wrote its PNGs with it |
| pandoc | The `x86_64` file in "Prerequisite for documents". It gave the same document bytes as `ci.yml`'s `.deb`, and the byte test passed |
| The tokensave fork (`/tokensave-fork`) | Its Rust toolchain folder is `1.98.1-x86_64-apple-darwin`. Homebrew's `rust` 1.98.1, at commit `48a229cea`, built it with no rustup, in 19 min 51 s against 3 minutes on an M-series Mac |

Not tested on an Intel Mac: decks, because LibreOffice and `pdftoppm` were not installed; an SVG in a document, because
`rsvg-convert` was not installed; the rustup way to build the tokensave fork.

### Linux requirements

Ubuntu/Debian packages (tested on Ubuntu 24.04):

```sh
sudo apt-get install -y python3-venv          # the kit's venv
sudo .venv/bin/playwright install-deps chromium   # Chromium's system libraries
# documents built from the figures: pandoc as "Prerequisite for documents" says, then
sudo apt-get install -y libreoffice-impress   # .pptx to PDF, to look at slides before sharing
sudo apt-get install -y poppler-utils         # pdftoppm: PDF pages to PNG
sudo apt-get install -y podman                # optional: the Containerfile check
sudo apt-get install -y gh                    # pull requests to the kit (or GitHub's apt repo for the current release)
```

`gh auth login --hostname github.com --git-protocol ssh --web` once; it reuses an SSH key GitHub already knows.
Changes to the kit go in as pull requests (`CONTRIBUTING.md`): `gh pr create` from a branch.

Fonts need no package: each render loads IBM Plex from Google Fonts, so the machine needs network access.
`libreoffice-core` alone cannot open a `.pptx` (`source file could not be loaded`); install `libreoffice-impress`.

Look at a deck the way a reader will:

```sh
soffice -env:UserInstallation=file://$PWD/.lo --headless --convert-to pdf deck.pptx
pdftoppm -r 50 -png deck.pdf slide      # slide-1.png, slide-2.png, …: check nothing runs off a slide
```

Or open `deck.pdf` in a browser and page through it, with the kit's Playwright Chromium or with Claude in Chrome.
Claude in Chrome cannot open `file://` pages, so serve a folder holding only the PDF, on loopback only:

```sh
mkdir -p /tmp/deck-view && cp deck.pdf /tmp/deck-view/
python3 -m http.server 8765 --bind 127.0.0.1 --directory /tmp/deck-view   # leave running; Ctrl-C to stop
# open http://127.0.0.1:8765/deck.pdf (add ?v=2 after a rebuild so the browser does not show the cached copy)
```

`--bind 127.0.0.1` keeps it off the network; `--directory` serves that folder and nothing above it. Copy the
PDF in again after each rebuild, and stop the server when the review is done.

### In a repository's CI

`diagram-render --check <page.html>...` puts every page through the same checks and writes no PNG. A repository
calls the kit's job, and copies no steps:

```yaml
jobs:
  diagrams:
    uses: ephico2real2/diagram-kit/.github/workflows/check-diagrams.yml@v0.2.6
    with:
      kit: v0.2.6
```

It checks every tracked file named `source.html` (the input `pages` takes another git pathspec) and fails when none is
found. A page that cannot be read or loaded fails like any other, and so does one that is not done in two minutes
(a script on it that never ends); the pages after it are still checked.

Chromium on Linux and on macOS draw text at the same widths since 0.2.3. For the day a page passes on a Mac and fails
in CI all the same, the `Containerfile` builds a Linux with the kit and its Chromium:

```sh
podman build --build-arg KIT_REF=v0.2.6 -t diagram-kit-linux .
podman run --rm -v "$PWD":/repo:ro diagram-kit-linux --check docs/diagrams/<slug>/source.html
```
The tag is given twice because a called workflow cannot learn the ref it was called at.

## Dashboards

A dashboard is a figure that moves, and it goes wrong the same way: built from memory, coloured by a palette nobody
chose, never looked at. `skill/dashboard/SKILL.md` is the standard, and two commands do the parts a person should not
do by hand:

```sh
# every metric a workload emits, with the kind of data each is: the list a dashboard is chosen from
.venv/bin/metrics-inventory --prometheus <url> --match '{namespace="app",job="app"}' > docs/metrics-inventory-app.md

# the Perses form of a Grafana dashboard, the Grafana JSON staying the only file edited (needs podman or docker)
.venv/bin/perses-dashboard dashboards/app.json dashboards/app.perses.json --datasource app-thanos
```

`metrics-inventory` reads a Prometheus-compatible API (a bearer token from the environment variable
`PROMETHEUS_TOKEN`, never from the command line) or a saved `/metrics` page (`--text`). `perses-dashboard` runs
`percli migrate` from the Perses image and refuses a panel that became a placeholder or a query that differs from
the source; it writes nothing when a check fails. `RESEARCH.md` §7 has what both were measured on.

## Documents

A Word document is made from Markdown, never edited by hand, the way a PNG is made from its page.
`skill/document/SKILL.md` is the standard; `doc-docx` does the build (it needs pandoc, at the version your CI pins:
see "Prerequisite for documents"):

```sh
# the guide, then the checklist, each after a page break, links between them kept inside the document
.venv/bin/doc-docx docs/ONBOARDING.docx docs/ONBOARDING.md docs/ONBOARDING_CHECKLIST.md --date 2026-10-13
```

It refuses a link that would lead nowhere in the document, a link to a `.md` file it was not given, and an image it
cannot find. The date is stamped on the file, so the same Markdown and the same pandoc give the same bytes on every
machine; the kit's CI pins pandoc 3.12.1, and a repository that commits the `.docx` and compares it in CI pins the
same version.

## Document pages

A document page is made from one Markdown document in a repository, never edited by hand. Its figures are the light
PNGs that `diagram-render` writes, and the page is light only, on a white background. `doc-page` does the build. It
needs pandoc, and it runs pandoc in the folder of the document, so relative image paths resolve.

```sh
.venv/bin/doc-page docs/DESIGN.md design.html --eyebrow "Design · epic 12" --title "Design Review" --figures 2 \
  --band summary
```

Each picture must have an italic caption paragraph after it, and the document opens with an H1 and a byline. The
command refuses a picture with no caption, a figure count that differs from `--figures`, a `--band` section that does
not exist, a `--title` that is not two to four words, and a link to a private claude.ai page. Publish the images next
to the page at the same relative paths. A second page published beside the main page takes `--standalone`, which adds
the doctype and the charset. Each page has one look: `skill/document/SKILL.md`, "The page look", holds its colours.

## Delivery pages

A delivery page is made from a repository's tracker, handover and resume documents, at one commit, and it names that
commit. `skill/delivery-page/SKILL.md` is the standard, and `delivery-page` does the build. It needs git and pandoc.

```sh
# a starter for each document that does not exist; it never overwrites a file
.venv/bin/delivery-page --init --repo .
# the page, from what the default branch holds
git fetch origin main
.venv/bin/delivery-page delivery.html --repo . --ref refs/remotes/origin/main
```

The command refuses to write if one of the three documents is missing, empty or still starter text, and it names each
one. Raw HTML in the Markdown shows as text, and a link with an unsafe scheme keeps only its words.

## Mockups

An app mockup is the contract for the page built from it, so it is built to be translated, not interpreted. Two
skills make one standard and change together:

- **`skill/build-mockup/SKILL.md`** builds the mockup on a design canvas. It declares the target framework first:
  `react-ts`, `preact-ts` or `react-pf-ts`. It holds one interactive app with preview frames, and every colour as a
  named token in one table. It declares shared state one time, with its owner and persistence. Sample data is in
  typed datasets with their API source. Every section is one of ten fixed types. Each section shows its UI states:
  `loading`, `empty`, `error`, `forbidden`, `conflict` and `success`. Each action obeys the permissions that the API
  gives. Before you publish the mockup, the checks open every tab, theme, range and state at 390, 820 and 1440 px.
  Its example, `skill/build-mockup/example/workspaces.html`, opens from disk. `tests/test_mockup_example.py` does a
  test of the example in each state, at each width, in both themes.
- **`skill/mockup-to-page/SKILL.md`** translates that mockup one-to-one: tokens to `tokens.css`, state to the URL
  or browser storage, datasets to typed API schemas, and each section type to one component. The page is then proven
  to match at the same widths in both themes, with an accessibility scan and contract tests in CI.
- **`skill/mobile-app-designer/SKILL.md`** designs the screens of a mobile app on top of `/build-mockup`. It reads
  Apple's Human Interface Guidelines, measures Apple's system colors on the simulator with `ios-color-probe.swift`,
  makes the color tokens with a script that tests every contrast pair, chooses category colors by measured
  separation, and publishes an interactive review page.
- **`skill/mobile-app-delivery/SKILL.md`** runs a new mobile app end to end on these standards. It asks the owner
  once, stops only at the gates of money, credentials, licenses, security and approved decisions, and uses the other
  skills for each step. Its first app is local-first, with no backend, so the backend steps are marked as not proven.
- **`skill/mockup-to-page-react/SKILL.md`** translates a mockup into React, TypeScript, Vite and PatternFly for a
  console-style app. PatternFly replaces the look, so the page is proven on content, states and behaviour, not by a
  pixel diff against the mockup.

Each page skill ends with the example's list section in its framework, as code that compiles with `tsc --strict`.

Link them to install them:

```sh
ln -s "$PWD/skill/build-mockup" ~/.claude/skills/build-mockup
ln -s "$PWD/skill/mockup-to-page" ~/.claude/skills/mockup-to-page
ln -s "$PWD/skill/mockup-to-page-react" ~/.claude/skills/mockup-to-page-react
ln -s "$PWD/skill/mobile-app-designer" ~/.claude/skills/mobile-app-designer
ln -s "$PWD/skill/mobile-app-delivery" ~/.claude/skills/mobile-app-delivery
ln -s "$PWD/skill/mobile-device-test" ~/.claude/skills/mobile-device-test
```

The render and check tools they use live in Inkcast's `scripts/mockups/` (`render.js`, `check.py`), where the
standard was decided (Inkcast ADR-0016); the skills name them and their commands.

## Application architecture

**`skill/app-architect/SKILL.md`** reviews an application, new or existing, and returns a modernization plan grounded
in measured evidence: inventories, a twelve-factor scorecard, observability against a layered OpenTelemetry standard,
an adversarial security review, KEDA scaling with the TLS and identity each scaler needs, CI/CD, a portability map to
open standards and managed services, and a phased roadmap. Every finding carries its full fix and a test that fails
before it and passes after. The skill runs in its own forked agent (`context: fork`), so the review's reading stays
out of the conversation and only its report comes back. Its figures are made with `/visual` and its dashboards with
`/dashboard`. Its worked example is Fabric Coffee, demo 57 of
[cilium-implementation-poc](https://github.com/ephico2real2/cilium-implementation-poc). Its section 0 is contracts first:
`skill/app-architect/CONTRACTS.md` holds the contracts that an application defines on day 1, each with its open
standard, the check that fails CI, its artifact, and [cmapi](https://github.com/ephico2real2/cmapi) as the example.

If a provider has no sandbox, **`skill/mock-app/SKILL.md`** plans a mock app for it. It runs in its own forked agent. It researches current practice online, reads the public API documentation
and contract of each provider, and compares them with the calls of the client. The plan gives the build choice, and an
OpenAPI contract and the authentication of each provider, with test values only. It also gives the contract tests
and a phased plan with a proof for each step. `/app-architect` sends each provider with no sandbox to it.

```sh
ln -s "$PWD/skill/app-architect" ~/.claude/skills/app-architect
```

The method and a sample prompt are in [Design an app: a sample prompt](#design-an-app-a-sample-prompt).

## Adversarial review

**`skill/adversarial-review/SKILL.md`** is the review pass every change gets before it is called ready, and the one
`/app-architect` asks for. A brief of numbered claims goes to two reviewers or more from different model families,
never the author. Each verdict carries its artefact, and each finding carries its full fix and a test that fails
before it and passes after. The orchestrator traces every fix, writes each decision with its reason, applies and
tests, writes the record, and runs a second pass on the fixed head.

```sh
ln -s "$PWD/skill/adversarial-review" ~/.claude/skills/adversarial-review
```

A personal skill wins over a project skill of the same name, so this link hides a repository's own
`.claude/skills/adversarial-review` in that repository.

## Skills: the kit is the one copy

Each general skill lives here, and `~/.claude/skills/<name>` is a link to its directory. Change a skill here, through
a pull request, and never in a copy under `~/.claude/skills`. A copy drifts: on 2026-11-07, three local copies differed
from the kit, and the newer rules were in different places.

```sh
ln -s "$PWD/skill/<name>" ~/.claude/skills/<name>
```

- A new general skill comes here in its first pull request, with its README row and its name in
  `tests/test_skills.py`.
- This repository is public. A skill holds no firm name, no client name, no client number and no private host. An
  example from client work names the kind of work, not the client.
- A skill for one client or one project lives in that repository, under `.claude/skills/`.
- A fact about one machine, such as an installed version, goes into the memory of the agent, not into the skill.

## Why a kit

The renderer used to live in three copies with two behaviours. A fix made in one place (#342's failed-font check)
did not reach the others, and one vendored copy still lacks it
(group-sync-dashboard #436). Installing one pinned version replaces the copies.

## Tests

Install first, once per clone, and run from that virtualenv:

```sh
python3 -m venv .venv
.venv/bin/pip install ".[test]"
.venv/bin/playwright install chromium
.venv/bin/python -m pytest tests -q
```

A `pytest` from your PATH fails at collection with `ModuleNotFoundError: No module named 'diagram_kit'` or `'playwright'`.
That means the setup above has not been done, not that a test failed. `tests/test_skills.py` has no such imports, so it
passes either way and proves nothing about the rest. The tests of `doc-docx` skip without `pandoc` on the PATH, and its byte test skips on any version but 3.12.1.

No test reaches the network. The browser tests inline a font from `tests/fixtures/fonts/` (Inter, SIL Open Font
License 1.1, `tests/fixtures/fonts/OFL.txt`). The dashboard tests run no container and ask no Prometheus: they use a
saved `percli` result (`tests/fixtures/dashboard/`) and an API answered from a table.

## Prior art

[cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) (MIT, Cathryn Lavery) is the same
pattern: self-contained HTML and SVG pages, colour tokens, and a Playwright export. It was there first. This kit was
written independently, and keeps its own page format. From diagram-design it borrows:

- **measuring labels against their boxes.** Its `verify-geometry.py` checks label plates against nodes, and its
  `verify-treemap.py` estimates text width per em. Ours measures the drawn text in the browser;
- **WCAG contrast as a gate.** Its `verify-heatmap.py`, `verify-dumbbell.py` and onboarding rules check contrast;
  ours checks every figure text against the box under it, and the template's tokens;
- **an exactly pinned Playwright**, chosen deliberately, because the output is pixels.

`RESEARCH.md` §1 lists each of its checks and what was taken, adapted or left, and why.

## Licence

| What | Licence | What it means |
|---|---|---|
| the renderer, the tests, the documents | [MPL-2.0](LICENSE) | use it for anything, commercial included; keep the notices; a changed copy of a kit file you distribute stays open under the MPL |
| `diagram_kit/template.html`, `examples/` | [MIT-0](LICENSES/MIT-0.txt) | a page started from the template, and its PNGs, are yours with no obligation |

Credit the kit as `diagram-kit (https://github.com/ephico2real2/diagram-kit), MPL-2.0` and keep `NOTICE` with any
copy. Please send enhancements back as a pull request (`CONTRIBUTING.md`): the licence keeps changed kit files open,
and a pull request is how they reach every project that uses the kit.
