# Python + Robot Framework Automation Framework

## Overview

This project aims to build a modular, reusable automation framework for UI and API testing using Python and Robot Framework. It separates configuration, test data, reusable keywords (resource files), Python libraries and test suites so that each layer can be maintained and extended independently.

## Technology Stack

- Python 3.12
- Robot Framework
- Playwright Browser Library (`robotframework-browser`)
- RequestsLibrary (`robotframework-requests`)
- PyYAML
- Faker
- Allure (`allure-robotframework`)
- Robocop
- Docker
- GitHub Actions

## Project Structure

```text
.
├── .github/workflows/
│   └── test-pipeline.yml
├── config/
│   ├── dev.yaml
│   ├── qa.yaml
│   └── staging.yaml
├── data/
│   └── users.yaml
├── docker/
│   ├── Dockerfile
│   └── docker-compose.yml
├── libraries/
│   ├── __init__.py
│   ├── config_loader.py
│   └── data_factory.py
├── resources/
│   ├── api/
│   │   ├── api_common.resource
│   │   ├── auth_api.resource
│   │   └── users_api.resource
│   ├── common/
│   │   ├── browser.resource
│   │   └── variables.resource
│   └── pages/
│       ├── base_page.resource
│       ├── login_page.resource
│       └── products_page.resource
├── tests/
│   ├── api/
│   │   ├── __init__.robot
│   │   └── users/users.robot
│   └── ui/
│       ├── __init__.robot
│       └── login/login.robot
├── .env.example
├── .gitignore
├── pyproject.toml
├── requirements.txt
└── robot.toml
```

## Target Applications

- **UI testing:** [SauceDemo](https://www.saucedemo.com)
- **API testing:** [JSONPlaceholder](https://jsonplaceholder.typicode.com)

## Environment Configuration

Environment-specific, non-secret settings live in `config/dev.yaml`, `config/qa.yaml` and `config/staging.yaml`. Each file defines `environment`, `ui_base_url`, `api_base_url`, `browser` and `headless`.

- The `ENV` environment variable selects the file (`dev`, `qa` or `staging`; default `qa`).
- Any value can be overridden with the environment variables `UI_BASE_URL`, `API_BASE_URL`, `BROWSER` and `HEADLESS`.
- Secrets must not be stored in the YAML files. [`.env.example`](.env.example) lists the variables as placeholders; `.env` files are not loaded automatically, so set them in your shell or CI environment.

Loader details are documented in [`libraries/config_loader.py`](libraries/config_loader.py). To inspect the resolved configuration:

```powershell
python libraries/config_loader.py --show
```

## Setup

Prerequisite: Python 3.12.

Create and activate a virtual environment:

```powershell
py -3.12 -m venv .venv
```

```powershell
.\.venv\Scripts\Activate.ps1
```

On Linux/macOS: `python3.12 -m venv .venv && source .venv/bin/activate`.

Install dependencies:

```powershell
pip install -r requirements.txt
```

Initialize the Browser library (downloads the Playwright browsers):

```powershell
rfbrowser init
```

## Running Tests with Docker

The Docker setup ([`docker/Dockerfile`](docker/Dockerfile), [`docker/docker-compose.yml`](docker/docker-compose.yml)) runs the suites in a container with Python 3.12, Robot Framework and Chromium, as a non-root user.

**Prerequisites:** Docker Desktop, or Docker Engine with Docker Compose. Run all commands from the project root.

Build the image:

```powershell
docker compose -f docker/docker-compose.yml --profile "*" build
```

Run the tests:

```powershell
# API tests
docker compose -f docker/docker-compose.yml run --rm api

# UI tests
docker compose -f docker/docker-compose.yml run --rm ui

# All tests
docker compose -f docker/docker-compose.yml run --rm all
```

The container exits with Robot Framework's exit code, so a failing test makes `docker compose run` exit non-zero.

### Environment configuration

QA is the default environment. `ENV` accepts `dev`, `qa` or `staging`; any other value is rejected with an error. `UI_BASE_URL` and `API_BASE_URL` override the values from the selected YAML file. They are passed from your shell into the container, and blank values are ignored by the configuration loader.

```powershell
$env:ENV = "staging"
$env:UI_BASE_URL = "https://www.saucedemo.com"
docker compose -f docker/docker-compose.yml run --rm ui
```

On Linux/macOS:

```bash
ENV=staging UI_BASE_URL=https://www.saucedemo.com docker compose -f docker/docker-compose.yml run --rm ui
```

### Results and Allure report

- Robot Framework output (`output.xml`, `log.html`, `report.html`) is written to `results/ui`, `results/api` or `results/all`, depending on the service.
- Allure result files are written to `allure-results/`. Each run clears this folder first, so it only contains results from the latest run.

Both folders are bind-mounted from the project root. Generate and open the HTML report on the host (requires Node.js):

```powershell
npx --yes allure@3.33.0 generate allure-results --clean -o allure-report
```

```powershell
npx --yes allure@3.33.0 open allure-report
```

### Linux host note

On Linux, create the output directories before the first run:

```bash
mkdir -p results allure-results
```

If they do not exist, Docker creates them owned by root, and the non-root `robot` user inside the container cannot write to them.

## GitHub Actions CI/CD

The workflow [`.github/workflows/test-pipeline.yml`](.github/workflows/test-pipeline.yml) runs on every push to `main` and on every pull request targeting `main`. It runs directly on an `ubuntu-24.04` GitHub-hosted runner (it does not use Docker) and, in order:

1. Sets up Python 3.12 and installs `requirements.txt`.
2. Runs Robocop (`robocop check .`).
3. Installs Chromium for the Browser library (`rfbrowser init chromium --with-deps`).
4. Runs the API tests, then the UI tests. The UI tests still run if the API tests fail, but neither suite runs if a setup, Robocop or browser step failed. Any failing suite fails the workflow.

No secrets or repository variables are required; the tests use the public SauceDemo and JSONPlaceholder sites.

### Artifacts

The workflow attempts to upload both artifacts after each run, including failed runs (but not cancelled ones). Artifacts are available when the corresponding result files have been generated. They are retained for 14 days.

- `robot-test-results`: the contents of `results/` (`output.xml`, `log.html` and `report.html` for each suite).
- `allure-results`: the raw Allure result files.

To download them, open the repository's **Actions** tab, select the workflow run, and use the **Artifacts** section at the bottom of the run summary page.

To view the Allure report locally, extract the downloaded `allure-results` artifact into an `allure-results` folder in the project root, then generate and open the report (requires Node.js):

```powershell
npx --yes allure@3.33.0 generate allure-results --clean -o allure-report
```

```powershell
npx --yes allure@3.33.0 open allure-report
```

## Project Status

**Implementation is in progress.** The environment configuration management, the UI and API test suites, Allure reporting and Docker support are implemented and validated. The Docker image builds successfully, the UI, API and combined suites have been run in containers, and Allure reports can be generated from the Docker results. The GitHub Actions CI/CD workflow is implemented, but its first run on GitHub is still pending verification, so it has not yet been confirmed to pass.
