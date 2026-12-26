#!/usr/bin/env python3
"""Draws all placeholder pictures as SVG into art_source/. Afterwards: node tools/render_art.mjs <name ...>
Every number that looks random comes from a fixed seed, so the same picture comes out every time."""
import draw_clothes
import draw_gretchen
import draw_things

for module in (draw_gretchen, draw_clothes, draw_things):
    module.draw()
