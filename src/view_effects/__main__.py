from interpreter import display
from views import Button, HStack, Rectangle, ScrollView, Slider, Spacer, Text, VStack, animate

from view_effects import Wind


DURATION = 3.2
PAPER = '#F5EBDD'
MUTED = '#A8B5B8'
ACCENT = '#E7A47A'

title = VStack(
    Text('風').font('large_title').bold(),
    Text('The wind rises').font('title2'),
    spacing=6,
).foreground(PAPER)
wind = Wind(title.align('center'))  # The full transparent stage leaves room for particles.

readout = Text('0%')


def update_timeline(progress: float) -> None:
    timeline.value = progress
    readout.text = f'{progress:.0%}'


def seek(progress: float) -> None:
    wind.progress = progress
    update_timeline(wind.progress)


def reset() -> None:
    seek(0.0)


def play() -> None:
    if wind.progress >= 1.0:
        reset()
    duration = DURATION * (1.0 - wind.progress)
    animate(lambda: update_timeline(1.0), duration=duration)
    wind.disintegrate(duration=duration)


timeline = Slider(label='Disintegration progress', on_change=seek)
stage = (
    Rectangle('#293C48', corner_radius=9).size(aspect_ratio=1.0)
    .overlay(wind)
    .overlay(Text('↗  Wind direction').font('caption').foreground(ACCENT).padding(14),
             'bottom-trailing')
)
controls = VStack(
    HStack(Text('Disintegration'), Spacer(), readout.monospaced()),
    timeline.tint(ACCENT),
    HStack(Button('Release wind', action=play), Button('Reset', action=reset), Spacer()),
    spacing=8,
).foreground(PAPER).tint(ACCENT).padding(14).background(
    Rectangle('#192228', corner_radius=9)
).disabled(not wind.available)

status = 'Metal layer effect' if wind.available else 'Metal unavailable on this device'
content = VStack(
    stage,
    controls,
    Text(status).font('caption').foreground(MUTED).align('leading'),
    spacing=14,
).size(max_width=520)
