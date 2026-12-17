# View Effects

Reusable view effects for PyPrompt, drawn with Metal. `Wind` breaks its content into windblown particles, `Burn` burns it away behind a glowing ember rim, and `Ripple` sends a water ripple across it.

Needs PyPrompt 2.5.0 or later.

## Install

In your project, tap **Add Dependency** and choose **View Effects** under **PyPrompt**. Or add the line yourself to `pyproject.toml`:

```toml
[project]
dependencies = [
    "view_effects @ git+https://github.com/pyprompt/view_effects@v0.1.0",
]
```

Then import from `view_effects`:

```python
from view_effects import Burn, Ripple, Wind
```

Or copy an effect's `.py` and `.metal` files into your project's Python package, keeping them next to each other, and import it from `<your_package>.<effect>`, such as `<your_package>.wind`.

Every effect wraps a view without changing its layout.

## Wind

```python
from views import Button, Rectangle, Text, VStack, Window
from view_effects import Wind  # Or: from your_package.wind import Wind

wind = Wind(Text('Gone with the wind').bold().foreground('white').align('center'))
stage = Rectangle('#223747').size(width=320, height=200).overlay(wind)
Window(VStack(stage, Button('Release wind', action=wind.disintegrate),
              Button('Reset', action=wind.reset))).show()
```

- Call `wind.disintegrate(duration=3.2)` to animate from the current state to fully dispersed. Call `wind.reset()` before replaying a completed effect.
- Set `wind.progress` directly to scrub: `0.0` is intact and `1.0` is fully transparent. You can also pass an initial `progress` when creating the view.
- Keep the background outside `Wind` to leave it untouched. Give the wrapped content transparent space above and to its right, using padding or a larger stage as in the example, so the particles have room to travel.

## Burn

```python
from views import Button, Rectangle, Text, VStack, Window
from view_effects import Burn  # Or: from your_package.burn import Burn

card = Rectangle('#F5EBDD', corner_radius=6).overlay(Text('Into the fire').foreground('#3B2A20'))
burn = Burn(card.padding(24))
stage = Rectangle('#293C48').size(width=320, height=240).overlay(burn)
Window(VStack(stage, Button('Light it', action=burn.burn),
              Button('Reset', action=burn.reset))).show()
```

- Call `burn.burn(duration=2.6)` to animate from the current state to burned away. Call `burn.reset()` before replaying a completed effect.
- Set `burn.progress` directly to scrub: `0.0` is intact and `1.0` is burned away. You can also pass an initial `progress` when creating the view.
- The fire starts at the bottom edge and climbs, leaning right, along a ragged front that chars and scorches the content just ahead of it. Only opaque content burns, so wrap an opaque card, as in the example, for the full charred edge; what is behind `Burn` shows through the ash.

## Ripple

```python
from views import Button, Rectangle, Text, VStack, Window
from view_effects import Ripple  # Or: from your_package.ripple import Ripple

pool = Rectangle('#1C5566').overlay(Text('Tap the water').foreground('white'))
ripple = Ripple(pool.size(width=320, height=240))
Window(VStack(ripple.on_tap(lambda point: ripple.ripple(at=point)),
              Button('Drop a stone', action=ripple.ripple))).show()
```

- Call `ripple.ripple(at=point, duration=1.8)` to animate a new ripple from `point`, in points from the view's top left; without `at`, it starts at the centre. Call it again at any time, even while one is spreading.
- Set `ripple.progress` directly to scrub: `0.0` is before the ripple and `1.0` is after it has settled, both undistorted. `ripple.reset()` removes it immediately.
- Pass `amplitude` when creating the view to change how far, in points, the strongest wave moves the content (8 by default). Content near the edges stretches rather than showing what's behind it.

## Where it doesn't run

The effects need Metal shaders, which PyPrompt can't compile in the simulator or on Apple Watch. There, an effect's `available` is `False` and its content shows plain, without the effect, so the same code runs everywhere.

## Gallery

`src/view_effects/__main__.py` shows all three, each with a slider to scrub it. On Home, tap **Clone** under Projects, give `https://github.com/pyprompt/view_effects`, and tap **Run** in the project.

## Assistant skill

The package ships the skill `effects` in `.agents/skills`. Once View Effects is a dependency, PyPrompt's assistant offers it as `/view-effects:effects` and reads it when you ask for one of these effects.

## License

MIT, see [LICENSE](LICENSE).
