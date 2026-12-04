<#--
  First step of "sign in with phone": only the number is asked.

  No JavaScript and no CDN. This project's phone number template loads Vue and axios from jsdelivr
  for the intermediate call: on a login page, whoever serves that CDN could change what the user
  sees while typing a number. Two server-rendered pages need nothing and work without JavaScript.
-->
<#import "template.ftl" as layout>
<@layout.registrationLayout displayMessage=!messagesPerField.existsError('phoneNumber'); section>
    <#if section = "header">
        ${msg("loginPhoneTitle")}
    <#elseif section = "form">
        <form id="kc-phone-number-form" action="${url.loginAction}" method="post">
            <div class="${properties.kcFormGroupClass!}">
                <label for="phoneNumber" class="${properties.kcLabelClass!}">${msg("phoneNumber")}</label>
                <input tabindex="1" id="phoneNumber" name="phoneNumber" type="tel"
                       class="${properties.kcInputClass!}"
                       value="${(attemptedPhoneNumber!'')}"
                       autocomplete="tel" inputmode="tel" autofocus
                       aria-invalid="<#if messagesPerField.existsError('phoneNumber')>true</#if>"/>
            </div>

            <div id="kc-form-buttons" class="${properties.kcFormGroupClass!}">
                <input tabindex="2" name="save" id="kc-login" type="submit"
                       class="${properties.kcButtonClass!} ${properties.kcButtonPrimaryClass!} ${properties.kcButtonBlockClass!} ${properties.kcButtonLargeClass!}"
                       value="${msg("sendVerificationCode")}"/>
            </div>
        </form>
    </#if>
</@layout.registrationLayout>
