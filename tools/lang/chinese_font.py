"""Draw the font for Chinese text, src/main/resources/chinese/font.png, from a TrueType font.

One cell for every place in characters.txt, in the same order, 56 to a row. FontManager reads it with the same numbers.
Characters are white with smooth edges in the alpha channel. Each is 64 pixels for the 13 it takes up on screen, with 8 empty
pixels to the next one, so that neighbours never mix, even in the smaller copies the graphics card makes (up to 1/8 size).

The picture was made with LXGW WenKai GB Medium 1.530 (SIL Open Font License 1.1, https://github.com/lxgw/LxgwWenKaiGB) and
Pillow 13. The TrueType font itself is not part of this project. The licence reserves the name "LXGW", so the picture must not use it.

    python chinese_font.py <LXGWWenKaiGB-Medium.ttf> [output.png]
"""
import hashlib
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont
from PIL.PngImagePlugin import PngInfo

ROOT = Path(__file__).resolve().parents[2]
SHA256 = '6d30174e433f33c582f6dc2e221aea0d53ca70f2f6ee12929bb60577bb24cc73'
NO_CHARACTER = '\ufffd'
COLUMNS = 56
SIZE = 64
SPACING = 72
OVERSAMPLE = 8  # Drawn larger and averaged, so that the result doesn't depend on hinting
MARGIN = 16
# The font has these in Latin width. Put them next to the words they belong to, like on the discs: right edge, left edge
QUOTES = {'\u201c': 60, '\u201d': 4}


def characters():
    return (ROOT / 'src/main/resources/chinese/characters.txt').read_text(encoding='utf-8').replace('\n', '')


def draw(font_path, cells):
    font = ImageFont.truetype(str(font_path), SIZE * OVERSAMPLE, layout_engine=ImageFont.Layout.BASIC)
    nothing = font.getmask('\U0010fffd').getbbox(), bytes(font.getmask('\U0010fffd'))
    atlas = Image.new('L', (COLUMNS * SPACING, -(-len(cells) // COLUMNS) * SPACING))
    edge = MARGIN * OVERSAMPLE
    large = SIZE * OVERSAMPLE + 2 * edge

    for index, character in enumerate(cells):
        if character in (NO_CHARACTER, '\u3000'):
            continue
        mask = font.getmask(character)
        if not mask.getbbox() or (mask.getbbox(), bytes(mask)) == nothing:
            raise SystemExit(f'The font has no {character!r}')

        image = Image.new('L', (large, large))
        ImageDraw.Draw(image).text((large // 2, large // 2), character, font=font, anchor='mm', fill=255)
        box = image.getbbox()
        shape = image.crop(box)
        width, height = shape.size
        limit = SIZE * OVERSAMPLE
        if max(width, height) > limit:
            raise SystemExit(f'{character!r} is too large')
        # A few stick out of their cell on one side. Move them in.
        left, top = (min(max(low - edge, 0), limit - size) for low, size in ((box[0], width), (box[1], height)))
        if character in QUOTES:
            left = QUOTES[character] * OVERSAMPLE - (width if character == '\u201c' else 0)
        cell = Image.new('L', (limit, limit))
        cell.paste(shape, (left, top))
        atlas.paste(cell.reduce(OVERSAMPLE), (index % COLUMNS * SPACING, index // COLUMNS * SPACING))

    return atlas


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    source = Path(sys.argv[1])
    if hashlib.sha256(source.read_bytes()).hexdigest() != SHA256:
        raise SystemExit('Not the font this picture is made with')
    text = characters()
    picture = draw(source, text)
    white = Image.merge('LA', (Image.new('L', picture.size, 255), picture))
    info = PngInfo()
    info.add_text('characters', hashlib.sha256(text.encode('utf-8')).hexdigest())  # A test compares it with characters.txt
    output = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT / 'src/main/resources/chinese/font.png'
    white.save(output, optimize=True, pnginfo=info)
    print(white.size, output.stat().st_size, 'bytes')
