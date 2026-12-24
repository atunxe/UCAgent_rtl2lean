"""Small, advisory SAT queries over a single-clock rtl2lean IR. No proof-result writer."""
from hashlib import sha256
from itertools import product
import json
import os
from pathlib import Path
import subprocess
from time import monotonic


OPS = {
    "not": lambda a: not a, "and": lambda a, b: a and b, "or": lambda a, b: a or b,
    "xor": lambda a, b: a != b, "xnor": lambda a, b: a == b,
    "nand": lambda a, b: not (a and b), "nor": lambda a, b: not (a or b),
    "andnot": lambda a, b: a and not b, "ornot": lambda a, b: a or not b,
    "mux": lambda a, b, c: b if a else c,
}


class Cone:
    """Number wires as in the IR, retaining the two constant wires and all free inputs."""

    def __init__(self, ir):
        if ir["version"] != 1 or ir["timebase"] != "rising_edge":
            raise ValueError("SAT 探测仅支持版本 1 的单上升沿模型")
        self.regs = ir["registers"]
        inputs = [b for port in ir["inputs"] for b in port["bits"]]
        self.start = 2 + len(inputs)
        self.offset = self.start + len(self.regs)
        bits = ["0", "1", *inputs, *(r["bit"] for r in self.regs)]
        self.wire = {bit: i for i, bit in enumerate(bits)}
        if len(self.wire) != len(bits):
            raise ValueError("duplicate IR seed")
        self.gates = []
        for g in ir["gates"]:
            op = g["op"]
            if op not in OPS or len(g["args"]) != OPS[op].__code__.co_argcount:
                raise ValueError(f"unsupported IR gate {op}")
            if g["bit"] in self.wire:
                raise ValueError("duplicate IR driver")
            self.gates.append((op, [self.wire[x] for x in g["args"]]))
            self.wire[g["bit"]] = len(self.wire)
        self.stride = len(self.wire)
        self.next = [self.wire[r["next"]] for r in self.regs]
        if any(r.get("init") not in (0, 1, None) for r in self.regs):
            raise ValueError("unknown initial encoding")
        self.properties = {p["id"]: p for p in ir["properties"] if p["kind"] == "assert"}

    def query(self, key, phase):
        # Ask for a failure, including the enable. Never constrain unspecified initial bits.
        p = self.properties[key]
        en, cond = self.wire[p["enable"]], self.wire[p["condition"]]
        depth = int(phase in ("step", "induction"))
        def var(t, v):
            return 1 + t * self.stride + v
        clauses = [[var(depth, en)], [-var(depth, cond)]]
        for t in range(depth + 1):
            clauses.extend([[-var(t, 0)], [var(t, 1)]])
        if phase == "induction":
            clauses.append([-var(0, en), var(0, cond)])
        stack = [divmod(abs(v)-1, self.stride) for c in clauses for v in c]
        seen = set()
        gates = [[] for _ in range(depth + 1)]
        regs = [[] for _ in range(depth + 1)]
        while stack:
            t, wire = stack.pop()
            if (t, wire) in seen:
                continue
            seen.add((t, wire))
            out = var(t, wire)
            if wire >= self.offset:
                i = wire - self.offset
                gates[t].append(i)
                op, args = self.gates[i]
                stack.extend((t, a) for a in args)
                for values in product((False, True), repeat=len(args)):
                    clause = [-var(t, a) if val else var(t, a) for a, val in zip(args, values)]
                    clause.append(out if OPS[op](*values) else -out)
                    clauses.append(clause)
            elif wire >= self.start:
                i = wire - self.start
                regs[t].append(i)
                if t:
                    src = var(t-1, self.next[i])
                    clauses.extend([[-out, src], [out, -src]])
                    stack.append((t-1, self.next[i]))
                elif phase == "base" and self.regs[i].get("init") is not None:
                    clauses.append([out if self.regs[i]["init"] else -out])
        return clauses, {"phase": phase, "id": key, "enable": en, "condition": cond,
                         "stride": self.stride, "first_register": self.start, "first_gate": self.offset,
                         "gate_indices": list(map(sorted, gates)), "register_indices": list(map(sorted, regs))}


def solve(cone, key, phase, folder, solver, deadline):
    clauses, mapping = cone.query(key, phase)
    base = folder / phase
    cnf = base.with_suffix(".cnf")
    cert = base.with_suffix(".lrat")
    base.with_suffix(".json").write_text(json.dumps(mapping) + "\n")
    with cnf.open("w") as f:
        f.write(f"p cnf {max(abs(v) for c in clauses for v in c)} {len(clauses)}\n")
        for c in clauses:
            f.write(" ".join(map(str, c)) + " 0\n")
    job = {"phase": phase, "gate_counts": list(map(len, mapping["gate_indices"])),
           "links": sum(map(len, mapping["register_indices"][1:])),
           "cnf": str(cnf.relative_to(folder.parent.parent)), "result": "timeout"}
    left = deadline - monotonic()
    if left <= 0:
        return job
    try:
        with base.with_suffix(".log").open("w") as log:
            rc = subprocess.run([solver, "--lrat", "--binary=false", cnf, cert],
                                stdout=log, stderr=subprocess.STDOUT, timeout=left).returncode
    except subprocess.TimeoutExpired:
        return job
    job["result"] = {10: "sat", 20: "unsat"}.get(rc, "solver_error")
    if rc == 20 and cert.exists() and cert.stat().st_size:
        job["candidate_lrat"] = str(cert.relative_to(folder.parent.parent))
    return job


def probe(project, output, pending, digest, seconds):
    deadline = monotonic() + seconds
    raw = (project / "model.ir.json").read_bytes()
    if sha256(raw).hexdigest() != digest:
        raise ValueError("IR changed since verification")
    cone = Cone(json.loads(raw))
    try:
        prefix = subprocess.check_output([os.environ.get("LAKE", "lake"), "env", "lean", "--print-prefix"],
                                         text=True, cwd=project, timeout=min(10, seconds)).strip()
    except subprocess.SubprocessError as e:
        raise RuntimeError("无法定位模型使用的 Lean 工具链") from e
    solver = Path(prefix) / "bin/cadical"
    if not solver.is_file():
        raise ValueError("找不到 Lean 自带的 CaDiCaL")
    for index, target in enumerate(pending):
        key = target["id"]
        if key not in cone.properties:
            target["advice"] = "IR 中没有此 RTL 断言，跳过探测。"
            continue
        if monotonic() >= deadline:
            target["advice"] = "已达到探测时间预算。"
            continue
        folder = output / "probes" / str(index)
        folder.mkdir(parents=True)
        jobs = target["jobs"] = []
        for phase in ("comb", "base", "step", "induction"):
            job = solve(cone, key, phase, folder, solver, deadline)
            jobs.append(job)
            if job["result"] not in ("sat", "unsat"):
                target["advice"] = "探测超时或求解器异常，检查日志，必要时按槽位分解。"
                break
            if phase == "base":
                if job["result"] == "sat":
                    target["advice"] = "先核对初态、复位采样和环境假设，再检查初态见证能否回放。"
                    break
            elif job["result"] == "unsat":
                target["advice"] = {
                    "comb": "可尝试任意当前状态上的局部组合证明。",
                    "step": "可尝试初态加任意一步转移证明，宽载荷可按槽位分解。",
                    "induction": "可尝试用原性质作归纳假设，分别证明初态和保持性。",
                }[phase]
                break
            elif phase == "induction":
                target["advice"] = ("检查已有环境约束及可达性。必要时联合归纳监视器与 RTL 状态一致性，"
                                    "单独证明辅助不变量的初态和保持性。")
    return {"solver": str(solver), "seconds": seconds, "gates": len(cone.gates),
            "registers": len(cone.regs), "environment_applied": False,
            "variable": "1 + frame * stride + wire (zero-based IR order)"}
