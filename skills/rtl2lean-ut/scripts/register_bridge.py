"""Generate and check packed-state access lemmas for the pinned model format."""

import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile


PACKED = re.compile(r"wires\[(\d+)\]!|(true|false)")
TOP = re.compile(r"[a-zA-Z_][a-zA-Z_0-9]*")
SEED = re.compile(r"private def wireInit_\d+ \([^\n]+\) : Array Bool := #\[(.*?)\]", re.S)
BLOCK = re.compile(r"def (gateBlock_\d+) : Array .*? := #\[(.*?)\]", re.S)
GATE = re.compile(r"⟨\.(\w+)Gate, (\d+), (\d+), (\d+)⟩")


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def comma_list(body, grammar, subject):
    items = [part.strip() for part in body.split(",") if part.strip()]
    if not all(grammar.fullmatch(item) for item in items):
        raise ValueError(f"unsupported Lean syntax for {subject}")
    return items


def unpack(model, manifest, ir):
    """Cross-check IR signal IDs against the emitted seed and gate wiring."""
    module = manifest["model_module"]
    if not TOP.fullmatch(module) or any(not TOP.fullmatch(n) for n in manifest["gate_modules"]):
        raise ValueError("unsupported generated Lean module name")
    path = model / f"{module}.lean"
    code = path.read_text(encoding="utf-8")
    registers = ir["registers"]
    width = len(registers)
    if (not width or manifest["timebase"] != "rising_edge"
            or not re.search(rf"(?m)^  regs : BitVec {width}$", code)):
        raise ValueError("expected a rising-edge model with packed registers")
    # 3617499 may implement selected next-state bits as dedicated projections.
    # Parse only the clock-edge base, never the separate asynchronous settle path.
    projected = "then (RTL2Lean.stateBits " in code
    if projected:
        prefix = rf"private def baseRegs \(wires : Array Bool\) : BitVec {width} := BitVec.ofNat {width} "
        if ("private theorem nextValue_get " not in code or
                f"then (RTL2Lean.stateBits {width} (nextValue state input wires (baseRegs wires))).val" not in code):
            raise ValueError("unsupported stateBits projection scheme")
    else:
        prefix = r"let next : State := \{ regs := if clockEdge then BitVec.ofNat _ "
    nxt = re.search(prefix + r"\(RTL2Lean.pack \[(.*?)\]\)", code, re.S)
    chunks = []
    if nxt:
        packed = comma_list(nxt[1], PACKED, "next-state bits")
    else:
        order = re.search(prefix + r"\(RTL2Lean.packChunks \[(.*?)\]\)", code, re.S)
        if order:
            definitions = dict(re.findall(r"private def (packChunk_\d+) \(wires : Array Bool\) : List Bool :=\s*\[(.*?)\]$", code, re.M | re.S))
            for item in comma_list(order[1], re.compile(r"packChunk_\d+ wires"), "chunk order"):
                name = item.split()[0]
                chunks.append((name, comma_list(definitions[name], PACKED, name)))
        packed = [term for _, terms in chunks for term in terms]
    if not packed:
        raise ValueError("could not find the generated next-state packing")
    if len(packed) != width:
        raise ValueError("next-state packing width disagrees with IR")
    input_bits = {d["name"]: d["bits"] for d in ir["inputs"]}
    slot = {}
    reg_seed = {}
    seed_pattern = re.compile(r"false|true|state\.regs\.getLsbD (\d+)|input\.«([^»]+)»\.getLsbD (\d+)")
    seeds = [word for match in SEED.finditer(code) for word in comma_list(match[1], seed_pattern, "wire seed")]
    if seeds[:2] != ["false", "true"]:
        raise ValueError("unsupported wire seed constants")
    for index, token in enumerate(seeds):
        m = seed_pattern.fullmatch(token)
        if m[1] is not None:
            p = int(m[1])
            reg_seed[p] = index
            bit = registers[p]["bit"]
        elif m[2] is not None:
            bit = input_bits[m[2]][int(m[3])]
        else:
            bit = "1" if token == "true" else "0"
        if bit in slot:
            raise ValueError(f"ambiguous wire seed for IR bit {bit}")
        slot[bit] = index
    if set(reg_seed) != set(range(width)):
        raise ValueError("one or more IR registers have no state seed")
    blocks = {}
    for name in manifest["gate_modules"]:
        text = (model / f"{name}.lean").read_text(encoding="utf-8")
        for block in BLOCK.finditer(text):
            words = GATE.findall(block[2])
            if GATE.sub("", block[2]).replace(",", "").strip():
                raise ValueError(f"unsupported gates in {name}.{block[1]}")
            blocks[f"{name}.{block[1]}"] = words
    if not blocks:
        # Small models emit gate blocks directly within the model module.
        for block in BLOCK.finditer(code):
            words = GATE.findall(block[2])
            if GATE.sub("", block[2]).replace(",", "").strip():
                raise ValueError(f"unsupported gates in {block[1]}")
            blocks[block[1]] = words
    order = re.findall(r"let wires := RTL2Lean\.evalGates RTL2Lean\.evaluateGate ([\w.]+) wires", code)
    gates = [gate for name in order for gate in blocks[name]]
    if len(gates) != len(ir["gates"]):
        raise ValueError("Lean gate count disagrees with IR")
    # Match topologically available IR gates by operation and the allocated input wires.
    # Checking dependencies catches format drift even if the two outputs use different orderings.
    from collections import defaultdict
    pending = defaultdict(list)
    waiting = defaultdict(list)
    remaining = []
    for g in ir["gates"]:
        unknown = set(g["args"]) - slot.keys()
        remaining.append(len(unknown))
        for bit in unknown:
            waiting[bit].append(g)
        if not unknown:
            key = (g["op"], *(slot[b] for b in g["args"]), *([0] * (3 - len(g["args"]))))
            pending[key].append(g)
    gate_idx = {g["bit"]: i for i, g in enumerate(ir["gates"])}
    for index, (op, a, b, c) in enumerate(gates, len(seeds)):
        key = (op, int(a), int(b), int(c))
        candidates = pending[key]
        if len(candidates) != 1:
            raise ValueError(f"IR connectivity cannot be matched uniquely at Lean wire {index} ({key})")
        g = candidates.pop()
        bit = g["bit"]
        slot[bit] = index
        for nxt_gate in waiting.pop(bit, ()):
            i = gate_idx[nxt_gate["bit"]]
            remaining[i] -= 1
            if remaining[i] == 0:
                args = nxt_gate["args"]
                k = (nxt_gate["op"], *(slot[b] for b in args), *([0] * (3 - len(args))))
                pending[k].append(nxt_gate)
    for i, r in enumerate(registers):
        term = packed[i]
        m = PACKED.fullmatch(term)
        expected = slot[r["next"]]
        observed = int(m[1]) if m[1] is not None else int(m[2] == "true")
        if expected != observed:
            raise ValueError(f"next-state packing disagrees with IR at state bit {i}")
    return packed, reg_seed, chunks


def select(ir, queries, packed, seed):
    rows = {}
    aliases = [(a["name"], a["index"], i)
               for i, r in enumerate(ir["registers"]) for a in r.get("aliases", [])]
    for query in queries:
        m = re.fullmatch(r"(.+)\[(-?\d+)\]", query)
        name = m[1] if m else query
        bit = int(m[2]) if m else None
        matches = [(n, j, i) for n, j, i in aliases if n == name and (bit is None or bit == j)]
        if not matches:
            raise ValueError(f"no packed register alias {query!r} in model")
        for name, j, i in sorted(matches):
            key = (name, j)
            r = ir["registers"][i]
            row = {"name": name, "rtl_bit": j, "state_bit": i, "seed_wire": seed[i],
                   "ir_bit": r["bit"], "ir_next_bit": r["next"], "next_expr": packed[i]}
            if key in rows and rows[key] != row:
                raise ValueError(f"ambiguous register alias {name}[{j}]")
            rows[key] = row
    return list(rows.values())


def lean_text(module, bits, rows, chunks=(), state_bits=False):
    width = len(bits)
    header = f"""import Verification

open Model RTL2Lean
namespace RTL2LeanRegisterBridge
set_option maxRecDepth 32768
set_option maxHeartbeats 400000

private def modelName (n : String) : Lean.Name :=
  .str (.str (.num (.str (.mkSimple "_private") "{module}") 0) "Model") n

open Lean Elab Term in
elab "bridgeModelFn%" n:str : term => return mkConst (modelName n.getString)

open Lean Elab Tactic in
elab "bridgeExpandEval" : tactic => liftMetaTactic1 fun g => do
  g.deltaTarget fun n => n == modelName "evaluate"

abbrev wires := bridgeModelFn% "evalWires"

private theorem packBit (bs : List Bool) (i : Nat) : (pack bs).testBit i = bs.getD i false := by
  induction bs generalizing i with
  | nil => simp [pack, List.getD]
  | cons x xs ih =>
    change (pack xs * 2 + (if x then 1 else 0)).testBit i = _
    cases i with
    | zero => cases x <;> simp [Nat.testBit_zero, List.getD, Nat.add_mod]
    | succ i =>
      rw [Nat.testBit_succ, show (pack xs * 2 + (if x then 1 else 0)) / 2 = pack xs by split <;> omega, ih]
      rfl

"""
    if state_bits:
        return header + projected_text(width, bits, chunks, rows)
    if chunks:
        return header + chunked_text(width, chunks, rows)
    header += f"""
def nextBits (wires : Array Bool) : List Bool := [{", ".join(bits)}]

private theorem nextPacked (s : State) (u : Inputs) :
    (step s u).1.regs = BitVec.ofNat {width} (pack (nextBits (wires s u))) := by
  unfold step
  bridgeExpandEval
  dsimp only
  rw [if_pos rfl]
  rfl
"""
    body = []
    unique = {row["state_bit"]: row["next_expr"] for row in rows}
    for i, expr in sorted(unique.items()):
        rhs = expr.replace("wires[", "(wires s u)[")
        body.append(f"""
def current_{i} (s : State) : Bool := s.regs.getLsbD {i}

private theorem packed_{i} (wires : Array Bool) :
    (BitVec.ofNat {width} (pack (nextBits wires))).getLsbD {i} = {expr} := by
  rw [BitVec.getLsbD_ofNat, packBit, decide_eq_true (by decide : {i} < {width}), Bool.true_and]
  rfl

theorem next_{i} (s : State) (u : Inputs) :
    current_{i} (step s u).1 = {rhs} :=
  (congrArg (fun r : BitVec {width} => r.getLsbD {i}) (nextPacked s u)).trans (packed_{i} (wires s u))
""")
    return header + "".join(body) + "\nend RTL2LeanRegisterBridge\n"


def projected_text(width, bits, chunks, rows):
    """Use the native nextBit theorem where available and prove base packing otherwise."""
    result = """
abbrev baseRegsFn := bridgeModelFn% "baseRegs"
"""
    unique = {row["state_bit"]:row for row in rows}
    for i, row in sorted(unique.items()):
        if row["projection"] == "native":
            result += f"""
def current_{i} (s : State) : Bool := s.regs.getLsbD {i}
theorem next_{i} (s : State) (u : Inputs) :
    current_{i} (step s u).1 = Model.nextBit_{i} s u :=
  Model.nextBit_{i}_eq s u
"""
        else:
            result += f"""
private theorem base_{i} (s : State) (u : Inputs) :
    (step s u).1.regs.getLsbD {i} = (baseRegsFn (wires s u)).getLsbD {i} :=
  (bridgeModelFn% "nextValue_get") s u {i} (by decide)
"""
    normal = [r for r in rows if r["projection"] == "base"]
    if not normal:
        return result + "\nend RTL2LeanRegisterBridge\n"
    if chunks:
        return result + chunked_text(width, chunks, normal, state_bits=True)
    result += f"""
def nextBits (w : Array Bool) : List Bool := [{", ".join(e.replace("wires[", "w[") for e in bits)}]
private theorem basePacked (w : Array Bool) :
    baseRegsFn w = BitVec.ofNat {width} (pack (nextBits w)) := by
  with_unfolding_all rfl
"""
    for i, expr in sorted({r["state_bit"]:r["next_expr"] for r in normal}.items()):
        rhs = expr.replace("wires[", "(wires s u)[")
        wexpr = expr.replace("wires[", "w[")
        result += f"""
def current_{i} (s : State) : Bool := s.regs.getLsbD {i}
private theorem packed_{i} (w : Array Bool) :
    (baseRegsFn w).getLsbD {i} = {wexpr} := by
  rw [basePacked, BitVec.getLsbD_ofNat, packBit, decide_eq_true (by decide : {i} < {width}), Bool.true_and]
  rfl

theorem next_{i} (s : State) (u : Inputs) :
    current_{i} (step s u).1 = {rhs} :=
  (base_{i} s u).trans (packed_{i} (wires s u))
"""
    return result + "\nend RTL2LeanRegisterBridge\n"


def chunked_text(width, chunks, rows, state_bits=False):
    """Prove a projection by stepping over whole chunks, then reducing just one chunk."""
    text = """
private theorem low (bs : List Bool) (cs : List (List Bool)) (i : Nat) (h : i < bs.length) :
    (packChunks (bs :: cs)).testBit i = bs.getD i false := by
  change ((packChunks cs <<< bs.length) ||| pack bs).testBit i = _
  simp [Nat.testBit_shiftLeft, show ¬ bs.length ≤ i by omega, packBit]

private theorem high (bs : List Bool) (cs : List (List Bool)) (i : Nat) (h : bs.length ≤ i) :
    (packChunks (bs :: cs)).testBit i = (packChunks cs).testBit (i - bs.length) := by
  change ((packChunks cs <<< bs.length) ||| pack bs).testBit i = _
  simp [Nat.testBit_shiftLeft, h, packBit, List.getD]
"""
    for k, (name, terms) in enumerate(chunks):
        text += f'''
abbrev block{k} := bridgeModelFn% "{name}"
private theorem size{k} (w : Array Bool) : (block{k} w).length = {len(terms)} := by rfl
'''
    exprs = ", ".join(f"block{k} (wires s u)" for k in range(len(chunks)))
    if state_bits:
        exprs = exprs.replace("(wires s u)", "w")
        text += f"""
private theorem basePacked (w : Array Bool) :
    baseRegsFn w = BitVec.ofNat {width} (packChunks [{exprs}]) := by
  with_unfolding_all rfl
"""
    else:
        text += f"""
private theorem nextPacked (s : State) (u : Inputs) :
    (step s u).1.regs = BitVec.ofNat {width} (packChunks [{exprs}]) := by
  with_unfolding_all rfl
"""
    params = [f"c{k}" for k in range(len(chunks))]
    actual = " ".join(f"(block{k} w)" for k in range(len(chunks)))
    for i, expr in sorted({r["state_bit"]: r["next_expr"] for r in rows}.items()):
        rhs = expr.replace("wires[", "(wires s u)[")
        bit = i
        steps, sizes = [], []
        for k, (_, terms) in enumerate(chunks):
            sizes.append(f"(h{k} : c{k}.length = {len(terms)})")
            if bit < len(terms):
                steps.append(f"  exact low _ _ _ (by rw [h{k}]; decide)")
                break
            bit -= len(terms)
            steps.append(f"  rw [high _ _ _ (by rw [h{k}]; decide), h{k}]\n"
                         f"  change (packChunks [{', '.join(params[k+1:])}]).testBit {bit} = _")
        proofs = " ".join(f"(size{j} w)" for j in range(k+1))
        wire_expr = expr.replace("wires[", "w[")
        rule = f"base_{i}, basePacked" if state_bits else "nextPacked"
        text += f"""
private theorem skip_{i} ({" ".join(params)} : List Bool) {" ".join(sizes)} :
    (packChunks [{", ".join(params)}]).testBit {i} = c{k}.getD {bit} false := by
{chr(10).join(steps)}

private theorem read_{i} (w : Array Bool) :
    (block{k} w).getD {bit} false = {wire_expr} := by rfl

private theorem packed_{i} (w : Array Bool) :
    (packChunks [{", ".join(f"block{j} w" for j in range(len(chunks)))}]).testBit {i} = {wire_expr} :=
  (skip_{i} {actual} {proofs}).trans (read_{i} w)

def current_{i} (s : State) : Bool := s.regs.getLsbD {i}
theorem next_{i} (s : State) (u : Inputs) :
    current_{i} (step s u).1 = {rhs} := by
  unfold current_{i}
  rw [{rule}, BitVec.getLsbD_ofNat, decide_eq_true (by decide : {i} < {width}), Bool.true_and]
  exact packed_{i} (wires s u)
"""
    return text + "\nend RTL2LeanRegisterBridge\n"


def build(args):
    model = args.model.resolve(strict=True)
    output = args.out.resolve()
    if output.is_relative_to(model):
        raise ValueError("put the bridge output outside the generated Lean project")
    manifest = load(model / "manifest.json")
    manifest.setdefault("gate_modules", [])
    ir = load(model / "model.ir.json")
    packed, seed, chunks = unpack(model, manifest, ir)
    rows = select(ir, args.signal, packed, seed)
    code = (model / (manifest["model_module"] + ".lean")).read_text()
    state_bits = "then (RTL2Lean.stateBits " in code
    if state_bits:
        native_bits = set(map(int, re.findall(r"(?m)^theorem nextBit_(\d+)_eq ", code)))
        for row in rows:
            i = row["state_bit"]
            row["projection"] = "native" if i in native_bits else "base"
            if i in native_bits:
                row["base_expr"] = row["next_expr"]
                row["next_expr"] = f"Model.nextBit_{i} s u"
    output.mkdir(parents=True, exist_ok=False)
    bridge = output / "RTL2LeanRegisterBridge.lean"
    bridge.write_text(lean_text(manifest["model_module"], packed, rows, chunks, state_bits), encoding="utf-8")
    lake = os.environ.get("LAKE", "lake")
    # Compile from source without trusting previous .olean files or changing the source model.
    names = ["lakefile.toml", "lean-toolchain", "Runtime.lean", "Verification.lean",
             manifest["model_module"] + ".lean", *(n + ".lean" for n in manifest["gate_modules"])]
    with (output / "bridge_lean.log").open("w", encoding="utf-8") as log:
        with tempfile.TemporaryDirectory(prefix="rtl2lean-bridge-") as tmp:
            for name in names:
                shutil.copy2(model / name, Path(tmp) / name)
            for command in ([lake, "build"], [lake, "env", "lean", str(bridge)]):
                process = subprocess.run(command, cwd=tmp, stdout=log, stderr=subprocess.STDOUT,
                                         timeout=args.timeout)
                if process.returncode != 0:
                    raise ValueError(f"Lean could not check the bridge; see {log.name}")
    for row in rows:
        bit = row["state_bit"]
        row["lean_current"] = f"RTL2LeanRegisterBridge.current_{bit}"
        row["lean_next"] = f"RTL2LeanRegisterBridge.next_{bit}"
    summary = {"schema": 1, "status": "lean_checked", "model": str(model), "register_bits": rows}
    (output / "register_map.json").write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
    print(f"Lean checked {len(rows)} register bit mappings · {output}")
    return 0
