*** Settings ***
Documentation     SauceDemo products page: locators and user actions.
...
...               Products are located by their displayed name, not by position.
...               The cart link and item buttons use the same markup on the cart page,
...               so Remove Product From Cart and Verify Cart Item Count also work there.
Library           String
Resource          base_page.resource


*** Variables ***
${PRODUCTS_TITLE}         css=[data-test="title"]
${CART_LINK}              css=[data-test="shopping-cart-link"]
${CART_BADGE}             css=[data-test="shopping-cart-badge"]
${PRODUCT_ITEM}           xpath=//*[@data-test="inventory-item"]
# PRODUCT_NAME is replaced with the displayed product name by Get Product Locator.
${PRODUCT_NAME_FILTER}    [.//*[@data-test="inventory-item-name" and .="PRODUCT_NAME"]]
${ADD_TO_CART_BUTTON}     //button[starts-with(@data-test, "add-to-cart")]
${REMOVE_BUTTON}          //button[starts-with(@data-test, "remove")]


*** Keywords ***
Verify Products Page Is Loaded
    [Documentation]    Verifies the "Products" page title is visible.
    Verify Element Is Visible    ${PRODUCTS_TITLE}
    ${title}=    Get Element Text    ${PRODUCTS_TITLE}
    Should Be Equal    ${title}    Products

Add Product To Cart
    [Documentation]    Clicks "Add to cart" for the product with the displayed name ${product_name}.
    [Arguments]    ${product_name}
    ${item}=    Get Product Locator    ${product_name}
    Click Element    ${item}${ADD_TO_CART_BUTTON}

Remove Product From Cart
    [Documentation]    Clicks "Remove" for the product with the displayed name ${product_name}.
    [Arguments]    ${product_name}
    ${item}=    Get Product Locator    ${product_name}
    Click Element    ${item}${REMOVE_BUTTON}

Open Shopping Cart
    [Documentation]    Clicks the shopping cart icon.
    Click Element    ${CART_LINK}

Verify Cart Item Count
    [Documentation]    Verifies the cart badge shows ${expected_count} items.
    ...                The badge is absent when the cart is empty, so 0 checks for no badge.
    [Arguments]    ${expected_count}
    Verify Element Is Visible    ${CART_LINK}
    IF    ${expected_count} == 0
        Get Element Count    ${CART_BADGE}    ==    0
    ELSE
        ${count}=    Get Element Text    ${CART_BADGE}
        Should Be Equal As Integers    ${count}    ${expected_count}
    END

Get Product Locator
    [Documentation]    Returns the locator of the product container with the displayed name ${product_name}.
    [Arguments]    ${product_name}
    ${locator}=    Replace String    ${PRODUCT_NAME_FILTER}    PRODUCT_NAME    ${product_name}
    RETURN    ${PRODUCT_ITEM}${locator}
