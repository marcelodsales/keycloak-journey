<#macro emailLayout>
<html>
<body style="margin:0; padding:0; background-color:#1A3A5C;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#1A3A5C;">
    <tr>
      <td align="center" style="padding:30px 0 20px 0;">
        <img src="${url.resourcesUrl}/img/mediterranean-logo.svg"
             alt="Mediterranean Holdings"
             width="220" style="display:block;" />
      </td>
    </tr>
    <tr>
      <td align="center">
        <table width="600" cellpadding="0" cellspacing="0"
               style="background-color:#FFFFFF; border-top:4px solid #E8A838; border-radius:8px;">
          <tr>
            <td style="padding:40px 40px 30px 40px; font-family:Arial,Helvetica,sans-serif; font-size:15px; color:#333333; line-height:1.6;">
              <#nested>
            </td>
          </tr>
        </table>
      </td>
    </tr>
    <tr>
      <td align="center" style="padding:20px 0; color:rgba(255,255,255,0.6); font-family:Arial,Helvetica,sans-serif; font-size:12px;">
        &copy; ${.now?string('yyyy')} Mediterranean Holdings
      </td>
    </tr>
  </table>
</body>
</html>
</#macro>
