"""Local development entrypoint: `uv run python -m main`.

Production runs uvicorn against `matcha.main:app` directly (see Dockerfile),
so this module only exists to make `make run` convenient.
"""

import uvicorn

from matcha.settings import get_settings


def main() -> None:
    settings = get_settings()
    uvicorn.run(
        "matcha.main:app",
        host="0.0.0.0",  # noqa: S104
        port=settings.port,
        reload=not settings.is_production,
    )


if __name__ == "__main__":
    main()
