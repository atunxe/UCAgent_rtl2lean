import random
import subprocess as sp
import tempfile
from pathlib import Path as P

r = P(__file__).resolve().parents[1]


def simulate(n, code, files):
    with tempfile.TemporaryDirectory() as t:
        p = P(t)
        (p / "bench.sv").write_text("module bench;\n" + code + "\nendmodule\n")
        sp.run(
            [
                "iverilog",
                "-g2012",
                "-DSYNTHESIS",
                "-s",
                "bench",
                "-o",
                "run",
                "bench.sv",
                *[r / n / "sources" / f for f in files],
            ],
            cwd=t,
            check=True,
        )
        return sp.check_output(["vvp", "run"], cwd=t, text=True).splitlines()


def pmp():
    random.seed(540)
    xs = []
    words = [0, 0, 0x0B0B0B0F0B000000, 0x186F0B080B0B0B0F]
    upper = [0] * 19 + [
        0x4000000,
        0x8000000,
        0xC004000,
        0xC014000,
        0xE008000,
        0xE008400,
        0xE008800,
        0xE400000,
        0xE400800,
        0xE800000,
        0x20000000,
        0x20000000000,
        0x1FFFFFFFFFFF,
    ]

    def default():
        return [(0, 0, 0)] * 32 + [
            (
                words[i // 8] >> (8 * (i % 8)) & 255,
                upper[i],
                0xFFF if i < 31 else 0xFFFFFFFFFFFF,
            )
            for i in range(32)
        ]

    def mask(a):
        b = ((a << 1) | 1023) & ((1 << 46) - 1)
        return ((b & ~(b + 1)) << 2) | 3

    def commit(state, cmd):
        rst, valid, addr, data = cmd
        new = state[:]
        if valid and not rst:
            for k, (c, a, m) in enumerate(state):
                i = k % 32
                if c & 128:
                    continue
                if addr == (0x3A0 if k < 32 else 0x7C0) + 2 * (i // 8):
                    b = (data >> (8 * (i % 8))) & 255
                    if b & 24 == 16:
                        b |= 8
                    if not b & 1:
                        b &= ~2
                    new[k] = (b, a, mask(a) if b & 16 else m)
                if addr == (0x3B0 if k < 32 else 0x7C8) + i and not (
                    i < 31 and state[k + 1][0] & 0x98 == 0x88
                ):
                    val = data & ((1 << 46) - 1)
                    new[k] = (c, val, mask(val))
        return new

    for bank in (0, 1):
        cfg, ad = (0x3A0, 0x3B0) if bank == 0 else (0x7C0, 0x7C8)
        for i in range(32):
            for b in (0x02, 0x08, 0x10, 0x1F, 0x88, 0xFF):
                xs.extend(
                    [
                        (1, 1, cfg, 0),
                        (0, 1, ad + i, 0xFFFF),
                        (0, 1, cfg + 2 * (i // 8), b << (8 * (i % 8))),
                        (0, 1, ad + i, 0x273),
                        (0, 1, ad + max(i - 1, 0), 0xDEF),
                        (0, 1, cfg + 2 * (i // 8), 0),
                        (0, 0, 0, 0),
                        (0, 0, 0, 0),
                    ]
                )
    for i in range(4096):
        xs.append(
            (
                int(i % 128 == 0),
                int(i % 11 != 0),
                random.choice(
                    [
                        random.randrange(4096),
                        random.randrange(0x3A0, 0x3D0),
                        random.randrange(0x7C0, 0x7E8),
                    ]
                ),
                random.getrandbits(64),
            )
        )
    code = (
        """bit clock,reset,io_distribute_csr_w_valid;
bit [11:0] io_distribute_csr_w_bits_addr;
bit [63:0] io_distribute_csr_w_bits_data;
"""
        + "".join("wire [101:0] entry%d;\n" % i for i in range(64))
        + "Pack dut(.*);\ninitial begin\n"
    )
    code += "".join(
        f"reset={a}; io_distribute_csr_w_valid={v}; io_distribute_csr_w_bits_addr={b}; io_distribute_csr_w_bits_data=64'h{c:x}; #2; sample; #2; clock=1; #2; clock=0; #2;\n"
        for a, v, b, c in xs
    )
    code += (
        'end\ntask sample; $display("%h",{'
        + ",".join("entry%d" % i for i in reversed(range(64)))
        + "}); endtask"
    )
    logs = simulate("pmp", code, ["rtl/PMP.sv", "monitors/packed/top_pack.sv"])
    assert len(logs) == len(xs)
    state = default()
    pending = (0, 0, 0, 0)
    errors = 0
    for t, (x, log) in enumerate(zip(xs, logs)):
        if x[0]:
            state = default()
            pending = (0, 0, 0, 0)
        value = int(log, 16)
        for i, (c, a, m) in enumerate(state):
            actual = value >> (102 * i) & ((1 << 102) - 1)
            want = (c & (159 if i < 32 else 127)) << 94 | a << 48 | m
            if want != actual:
                if errors < 5:
                    print(t, i, hex(actual), hex(want), xs[t - 2])
                errors += 1
        state = commit(state, pending)
        pending = x
    print("PMP", len(xs), "cycles x 64 entries, mismatches", errors, flush=True)
    assert errors == 0


def mq():
    random.seed(551)
    xs = [(1, 0, 0, 0, 0)]
    for fl in range(32):
        for i in range(200):
            xs.append(
                (
                    int(i == 196),
                    fl if i == 140 else 0,
                    int(i < 49 or (i >= 93 and random.randrange(2))),
                    int(49 <= i < 93 or (i >= 93 and random.randrange(2))),
                    random.getrandbits(43),
                )
            )
    code = """bit clock,reset,io_in_valid,io_out_ready;
 bit [4:0] flush;
 bit [42:0] payload;
 wire io_in_ready,io_out_valid;
 wire [46:0] actual;
 L2TlbMissQueue dut(clock,reset,flush[0],flush[1],flush[2],flush[3],flush[4],io_in_ready,io_in_valid,payload[42:5],payload[4:3],payload[2:1],payload[0],io_out_ready,io_out_valid,actual[46:9],actual[8:7],actual[6:5],actual[4],actual[3],actual[2:0]);
 initial begin
 """
    code += "".join(
        f"reset={a}; flush={b}; io_in_valid={v}; io_out_ready={w}; payload=43'h{q:x}; #2; sample; #2; clock=1; #2; clock=0; #2;\n"
        for a, b, v, w, q in xs
    )
    code += 'end\ntask sample; $display("%d %d %h %d %d",io_in_ready,io_out_valid,actual,dut.io_out_q.enq_ptr_value,dut.io_out_q.deq_ptr_value); endtask'
    logs = simulate(
        "l2mq",
        code,
        [
            "rtl/" + s
            for s in (r / "l2mq/sources/rtl/filelist.f").read_text().splitlines()
        ],
    )
    assert len(logs) == len(xs)
    queue = []
    maxptr = 0
    for t, ((rst, fl, v, w, q), line) in enumerate(zip(xs, logs)):
        a, b, h, en, de = line.split()
        maxptr = max(maxptr, int(en), int(de))
        if rst:
            queue = []
        assert (int(a), int(b)) == (len(queue) < 40, len(queue) > 0), t
        if queue:
            assert int(h, 16) == queue[0], t
        if w and queue:
            queue.pop(0)
        if v and int(a):
            queue.append((q >> 1) << 5 | (q & 1) << 3)
        if fl or rst:
            queue = []
    print("L2MQ", len(xs), "cycles, max pointer", maxptr, "mismatches 0", flush=True)
    assert maxptr == 39


if __name__ == "__main__":
    mq()
    pmp()
