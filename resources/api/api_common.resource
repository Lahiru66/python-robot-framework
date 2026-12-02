*** Settings ***
Documentation     Shared API session management (create and close only).
...
...               Keywords: Create API Session, Close API Session.
...               Endpoint-specific requests belong in the other resources/api/*.resource
...               files, which use the session alias ${API_SESSION}.
...
...               The base URL comes from variables.resource (${API_BASE_URL}), which is
...               loaded from config/<ENV>.yaml plus environment variable overrides.
Library           RequestsLibrary
Resource          ../common/variables.resource


*** Variables ***
${API_SESSION}      api
${API_TIMEOUT}      15


*** Keywords ***
Create API Session
    [Documentation]    Creates the session ${API_SESSION} for ${API_BASE_URL} with JSON
    ...                Content-Type and Accept headers. Any existing session with the same
    ...                alias is replaced. Fails if ${API_BASE_URL} is empty.
    [Arguments]    ${extra_headers}=${NONE}
    Should Not Be Empty    ${API_BASE_URL}
    ...    msg=API_BASE_URL is empty. Check config/<ENV>.yaml or the API_BASE_URL variable.
    VAR    &{headers}    Content-Type=application/json    Accept=application/json
    IF    $extra_headers is not None
        Set To Dictionary    ${headers}    &{extra_headers}
    END
    Create Session    ${API_SESSION}    ${API_BASE_URL}
    ...    headers=${headers}    timeout=${API_TIMEOUT}    verify=${TRUE}
    RETURN    ${API_SESSION}

Close API Session
    [Documentation]    Closes all API sessions. Safe to call when no session exists.
    Delete All Sessions
