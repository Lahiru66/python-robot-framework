*** Settings ***
Documentation     Reusable helper for building authentication headers.
...
...               This is a helper for future authenticated API integrations. It is NOT an
...               authentication test: JSONPlaceholder, the current demo API, has no
...               authentication endpoints. It is independent of any specific API.
...
...               Pass the result as ${extra_headers} to Create API Session
...               (api_common.resource). Read the token from an environment variable or a
...               secret store; never hardcode it. Note that Robot Framework logs keyword
...               arguments, so use a masked or secret-typed value when logging matters.
Library           String


*** Keywords ***
Build Bearer Authorization Headers
    [Documentation]    Returns a dictionary with one entry: Authorization=Bearer <token>.
    ...                Fails if ${token} is empty or contains only whitespace. The error
    ...                message does not include the token.
    [Arguments]    ${token}
    ${stripped}    Strip String    ${token}
    Should Not Be Empty    ${stripped}    msg=Bearer token must not be empty or whitespace only.
    VAR    &{headers}    Authorization=Bearer ${stripped}
    RETURN    ${headers}
