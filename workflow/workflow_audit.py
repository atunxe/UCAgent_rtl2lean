"""Adapt the pinned native plan map without changing the native package or proof counts."""
from collections import defaultdict


def audit(ck, contract, plan, plan_data, inventory, report, evidence):
    result = ck.progress(contract, plan, plan_data, inventory, report)
    summary = result["summary"]
    counts = summary["by_status"]
    rows = {r["id"]: r for r in report["properties"]}
    by_path = defaultdict(list)
    issues = result["issues"]
    native = report["exit_code"]
    if native != 2:
        sources = report.get("proof_sources", [])
        if (len(sources) != len(evidence["proofs"]) or
                {s["file"]: s["sha256"] for s in sources} != evidence["proofs"]):
            issues.append(ck.issue("proof_source_mismatch", "Native proof sources differ from the inventory"))
        if not any(r["kind"] in ck.GOALS for r in contract["properties"]):
            issues.append(ck.issue("no_goals", "Environment constraints alone cannot verify a design"))
    for item in result["environment"]:
        key = item["id"]
        status = rows.get(key, {}).get("status", "not_run")
        item["status"] = status
        if native != 2 and status != "assumption":
            issues.append(ck.issue("environment_status", "Expected a native assumption", property_id=key))
        if item["checkpoint"] in plan_data:
            by_path[item["checkpoint"]].append(dict(item, witness_cycle=None, reason_code=None))

    counts["environment"] = 0
    for checkpoint in result["checkpoints"]:
        env = by_path.get(checkpoint["path"], [])
        if not env:
            continue
        # A mixed checkpoint keeps exactly the original goal outcome, including bounded or OPEN.
        if checkpoint["status"] == "missing" and all(e["status"] == "assumption" for e in env):
            counts["missing"] -= 1
            counts["environment"] += 1
            checkpoint["status"] = "environment"
        checkpoint["properties"].extend(env)
    total = summary["planned"]
    goals = total - counts["environment"]
    linked = total - counts["missing"]
    summary.update(mapped=linked, environment_only=counts["environment"], goal_checkpoints=goals,
                   mapping_percent=round(100 * linked / total, 2),
                   resolved_percent=round(100 * counts["resolved"] / goals, 2) if goals else None)
    if native == 2 or any(i["severity"] == "error" for i in issues):
        result["exit_code"] = 2
    elif native == 1:
        result["exit_code"] = 1
    elif (native != 0 or counts["resolved"] != goals or
          any(i["severity"] == "open" for i in issues)):
        result["exit_code"] = 3
    else:
        result["exit_code"] = 0
    return result


def headline(summary):
    return (f"Mapped **{summary['mapped']}/{summary['planned']}** · "
            f"Goal checkpoints resolved **{summary['resolved']}/{summary['goal_checkpoints']}** · "
            f"Environment only **{summary['environment_only']}** (excluded from proof counts)")


def render(ck, result):
    lines = ck.render_map(result).splitlines()
    intro = ["> 仅检查锁定的局部计划。整模块状态见 verify-spec 的 module_result.json。", ""]
    intro.extend(f"> 独立性复核 · {w}" for w in result.get("review_warnings", []))
    return "\n".join(intro + [""] + [headline(result["summary"]) if line.startswith("Mapped **")
                                      else line for line in lines]) + "\n"


def summarize(result):
    print(result["top"], headline(result["summary"]).replace("**", ""))
    for row in result["checkpoints"]:
        if row["status"] not in {"resolved", "environment"}:
            print(row["status"], row["path"])
    for item in result["issues"]:
        print(item["code"], item["message"])
