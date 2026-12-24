"""Produce advisory follow-up work. No diagnostic changes proof status or the audit exit."""
import json


def alternatives(path, properties, current, targets, read_inventory):
    """Suggest other local inventories by validated ID coverage. Never execute or auto-select."""
    missing = {t["id"] for t in targets if not t["in_inventory"]}
    if not missing:
        return []
    candidates = []
    for other in sorted(path.parent.glob("config_evidence*.json")):
        if other == path or other.is_symlink() or not other.is_file():
            continue
        try:
            ids = {e["property_id"] for e in read_inventory(other, properties) if e["property_id"]}
        except (OSError, ValueError, KeyError, TypeError, RuntimeError):
            continue
        if ids >= current and ids & missing:
            candidates.append({"inventory": str(other), "additional_targets": sorted(ids & missing)})
    return candidates


def diagnose(project, output, result, report, snapshot, seconds, path, read_inventory):
    inventory = {e["property_id"] for e in result["files"] if e["property_id"]}
    targets = []
    for r in report["properties"]:
        if r["status"] in {"proven", "covered", "assumption"}:
            continue
        targets.append({"id": r["id"], "kind": r["kind"], "status": r["status"],
                        "source": r.get("source"), "reason": r.get("reason_code"),
                        "in_inventory": r["id"] in inventory,
                        "statement": r.get("lean", {}).get("statement"),
                        "cycle": (r.get("witness") or {}).get("cycle")})
    missing = [c["path"] for c in result["checkpoints"] if c["status"] == "missing"]
    actions = {
        0: "局部计划已通过锁定审计。使用 verify-spec 检查原规格缺口，不能据此签核整模块。",
        1: "先回放已核验的反例，核对复位、无请求保持、flush 与响应同拍以及下一拍可见性。保留原始轨迹。",
        2: "先处理编译、证据归属或映射错误，查看 log_verify.log 和 result_map.md。",
        3: "检查遗漏的检查点和证据。覆盖项需要见证，未决安全断言需要原始 Lean 安全定理。",
    }
    data = {"advisory_only": True, "exit_code": result["exit_code"], "inventory": str(path),
            "model_ir_sha256": snapshot["model_sha256"]["model.ir.json"],
            "action": actions[result["exit_code"]], "missing": missing,
            "issues": result["issues"], "targets": targets}
    pending = [t for t in targets if t["kind"] == "assert" and t["status"] in
               {"unresolved", "bounded_proven", "open"}]
    if pending and seconds and result["exit_code"] == report["exit_code"] == 3:
        from cone_probe import probe
        try:
            data["probe"] = probe(project, output, pending, data["model_ir_sha256"], seconds)
        except (OSError, ValueError, KeyError, TypeError, IndexError, RuntimeError) as error:
            data["probe_error"] = str(error)
    if result["exit_code"] == 3:
        data["candidate_inventories"] = alternatives(path, report["properties"], inventory, targets, read_inventory)
    lines = ["# " + report["top"] + " 验证诊断", "", data["action"], "",
             "SAT 探测仅供选择证明路线。未约束环境的 SAT 赋值可能不可达，不能作为 RTL 反例。"
             "UNSAT 及 LRAT 文件须经 Lean 校验模型对应关系和原始定理后才能计为证明。", ""]
    for m in missing:
        lines.append(f"- 缺少映射 `{m}`")
    for i in result["issues"]:
        lines.append(f"- `{i['code']}` {i['message']}")
    if "probe_error" in data:
        lines.append("探测未完成 " + data["probe_error"])
    for candidate in data.get("candidate_inventories", []):
        lines.append(f"- 候选清单 `{candidate['inventory']}` 另有 {len(candidate['additional_targets'])} 个未决目标的登记。"
                     "请先核对来源和依赖，再单独复验。未自动切换或执行。")
    for t in targets:
        lines.extend(["", f"## {t['id']} · {t['status']}", "", str(t["source"] or "")])
        if t["cycle"] is not None:
            lines.append(f"- 见证位于第 {t['cycle']} 拍，详见 result_proof.json。")
        if t["statement"]:
            lines.append(f"- 原始目标 `{t['statement']}`")
        if not t["in_inventory"]:
            lines.append("- 当前证据清单没有登记此目标。先核对清单版本和依赖顺序。")
        if t.get("reason"):
            lines.append("- 原生原因 " + t["reason"])
        if "advice" in t:
            lines.append("- " + t["advice"])
        for job in t.get("jobs", []):
            lines.append(f"- [{job['phase']}]({job['cnf']}) · {job['result']} · "
                         f"各帧门数 {job['gate_counts']} · 跨帧寄存器位数 {job['links']}")
    (output / "diagnosis.json").write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (output / "diagnosis_zh.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("Diagnostics ·", output / "diagnosis_zh.md")
