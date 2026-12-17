class Memcap < Formula
  desc "Keep AI coding agents inside a RAM budget on macOS"
  homepage "https://github.com/alextitov19/memcap"
  url "https://github.com/alextitov19/memcap/archive/refs/tags/v0.32.8.tar.gz"
  sha256 "1730bc727caa153b6e2d03ae0e656d753510f913d5653f9195248a79ed7f8ae7"
  license "MIT"

  depends_on "jq"
  depends_on :macos

  def install
    libexec.install Dir["libexec/*"]
    (bin/"memcap").write <<~SH
      #!/usr/bin/env bash
      MEMCAP_ROOT="#{prefix}" exec /bin/bash "#{prefix}/bin/memcap-real" "$@"
    SH
    (prefix/"bin").install "bin/memcap" => "memcap-real"
    chmod 0755, bin/"memcap"
  end

  # No `service do` block on purpose: a Homebrew-managed service writes
  # homebrew.mxcl.memcap.plist, which any `brew services stop memcap` removes --
  # whoever or whatever issues it -- leaving memcap not running and unable to
  # return at login, since the plist that would load it is gone. (An earlier
  # version of this comment said `brew upgrade` removes it. That is unproven: the
  # plist survived the upgrade to v0.2.0 on the author's machine. The `stop` path
  # is the one actually observed, and is enough on its own.) memcap installs its
  # own agent instead, which Homebrew never created
  # and so cannot remove. Keeping the block would also leave
  # `brew services start memcap` live as a second mechanism, loading a second
  # agent alongside memcap's own and racing it every 60 seconds.
  #
  # Correction, recorded rather than deleted: an earlier version of this comment
  # blamed `brew upgrade` for a 28-hour enforcement outage on the author's
  # machine. That was wrong. The cause was `memcap uninstall` calling
  # `brew services stop` unsandboxed, reached by the test suite five times per
  # run. Fixed in v0.2.0.
  def caveats
    <<~EOS
      New installations: run `memcap init` to install memcap's own LaunchAgent.
      Existing installations do not need init again. Upgrades preserve the
      owner pause, live policy, Docker settings and agent hook trust.

      v0.32.8 archives reports of accepted tradeoffs (queue waits, queued
      light commands, polling, and memcap's own kills and shutdowns) on this
      Mac instead of filing GitHub issues, and reports now say how long ago
      memcap last acted. Admission, measurement and enforcement are unchanged.

      v0.32.7 keeps a simulator booted while an agent's queued job names it,
      and agent reports now say whether memcap itself acted recently.

      v0.32.6 makes `memcap help` readable and tells init users how to add
      agent hooks later when no Claude Code or Codex profile exists yet.

      v0.32.5 lets a running job's reservation shrink after its peak while the
      queue is busy, instead of holding the peak until the job ends.

      v0.32.4 keeps queued jobs moving across upgrades: a waiting job whose
      installation was removed falls back to the installed memcap. Jobs already
      waiting on an older version still need it; for this one upgrade, use
        HOMEBREW_NO_INSTALL_CLEANUP=1 brew upgrade memcap
      and run `brew cleanup memcap` after they finish.

      v0.32.2 lets the watchdog find Homebrew tools such as docker, so finished
      disposable test environments are cleaned up again. An enabled analytics
      collector is now refreshed automatically by the first watch pass after an
      upgrade; the manual kickstart below is no longer needed. Doctor ignores
      whitespace-only CLAUDE.md/AGENTS.md differences. Admission is unchanged.
      v0.32.3 retires test environments whose containers no longer exist.

      v0.31.0 keeps emulator listings native and explains compound heavyweight
      commands and explicit waits. Private cancellation evidence, bounded 90-day
      checkpoints, compiler learning diagnostics and matched release comparisons
      improve incident diagnosis. Memory limits and kill eligibility are unchanged.
      Existing jobs retain loaded code. Stable hooks adopt the new installation.
      If analytics is enabled, refresh only its collector:
        launchctl kickstart -k gui/$(id -u)/com.memcap.analytics

      v0.30.0 keeps version/lookups native, preserves Codex working directories
      and isolated Claude commands, and corrects queue reporting guidance.
      Expo starts use admission and bounded Metro workers. Supported Expo and
      Android emulator starts retain memory accounting as persistent resources.
      Existing jobs keep loaded code and classification until they finish.
      No owner budgets, pressure gates, VM settings or hook trust are changed.
      Stable hooks adopt the new code. If analytics is enabled, refresh it:
        launchctl kickstart -k gui/$(id -u)/com.memcap.analytics

      v0.29.0 fixes filename-only Python routing, adaptive request admission,
      bounded sampler handoff and child-birth learning. Direct live-agent
      simulator drivers retain ownership protection. Private incident bundles,
      diagnostic retention and runner provenance improve release comparisons.
      No owner budgets, headroom, worker limits or VM settings are changed.
      Doctor distinguishes configuration and trust problems; only the owner can
      review modified Codex hooks in /hooks. Existing jobs retain loaded code.
      Stable hooks load new code on the next invocation. If analytics is enabled:
        launchctl kickstart -k gui/$(id -u)/com.memcap.analytics

      v0.28.2 adds private sampler retry and queue-hook startup/response timing.
      Historical missing timings remain unknown in release comparisons. This
      release measures latency; admission, pressure, cleanup and VM policy stay
      unchanged. No hook integration or agent restart is required. Existing jobs
      retain their loaded runner. If analytics is enabled, refresh its collector:
        launchctl kickstart -k gui/$(id -u)/com.memcap.analytics

      v0.28.1 reports the selected running Colima profile's VM memory ceiling.
      This is a read-only status query; admission, cleanup and VM settings are
      unchanged. No engine restart or hook integration refresh is required.

      v0.28.0 counts OrbStack VM/helper memory and follows the selected Docker
      endpoint. Desktop settings no longer describe an OrbStack ceiling.
      Supported mise/just/hyperfine and developer tool wrappers retain native
      lightweight calls while known heavy work uses the existing admission policy.
      No budgets, headroom, pressure thresholds or worker limits are changed.
      Existing trusted hooks load the new package at their next invocation;
      existing jobs retain their loaded runner. No integration/trust reset is needed.

      v0.27.0 uses explicit Bash dispatch in memcap-owned bridges and this wrapper
      to mitigate a reported macOS nested-script kernel allocation leak. Existing
      leaked memory cannot be reclaimed by upgrading; save work before a reboot.
      New analytics records signed kernel-zone growth with boot/build coverage.
      Fully measured child births can contribute to conservative learning; missing
      measurements still cannot lower estimates. Environment help remains native.
      Abandoned simulator leaves can enter idle observation during Shutting Down;
      live mobile tools, active devices, ownership, grace and signal checks remain.
      Pressure, headroom, fixed memory floors and the owner pause stay unchanged.
      If analytics is already enabled, refresh only its collector for new fields:
        launchctl kickstart -k gui/$(id -u)/com.memcap.analytics
      Existing managed jobs keep their loaded runner; new commands use this version.
      Existing trusted stable hooks remain compatible; their text need not change.
      Explicit integration adopts new hook templates and requires session reload
      and independent owner review of any changed Codex hook trust.

      v0.23.0 learns automatic estimates from fixed requests without changing
      their floors. For ordinary builds/tests, omit --memory for automatic sizing.
      Save private release baselines outside rolling retention:
        memcap analytics snapshot ~/memcap-before --days 1
        memcap analytics release-compare ~/memcap-before ~/memcap-after
      Compare completed waits, pending ages, pressure and measurement coverage.
      Version labels follow recorded runner metadata, not installation time.

      v0.22.0 reserves disposable test stacks and their workload together before
      starting containers: `memcap environment run --memory TOTAL_GIB
      --compose compose.test.yaml -- TEST_COMMAND`. Verified owned containers stop
      after completion; volumes, pins, live claims and uncertain ownership remain
      protected. Existing untracked stacks are not adopted or stopped.
      Lightweight wrappers stay native, supported shell stages admit separately,
      and analytics retain pending ages and separate tagged monitoring work.
      Existing supervisors keep their loaded code; active jobs are not restarted.

      v0.21.0 routes lightweight and unknown-demand calls natively. Only positive
      heavyweight evidence enters the shared queue. Local helpers, package scripts
      and Git hooks are inspected without execution; tool permissions still apply.
      First-run unknown allocations remain possible; memcap is not a kernel cap.
      Heavy admissions rotate across parent sessions. Pressure and headroom checks
      remain; accumulated swap alone is not an admission blocker.

      Refresh agent guidance and managed timeout ceilings after upgrading:
        memcap integrate
        memcap doctor
      Integration preserves unrelated settings and backs up changed originals.
      Reload sessions to adopt changed hooks or timeout ceilings. Existing runners
      retain their loaded code. Codex hook trust is reviewed by the owner in /hooks.
      Stable hooks load new code at their next invocation.

      Allow needed managed jobs up to 24 hours, including admission waiting:
        memcap run --wait 86400 -- your-build-command
      Prefer native completion notifications. Otherwise block on the existing
      native task; if unavailable, `memcap wait --session --timeout 60` observes
      this scope without creating another job. Never duplicate queued work.

      Optional local analytics (Python 3.9+):
        memcap analytics enable --service --claude
        memcap analytics today
        memcap analytics html ~/Downloads/memcap-performance.html
        memcap analytics doctor
      v0.21.0 repairs recording at the SQLite storage cap. Analytics distinguishes
      build, policy and pause cohorts; missing coverage remains unknown. Native
      Claude token telemetry requires a newly started process; Codex token usage
      remains unknown. No transcript scraping or public analytics upload.

      Optional temporary raw command evidence, kept only on this Mac:
        memcap trace on
        memcap trace status
        memcap trace clear
      Capture expires after 24 hours and storage is bounded. Raw commands are
      separate from public reporting. Inspect routing with `memcap classify`.

      Optional sanitized feedback requires explicit owner opt-in:
        memcap report enable
        memcap report lightweight-queued --context repository-search
      Reports contain fixed categories and numeric facts, never raw commands or
      private paths. Report each incident once; without consent it stays local.

      Inspect current enforcement, queue and diagnostics:
        memcap status
        memcap queue
        memcap diagnostics
      Docker's VM ceiling is not a reservation. Never infer admission from it.
      Paused commands retain native task behavior and worker settings.
    EOS
  end

  test do
    ENV["MEMCAP_CONFIG_HOME"] = (testpath/"config").to_s
    ENV["MEMCAP_STATE_HOME"] = (testpath/"state").to_s
    ENV["MC_DRY_RUN"] = "1"
    assert_match "usage", shell_output("#{bin}/memcap help")
    assert_match "memcap #{version}", shell_output("#{bin}/memcap version")
    assert_match "No pressure snapshots", shell_output("#{bin}/memcap diagnostics")
  end
end
