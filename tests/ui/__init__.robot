*** Settings ***
Documentation     UI suite lifecycle.
...
...               The browser is launched once per suite run (using ${BROWSER} and ${HEADLESS}).
...               Every test gets its own isolated browser context and page opened at
...               ${BASE_URL}, closed again in Test Teardown, so cookies, login sessions and
...               cart state never leak between tests.
...
...               Open Application from browser.resource is not used here because it also
...               creates a context and page, which would leave an unused context open for
...               the whole suite. Close Application is used for the final cleanup.
...
...               Robot Framework does not share keywords or imported variables from an
...               __init__ file with child suites. Test Setup and Teardown therefore call
...               Browser library keywords directly (every UI test file gets that library
...               through its page resources), and Start Browser publishes ${BASE_URL}.
Resource          ../../resources/common/browser.resource
Suite Setup       Start Browser
Suite Teardown    Close Application
Test Setup        Run Keywords    New Context    AND    New Page    ${BASE_URL}
Test Teardown     Run Keyword And Warn On Failure    Close Context
Test Tags         ui


*** Keywords ***
Start Browser
    [Documentation]    Launches the configured browser once for the whole suite and makes
    ...                ${BASE_URL} available to the child suites' Test Setup.
    New Browser    browser=${BROWSER}    headless=${HEADLESS}
    VAR    ${BASE_URL}    ${BASE_URL}    scope=SUITES    # robocop: off=VAR05
