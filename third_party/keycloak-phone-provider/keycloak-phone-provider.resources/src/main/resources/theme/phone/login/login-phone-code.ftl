<#--
  Second step of "sign in with phone": the code received by SMS.

  The number is shown again so that a mistyped digit is noticed here, not after waiting for an
  SMS that never arrives; "change number" is a button of the same form, so going back to the
  first step needs no JavaScript.
-->
<#import "template.ftl" as layout>
<@layout.registrationLayout displayMessage=!messagesPerField.existsError('code'); section>
    <#if section = "header">
        ${msg("loginPhoneCodeTitle")}
    <#elseif section = "form">
        <form id="kc-phone-code-form" action="${url.loginAction}" method="post">
            <div class="${properties.kcFormGroupClass!}">
                <p class="${properties.kcInfoAreaWrapperClass!}">
                    ${msg("loginPhoneCodeSentTo", (attemptedPhoneNumber!''))}
                </p>
            </div>

            <div class="${properties.kcFormGroupClass!}">
                <label for="code" class="${properties.kcLabelClass!}">${msg("verificationCode")}</label>
                <input tabindex="1" id="code" name="code" type="text"
                       class="${properties.kcInputClass!}"
                       autocomplete="one-time-code" inputmode="numeric" autofocus
                       aria-invalid="<#if messagesPerField.existsError('code')>true</#if>"/>
            </div>

            <div id="kc-form-buttons" class="${properties.kcFormGroupClass!}">
                <input tabindex="2" name="save" id="kc-login" type="submit"
                       class="${properties.kcButtonClass!} ${properties.kcButtonPrimaryClass!} ${properties.kcButtonBlockClass!} ${properties.kcButtonLargeClass!}"
                       value="${msg("doSubmit")}"/>
                <input tabindex="3" name="changeNumber" id="kc-change-number" type="submit"
                       class="${properties.kcButtonClass!} ${properties.kcButtonDefaultClass!} ${properties.kcButtonBlockClass!}"
                       value="${msg("loginPhoneChangeNumber")}"/>
            </div>
        </form>
    </#if>
</@layout.registrationLayout>
