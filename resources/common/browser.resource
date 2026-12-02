*** Settings ***
Documentation     Browser lifecycle management (start and stop only).
...
...               Keywords: Open Application, Close Application.
...               Page-specific actions belong in resources/pages/*.resource.
...
...               The browser, headless mode and start URL come from variables.resource
...               (${BROWSER}, ${HEADLESS}, ${BASE_URL}), which are loaded from
...               config/<ENV>.yaml plus environment variable overrides.
Library           Browser
Resource          variables.resource


*** Keywords ***
Open Application
    [Documentation]    Launches ${BROWSER} (headless when ${HEADLESS} is true),
    ...                creates a new browser context and opens ${BASE_URL} in a new page.
    New Browser    browser=${BROWSER}    headless=${HEADLESS}
    New Context
    New Page    ${BASE_URL}

Close Application
    [Documentation]    Closes all browsers together with their contexts and pages.
    ...                Safe to call when no browser is open.
    Close Browser    ALL
