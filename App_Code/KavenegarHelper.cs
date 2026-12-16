using System;
using System.Configuration;
using System.IO;
using System.Net;
using System.Text;
using System.Web.Script.Serialization;

public static class KavenegarHelper
{
    public static bool SendOtp(string mobile, string code, out string errorMessage)
    {
        errorMessage = "";
        string apiKey = ConfigurationManager.AppSettings["KavenegarApiKey"];
        string template = ConfigurationManager.AppSettings["KavenegarOtpTemplate"];

        if (string.IsNullOrEmpty(apiKey) || apiKey == "4973797166676F756B33584A3938596A5963436A70306B506651796769654139644D7236716D684E6451493D")
        {
            errorMessage = "کلید API کاوه‌نگار در Web.config تنظیم نشده.";
            return false;
        }

        ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

        string url = string.Format(
            "https://api.kavenegar.com/v1/{0}/verify/lookup.json?receptor={1}&token={2}&template={3}",
            apiKey, mobile, code, template);

        try
        {
            HttpWebRequest request = (HttpWebRequest)WebRequest.Create(url);
            request.Method = "GET";

            using (HttpWebResponse response = (HttpWebResponse)request.GetResponse())
            using (StreamReader reader = new StreamReader(response.GetResponseStream(), Encoding.UTF8))
            {
                string responseText = reader.ReadToEnd();
                JavaScriptSerializer serializer = new JavaScriptSerializer();
                var result = serializer.Deserialize<System.Collections.Generic.Dictionary<string, object>>(responseText);

                if (result.ContainsKey("return"))
                {
                    var ret = (System.Collections.Generic.Dictionary<string, object>)result["return"];
                    int status = Convert.ToInt32(ret["status"]);
                    if (status == 200)
                    {
                        return true;
                    }
                    errorMessage = ret.ContainsKey("message") ? ret["message"].ToString() : "خطای نامشخص از سمت کاوه‌نگار.";
                    return false;
                }

                errorMessage = "پاسخ نامعتبر از سرویس پیامک.";
                return false;
            }
        }
        catch (WebException wex)
        {
            using (var reader = new StreamReader(wex.Response.GetResponseStream()))
            {
                errorMessage = "خطا در ارتباط با کاوه‌نگار: " + reader.ReadToEnd();
            }
            return false;
        }
    }
}