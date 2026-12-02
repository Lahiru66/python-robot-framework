*** Settings ***
Documentation     Generic page interactions shared by all page resources.
...
...               Contains no application-specific locators. Page resources import this
...               file and pass their own locators to these keywords.
Library           Browser


*** Variables ***
${DEFAULT_TIMEOUT}    10s


*** Keywords ***
Wait Until Element Is Visible
    [Documentation]    Waits until the element identified by ${locator} is visible.
    [Arguments]    ${locator}    ${timeout}=${DEFAULT_TIMEOUT}
    Wait For Elements State    ${locator}    visible    timeout=${timeout}

Click Element
    [Documentation]    Waits for the element to be visible and clicks it.
    [Arguments]    ${locator}
    Wait Until Element Is Visible    ${locator}
    Click    ${locator}

Enter Text
    [Documentation]    Waits for the input to be visible, then replaces its content with ${text}.
    [Arguments]    ${locator}    ${text}
    Wait Until Element Is Visible    ${locator}
    Fill Text    ${locator}    ${text}

Get Element Text
    [Documentation]    Returns the text of the element once it is visible.
    [Arguments]    ${locator}
    Wait Until Element Is Visible    ${locator}
    ${text}=    Get Text    ${locator}
    RETURN    ${text}

Verify Element Is Visible
    [Documentation]    Fails if the element is not visible within the timeout.
    [Arguments]    ${locator}    ${timeout}=${DEFAULT_TIMEOUT}
    Wait Until Element Is Visible    ${locator}    ${timeout}
