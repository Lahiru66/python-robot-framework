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

## Project Status

**Implementation is in progress.** The environment configuration management is in place. UI and API test suites, Docker support, Allure reporting and the GitHub Actions pipeline are present as initial files but are not yet complete or verified; this README will be updated as each part is implemented.
