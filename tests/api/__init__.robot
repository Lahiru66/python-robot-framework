*** Settings ***
Documentation     API suite lifecycle.
...
...               Creates the API session (${API_SESSION}, base URL ${API_BASE_URL}) once before
...               the API tests and closes it afterwards, also when tests fail.
...               No browser is started for API tests.
...
...               Robot Framework does not share an __init__ file's keywords or imported
...               variables with child suites, so every API test file imports
...               users_api.resource (or another endpoint resource) itself.
Resource          ../../resources/api/api_common.resource
Suite Setup       Create API Session
Suite Teardown    Close API Session
Test Tags         api
