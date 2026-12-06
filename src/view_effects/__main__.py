from collections.abc import Callable
from typing import Any

from interpreter import display
from views import Button, HStack, Rectangle, ScrollView, Slider, Spacer, Text, VStack, View, animate

from view_effects import Burn, Ripple, Wind


PAPER = '#F5EBDD'
MUTED = '#A8B5B8'
ACCENT = '#E7A47A'
STAGE = '#293C48'
INK = '#3B2A20'
WATER = '#1C5566'
CAUSTIC = '#6FB7C4'


class Card:
    """An effect's stage, with a slider following its progress and play and reset buttons."""

    def __init__(self, effect: Wind | Burn | Ripple, stage: View, name: str, play_title: str,
                 start: Callable[..., Any], duration: float, restarts: bool = False) -> None:
        self.effect = effect
        self.start = start  # Called with the duration and what `play` was given.
        self.duration = duration
        self.restarts = restarts
        self.readout = Text('0%')
        self.timeline = Slider(label=f'{name} progress', on_change=self.seek)
        controls = VStack(
            HStack(Text(name), Spacer(), self.readout.monospaced()),
            self.timeline.tint(ACCENT),
            HStack(Button(play_title, action=self.play), Button('Reset', action=self.reset), Spacer()),
            spacing=8,
        ).foreground(PAPER).tint(ACCENT).padding(14).background(
            Rectangle('#192228', corner_radius=9)
        ).disabled(not effect.available)
        self.view = VStack(stage, controls, spacing=14)

    def update_timeline(self, progress: float) -> None:
        self.timeline.value = progress
        self.readout.text = f'{progress:.0%}'

    def seek(self, progress: float) -> None:
        self.effect.progress = progress
        self.update_timeline(self.effect.progress)

    def reset(self) -> None:
        self.seek(0.0)

    def play(self, *args: Any) -> None:
        if self.restarts or self.effect.progress >= 1.0:
            self.reset()
        duration = self.duration * (1.0 - self.effect.progress)
        animate(lambda: self.update_timeline(1.0), duration=duration)
        self.start(duration, *args)


def caption(text: str) -> View:
    return Text(text).font('caption').foreground(ACCENT).padding(14)


title = VStack(
    Text('風').font('large_title').bold(),
    Text('The wind rises').font('title2'),
    spacing=6,
).foreground(PAPER)
wind = Wind(title.align('center'))  # The full transparent stage leaves room for particles.
wind_card = Card(
    wind,
    Rectangle(STAGE, corner_radius=9).size(aspect_ratio=1.0)
    .overlay(wind)
    .overlay(caption('↗  Wind direction'), 'bottom-trailing'),
    'Disintegration', 'Release wind',
    lambda duration: wind.disintegrate(duration=duration), duration=3.2,
)

letter = Rectangle(PAPER, corner_radius=6).overlay(
    VStack(
        Text('火').font('large_title').bold(),
        Text('Into the fire').font('title2'),
        spacing=6,
    ).foreground(INK)
).padding(36)
burn = Burn(letter)
burn_card = Card(
    burn,
    Rectangle(STAGE, corner_radius=9).size(aspect_ratio=1.0)
    .overlay(burn)
    .overlay(caption('↑  Burns from the bottom'), 'bottom-trailing'),
    'Burn', 'Light it',
    lambda duration: burn.burn(duration=duration), duration=2.6,
)


def grid_lines(stack: type[HStack] | type[VStack], line: Callable[[], View]) -> View:
    return stack(*[view for _ in range(9) for view in (Spacer(), line())], Spacer(), spacing=0)


pool = Rectangle(WATER, corner_radius=9).size(aspect_ratio=1.0).overlay(
    grid_lines(VStack, lambda: Rectangle(CAUSTIC).size(height=1.5))
).overlay(
    grid_lines(HStack, lambda: Rectangle(CAUSTIC).size(width=1.5))
).overlay(
    VStack(
        Text('波').font('large_title').bold(),
        Text('Ripples on the water').font('title2'),
        spacing=6,
    ).foreground(PAPER).padding(12).background(Rectangle(WATER, corner_radius=9))
)
ripple = Ripple(pool)
ripple_card = Card(
    ripple,
    ripple.on_tap(lambda point: ripple_card.play(point))
    .overlay(caption('Tap the water'), 'bottom-trailing'),
    'Ripple', 'Drop a stone',
    lambda duration, at=None: ripple.ripple(at=at, duration=duration), duration=1.8, restarts=True,
)

status = 'Metal layer effects' if wind.available else 'Metal unavailable on this device'
content = ScrollView(
    VStack(
        wind_card.view,
        burn_card.view,
        ripple_card.view,
        Text(status).font('caption').foreground(MUTED).align('leading'),
        spacing=28,
    ).size(max_width=520).padding()
)
