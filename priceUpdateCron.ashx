<%@ WebHandler Language="C#" Class="priceUpdateCron" %>

using System;
using System.Configuration;
using System.Web;

public class priceUpdateCron : IHttpHandler
{
    public void ProcessRequest(HttpContext context)
    {
        context.Response.ContentType = "text/plain; charset=utf-8";

        string configuredKey = ConfigurationManager.AppSettings["PriceCronSecretKey"];
        string providedKey = context.Request.QueryString["key"];

        if (string.IsNullOrEmpty(configuredKey) || configuredKey.IndexOf("REPLACE_ME", StringComparison.OrdinalIgnoreCase) >= 0)
        {
            context.Response.StatusCode = 500;
            context.Response.Write("PriceCronSecretKey در Web.config تنظیم نشده.");
            return;
        }

        if (string.IsNullOrEmpty(providedKey) || providedKey != configuredKey)
        {
            context.Response.StatusCode = 403;
            context.Response.Write("کلید نامعتبر است.");
            return;
        }

        try
        {
            PriceReferenceHelper.FetchAllActiveSources();
            context.Response.Write("OK - " + DateTime.Now.ToString());
        }
        catch (Exception ex)
        {
            context.Response.StatusCode = 500;
            context.Response.Write("خطا: " + ex.Message);
        }
    }

    public bool IsReusable { get { return false; } }
}
