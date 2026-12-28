"""Checks every translation in Localization/ against en.lua: the same texts, with the same values, valid
UTF-8 without a byte order mark, listed in the manifest, and dropdown choices short enough to be read.
Run by tests/run.py."""

import glob
import io
import os
import re
import unicodedata

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEXT = re.compile(r'^\s*(?:T\.)?([a-zA-Z]+) = "((?:[^"\\]|\\.)*)",?(?: --.*)?$', re.M)
VALUE = re.compile(r"<<(?:\w:)?(\d)>>")
CHOICES = ("setGoldAll", "setGoldOne", "setGoldNone")
MAX_CHOICE = 21  # what LibAddonMenu's dropdown shows; "Carry, Speed, Stamina" was seen to fit


def width(text):
    """Chinese and Japanese characters take the place of two."""
    return sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in text)


def load(path):
    with io.open(path, encoding="utf-8") as handle:
        source = handle.read()
    pairs = TEXT.findall(source)
    return source, dict(pairs), len(pairs)


def check():
    manifest = io.open(os.path.join(ROOT, "RidingTrainer.txt"), encoding="utf-8").read().splitlines()
    english = load(os.path.join(ROOT, "Localization", "en.lua"))[1]
    problems, languages = [], []
    for path in sorted(glob.glob(os.path.join(ROOT, "Localization", "*.lua"))):
        name = os.path.basename(path)
        source, texts, count = load(path)
        languages.append(name[:-4])
        say = lambda text: problems.append("%s: %s" % (name, text))
        if source.startswith("\ufeff"):
            say("byte order mark")
        if "Localization/" + name not in manifest:
            say("not in the manifest")
        if count != len(texts):
            say("a text is defined twice")
        for key in sorted(set(english) ^ set(texts)):
            say(("missing " if key in english else "unknown ") + key)
        for key in set(english) & set(texts):
            if set(VALUE.findall(english[key])) != set(VALUE.findall(texts[key])):
                say(key + " does not show the same values")
            if key in CHOICES and width(texts[key]) > MAX_CHOICE:
                say("%s is too long for a dropdown" % key)
        if name == "fr.lua":
            for key, text in texts.items():
                if re.search("[^\u00a0]:(?!\\d>>)", text):
                    say(key + ": a no-break space goes before the colon")
    used = set()
    for path in glob.glob(os.path.join(ROOT, "*.lua")):
        source = io.open(path, encoding="utf-8").read()
        used |= {k for k in english if '"%s"' % k in source or "NS.Text." + k in source or '"%s"' % k.replace("Tip", "") in source}
    problems += ["en.lua: %s is not used" % key for key in sorted(set(english) - used)]
    for problem in problems:
        print(problem)
    if not problems:
        print("%-20s %d texts in: %s" % ("RidingTrainer", len(english), ", ".join(languages)))
    return not problems
