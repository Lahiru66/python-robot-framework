"""Configuration loader for the Robot Framework test project.

Loads ``config/<ENV>.yaml`` and lets environment variables override values.

Selection
    ``ENV`` environment variable: dev | qa | staging (default: qa, case-insensitive).

Overrides (environment variable -> config key)
    UI_BASE_URL  -> ui_base_url
    API_BASE_URL -> api_base_url
    BROWSER      -> browser
    HEADLESS     -> headless   (true/false, 1/0, yes/no, on/off)

Robot Framework integration
    This module doubles as a Robot *variable file*: ``get_variables()`` returns
    ``ENVIRONMENT``, ``BASE_URL``, ``API_BASE_URL``, ``BROWSER`` and ``HEADLESS``.
    ``resources/common/variables.resource`` imports it with ``Variables``.

Python-level check (no extra dependencies)
    python libraries/config_loader.py --self-check
    python libraries/config_loader.py --show
"""

from __future__ import annotations

import os
import sys
from pathlib import Path
from typing import Any, Mapping

import yaml

PROJECT_ROOT = Path(__file__).resolve().parents[1]
CONFIG_DIR = PROJECT_ROOT / "config"

SUPPORTED_ENVIRONMENTS = ("dev", "qa", "staging")
DEFAULT_ENVIRONMENT = "qa"
SUPPORTED_BROWSERS = ("chromium", "firefox", "webkit")

# Required keys in each YAML file.
REQUIRED_KEYS = ("environment", "ui_base_url", "api_base_url", "browser", "headless")

# Environment variable -> config key.
OVERRIDES = {
    "UI_BASE_URL": "ui_base_url",
    "API_BASE_URL": "api_base_url",
    "BROWSER": "browser",
    "HEADLESS": "headless",
}

_TRUE_VALUES = {"true", "1", "yes", "y", "on"}
_FALSE_VALUES = {"false", "0", "no", "n", "off"}


class ConfigError(Exception):
    """Raised for any configuration problem, with a message that says how to fix it."""


def parse_bool(value: Any, source: str = "value") -> bool:
    """Convert a bool or a string such as 'true'/'False'/'1'/'no' to a real bool."""
    if isinstance(value, bool):
        return value
    text = str(value).strip().lower()
    if text in _TRUE_VALUES:
        return True
    if text in _FALSE_VALUES:
        return False
    raise ConfigError(
        f"Invalid boolean for {source}: {value!r}. "
        f"Use one of: {', '.join(sorted(_TRUE_VALUES | _FALSE_VALUES))}."
    )


def resolve_environment(env: Mapping[str, str] | None = None) -> str:
    """Return the normalized, validated environment name (default: qa)."""
    env = os.environ if env is None else env
    name = (env.get("ENV") or "").strip().lower() or DEFAULT_ENVIRONMENT
    if name not in SUPPORTED_ENVIRONMENTS:
        raise ConfigError(
            f"Unsupported ENV {name!r}. Supported environments: "
            f"{', '.join(SUPPORTED_ENVIRONMENTS)}."
        )
    return name


def _read_yaml(path: Path) -> dict:
    if not path.is_file():
        raise ConfigError(f"Configuration file not found: {path}")
    try:
        with path.open("r", encoding="utf-8") as handle:
            data = yaml.safe_load(handle)
    except yaml.YAMLError as exc:
        raise ConfigError(f"Invalid YAML in {path}: {exc}") from exc
    if not isinstance(data, dict):
        raise ConfigError(f"{path} must contain a YAML mapping of keys to values.")
    return data


def load_config(env: Mapping[str, str] | None = None, config_dir: Path | None = None) -> dict:
    """Load and validate the configuration for the selected environment.

    Args:
        env: Mapping to read ENV and overrides from (default: ``os.environ``).
        config_dir: Directory holding ``<env>.yaml`` (default: ``<project>/config``).

    Returns:
        dict with keys: environment, ui_base_url, api_base_url, browser, headless.
    """
    env = os.environ if env is None else env
    config_dir = CONFIG_DIR if config_dir is None else Path(config_dir)

    name = resolve_environment(env)
    path = config_dir / f"{name}.yaml"
    config = _read_yaml(path)

    missing = [key for key in REQUIRED_KEYS if config.get(key) in (None, "")]
    if missing:
        raise ConfigError(f"Missing required value(s) in {path}: {', '.join(missing)}.")

    if str(config["environment"]).strip().lower() != name:
        raise ConfigError(
            f"{path} declares environment {config['environment']!r} but was loaded for {name!r}."
        )

    # Environment variables win over YAML; blank values are ignored.
    for var, key in OVERRIDES.items():
        value = env.get(var)
        if value is not None and value.strip() != "":
            config[key] = value.strip()

    config["environment"] = name
    config["headless"] = parse_bool(config["headless"], "headless (HEADLESS or YAML)")
    config["browser"] = str(config["browser"]).strip().lower()
    if config["browser"] not in SUPPORTED_BROWSERS:
        raise ConfigError(
            f"Unsupported browser {config['browser']!r}. "
            f"Supported browsers: {', '.join(SUPPORTED_BROWSERS)}."
        )
    for key in ("ui_base_url", "api_base_url"):
        config[key] = str(config[key]).strip().rstrip("/")
        if not config[key].lower().startswith(("http://", "https://")):
            raise ConfigError(f"{key} must start with http:// or https://, got {config[key]!r}.")

    return {key: config[key] for key in REQUIRED_KEYS}


def get_variables() -> dict:
    """Robot Framework variable-file entry point.

    Robot calls this when the module is imported with ``Variables``; the returned
    names become ``${ENVIRONMENT}``, ``${BASE_URL}``, etc.
    """
    config = load_config()
    return {
        "ENVIRONMENT": config["environment"],
        "BASE_URL": config["ui_base_url"],
        "API_BASE_URL": config["api_base_url"],
        "BROWSER": config["browser"],
        "HEADLESS": config["headless"],
    }


def self_check() -> None:
    """Verify defaults, overrides and boolean conversion. Raises AssertionError on failure."""
    # 1. QA is the default when ENV is not set.
    config = load_config(env={})
    assert config["environment"] == "qa", f"expected default 'qa', got {config['environment']!r}"

    # ENV is normalized to lowercase and each supported environment loads.
    for name in SUPPORTED_ENVIRONMENTS:
        assert load_config(env={"ENV": f"  {name.upper()} "})["environment"] == name

    # 2. Environment variables override YAML values.
    overridden = load_config(
        env={
            "ENV": "dev",
            "UI_BASE_URL": "https://ui.example.test/",
            "API_BASE_URL": "https://api.example.test",
            "BROWSER": "Firefox",
        }
    )
    assert overridden["environment"] == "dev"
    assert overridden["ui_base_url"] == "https://ui.example.test"
    assert overridden["api_base_url"] == "https://api.example.test"
    assert overridden["browser"] == "firefox"

    # 3. HEADLESS strings become real booleans (and YAML default is a bool).
    assert load_config(env={})["headless"] is True
    for text in ("false", "False", "0", "no", "off"):
        assert load_config(env={"HEADLESS": text})["headless"] is False, text
    for text in ("true", "TRUE", "1", "yes", "on"):
        assert load_config(env={"HEADLESS": text})["headless"] is True, text

    # Error handling.
    for bad_env, bad_value in (({"ENV": "prod"}, "ENV"), ({"HEADLESS": "maybe"}, "HEADLESS")):
        try:
            load_config(env=bad_env)
        except ConfigError:
            pass
        else:
            raise AssertionError(f"expected ConfigError for invalid {bad_value}")

    print("config_loader self-check: OK")


if __name__ == "__main__":
    try:
        if "--self-check" in sys.argv:
            self_check()
        else:
            for key, value in load_config().items():
                print(f"{key}={value}")
    except (ConfigError, AssertionError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        sys.exit(1)
