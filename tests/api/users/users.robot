*** Settings ***
Documentation     JSONPlaceholder /users endpoint tests.
...
...               The session is created in tests/api/__init__.robot. JSONPlaceholder only
...               simulates POST, PUT and DELETE, so these tests assert on the responses
...               and never expect changes to persist.
Library           Collections
Library           String
Library           ../../../libraries/data_factory.py
Resource          ../../../resources/api/users_api.resource
Test Tags         regression


*** Variables ***
${EXISTING_USER_ID}         1
${NON_EXISTENT_USER_ID}     9999
@{USER_FIELDS}              id    name    username    email    address    phone    website    company
@{ADDRESS_FIELDS}           street    suite    city    zipcode    geo


*** Test Cases ***
Get All Users Returns User List
    [Documentation]    GET /users returns 200 and a list of complete user objects.
    [Tags]    smoke
    ${response}    Get All Users
    Status Should Be    200    ${response}
    VAR    ${users}    ${response.json()}
    Should Be True    isinstance($users, list)
    Length Should Be    ${users}    10
    FOR    ${user}    IN    @{users}
        Verify User Has Expected Fields    ${user}
    END

Get User By Id Returns Matching User
    [Documentation]    GET /users/1 returns 200 and the user with id 1.
    [Tags]    smoke
    ${response}    Get User By Id    ${EXISTING_USER_ID}
    Status Should Be    200    ${response}
    VAR    ${user}    ${response.json()}
    Verify User Has Expected Fields    ${user}
    Should Be Equal As Integers    ${user}[id]    ${EXISTING_USER_ID}
    Should Not Be Empty    ${user}[name]
    Should Not Be Empty    ${user}[username]
    Should Contain    ${user}[email]    @
    Dictionary Should Contain Key    ${user}[address]    city

Get Non Existent User Returns 404
    [Documentation]    GET for an unknown id returns 404 and an empty JSON object.
    ${response}    Get User By Id    ${NON_EXISTENT_USER_ID}    expected_status=404
    Status Should Be    404    ${response}
    VAR    ${body}    ${response.json()}
    Should Be True    isinstance($body, dict)
    Should Be Empty    ${body}

Create User Returns Created User With Id
    [Documentation]    POST /users returns 201, echoes the submitted data and adds an id.
    ${payload}    Build User Payload
    ${response}    Create User    ${payload}
    Status Should Be    201    ${response}
    VAR    ${created}    ${response.json()}
    Should Be Equal    ${created}[name]    ${payload}[name]
    Should Be Equal    ${created}[username]    ${payload}[username]
    Should Be Equal    ${created}[email]    ${payload}[email]
    Dictionary Should Contain Key    ${created}    id
    Should Be True    ${created}[id] > 0

Update User Returns Updated Data
    [Documentation]    PUT /users/1 returns 200 and the submitted values for that user id.
    ${payload}    Build User Payload
    ${response}    Update User    ${EXISTING_USER_ID}    ${payload}
    Status Should Be    200    ${response}
    VAR    ${updated}    ${response.json()}
    Should Be Equal As Integers    ${updated}[id]    ${EXISTING_USER_ID}
    Should Be Equal    ${updated}[name]    ${payload}[name]
    Should Be Equal    ${updated}[username]    ${payload}[username]
    Should Be Equal    ${updated}[email]    ${payload}[email]

Delete User Returns 200
    [Documentation]    DELETE /users/1 returns 200.
    ${response}    Delete User    ${EXISTING_USER_ID}
    Status Should Be    200    ${response}


*** Keywords ***
Build User Payload
    [Documentation]    Returns a user payload (name, username, email) built from generated data.
    ${user}    Generate User
    ${username}    Convert To Lower Case    ${user}[first_name]${user}[last_name]
    ${username}    Replace String Using Regexp    ${username}    [^a-z0-9]    ${EMPTY}
    VAR    &{payload}    name=${user}[full_name]    username=${username}    email=${user}[email]
    RETURN    ${payload}

Verify User Has Expected Fields
    [Documentation]    Fails unless ${user} has every top-level field and a complete address.
    [Arguments]    ${user}
    FOR    ${field}    IN    @{USER_FIELDS}
        Dictionary Should Contain Key    ${user}    ${field}
    END
    FOR    ${field}    IN    @{ADDRESS_FIELDS}
        Dictionary Should Contain Key    ${user}[address]    ${field}
    END
