import argparse


def process_moore(trans, outputs, initial, input_str, symbols):
    st = initial
    states = [st]
    outs = [outputs.get(st, "")]
    for c in input_str:
        if c not in symbols:
            raise ValueError(f"Bad symbol: {c}")
        key = f"{st},{c}"
        nxt = trans.get(key)
        if nxt is None:
            raise ValueError(f"No transition for {key}")
        st = nxt
        states.append(st)
        outs.append(outputs.get(st, ""))
    return {"states": states, "outputs": outs}


def process_mealy(trans, initial, input_str, symbols):
    st = initial
    states = [st]
    outs = []
    for c in input_str:
        if c not in symbols:
            raise ValueError(f"Bad symbol: {c}")
        key = f"{st},{c}"
        pair = trans.get(key)
        if pair is None:
            raise ValueError(f"No transition for {key}")
        nxt, o = pair
        outs.append(o)
        st = nxt
        states.append(st)
    return {"states": states, "outputs": outs}


def moore_parity_example():
    symbols = ["0", "1"]
    trans = {"even,0": "even", "even,1": "odd", "odd,0": "odd", "odd,1": "even"}
    outputs = {"even": "0", "odd": "1"}
    return trans, outputs, "even", symbols


def mealy_01_detector():
    symbols = ["0", "1"]
    trans = {"s0,0": ("s1", "0"), "s0,1": ("s0", "0"), "s1,0": ("s1", "0"), "s1,1": ("s0", "1")}
    return trans, None, "s0", symbols


def demo(kind, inp):
    if kind == "moore":
        trans, outputs, initial, symbols = moore_parity_example()
        r = process_moore(trans, outputs, initial, inp, symbols)
    else:
        trans, _, initial, symbols = mealy_01_detector()
        r = process_mealy(trans, initial, inp, symbols)
    print("Input:", inp)
    print("States:", " -> ".join(r["states"]))
    print("Outputs:", " ".join(r["outputs"]))


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--demo", choices=["moore", "mealy"])
    p.add_argument("--input")
    a = p.parse_args()
    if a.demo:
        demo(a.demo, a.input or "01011")
    else:
        print("Run with --demo moore|mealy --input 01011")
