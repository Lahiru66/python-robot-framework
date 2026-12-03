# Robot Framework UI + API test runner (Python 3.12, Browser Library, Chromium).
# Build from the project root:  docker compose -f docker/docker-compose.yml build
FROM python:3.12-slim-bookworm

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONIOENCODING=utf-8 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright

WORKDIR /app

# Browser Library (via BrowserBatteries) runs Playwright with its own bundled Node.js binary,
# which needs libatomic.so.1. The slim Debian image does not include it.
# Package lists are removed in the same layer to keep the image small.
RUN apt-get update \
    && apt-get install -y --no-install-recommends libatomic1 \
    && rm -rf /var/lib/apt/lists/*

# "rfbrowser init" needs Node.js 20+ and npm on the PATH (Playwright 1.65 requires Node 20+).
# Debian Bookworm only packages Node 18, so copy Node 22 from the official Node image.
COPY --from=node:22-bookworm-slim /usr/local/ /usr/local/
RUN node --version && npm --version

# Python dependencies next, so this layer is cached until requirements.txt changes.
COPY requirements.txt .
RUN pip install -r requirements.txt \
    && rfbrowser init chromium --with-deps \
    && chmod -R a+rX /opt/ms-playwright

# Only what the tests need. Results and reports are mounted at run time, never baked in.
COPY config/ config/
COPY data/ data/
COPY libraries/ libraries/
COPY resources/ resources/
COPY tests/ tests/

RUN useradd --create-home --uid 1000 robot \
    && mkdir -p results allure-results \
    && chown -R robot:robot /app
USER robot

# Default command: run all tests. docker compose overrides this for each service.
CMD ["robot", "--listener", "allure_robotframework:allure-results", "--outputdir", "results/all", "tests"]
