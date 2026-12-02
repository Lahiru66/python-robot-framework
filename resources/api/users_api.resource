*** Settings ***
Documentation     Requests for the /users endpoint (JSONPlaceholder).
...
...               Each keyword returns the response object so test suites can make their
...               own assertions. A response whose status differs from ${expected_status}
...               fails the keyword; pass a different ${expected_status} (for example 404
...               or any) to test error responses.
...
...               Requires an active session: call Create API Session first.
...               JSONPlaceholder only simulates POST, PUT and DELETE: changes are not
...               persisted, so later GET requests will not reflect them.
Resource          api_common.resource


*** Variables ***
${USERS_ENDPOINT}    /users


*** Keywords ***
Get All Users
    [Documentation]    GET /users. Returns the response.
    [Arguments]    ${expected_status}=200
    ${response}=    GET On Session    ${API_SESSION}    ${USERS_ENDPOINT}
    ...    expected_status=${expected_status}
    RETURN    ${response}

Get User By Id
    [Documentation]    GET /users/${user_id}. Returns the response.
    [Arguments]    ${user_id}    ${expected_status}=200
    ${response}=    GET On Session    ${API_SESSION}    ${USERS_ENDPOINT}/${user_id}
    ...    expected_status=${expected_status}
    RETURN    ${response}

Create User
    [Documentation]    POST /users with ${payload} (a dictionary) as JSON. Returns the response.
    [Arguments]    ${payload}    ${expected_status}=201
    ${response}=    POST On Session    ${API_SESSION}    ${USERS_ENDPOINT}
    ...    json=${payload}    expected_status=${expected_status}
    RETURN    ${response}

Update User
    [Documentation]    PUT /users/${user_id} with ${payload} (a dictionary) as JSON. Returns the response.
    [Arguments]    ${user_id}    ${payload}    ${expected_status}=200
    ${response}=    PUT On Session    ${API_SESSION}    ${USERS_ENDPOINT}/${user_id}
    ...    json=${payload}    expected_status=${expected_status}
    RETURN    ${response}

Delete User
    [Documentation]    DELETE /users/${user_id}. Returns the response.
    [Arguments]    ${user_id}    ${expected_status}=200
    ${response}=    DELETE On Session    ${API_SESSION}    ${USERS_ENDPOINT}/${user_id}
    ...    expected_status=${expected_status}
    RETURN    ${response}
