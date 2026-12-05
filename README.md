# view_effects

Reusable view effects for PyPrompt. `Wind` breaks its content into windblown particles using Metal.

## Use it in another PyPrompt project

Copy `src/view_effects/wind.py` and `src/view_effects/wind.metal` into your project's Python package, keeping them next to each other. Then import `Wind` from `<your_package>.wind`. In this project you can use `from view_effects import Wind`.

```python
from views import Button, Rectangle, Text, VStack, Window
from view_effects import Wind  # Or: from your_package.wind import Wind

wind = Wind(Text('Gone with the wind').bold().foreground('white').align('center'))
stage = Rectangle('#223747').size(width=320, height=200).overlay(wind)
Window(VStack(stage, Button('Release wind', action=wind.disintegrate),
              Button('Reset', action=wind.reset))).show()
```

- Call `wind.disintegrate(duration=2.0)` to animate from the current state to fully dispersed. Call `wind.reset()` before replaying a completed effect.
- Set `wind.progress` directly to scrub: `0.0` is intact and `1.0` is fully transparent. You can also pass an initial `progress` when creating the view.
- Keep the background outside `Wind` to leave it untouched. Give the wrapped content transparent space above and to its right, using padding or a larger stage as in the example, so the particles have room to travel.
- On a runtime that cannot compile Metal shaders, `wind.available` is `False` and the content stays visible without the effect.

