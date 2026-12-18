import sys
from pathlib import Path

TONES = ["1F3FB", "1F3FC", "1F3FD", "1F3FE", "1F3FF"]

CATEGORIES = [
    ("smileys", ["Smileys & Emotion", "People & Body"]),
    ("animals", ["Animals & Nature"]),
    ("food", ["Food & Drink"]),
    ("activities", ["Activities"]),
    ("travel", ["Travel & Places"]),
    ("objects", ["Objects"]),
    ("symbols", ["Symbols"]),
    ("flags", ["Flags"]),
]

BLOCKED = {
    "middle finger",
    "face with symbols on mouth",
    "beer mug",
    "clinking beer mugs",
    "wine glass",
    "cocktail glass",
    "tropical drink",
    "tumbler glass",
    "bottle with popping cork",
    "sake",
    "clinking glasses",
    "cigarette",
    "pill",
    "syringe",
    "drop of blood",
    "kitchen knife",
    "dagger",
    "bomb",
    "water pistol",
    "coffin",
    "headstone",
    "funeral urn",
    "slot machine",
    "no one under eighteen",
    "eggplant",
    "peach",
    "sweat droplets",
    "tongue",
    "biting lip",
    "kiss mark",
    "kiss",
    "bikini",
}

OUTPUT = Path("lib/game/mood/configs/mood_emoji_config.dart")


def parse(source):
    group = ""
    entries = []
    for line in source.read_text(encoding="utf-8").splitlines():
        if line.startswith("# group:"):
            group = line.split(":", 1)[1].strip()
            continue
        if not line or line.startswith("#"):
            continue
        codes, rest = line.split(";", 1)
        status, comment = rest.split("#", 1)
        if status.strip() != "fully-qualified":
            continue
        name = comment.strip().split(" ", 2)[2]
        entries.append((group, codes.split(), name))
    return entries


def blocked(name):
    return name.split(":", 1)[0] in BLOCKED


def text(codes):
    return "".join(chr(int(code, 16)) for code in codes)


def key(codes):
    return tuple(code for code in codes if code != "FE0F" and code not in TONES)


def build(entries):
    bases = {}
    order = []
    for group, codes, name in entries:
        if blocked(name) or group == "Component":
            continue
        tones = [code for code in codes if code in TONES]
        if tones:
            continue
        bases[key(codes)] = {"group": group, "base": text(codes), "tones": [""] * len(TONES)}
        order.append(key(codes))
    for group, codes, name in entries:
        tones = [code for code in codes if code in TONES]
        if not tones or blocked(name) or len(set(tones)) != 1:
            continue
        entry = bases.get(key(codes))
        if entry is None:
            continue
        entry["tones"][TONES.index(tones[0])] = text(codes)
    for entry in bases.values():
        if any(tone == "" for tone in entry["tones"]):
            entry["tones"] = []
    return [bases[item] for item in order]


def dart(emojis):
    lines = [
        "import '../models/mood_emoji_model.dart';",
        "",
        "abstract final class MoodEmojiConfig {",
    ]
    for category, groups in CATEGORIES:
        lines.append(f"  static const List<MoodEmojiModel> {category} = [")
        for emoji in emojis:
            if emoji["group"] not in groups:
                continue
            tones = ", ".join(f"'{tone}'" for tone in emoji["tones"])
            lines.append(f"    MoodEmojiModel(base: '{emoji['base']}', tones: [{tones}]),")
        lines.append("  ];")
    lines.append("}")
    return "\n".join(lines) + "\n"


def main():
    source = Path(sys.argv[1])
    emojis = build(parse(source))
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(dart(emojis), encoding="utf-8")
    print(f"emojis={len(emojis)} toned={sum(1 for emoji in emojis if emoji['tones'])}")


main()
