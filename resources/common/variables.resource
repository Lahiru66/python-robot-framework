*** Settings ***
Documentation     Exposes the active environment configuration to Robot Framework.
...
...               Values come from libraries/config_loader.py (config/<ENV>.yaml plus
...               environment variable overrides). Select the environment with the ENV
...               environment variable (dev, qa or staging; default qa).
...
...               Variables: ${ENVIRONMENT}, ${BASE_URL}, ${API_BASE_URL}, ${BROWSER}, ${HEADLESS}
...               ${HEADLESS} is a real boolean.
Variables         ${CURDIR}/../../libraries/config_loader.py
