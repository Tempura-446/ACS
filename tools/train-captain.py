#!/usr/bin/env python3
"""Fits the enemy captain's network to logged raids and writes sim/captain_mind.gd.

    for i in 1 2 3 4; do godot --headless -s tests/train.gd -- log ${i}0000 400 60 > log$i.txt & done; wait
    python3 tools/train-captain.py log*.txt
"""
import sys, re, numpy as np

IN, HID, OUT = 16, 10, 5
FADE = 0.5  # how much the next stretch of the raid counts beside this one
rows = []
for f in sys.argv[1:]:
    for l in open(f):
        if not l.startswith("R "): continue
        v = [float(x) for x in l.split()[1:]]
        gains = v[2 + IN:]
        back, last, w = 0.0, 0.0, 1.0
        for x in gains:
            back += w * (x - last); last = x; w *= FADE
        rows.append([int(v[0])] + v[1:1 + IN] + [int(v[1 + IN]), back])
d = np.array(rows)
held = (d[:, 0].astype(int) % 7) == 0  # whole raids are kept aside
X, A, Y = d[:, 1:1 + IN], d[:, 1 + IN].astype(int), d[:, 2 + IN]
mean, sd = Y[~held].mean(), Y[~held].std()
Y = (Y - mean) / sd
rng = np.random.default_rng(7)

def fit(train, steps=6000):
    W1 = rng.normal(0, 0.35, (HID, IN + 1)); W2 = rng.normal(0, 0.1, (OUT, HID + 1))
    P = [W1, W2]; M = [np.zeros_like(p) for p in P]; V = [np.zeros_like(p) for p in P]
    idx = np.flatnonzero(train)
    for t in range(1, steps + 1):
        b = rng.choice(idx, 256)
        x = np.c_[X[b], np.ones(len(b))]
        h = np.tanh(x @ P[0].T); hb = np.c_[h, np.ones(len(b))]
        e = (hb @ P[1].T)[np.arange(len(b)), A[b]] - Y[b]
        g2 = np.zeros((len(b), OUT)); g2[np.arange(len(b)), A[b]] = e / len(b)
        G = [((g2 @ P[1][:, :HID]) * (1 - h ** 2)).T @ x + 2e-4 * P[0], g2.T @ hb + 2e-4 * P[1]]
        lr = 0.006 * (1 - t / steps) + 0.0003
        for i in range(2):
            M[i] = 0.9 * M[i] + 0.1 * G[i]; V[i] = 0.999 * V[i] + 0.001 * G[i] ** 2
            P[i] = P[i] - lr * (M[i] / (1 - 0.9 ** t)) / (np.sqrt(V[i] / (1 - 0.999 ** t)) + 1e-8)
    return P

def out(P, x): return np.c_[np.tanh(np.c_[x, np.ones(len(x))] @ P[0].T), np.ones(len(x))] @ P[1].T

P = fit(~held)
q = out(P, X)
err = lambda m: float(np.mean((q[m, A[m]] - Y[m]) ** 2))
print("%d decisions; error %.3f on what it saw, %.3f on raids kept aside (1.0 is knowing nothing)" % (len(Y), err(~held), err(held)))
q -= q.mean(1, keepdims=True)
size = q.std()
print("spread of its opinions %.3f" % size)
# Scores are scaled so that a clear preference is about one, which is what Captain.choose expects.
P[1] = P[1] / size * 0.7
w = np.concatenate([P[0].ravel(), P[1].ravel()])
open(sys.path[0] + "/../sim/captain_mind.gd", "w").write(
    "class_name CaptainMind\n## What the captain's network learned. Written by tools/train-captain.py; not meant to be read.\n\nstatic var W := PackedFloat32Array(["
    + ", ".join("%.4f" % v for v in w) + "])\n")
