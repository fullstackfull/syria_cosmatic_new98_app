"""Draw the launch screens the platforms show before any Dart runs, from the logo of the shop.

  launch_logo   the logo, which Android and iOS centre over the ground of the launch.
  launch_icon   the same at the same size on the screen, on the canvas that Android 12 shows
                through a circle.

It is the whole logo, or the sign where the guide of the brand wants the whole logo larger than that
circle. The ground and the drawings are read from lib/theme/aura_identity.dart, where the app's own
opening (AuraLaunch) has them from: between the three the logo changes neither its colour nor its
place. A drawing is drawn at every size; a photograph is made smaller, or a little larger where it
is all a brand has.
"""

import io
import os
import re
import subprocess

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, 'android/app/src/main/res')
STORYBOARD = os.path.join(ROOT, 'ios/Runner/Base.lproj/LaunchScreen.storyboard')

# The circle the logo stands in on the screen (AuraLaunch has the same number).
CIRCLE_DP = 180

# Android 12 draws its icon, a canvas of 240dp, a fifth larger, and shows the middle 160dp of it.
ICON_CANVAS_DP = 240
ICON_GROWS = 1.2

ANDROID = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0}
IOS = {'LaunchImage.png': 1.0, 'LaunchImage@2x.png': 2.0, 'LaunchImage@3x.png': 3.0}

# How much larger than it is a photograph of the logo may be shown before it is seen to be blurred.
GROWS_BY_MOST = 1.25


def read(name: str) -> str:
    with open(os.path.join(ROOT, name), encoding='utf-8') as file:
        return file.read()


def opening() -> tuple[str, str]:
    """The ground the app opens on, and which of the two logos stands on it."""
    says = read('lib/theme/aura_identity.dart')
    ground = re.search(r'launchGround = Color\(0xFF([0-9A-F]{6})\);', says)[1]
    return ground, 'OnDark' if 'isLaunchDark = true;' in says else 'OnLight'


def logo_on(side: str) -> tuple[str, float, float]:
    """What stands on the ground: its file, and how wide and how tall it is on the screen."""
    says = read('lib/theme/aura_identity.dart')
    for name in ('logo', 'sign'):
        file, shape, least = re.search(
            rf"{name}{side} = \(\s+file: '([^']+)',\s+shape: ([0-9.]+),\s+least: ([0-9]+),", says).groups()
        tall = CIRCLE_DP / (1 + float(shape) ** 2) ** .5
        wide = tall * float(shape)
        if wide >= float(least):
            return os.path.join(ROOT, file), wide, tall
    raise SystemExit('neither the logo nor the sign may stand in the circle of the launch')


def draw(logo: str, width: int, height: int) -> Image.Image:
    if logo.endswith('.svg'):
        png = subprocess.run(
            ['rsvg-convert', '-w', str(width), '-h', str(height), '-b', 'none', logo],
            check=True, capture_output=True).stdout
        return Image.open(io.BytesIO(png)).convert('RGBA')
    picture = Image.open(logo).convert('RGBA')
    if picture.width * GROWS_BY_MOST < width:
        raise SystemExit(f'{logo} is {picture.width} wide, and {width} are needed')
    return picture.resize((width, height), Image.LANCZOS)


def on_canvas(mark: Image.Image, side: int) -> Image.Image:
    canvas = Image.new('RGBA', (side, side), (0, 0, 0, 0))
    canvas.alpha_composite(mark, ((side - mark.width) // 2, (side - mark.height) // 2))
    return canvas


def write(image: Image.Image, path: str) -> None:
    image.save(path, optimize=True)
    print(f'{os.path.relpath(path, ROOT)}  {image.width}x{image.height}')


def rewrite(path: str, pattern: str, text: str) -> None:
    after, found = re.subn(pattern, text, read(path))
    if found != 1:
        raise SystemExit(f'{path} has {found} times {pattern}')
    with open(path, 'w', encoding='utf-8') as file:
        file.write(after)


def main() -> None:
    ground, side = opening()
    logo, wide, tall = logo_on(side)

    for bucket, scale in ANDROID.items():
        folder = os.path.join(RES, f'drawable-{bucket}')
        write(draw(logo, round(wide * scale), round(tall * scale)),
              os.path.join(folder, 'launch_logo.png'))
        icon = draw(logo, round(wide / ICON_GROWS * scale), round(tall / ICON_GROWS * scale))
        write(on_canvas(icon, round(ICON_CANVAS_DP * scale)),
              os.path.join(folder, 'launch_icon.png'))
    for name, scale in IOS.items():
        write(draw(logo, round(wide * scale), round(tall * scale)),
              os.path.join(ROOT, 'ios/Runner/Assets.xcassets/LaunchImage.imageset', name))

    rewrite(os.path.join(RES, 'values/colors.xml'),
            r'(<color name="launch_background">)[^<]*', rf'\g<1>#FF{ground}')
    red, green, blue = (round(int(ground[at:at + 2], 16) / 255, 6) for at in (0, 2, 4))
    rewrite(STORYBOARD, r'(<color key="backgroundColor") red="[^"]*" green="[^"]*" blue="[^"]*"',
            rf'\g<1> red="{red}" green="{green}" blue="{blue}"')
    rewrite(STORYBOARD, r'(<image name="LaunchImage") width="[^"]*" height="[^"]*"',
            rf'\g<1> width="{round(wide)}" height="{round(tall)}"')


if __name__ == '__main__':
    main()
