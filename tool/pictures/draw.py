"""Draws the pictures of the app in crayon.

    python3 tool/pictures/draw.py                    pictures that are not there yet
    python3 tool/pictures/draw.py act_read cat-face  these pictures again
    python3 tool/pictures/draw.py --all              everything again (half an hour)

lib/data/pictures.dart says which pictures there are. The names that start with
act_ and ui_ are ReadFlow's own drawings, in icons.py; hand_ is in hand.py. All
the others are OpenMoji pictures (openmoji.org, CC BY-SA 4.0), redrawn.

Needs Chrome, `pip install numpy scipy pillow playwright`, and the file
icons.json of the npm package @iconify-json/openmoji, named by OPENMOJI.
"""
import json
import os
import re
import sys

from playwright.sync_api import sync_playwright

import hand
from crayon import draw, seed_of
from icons import ICONS

APP = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
FOLDER = f'{APP}/assets/pictures'


def openmoji(name):
    data = json.load(open(os.environ['OPENMOJI']))
    icons, others = data['icons'], data.get('aliases', {})
    icon = icons.get(name) or icons[others[name]['parent']]
    width = icon.get('width', data.get('width', 72))
    height = icon.get('height', data.get('height', 72))
    return icon['body'], f'0 0 {width} {height}'


def picture(page, name):
    if name == 'hand_marks':
        return hand.marks()
    if name.startswith('hand_'):
        return hand.hand(int(name[5:]), face=True)
    if name in ICONS:
        return draw(page, ICONS[name], box='-4 -4 108 108', seed=seed_of(name),
                    fillopt=dict(press=.86, width=11), lineopt=dict(press=.90))
    body, box = openmoji(name)
    return draw(page, body, box=box, seed=seed_of(name),
                fillopt=dict(press=.86, width=10, neat=.65),
                lineopt=dict(press=.92))


if __name__ == '__main__':
    listed = open(f'{APP}/lib/data/pictures.dart').read()
    names = {'hand_1', 'hand_2', 'hand_3', 'hand_marks'} | set(
        re.findall(r"^  '[^']+': '([^']+)',", listed, re.M))
    asked = sys.argv[1:]
    with sync_playwright() as play:
        browser = play.chromium.launch(channel='chrome', args=['--no-sandbox'])
        page = browser.new_page()
        for name in sorted(names):
            path = f'{FOLDER}/{name}.webp'
            if '--all' in asked or name in asked or (
                    not asked and not os.path.exists(path)):
                picture(page, name).save(
                    path, 'WEBP', quality=82, alpha_quality=85, method=6)
                print(name, flush=True)
        browser.close()
