from pathlib import Path

from views import Effect, ShaderLibrary, View, animate


class Wind(View):
    """Apply the Metal wind dissolve to a view without changing its layout.

    Give the content transparent space above and to its right if you want
    particles to travel beyond the content's original bounds.
    """

    def __init__(self, content: View, *, progress: float = 0.0) -> None:
        super().__init__()
        self._content = content
        self._progress = self._clamp(progress)
        self._effect: Effect | None = None
        try:
            library = ShaderLibrary(path=str(Path(__file__).with_name('wind.metal')))
        except RuntimeError:
            # PyPrompt's simulator cannot compile Metal shaders.
            return
        self._effect = content.layer_effect(
            library, 'windDisintegrate', max_offset=190, progress=self._progress,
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
        """Dissolve position: 0 is intact and 1 is fully transparent on Metal."""
        return self._progress

    @progress.setter
    def progress(self, value: float) -> None:
        self._progress = self._clamp(value)
        if self._effect is not None:
            self._effect.progress = self._progress

    def disintegrate(self, duration: float = 3.2) -> None:
        """Animate from the current progress to fully dispersed."""
        def finish() -> None:
            self.progress = 1.0

        animate(finish, duration=duration)

    def reset(self) -> None:
        """Restore the original view immediately."""
        self.progress = 0.0
