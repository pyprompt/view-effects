---
name: effects
description: Add a Metal view effect from the view_effects package - Burn, Ripple or Wind - to a views view. Use when asked to burn, ripple, dissolve or blow away a view, or when changing code that imports view_effects.
---

# view_effects

`from view_effects import Burn, Ripple, Wind`. Each wraps one view without changing its layout, and is itself a `views.View`: put it where the content was.

| Effect | Constructor | Play | Scrub |
| --- | --- | --- | --- |
| `Wind` | `Wind(content, *, progress=0.0)` | `wind.disintegrate(duration=3.2)` | `progress`: 0 intact, 1 fully transparent |
| `Burn` | `Burn(content, *, progress=0.0)` | `burn.burn(duration=2.6)` | `progress`: 0 intact, 1 burned away |
| `Ripple` | `Ripple(content, *, progress=0.0, amplitude=8.0)` | `ripple.ripple(at=None, duration=1.8)` | `progress`: 0 before, 1 settled |

- `reset()` restores the content at once; call it before playing Wind or Burn again.
- Play animates from the current `progress` to 1. Set `progress` directly, for example from a `Slider`, to scrub.
- `Ripple.ripple(at=point)` starts from `point`, a `Vector2` or `(x, y)` in points from the view's top left; without it, the centre. It can be called again while one is spreading: `ripple.on_tap(lambda point: ripple.ripple(at=point))`. `amplitude` is how far, in points, the strongest wave moves the content.
- `available` is `False` where Metal shaders don't compile (the simulator, Apple Watch): the content shows unchanged and play does nothing visible. Don't treat that as an error.

## Layout

- Burn: only opaque content burns. Wrap an opaque card (`Rectangle(...).overlay(Text(...)).padding(24)`), and keep the background outside `Burn`; it shows through the ash.
- Wind: keep the background outside `Wind`, and give the content transparent space above and to its right (padding, or a larger stage behind it) so the particles have room.
- Ripple: wrap content that fills its frame; near the edges it stretches rather than showing what's behind.

```python
from views import Button, Rectangle, Text, VStack, Window
from view_effects import Burn

card = Rectangle('#F5EBDD', corner_radius=6).overlay(Text('Into the fire').foreground('#3B2A20'))
burn = Burn(card.padding(24))
stage = Rectangle('#293C48').size(width=320, height=240).overlay(burn)
Window(VStack(stage, Button('Light it', action=burn.burn), Button('Reset', action=burn.reset))).show()
```

Each effect loads its shader from the `.metal` file beside its `.py` (`burn.metal`, `ripple.metal`, `wind.metal`). To copy one effect into a project instead of depending on the package, copy both files into the same folder.
