"""R version, 2025 release: the README's figure and table, typeset like a LaTeX paper.

Reads out/r_key_drivers.csv (written by r/key_drivers.R) and writes r/figures/figure1_coefficients.svg and
r/figures/table1_releases.svg. Usage: python r/make_figures.py
"""
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import paperfig as pf  # noqa: E402
from paperfig import BODY, GREY, LINE, SMALL, Page  # noqa: E402

FIGS = os.path.join(HERE, "figures")
CSV = os.path.join(os.path.dirname(HERE), "out", "r_key_drivers.csv")
pf.set_salt("member-experience-r")


def figure1():
    rows = list(csv.DictReader(open(CSV, encoding="utf-8")))
    W, H = 560, 300
    p = Page(W, H)
    x0, x1, y0 = 210, 530, 24                     # plot area in points
    lo, hi = -0.10, 0.35
    sx = lambda v: x0 + (float(v) - lo) / (hi - lo) * (x1 - x0)  # noqa: E731
    row_h = 30
    y1 = y0 + row_h * len(rows) + 10
    p.box(x0, y0, x1 - x0, y1 - y0)
    for t in (-0.1, 0.0, 0.1, 0.2, 0.3):
        x = sx(t)
        p.line([x, x], [y1, y1 - 4])
        p.line([x, x], [y0, y0 + 4])
        p.math(x, y1 + 13, f"${t:.1f}$", SMALL, "center")
    p.line([sx(0), sx(0)], [y0, y1], dashed=True, color=GREY)
    for i, r in enumerate(rows):
        y = y0 + 20 + i * row_h
        p.text(x0 - 10, y + 3.5, r["driver"], BODY, "right")
        p.line([sx(r["ci_low"]), sx(r["ci_high"])], [y, y], lw=LINE)
        for end in (r["ci_low"], r["ci_high"]):
            p.line([sx(end), sx(end)], [y - 3, y + 3], lw=LINE)
        p.ax.plot([sx(r["beta"])], [y], marker="o", markersize=4.5, color="black", zorder=4)
    p.text((x0 + x1) / 2, y1 + 28, "Standardized coefficient", BODY, "center")
    cap = [("Driver weights on 2025 HCAHPS, with 95% confidence intervals, from ", "r"), ("r/key_drivers.R", "t"),
           (". Each dot is a standardized regression coefficient across 3,940 hospitals; the interval for "
            "communication about medicines crosses zero.", "r")]
    p.caption(y1 + 54, "Figure 1:", pf.caption_lines("Figure 1:", cap, W))
    return p.save(os.path.join(FIGS, "figure1_coefficients.svg"))


def table1():
    W = 560
    col = [30, 250, 400]
    rows = [
        ("Hospitals in the release", "4,792", "4,787"),
        ("Completed surveys", "2,302,474", "2,496,530"),
        ("R-squared", "0.58", "0.57"),
        ("Strongest driver", "Nurse communication (+0.28)", "Nurse communication (+0.26)"),
        ("Lowest-scoring dimension", "Quietness (55.8%)", "Restfulness (55.2%)"),
        ("Communication about medicines", "+0.02", "-0.01 (interval crosses 0)"),
    ]
    body = [[pf.cell(a, 210), pf.cell(b, 140), pf.cell(c, 140)] for a, b, c in rows]
    title = [("The original analysis and the 2025 release side by side. The 2025 survey replaced the quietness "
              "item with restfulness; the other 5 dimensions are unchanged.", "r")]
    return pf.table(os.path.join(FIGS, "table1_releases.svg"), "Table 1:", title,
                    ["Measure", "Original release", "2025 release"], body, col, W)


if __name__ == "__main__":
    for f in (figure1, table1):
        print(f())
