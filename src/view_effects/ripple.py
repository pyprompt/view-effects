from pathlib import Path

from views import Effect, ShaderLibrary, Vector2, View, animate


class Ripple(View):
    """Send a water ripple across a view without changing its layout.
    `amplitude` is how far, in points, its strongest wave moves the content."""

    def __init__(self, content: View, *, progress: float = 0.0, amplitude: float = 8.0) -> None:
        super().__init__()
        self._content = content
        self._progress = self._clamp(progress)
        # The shader uses only progress's fraction: each ripple runs from one
        # whole number to the next, so starting another always moves forward.
        self._cycle = 0
        self._effect: Effect | None = None
        try:
            library = ShaderLibrary(path=str(Path(__file__).with_name('ripple.metal')))
        except RuntimeError:
            # PyPrompt's simulator cannot compile Metal shaders.
            return
        self._effect = content.layer_effect(
            library, 'rippleWater', amplitude, max_offset=amplitude, progress=self._progress,
        )

    @staticmethod
    def _clamp(progress: float) -> float:
        return min(1.0, max(0.0, progress))

    def body(self) -> View:
        return self._effect if self._effect is not None else self._content

    @property
    def available(self) -> bool:
        """Whether the Metal effect is active; otherwise the view is unchanged."""
        return self._effect is not None

    @property
    def progress(self) -> float:
        """Ripple position: 0 is before it starts and 1 is after it has settled."""
        return self._progress

    @progress.setter
    def progress(self, value: float) -> None:
        value = self._clamp(value)
        if value == 0.0 and self._progress > 0.0:
            # 0 looks the same as 1: going on to the next cycle keeps it a step
            # forward, which an animation right after can start from.
            self._cycle += 1
        self._progress = value
        if self._effect is not None:
            self._effect.progress = self._cycle + self._progress

    def ripple(self, at: Vector2 | tuple[float, float] | None = None, duration: float = 1.8) -> None:
        """Animate a new ripple from `at`, in points from the top left; None is the centre."""
        def finish() -> None:
            self.progress = 1.0

        if self._effect is not None:
            self._effect.origin = at if at is None or isinstance(at, Vector2) else Vector2(*at)
        self.progress = 0.0
        animate(finish, duration=duration)

    def reset(self) -> None:
        """Remove the ripple immediately."""
        self.progress = 0.0
