#!/usr/bin/env python3
"""Emit the staylorx.com assets for EVERY story chart page.

Writes into an Eleventy repo:
  src/_includes/charts/<slug>.svg        the full chart (inline, internal beat links)
  src/_includes/charts/<slug>-mini.svg   the compact map for the sticky strip
  src/_data/stories.json                   the array the paginated template pages over

One story = one file in stories/ (see STORY-SCHEMA.md). Adding a story needs no new
template: the paginated page generates itself from stories.json.

Deterministic: no timestamps, no environment reads — a rebuild of the same commit
reproduces the same bytes, which is what CI checks.

Usage:  python3 build_eleventy.py /tmp/staylorx-allfilms
"""
import glob
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
for p in (HERE, os.path.join(HERE, "..", "scripts")):
    if p not in sys.path:
        sys.path.insert(0, p)

import story_chart as FC          # noqa: E402
import stories_yaml as FY          # noqa: E402
import reorder_chart as RC       # noqa: E402
import rubric27                  # noqa: E402
from alluvial_vlib import vribbon  # noqa: E402
from build_page import lane_rows   # noqa: E402

STORIES = os.path.abspath(os.path.join(HERE, "..", "stories"))

RUBRIC = {
    "title": rubric27.TITLE,
    "kaling": rubric27.KALING,
    "frame": rubric27.FRAME,
    "cats": rubric27.CATS,
    "genre_points": sum(c["pts"] for c in rubric27.CATS if c["id"] != "ebert"),
}


def blurb(film, n_beats, n_lanes):
    """The page's one-line summary.

    The default names the rubric only for a story the rubric actually grades
    (`rubric_for`): the romcom rubric is a property of the story being graded,
    never of the store, so an ungraded story must not inherit its wording
    (ALL-78). The guard is latent today — every ungraded story carries its own
    `blurb` — but the default must not mint the assumption.
    """
    if film.get("blurb"):
        return film["blurb"]
    text = (f"{n_beats} beats, {n_lanes} lanes. Who is with whom, and the moment it "
            "changes. ")
    if FC.rubric_for(film):
        text += ("Each beat names the rubric category its shape belongs to, and the "
                 "notes under it are computed from the diagram's own geometry, not "
                 "written by hand.")
    else:
        text += ("The notes under each beat are computed from the diagram's own "
                 "geometry, not written by hand.")
    return text


# ALL-16: the braid's own legible band is 6-11 lanes. Above it, a cast is read
# with FOCUS MODE on the page (ALL-14) — click a character, dim the rest — so
# only a cast that runs past the band gets the per-strand page data.
FOCUS_MIN_LANES = 12


def focus_lanes(spec, H):
    """Per-strand spotlight geometry for the page's focus mode (ALL-14).

    The renderer draws every ribbon UNGROUPED, so the page cannot pick a
    character's strands out of the DOM — and the SVG is byte-identity-gated, so
    it must not be regrouped. What the page CAN be handed is the exact set of
    ribbons to keep lit: this re-derives the layout the engine used (the same
    `lane_rows` stacking and the same `vribbon` path) and returns one entry per
    strand carrying the `d` of every ribbon, stub and terminal it owns. This is
    page data for stories.json; the chart bytes never move.

    A strand with no ribbon at all (a character present in a single beat, with
    no stub) is dropped: there is nothing to light, and an empty spotlight would
    dim the whole chart to no end.
    """
    char, order, cols, ys, S = (spec["char"], spec["order"], spec["cols"],
                                spec["ys"], spec["scale"])
    rows = lane_rows(spec)
    origin = spec["origin"]
    lanes = []
    for cid in order:
        name, w_raw, colour = char[cid]
        w = w_raw * S
        paths = []
        for i in range(len(cols) - 1):
            if cid in rows[i] and cid in rows[i + 1]:
                paths.append(vribbon(rows[i][cid], ys[i],
                                     rows[i + 1][cid], ys[i + 1], w))
        for i, c in enumerate(cols):
            for (scid, kind, _y) in c.get("stubs", []):
                if scid != cid:
                    continue
                x, y = rows[i][cid], ys[i]
                if kind == "in":
                    paths.append(vribbon(x, y - 58, x, y, 2, w))
                elif kind == "out":
                    paths.append(vribbon(x, y, x, y + 58, w, 2))
                elif kind == "break":
                    paths.append(vribbon(x, y, x, y + 46, w, 2))
                elif kind == "fade":
                    drift = 20 if x > origin else -20
                    paths.append(vribbon(x, y, x + drift, y + 135, w, 2))
        for i, c in enumerate(cols):
            term = c.get("terminal")
            if term and term[0] == cid:
                x = rows[i - 1][cid]
                y0 = ys[i - 1]
                y1 = y0 + (ys[i] - y0) * 0.60
                paths.append(vribbon(x, y0, x, y1, w, 2))
        if paths:
            lanes.append({"id": cid, "name": name, "colour": colour,
                          "paths": paths})
    return {"w": spec["W"], "h": H, "lanes": lanes}



def build(repo):
    charts = os.path.join(repo, "src", "_includes", "charts")
    data = os.path.join(repo, "src", "_data")
    os.makedirs(charts, exist_ok=True)

    # Discovery goes through the store — one loader, or the store forks. The
    # YAML store is the authored source (JSON is only a legacy fallback), so
    # globbing for *.json here found nothing the moment the JSON files were
    # removed. <slug> is a braid chart; <slug>-timechart is the other shape and
    # is rendered separately below.
    entries, seen = [], [s for s in sorted(FY.all_slugs()) if not FY.is_timechart(s)]
    for slug in seen:
        film = FY.load(slug)
        svg, spec, H, _ = FC.render(film)
        mini, mspec, Hm, _ = FC.render(film, mini=True)
        ito, _, _, _ = FC.render(film, ito=True)
        open(os.path.join(charts, f"{slug}.svg"), "w", encoding="utf-8").write(svg)
        open(os.path.join(charts, f"{slug}-mini.svg"), "w", encoding="utf-8").write(mini)
        open(os.path.join(charts, f"{slug}-cb-ito.svg"), "w", encoding="utf-8").write(ito)

        beats = FC.beats_data(film, spec, H, spec.get("beat_hit_half", 78))
        n_lanes = len(spec["order"])
        entry = {
            "slug": slug,
            "title": film["title"],
            "expression": film.get("expression"),
            "year": film.get("year"),
            "url": f"/stories/{slug}/",
            "score": film.get("score"),
            "score_note": film.get("score_note", ""),
            "runtime": (f"{film['runtime_min']} minutes" if film.get("runtime_min") else ""),
            "n_beats": len(beats),
            "n_lanes": n_lanes,
            "blurb": blurb(film, len(beats), n_lanes),
            "chart": f"src/_includes/charts/{slug}.svg",
            "mini": f"src/_includes/charts/{slug}-mini.svg",
            "chart_ito": f"src/_includes/charts/{slug}-cb-ito.svg",
            "hits": FC.hits(spec, H, spec.get("beat_hit_half", 78)),
            "minihits": FC.hits(mspec, Hm, mspec.get("beat_hit_half", 7.5)),
            "beats": beats,
            # The rubric travels with the story that declares one. A story that
            # declares none gets null here, so the page layer has nothing to print
            # — the romcom rubric is never assumed onto a story it doesn't grade.
            "rubric": RUBRIC if FC.rubric_for(film) else None,
        }
        # A cast past the legible band gets the page's focus-mode data: the
        # per-strand ribbons the page keeps lit while it dims the rest (ALL-14).
        if n_lanes >= FOCUS_MIN_LANES:
            entry["focus"] = focus_lanes(spec, H)
        entries.append(entry)
        # a film with two clocks gets the second chart underneath the braid
        if any(os.path.exists(os.path.join(STORIES, f"{slug}-timechart{ext}"))
               for ext in (".yaml", ".json")):
            tc_doc = FY.load(f"{slug}-timechart")
            tc_svg, tc_info = RC.render(tc_doc)
            open(os.path.join(charts, f"{slug}-timechart.svg"), "w",
                 encoding="utf-8").write(tc_svg)
            entries[-1]["timechart"] = f"src/_includes/charts/{slug}-timechart.svg"
            entries[-1]["timechart_scenes"] = len(tc_doc["scenes"])
            entries[-1]["timechart_notes"] = tc_doc.get("notes", [])
        print(f"  {slug:34s} {len(beats):2d} beats  {n_lanes} lanes  "
              f"{len(svg)/1024:5.1f} KB  H={H:.0f}")

    # the compendium's own order: by score, unscored last
    entries.sort(key=lambda e: (-(e["score"] if e["score"] else -1), e["title"]))
    open(os.path.join(data, "stories.json"), "w", encoding="utf-8").write(
        json.dumps(entries, indent=1, ensure_ascii=False) + "\n")

    print(f"\n{len(entries)} stor{'y' if len(entries) == 1 else 'ies'} -> {data}/stories.json "
          f"({os.path.getsize(os.path.join(data, 'stories.json'))/1024:.1f} KB)")


if __name__ == "__main__":
    build(sys.argv[1] if len(sys.argv) > 1 else "/tmp/staylorx-allfilms")
