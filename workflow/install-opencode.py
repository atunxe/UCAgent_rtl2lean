"""Update existing rtl2lean OpenCode instructions, preserving local content and a backup."""
from pathlib import Path
import os
import shutil
import stat
import subprocess
import tempfile

home = Path.home()
wf = home / ".local/bin/rtl2lean-workflow"
version = subprocess.check_output([wf, "--version"], text=True)
if not version.startswith("rtl2lean-workflow 1.5.1 "):
    raise SystemExit("Install the matching workflow first")
guide = wf.resolve().parent / "WORKFLOW_ZH.md"
if not guide.is_file():
    raise SystemExit("Missing workflow guide")
config = home / ".config/opencode"
src = home / "rtl2lean-open-evidence/opencode"
primary = config / "skills/rtl2lean-open-evidence"
ut = config / "skills/rtl2lean-ut"
prompt = """## Locked verification for module requests (workflow 1.3.0)

For new module verification and OPEN repair read `~/.local/share/rtl2lean-workflow/1.3.0/WORKFLOW_ZH.md` first.
Use `~/.local/bin/rtl2lean-workflow` (wf) and confirm its version. Use `wf native` for pinned conversion,
inspection and replay. On a new, frozen model create a lock with `wf lock-model`. Reuse existing locks
unchanged. For module acceptance use `wf verify-locked` with the plan and complete reviewed inventory.
This takes precedence over the legacy verify and ut.py verify paths below for locked module runs.
Keep named smoke/replay shortcuts and explicit user-requested checks intact. Run additional pytest
or coverage separately when needed. Use fresh directories and do not mix concurrent model builds.
Read workflow_result.json, result_map.md, diagnosis_zh.md and diagnosis.json. Check every environment-only
checkpoint against the specification, report assumptions separately, and preserve genuine missing goals.
First replay a checked failure, including reset idle, delayed flush, simultaneous response and the following
frame when applicable. Check alternate local inventory suggestions for missing evidence before authoring
new proofs. Inspect advisory probes for clean OPEN assertions. Use register-bridge for packed state,
split wide obligations by index, and prove auxiliary invariants rather than assuming them. Continue to
the original Lean theorem and rerun full locked acceptance. Never count SAT, UNSAT, LRAT files, or
bounded search alone as a Lean proof or checked counterexample."""
command = """模块验证和 OPEN 修复请先运行 `~/.local/bin/rtl2lean-workflow --version`，按 `~/.local/share/rtl2lean-workflow/1.3.0/WORKFLOW_ZH.md` 使用 lock-model 和 verify-locked。检查 diagnosis_zh.md，优先回放反例，核对候选清单，再继续补证。分开报告环境假设、Lean 证明和外部求解结果。保留现有快捷回归。"""
new_prompt = prompt.replace("1.3.0", "1.4.0").replace("For module acceptance", "For local batch acceptance")
new_prompt += """

For module requests start from the original design document and the complete RTL filelist.
Run wf clock-preflight before a single-clock conversion. Report all derived domains and retain the
original clock gates and X semantics. If conversion fails, report the blocker and continue with
explicitly scoped cone or slice work. Maintain the entire original CK set and review DUT outputs
even when labeled Assume. Review assertion similarity warnings with independent reference checks.
Record known conflicts, including strict stall stability versus gate cancellation. Keep earlier
counterexamples in scope. Audit positive and stale refill traces with check-trace where applicable.
Freeze the reviewed mappings and evidence with wf lock-spec and rerun wf verify-spec. Use
module_result.json and module_report_zh.md as final status. Local verified, simulation and cover
never establish module signoff. If the original spec or mapping is unavailable, report incomplete
scope and list the missing inputs. Do not synthesize a smaller spec from the local proof plan."""
new_command = """先确认 `~/.local/bin/rtl2lean-workflow --version`，按 `~/.local/share/rtl2lean-workflow/1.4.0/WORKFLOW_ZH.md` 操作。模块验证从原规格和完整 RTL 开始，执行 clock-preflight，按批 lock-model、verify-locked，再用 lock-spec 和 verify-spec 汇总。以 module_result.json 为准，单批通过不可签核整模块。保留反例、环境责任、仿真冲突和缺口。快捷回归保持原用法。"""
prompt_15 = new_prompt.replace("1.4.0", "1.5.0") + """

After verify-spec, inspect <out>/report/report_final.html even on nonzero exit. Include its absolute
path in the final response. Use wf report-html <out> to regenerate a saved audit without rerunning Lean.
Report the proven count and denominator separately from original CK coverage and module signoff.
If the audit is missing or inconsistent, describe the error and do not reuse an earlier report."""
command_15 = new_command.replace("1.4.0", "1.5.0") + """ 验证后检查本次输出目录的 report/report_final.html，给出绝对路径、Proven 分子与分母、原规格缺口和签核状态。已有审计可以用 report-html 单独导出。"""
targets = [(d / "SKILL.md", (prompt_15, new_prompt, prompt), prompt_15.replace("1.5.0", "1.5.1")) for d in (primary, ut, src)]
targets += [(p, (command_15, new_command, command), command_15.replace("1.5.0", "1.5.1"))
            for p in (config / "commands/rtl2lean-open.md", src / "rtl2lean-open.md")]
updates = {}
for path, previous, body in targets:
    text = path.read_text(encoding="utf-8")
    if body in text:
        continue
    old = next((s for s in previous if text.count(s) == 1), None)
    if old and not path.is_symlink():
        updates[path] = text.replace(old, body)
        continue
    if path.is_symlink() or "WORKFLOW_ZH.md" in text or not text.startswith("---\n"):
        raise ValueError(f"Review unexpected configuration: {path}")
    end = text.index("\n---\n", 4) + 5
    updates[path] = text[:end] + "\n" + body + "\n\n" + text[end:].lstrip()
if updates:
    backup = Path(tempfile.mkdtemp(prefix="workflow-1.5.1-", dir=home/".local/share/rtl2lean-workflow"))
    print("Backup:", backup)
    for path in updates:
        saved = backup / path.relative_to(home)
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, saved)
    for path, text in updates.items():
        with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False, encoding="utf-8") as tmp:
            tmp.write(text)
            os.fchmod(tmp.fileno(), stat.S_IMODE(path.stat().st_mode))
        os.replace(tmp.name, path)
        print("Updated", path)
else:
    print("OpenCode integration already current")
