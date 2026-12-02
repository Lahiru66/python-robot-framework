*** Settings ***
Documentation     SauceDemo login page: locators and user actions.
Resource          base_page.resource


*** Variables ***
${LOGIN_USERNAME_INPUT}    css=[data-test="username"]
${LOGIN_PASSWORD_INPUT}    css=[data-test="password"]
${LOGIN_BUTTON}            css=[data-test="login-button"]
${LOGIN_ERROR_MESSAGE}     css=[data-test="error"]


*** Keywords ***
Enter Username
    [Documentation]    Types ${username} into the username field.
    [Arguments]    ${username}
    Enter Text    ${LOGIN_USERNAME_INPUT}    ${username}

Enter Password
    [Documentation]    Types ${password} into the password field.
    ...                The value is not written to the log.
    [Arguments]    ${password}
    Wait Until Element Is Visible    ${LOGIN_PASSWORD_INPUT}
    Fill Secret    ${LOGIN_PASSWORD_INPUT}    $password

Click Login
    [Documentation]    Clicks the Login button.
    Click Element    ${LOGIN_BUTTON}

Login With Credentials
    [Documentation]    Enters ${username} and ${password}, then clicks Login.
    [Arguments]    ${username}    ${password}
    Enter Username    ${username}
    Enter Password    ${password}
    Click Login

Verify Login Error
    [Documentation]    Verifies the login error is shown and contains ${expected_message}.
    [Arguments]    ${expected_message}
    Verify Element Is Visible    ${LOGIN_ERROR_MESSAGE}
    ${actual}=    Get Element Text    ${LOGIN_ERROR_MESSAGE}
    Should Contain    ${actual}    ${expected_message}
