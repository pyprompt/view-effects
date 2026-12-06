# view_effects

Reusable view effects for PyPrompt, drawn with Metal. `Wind` breaks its content into windblown particles, `Burn` burns it away behind a glowing ember rim, and `Ripple` sends a water ripple across it. Run the package to see all three in a gallery.

## Use it in another PyPrompt project

Add `"view_effects @ git+https://github.com/pyprompt/view_effects"` to your project's `dependencies` and import from `view_effects`. Or copy an effect's `.py` and `.metal` files into your project's Python package, keeping them next to each other, and import it from `<your_package>.<effect>`, such as `<your_package>.wind`.

Every effect wraps a view without changing its layout. On a runtime that cannot compile Metal shaders, such as the simulator, its `available` is `False` and the content stays visible without the effect.

## Wind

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

- Call `burn.burn(duration=2.0)` to animate from the current state to burned away. Call `burn.reset()` before replaying a completed effect.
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
