using System;
using System.Collections.Generic;
using System.IO;
using System.Web.Script.Serialization;

public partial class uzersSina_aiAssistant : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        Response.ContentType = "application/json; charset=utf-8";
        Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);

        string body = "";
        if (Request.HttpMethod == "POST")
        {
            using (StreamReader sr = new StreamReader(Request.InputStream))
            {
                body = sr.ReadToEnd();
            }
        }
        else if (Request.HttpMethod == "GET")
        {
            // چون توی محیط بعضی از هاست‌ها/محیط‌ها درخواست POST قبل از رسیدن به این صفحه به GET تبدیل می‌شه،
            // اطلاعات رو از QueryString هم می‌خونیم تا مستقل از این مشکل کار کنه.
            body = Request.QueryString["data"];
        }

        if (string.IsNullOrEmpty(body))
        {
            Response.Write("{\"success\":false,\"error\":\"داده‌ای دریافت نشد.\"}");
            Response.End();
            return;
        }

        JavaScriptSerializer serializer = new JavaScriptSerializer();
        Dictionary<string, object> reqObj;
        try
        {
            reqObj = serializer.Deserialize<Dictionary<string, object>>(body);
        }
        catch
        {
            Response.StatusCode = 400;
            Response.Write("{\"success\":false,\"error\":\"بدنه‌ی درخواست نامعتبر است.\"}");
            Response.End();
            return;
        }

        string message = reqObj.ContainsKey("message") ? Convert.ToString(reqObj["message"]) : "";
        if (string.IsNullOrWhiteSpace(message))
        {
            Response.Write("{\"success\":false,\"error\":\"پیام خالی است.\"}");
            Response.End();
            return;
        }
        if (message.Length > 800)
        {
            message = message.Substring(0, 800);
        }

        List<Tuple<string, string>> history = new List<Tuple<string, string>>();
        if (reqObj.ContainsKey("history") && reqObj["history"] != null)
        {
            System.Collections.ArrayList histArr = (System.Collections.ArrayList)reqObj["history"];
            foreach (object item in histArr)
            {
                Dictionary<string, object> itemDict = (Dictionary<string, object>)item;
                string role = itemDict.ContainsKey("role") ? Convert.ToString(itemDict["role"]) : "user";
                string content = itemDict.ContainsKey("content") ? Convert.ToString(itemDict["content"]) : "";
                if (!string.IsNullOrEmpty(content)) history.Add(Tuple.Create(role, content));
            }
        }

        if (history.Count > 10)
        {
            history = history.GetRange(history.Count - 10, 10);
        }

        AiAssistantResult result = AiAssistantHelper.Ask(message, history);

        Dictionary<string, object> output = new Dictionary<string, object>();
        output["success"] = result.Success;
        if (!result.Success)
        {
            output["error"] = result.ErrorMessage;
        }
        else
        {
            output["reply"] = result.Reply;
            output["products"] = AiAssistantHelper.GetProductCards(result.ProductIds);
        }

        Response.Write(serializer.Serialize(output));
        Response.End();
    }
}