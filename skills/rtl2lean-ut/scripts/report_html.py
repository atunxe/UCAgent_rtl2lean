#!/usr/bin/env python3
"""Build an offline HTML report from a rtl2lean-workflow verify-spec result."""
import argparse
from collections import Counter, defaultdict
from hashlib import sha256
from html import escape
import json
import os
from pathlib import Path
import re
import sys
import tempfile
from urllib.parse import quote


PROOF = {"assert", "live", "custom"}
LABEL = dict(proven="已证明", counterexample="反例", unresolved="未决",
             bounded_proven="有界证明", covered="已覆盖", assumption="假设",
             missing="缺证据", conflict="有阻塞", environment="环境责任",
             review_required="待复核", partial="局部证据", owner_review="责任待定")
SCOPE = dict(full="整模", cone="输出锥", slice="局部切片")


def esc(x):
    return escape(str(x))


def badge(status):
    tone = {"proven": "ok", "covered": "ok", "counterexample": "bad",
            "bounded_proven": "warn", "unresolved": "warn", "conflict": "warn"}.get(status, "")
    return f'<span class="badge {tone}">{esc(LABEL.get(status, status))}</span>'


def ratio(a, b):
    return f"{100*a/b:.2f}%" if b else "—"


def read(p):
    return json.loads(p.read_text(encoding="utf-8"))


def witness_table(witness):
    """Limit the preview for large buses and long counterexample traces."""
    trace = witness.get("trace")
    if not isinstance(trace, list) or not trace:
        return ""
    focus = next((i for i, r in enumerate(trace) if isinstance(r, dict)
                  and r.get("cycle") == witness.get("cycle")), len(trace) - 1)
    start = max(0, focus - 15)
    window = [r for r in trace[start:focus+1] if isinstance(r, dict)]
    signals = list(dict.fromkeys((io, key) for r in window for io in ("inputs", "outputs")
                                 if isinstance(r.get(io), dict) for key in r[io]))
    if not signals:
        return ""
    parts = [f"<p>Lean 见证 · 展示 {len(window)} / {len(trace)} 拍，"
             f"{min(len(signals), 24)} / {len(signals)} 个信号。完整数据见批次 JSON。</p>",
             '<div class="scroll"><table class="wave"><thead><tr><th>信号 / 拍</th>']
    parts.extend(f'<th>{esc(r.get("cycle", "—"))}</th>' for r in window)
    parts.append("</tr></thead><tbody>")
    for io, key in signals[:24]:
        parts.append(f'<tr><th>{io} · {esc(key)}</th>')
        for r in window:
            data = r.get(io)
            value = str(data.get(key, "—")) if isinstance(data, dict) else "—"
            flag = ' class="bad"' if r.get("cycle") == witness.get("cycle") else ""
            parts.append(f'<td{flag}>{esc(value if len(value) <= 40 else value[:37] + "…")}</td>')
        parts.append("</tr>")
    return "".join(parts) + "</tbody></table></div>"


def collect(folder, result):
    problems = [str(x) for x in result["errors"]]
    mapped = defaultdict(list)
    for ck, row in result["rows"].items():
        for evidence in row["evidence"]:
            for prop in evidence["properties"]:
                mapped[evidence["batch"], prop["id"]].append((ck, prop))
    items, counts = {}, Counter()
    for name, batch in result["batches"].items():
        if not name or Path(name).name != name or name in (".", ".."):
            raise ValueError("无效批次名")
        path = folder / name / "result_proof.json"
        if batch["exit_code"] == 2 or not path.is_file() or not path.resolve().is_relative_to(folder):
            problems.append(f"{name} 审计失败或缺少性质结果")
            continue
        try:
            data = read(path)
        except (ValueError, OSError) as exc:
            problems.append(f"{name} 批次文件读取失败 · {exc}")
            continue
        sources = {s["file"]: s["sha256"] for s in data.get("proof_sources", [])}
        local = Counter()
        for p in data["properties"]:
            key = name, p["id"]
            links = mapped.pop(key, [])
            if key in items or any(p[k] != ref[k] for _, ref in links for k in ("status", "kind")):
                problems.append(f"{name} / {p['id']} 重复或映射不一致")
            items[key] = dict(p, cks=[ck for ck, _ in links], sources=sources,
                              anchor=f"prop-{len(items)}")
            if (p["kind"] not in PROOF | {"cover", "assume", "fair"} or
                    p["status"] not in {"proven", "counterexample", "unresolved", "bounded_proven",
                                        "covered", "assumption"}):
                problems.append(f"{name} / {p['id']} 未识别的性质类型或状态")
            local[p["status"]] += 1
        if local != Counter(data["summary"]):
            problems.append(f"{name} 性质计数与批次汇总不符")
        counts.update(local)
    if mapped or counts != Counter(result["native_counts"]):
        problems.append("批次明细与模块审计记录不符")
    return items, problems


def render(folder, out, notes_path=None):
    folder = folder.resolve()
    root = folder.parent
    manifest = folder / "module_result.json"
    raw = manifest.read_bytes()
    result = json.loads(raw)
    lock = folder / "spec.lock.json"
    hashes = read(lock).get("hashes", {}) if lock.is_file() else {}
    items, problems = collect(folder, result)
    notes = read(notes_path) if notes_path and notes_path.is_file() else {}
    stale_notes = bool(notes and notes.get("module_sha256") != sha256(raw).hexdigest())
    if stale_notes:
        notes = {}
    rows, batches = result["rows"], result["batches"]
    ck_ids = {k: f"ck-{i}" for i, k in enumerate(rows)}
    dut = [r for r in rows.values() if r["owner"] == "dut"]
    linked = sum(bool(r["evidence"]) for r in dut)
    stats = Counter(p["status"] for p in items.values() if p["kind"] in PROOF)
    other = Counter(p["kind"] for p in items.values())
    n = sum(stats.values())
    proven = stats["proven"]
    rate = "待核对" if problems else ratio(proven, n)
    title = notes.get("title", result["top"])

    def resolve_input(path):
        if os.name == "nt" and str(path).startswith("/") and root.drive.startswith("\\\\"):
            return (Path(root.anchor) / str(path).lstrip("/")).resolve()
        return Path(path).resolve()

    def link(path, label, *, locked=False):
        path = resolve_input(path)
        if not (locked or path.is_relative_to(root)) or not path.is_file():
            return ""
        # WSL files and Windows drives have different roots in Windows browsers.
        distro = os.environ.get("WSL_DISTRO_NAME", "")
        if distro and re.match(r"^/mnt/[a-z]/", out.as_posix()) and not re.match(r"^/mnt/[a-z]/", path.as_posix()):
            url = "file://wsl.localhost/" + quote(distro, safe="") + quote(path.as_posix())
            return f'<a href="{url}" target="_blank" rel="noopener">{esc(label)} ↗</a>'
        if path.drive != out.drive:
            return f'<a href="{esc(path.as_uri())}" target="_blank" rel="noopener">{esc(label)} ↗</a>'
        url = quote(os.path.relpath(path, out.parent).replace(os.sep, "/"))
        return f'<a href="{url}" target="_blank" rel="noopener">{esc(label)} ↗</a>'

    def prop_link(p):
        return f'<a href="#{p["anchor"]}">{esc(p["id"])}</a>'

    def caption(name, p):
        desc = re.sub(r"^\[FG-[^\]]+\]\s*", "", p.get("description") or "")
        return notes.get("labels", {}).get(name + "/" + p["id"], desc or p["id"])

    def evidence_html(p, ev):
        file = ev.get("file") or ""
        path = resolve_input(file)
        text = f'<p><b>{esc(ev.get("kind", ""))}</b>　{esc(ev.get("name", ""))} · '
        text += "已采纳" if ev.get("accepted") else "未采纳"
        locked = file in hashes and hashes[file] == p["sources"].get(file) and path.suffix == ".lean"
        text += f'　{link(path, path.name + " L" + str(ev.get("line", "")), locked=locked)}</p>'
        if file in p["sources"] and (locked or path.is_relative_to(root)) and path.is_file() and path.suffix == ".lean":
            if path.stat().st_size <= 32768:
                src = path.read_bytes()
                if sha256(src).hexdigest() == p["sources"][file]:
                    text += f'<pre class="src">{esc(src.decode("utf-8"))}</pre>'
                else:
                    text += '<p class="bad">文件与证明记录的 SHA-256 不符，已隐藏源码。</p>'
        if ev.get("axioms"):
            text += '<small>依赖公理　' + esc(" · ".join(ev["axioms"])) + '</small>'
        return text

    buf = []
    add = buf.append
    sign = "签核受阻" if result["module_signoff"] == "blocked" else "待人工复核"
    add(f"""<!doctype html><html lang="zh-CN"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{esc(title)} · Lean 验证报告</title><style>{CSS}</style>
<body><header><div class="wrap"><b>rtl2lean</b><span> /　工作流 {esc(result['workflow_version'])}</span>
<button id="print">打印 / PDF</button></div></header><main class="wrap">
<div class="intro"><div><small>模块验证报告　/　{esc(result['top'])}</small>
<h1>{esc(title)}</h1></div><div class="result">
<strong>{sign}</strong>　{esc(result['outcome'])} / {esc(result['module_signoff'])}</div></div>
<nav><a href="#summary">结果概览</a><a href="#props">Lean 性质</a><a href="#trace">反例分析</a>
<a href="#spec">原规格 CK</a><a href="#files">证据文件</a></nav>""")
    if problems:
        add('<p class="bad box">审计记录不完整，以下仅显示可读明细。' + esc(" · ".join(problems)) + '</p>')
    if stale_notes:
        add('<p class="warn box">本次结果已变化，旧版案例注释和回放已隐藏。</p>')
    add(f"""<section id="summary" class="grid"><div class="box main">
<b>Lean 证明率 · Proven</b><div class="rate">{rate} <span>{proven} / {n} 条</span></div>
<div class="bar">""")
    for state, count in stats.items():
        color = {"proven": "#0b917b", "counterexample": "#de614f"}.get(state, "#e4ac4d")
        add(f'<i style="background:{color};width:{count/n*100}%"></i>')
    add(f"""</div><div class="legend"><span>已证明 <b>{proven}</b></span>
<span>反例 <b>{stats['counterexample']}</b></span><span>未决 OPEN <b>{stats['unresolved']}</b></span>
<span>有界 <b>{stats['bounded_proven']}</b></span></div></div>
<div class="box"><b>原规格 · DUT 证据登记</b>
<div class="rate">{linked} / {len(dut)} <span>项有映射</span></div>
<div class="legend">""")
    for state, count in Counter(r["status"] for r in dut).items():
        add(f'<span>{badge(state)} <b>{count}</b></span>')
    add(f"""</div><p>共 {len(rows)} 项 CK。已登记项含反例和局部证据，不代表通过。</p></div></section>
<p>Proven 率 = 已证明条数 ÷ 各批次的证明目标总数（assert、live、custom）。辅助引理和仿真不计入。<br>
单独统计　cover {other['cover']} 条（已覆盖 {result['native_counts'].get('covered', 0)} 条） ·
假设及公平性约束 {other['assume']+other['fair']} 条</p>
<div class="scroll"><table><thead><tr><th>批次 / 范围</th><th>已证明 / 证明目标</th>
<th>Proven 率</th><th>反例</th><th>未决</th><th>原始结论</th></tr></thead><tbody>""")
    for name, batch in batches.items():
        c = Counter(p["status"] for (b, _), p in items.items() if b == name and p["kind"] in PROOF)
        scope = batch["scope"]
        add(f"""<tr><td><b>{esc(name)}</b>　{esc(SCOPE.get(scope, scope))} · {esc(scope)}</td>
<td>{c['proven']} / {sum(c.values())}</td><td>{'—' if problems else ratio(c['proven'], sum(c.values()))}</td>
<td>{c['counterexample']}</td><td>{c['unresolved']}</td><td>{esc(batch['outcome'])}</td></tr>""")
    add("</tbody></table></div>")
    for name, batch in batches.items():
        for msg in (batch.get("warnings") or []) + ([batch["error"]] if batch.get("error") else []):
            add(f'<p class="warn box">{esc(name)}　{esc(msg)}</p>')
    if notes.get("scope"):
        add(f'<p class="note">{esc(notes["scope"])}</p>')
    elif batches and all(b["scope"] != "full" for b in batches.values()):
        add('<p class="note">已登记的批次均为局部模型。即使所有性质都已证明，仍需检查整模与原规格的对应关系。</p>')
    clock = result.get("clock_check")
    if clock:
        add(f'<p>时钟检查　{esc(clock["outcome"])} · {esc(clock["detail"])}　'
            f'{link(folder / "clock_check" / clock["file"], "预检记录")}</p>')
    for sim in result.get("simulations", []):
        add(f'<p>仿真复核　{esc(sim["profile"])} · 退出码 {esc(sim["exit_code"])} · '
            f'异常拍 {esc(sim["cycles"])}　{link(folder / sim["report"], "记录")}</p>')

    add("""<section id="props"><h2>Lean 性质 <small>点击条目查看断言和证据</small></h2>
<div class="tools"><input id="q" type="search" placeholder="查找 CK、性质名、信号或定理" aria-label="搜索性质">""")
    for control, label, values in [("status", "状态", dict.fromkeys(p["status"] for p in items.values())),
                                   ("batch", "批次", batches)]:
        add(f'<select id="{control}" aria-label="{label}"><option value="">全部{label}</option>')
        for value in values:
            add(f'<option value="{esc(value)}">{esc(value)}</option>')
        add("</select>")
    add('<output aria-live="polite"></output><button id="clear">重置</button></div><div class="list">')
    for (name, _), p in items.items():
        st = p["status"]
        loc, lean = p.get("location") or {}, p.get("lean") or {}
        file = resolve_input(loc.get("file") or "")
        source = link(file, f"{file.name} L{loc.get('line', '')}",
                      locked=loc.get("file") in hashes) or esc(p.get("source", ""))
        cks = " · ".join(p["cks"]) or "无 CK 映射"
        add(f"""<details id="{p['anchor']}" data-status="{esc(st)}" data-batch="{esc(name)}">
<summary>{badge(st)}<div><b>{esc(caption(name,p))}</b><br><code>{esc(p['id'])} · {esc(p['kind'])}</code></div>
<div class="right">{esc(cks)}<br><small>{esc(name)} / {esc(st)}</small></div></summary>
<div class="detail"><p>{esc(p.get('description',''))}</p>
<b>RTL 检查目标</b>　{source}<pre>{esc(p.get('statement') or '')}</pre>
<b>Lean 命题</b>　<code>{esc(lean.get('statement',''))}</code>
<p>{esc(p.get('reason',''))} · {esc(p.get('scope',''))}</p>""")
        for ev in p.get("evidence", []):
            add(evidence_html(p, ev))
        if st == "counterexample":
            add(f'<a href="#trace-{p["anchor"]}">查看反例 ↓</a>　')
        for ck in p["cks"]:
            add(f'<a href="#{ck_ids[ck]}">{esc(ck)} 原规格 ↓</a>　')
        add("</div></details>")
    add('</div><p id="empty" hidden>没有匹配项，请更改筛选条件。</p></section>')
    add('<section id="trace"><h2>反例分析</h2><div class="grid">')
    cycles = set()
    for (name, pid), p in items.items():
        if p["status"] != "counterexample":
            continue
        cycle = (p.get("witness") or {}).get("cycle")
        cycles.add(cycle)
        when = f"t = {esc(cycle)}" if cycle is not None else "反例"
        add(f"""<article class="box" id="trace-{p['anchor']}"><b class="badge bad">{when}</b>　{prop_link(p)}
<h3>{esc(caption(name,p))}</h3>""")
        lines = notes.get("analysis", {}).get(name + "/" + pid, [])
        for line in lines or [rows[k]["blocker"] for k in p["cks"] if rows[k].get("blocker")]:
            add(f"<p>{esc(line)}</p>")
        add(witness_table(p.get("witness") or {}))
        add("</article>")
    if not cycles:
        add("<p>已读取的性质中无反例。</p>")
    add("</div>")
    if notes.get("replay_sha256"):
        log = (root / "replay/direct.log").resolve()
        if not log.is_relative_to(root) or not log.is_file() or sha256(log.read_bytes()).hexdigest() != notes["replay_sha256"]:
            add('<p class="warn">回放文件丢失或已变更，未展示回放数据。</p>')
        else:
            add(f'<p>{esc(notes["replay_note"])}</p><div class="scroll"><table class="wave"><thead><tr>')
            signals = [dict(re.findall(r"(\w+)=([\d,]+)", line)) for line in log.read_text().splitlines()
                       if line.startswith("cycle=")]
            for i in ["拍"] + [r["cycle"] for r in signals]:
                add(f"<th>{esc(i)}</th>")
            add('</tr></thead><tbody>')
            for key in signals[0]:
                if key == "cycle":
                    continue
                add(f'<tr><th>{esc(key)}</th>')
                for sample in signals:
                    flag = ' class="bad"' if int(sample["cycle"]) in cycles else ""
                    add(f'<td{flag}>{esc(sample[key])}</td>')
                add("</tr>")
            add("</tbody></table></div>")
    add("""</section><section id="spec"><h2>原规格 CK <small>点击性质名返回 Lean 证据</small></h2>
<p>同一项 CK 可以包含多条断言。某个子目标已证明，仍可能有其他子目标缺证据或出现反例。</p>
<div class="scroll"><table><thead><tr><th>原规格 / 行号</th><th>审计状态</th>
<th>要求与阻塞原因</th><th>关联性质</th></tr></thead><tbody>""")
    for ck, row in rows.items():
        links = [prop_link(items[e["batch"], p["id"]]) for e in row["evidence"] for p in e["properties"]
                 if (e["batch"], p["id"]) in items]
        add(f"""<tr id="{ck_ids[ck]}"><td><b>{esc(ck)}</b><br><small>L{esc(row['line'])} · {esc(row['kind'])}</small></td>
<td>{badge(row['status'])}<br><small>{esc(row['status'])}</small></td>
<td>{esc(row['requirement'])}<br><small>{esc(row.get('blocker') or '')}</small></td>
<td>{'<br>'.join(links) or '—'}</td></tr>""")
    add('</tbody></table></div></section><section id="files"><h2>证据文件</h2><div class="box links">')
    for rel, label in [("module_result.json", "审计汇总 JSON"), ("module_report_zh.md", "中文审计报告"),
                       ("spec.lock.json", "锁定清单"), ("clock_check/clocks.json", "时钟预检")]:
        add(link(folder / rel, label))
    add(link(result["spec"], "规格原文", locked=result["spec"] in hashes))
    for name in batches:
        add(link(folder / name / "result_proof.json", name + " 性质明细"))
        add(link(folder / name / "workflow_result.json", name + " 工作流结论"))
        add(link(folder / name / "diagnosis_zh.md", name + " 诊断"))
        add(link(folder / name / "result_map.md", name + " 映射"))
    for rel, label in notes.get("files", {}).items():
        add(link(root / rel, label))
    add(f"""</div><p>本页来自已保存的审计结果。文件链接需保留原目录结构。生成报告不会重跑证明或改变签核结论。</p>
<small>module_result.json · SHA-256　{sha256(raw).hexdigest()}</small></section></main>
<script>{JS}</script></body></html>""")
    return "".join(buf), rate, problems


def add_arguments(parser):
    parser.add_argument("folder", type=Path, nargs="?", default=Path.cwd(),
                        help="组件目录，或包含 module_result.json 的审计目录")
    parser.add_argument("--out", type=Path, help="输出的 HTML 文件")


def export(folder, out=None):
    """Keep reports isolated by audit, including concurrent exports."""
    folder = folder.resolve()
    out = (out or folder / "report/report_final.html").absolute()
    if out.suffix.lower() != ".html" or out.is_symlink():
        raise ValueError("输出必须为普通 .html 文件")
    if not out.parent.resolve().is_relative_to(folder) and out.parent == folder / "report":
        raise ValueError("报告目录不能链接到审计目录之外")
    notes = folder / "report/report_notes.json"
    if not notes.exists() and folder.name == "module":
        notes = folder.parent / "report/report_notes.json"
    page, rate, problems = render(folder, out, notes)
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=out.parent, delete=False, mode="w", encoding="utf-8") as tmp:
        tmp_path = Path(tmp.name)
        try:
            tmp.write(page)
            tmp.close()
            os.replace(tmp_path, out)
        finally:
            tmp_path.unlink(missing_ok=True)
    print(f"Lean Proven {rate}  ·  HTML {out}")
    if problems:
        print("；".join(problems), file=sys.stderr)
    return 2 if problems else 0


def run_report(args, native=None):
    folder = args.folder.resolve()
    if not (folder / "module_result.json").is_file():
        folder = folder / "module"
    return export(folder, args.out)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    add_arguments(parser)
    try:
        return run_report(parser.parse_args())
    except (OSError, ValueError, KeyError, TypeError, IndexError, AttributeError) as exc:
        parser.error(str(exc))


CSS = """
*{box-sizing:border-box}html{scroll-padding:18px}body{margin:0;background:#f4f7fa;color:#162d44;font:15px/1.65 "Segoe UI","Microsoft YaHei",sans-serif;font-variant-numeric:tabular-nums}
.wrap{max-width:1160px;width:92%;margin:auto}main{padding-bottom:60px}header{background:#112d44;color:white;padding:14px 0}
header b{font-size:20px;letter-spacing:.5px}header span{color:#c4d8ea;margin-left:12px;font-size:13px}
header button{float:right;color:white;background:#204660;border-color:#48708a}
h1,h2,h3,p{margin:0}h1{font:700 38px/1.25 Consolas,monospace;letter-spacing:-1px}h2{font-size:22px;margin-bottom:14px}h3{font-size:17px;margin-top:14px}
small,code,output{font-size:13px;color:#566d81;overflow-wrap:anywhere;font-weight:400}h2 small{margin-left:12px}p{color:#485f73;margin:12px 0}
a{color:#076593;text-decoration:none;font-weight:500}a:hover{text-decoration:underline}
.intro,.legend,.tools,.links,nav{display:flex;align-items:center;flex-wrap:wrap;gap:12px 22px}
.intro{justify-content:space-between;padding:30px 0 20px}.result{font:14px Consolas,monospace}.result strong{font:600 16px "Microsoft YaHei",sans-serif;color:#a63d31}
nav{border-bottom:1px solid #cedbe4;padding:0 0 13px;gap:10px 28px}nav a{color:#29475e;font-weight:600}
section{margin-top:34px}#summary{margin-top:21px}.grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:18px}
.box,.list,.scroll{background:white;border:1px solid #d8e2ea;border-radius:13px;overflow:hidden}.box{padding:20px 24px}.box p:last-child{margin-bottom:0}
.main{background:#122f48;color:white;border-color:#122f48}.rate{font-size:43px;font-weight:650;letter-spacing:-1.5px;line-height:1.5}.rate span{font-size:16px;letter-spacing:0;font-weight:400;opacity:.8}
.main .rate{color:#79e4ca}.main .rate span{color:white}.legend{font-size:14px;margin-top:14px;gap:10px 20px}.legend b{margin-left:4px}
.bar{display:flex;height:8px;border-radius:8px;overflow:hidden;background:#365269;margin:8px 0 17px}.bar i:first-child{background:#48caae}
.badge{display:inline-block;white-space:nowrap;min-width:64px;text-align:center;padding:3px 10px;border-radius:6px;font-size:13px;background:#edf2f6;color:#52677b;font-weight:600}
.ok{color:#006857;background:#d9f5ed}.bad{color:#a02e22;background:#ffe8e2}.warn{color:#8b5100;background:#fff0cc}
.scroll{overflow:auto}table{border-collapse:collapse;width:100%;font-size:14px;text-align:left}th,td{padding:11px 16px;border-bottom:1px solid #e4eaf0}th{background:#eaf0f6;color:#425b72;white-space:nowrap}
tr:last-child td{border:0}#spec td:not(:nth-child(3)){white-space:nowrap}#spec td:nth-child(3){min-width:240px}.wave td,.wave th{font:14px Consolas,monospace;text-align:center;white-space:nowrap;padding:10px}
.wave th:first-child{position:sticky;left:0}.wave td.bad{font-weight:bold}.note{border-left:3px solid #4084ab;background:#e8f2fa;padding:12px 16px}
input,select,button{background:white;color:inherit;border:1px solid #c7d5e2;border-radius:7px;padding:8px 12px;font-size:14px;font-family:inherit;min-height:36px}
button,select,summary{cursor:pointer}input{flex:1;min-width:150px}.tools{margin-bottom:13px;gap:10px}output{min-width:50px}
summary{display:grid;grid-template-columns:80px 1fr auto 18px;align-items:center;padding:14px 20px;gap:14px;list-style:none}
summary::after{content:'+';font-size:22px;color:#527993}details[open] summary::after{content:'−'}details+details{border-top:1px solid #e0e7ee}
summary:hover,details[open] summary{background:#eff6fb}.right{text-align:right;font-size:14px}.detail{padding:6px 24px 20px}
pre{white-space:pre-wrap;overflow-wrap:anywhere;background:#edf3f8;padding:14px 18px;border-radius:8px;font:14px/1.6 Consolas,monospace}
.src{background:#112d44;color:#dbf6ff}article,summary,.detail,.intro{overflow-wrap:anywhere}:target:is(details,tr,article){outline:2px solid #3185bf;outline-offset:-2px}
@media(max-width:780px){.grid{grid-template-columns:1fr}.box{padding:18px}summary{grid-template-columns:auto 1fr 14px;gap:8px;padding:12px}summary::after{grid-area:1/3}.right{grid-area:2/2;text-align:left}.right br{display:none}.right small{margin-left:8px}input{flex-basis:100%}h2 small{display:block;margin:0}h1{font-size:32px}.detail{padding:5px 12px 12px}nav{font-size:14px;gap:8px 15px}header span{margin-left:5px}}
@media print{body{background:white;font-size:11px;print-color-adjust:exact}nav,button,.tools{display:none}.wrap{width:100%}.grid{grid-template-columns:1fr 1fr}.scroll,.list{overflow:visible}td,th,.wave td,.wave th{font-size:10px;padding:5px}#spec td:nth-child(3){min-width:0}details,tr,article,pre{break-inside:avoid}pre,small,code{font-size:10px}section{margin-top:16px}}
"""

JS = """
const byId=id=>document.getElementById(id), rows=[...document.querySelectorAll('details')];
const q=byId('q'), statusSelect=byId('status'), batch=byId('batch');
function filter(){
  let hits=0;
  for(const row of rows){
    row.hidden=!!((statusSelect.value && row.dataset.status!==statusSelect.value) ||
      (batch.value && row.dataset.batch!==batch.value) ||
      !row.textContent.toLowerCase().includes(q.value.trim().toLowerCase()));
    if(!row.hidden) hits++;
  }
  document.querySelector('output').textContent=hits+' / '+rows.length+' 条';
  byId('empty').hidden=hits!==0;
}
function clearFilters(){q.value=statusSelect.value=batch.value='';filter()}
for(const el of [q,statusSelect,batch]) el.addEventListener('input',filter);
byId('clear').onclick=clearFilters;
function reveal(hash){
  const el=byId(hash.slice(1));
  if(el && el.tagName==='DETAILS'){
    if(el.hidden) clearFilters();
    el.open=true;
    el.scrollIntoView();
  }
}
document.querySelectorAll('a[href^="#prop-"]').forEach(a=>a.onclick=()=>reveal(a.hash));
window.addEventListener('hashchange',()=>reveal(location.hash));
byId('print').onclick=()=>window.print();
let saved=[];
window.addEventListener('beforeprint',()=>{saved=rows.map(r=>r.open);rows.forEach(r=>r.open=true)});
window.addEventListener('afterprint',()=>rows.forEach((r,i)=>r.open=saved[i]));
filter();reveal(location.hash);
"""

if __name__ == "__main__":
    sys.exit(main())
