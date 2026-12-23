"""Draw the Chinese title screen menu, src/main/resources/chinese/title_menu.png, in the layout of gfx/ui/title_menu.png.

Words are on the left, blurred copies on the right, and the icons in the last row are copied. Prints the word widths
that Ttle needs. The picture was made with Noto Serif SC Bold (SIL Open Font License 1.1,
https://github.com/notofonts/noto-cjk). The font itself is not part of this project.

    python title_menu_zh.py <NotoSerifSC-Bold.otf>
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
# New Campaign, Continue, Options, About, Quit, Convert Memcard, Update Available
WORDS = ('新的游戏', '继续游戏', '设定', '关于', '退出游戏', '转换记忆卡', '有可用更新')
ROW = 64
HALF = 512
MARGIN = 16
MIDDLE = 32  # Height of the middle of the words in their row
SIZE = 42
SPACING = 4
COLOUR = (240, 240, 240)
BLUR = 5
SHADOW_STRENGTH = 1.25


def draw(font_path):
    english = Image.open(ROOT / 'gfx/ui/title_menu.png').convert('RGBA')
    menu = Image.new('RGBA', english.size, COLOUR + (0,))
    menu.paste(english.crop((0, 7 * ROW, english.width, 8 * ROW)), (0, 7 * ROW))
    font = ImageFont.truetype(str(font_path), SIZE)
    # The same middle for every row, so that the words don't move up and down
    _, top, _, bottom = font.getbbox('国')
    widths = []

    for row, word in enumerate(WORDS):
        alpha = Image.new('L', (HALF, ROW))
        x = MARGIN
        for character in word:
            ImageDraw.Draw(alpha).text((x, MIDDLE - (top + bottom) / 2), character, font=font, fill=255)
            x += SIZE + SPACING
        widths.append(alpha.getbbox()[2] + MARGIN)
        shadow = alpha.filter(ImageFilter.GaussianBlur(BLUR)).point(lambda value: min(255, int(value * SHADOW_STRENGTH)))
        for left, part in ((0, alpha), (HALF, shadow)):
            piece = Image.new('RGBA', part.size, COLOUR + (0,))
            piece.putalpha(part)
            menu.paste(piece, (left, row * ROW))

    return menu, widths


if __name__ == '__main__':
    picture, word_widths = draw(Path(sys.argv[1]))
    picture.save(ROOT / 'src/main/resources/chinese/title_menu.png', optimize=True)
    print('Widths:', word_widths)
