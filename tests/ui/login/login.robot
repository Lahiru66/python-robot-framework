*** Settings ***
Documentation     SauceDemo login scenarios.
...
...               Each test starts on the login page in a fresh browser context
...               (see tests/ui/__init__.robot). Locators live in login_page.resource.
Test Tags         regression
Resource          ../../../resources/pages/login_page.resource
Resource          ../../../resources/pages/products_page.resource


*** Variables ***
# Public SauceDemo demo credentials.
${VALID_USERNAME}                 standard_user
${VALID_PASSWORD}                 secret_sauce
${INVALID_USERNAME}               invalid_user
${INVALID_PASSWORD}               invalid_password
${ERROR_CREDENTIALS_MISMATCH}     Username and password do not match any user in this service
${ERROR_USERNAME_REQUIRED}        Username is required
${ERROR_PASSWORD_REQUIRED}        Password is required


*** Test Cases ***
Valid Login Opens Products Page
    [Documentation]    A valid user can log in and reaches the products page.
    [Tags]    smoke
    Login With Credentials    ${VALID_USERNAME}    ${VALID_PASSWORD}
    Verify Products Page Is Loaded

Login With Invalid Username Shows Error
    [Documentation]    An unknown username with a valid password is rejected.
    Login With Credentials    ${INVALID_USERNAME}    ${VALID_PASSWORD}
    Verify Login Error    ${ERROR_CREDENTIALS_MISMATCH}

Login With Invalid Password Shows Error
    [Documentation]    A valid username with a wrong password is rejected.
    Login With Credentials    ${VALID_USERNAME}    ${INVALID_PASSWORD}
    Verify Login Error    ${ERROR_CREDENTIALS_MISMATCH}

Login With Empty Username Shows Required Error
    [Documentation]    Submitting only a password shows the username-required message.
    [Tags]    smoke
    Enter Password    ${VALID_PASSWORD}
    Click Login
    Verify Login Error    ${ERROR_USERNAME_REQUIRED}

Login With Empty Password Shows Required Error
    [Documentation]    Submitting only a username shows the password-required message.
    Enter Username    ${VALID_USERNAME}
    Click Login
    Verify Login Error    ${ERROR_PASSWORD_REQUIRED}
