using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Text;
using System.Web.Script.Serialization;

public static class ZarinpalHelper
{
    // Merchant ID تستی (Sandbox) - همیشه کار می‌کند، بدون نیاز به مدارک واقعی
    // وقتی مدارک واقعی (اینماد + کد اقتصادی) آماده شد، فقط همین مقدار عوض می‌شود
    private const string MerchantId = "00000000-0000-0000-0000-000000000000";

    private const string RequestUrl = "https://sandbox.zarinpal.com/pg/v4/payment/request.json";
    private const string VerifyUrl = "https://sandbox.zarinpal.com/pg/v4/payment/verify.json";
    private const string StartPayUrl = "https://sandbox.zarinpal.com/pg/StartPay/";

    static ZarinpalHelper()
    {
        // بدون این خط، اتصال به سرورهای زرین‌پال روی نسخه‌های قدیمی‌تر دات‌نت ممکن است شکست بخورد
        ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
    }

    public static string GetStartPayUrl(string authority)
    {
        return StartPayUrl + authority;
    }

    // amountToman: مبلغ به تومان که خودمان، سمت سرور، از روی سبد خرید محاسبه کرده‌ایم
    public static bool RequestPayment(decimal amountToman, string description, string callbackUrl, string mobile, out string authority, out string message)
    {
        authority = "";
        message = "";

        long amountRial = (long)(amountToman * 10); // API نسخه ۴ زرین‌پال مبلغ را به ریال می‌خواهد

        var payload = new
        {
            merchant_id = MerchantId,
            amount = amountRial,
            callback_url = callbackUrl,
            description = description,
            metadata = new { mobile = mobile ?? "" }
        };

        JavaScriptSerializer serializer = new JavaScriptSerializer();
        string json = serializer.Serialize(payload);

        try
        {
            byte[] data = Encoding.UTF8.GetBytes(json);

            HttpWebRequest request = (HttpWebRequest)WebRequest.Create(RequestUrl);
            request.Method = "POST";
            request.ContentType = "application/json";
            request.Accept = "application/json";
            request.ContentLength = data.Length;

            using (Stream stream = request.GetRequestStream())
            {
                stream.Write(data, 0, data.Length);
            }

            using (HttpWebResponse response = (HttpWebResponse)request.GetResponse())
            using (StreamReader reader = new StreamReader(response.GetResponseStream(), Encoding.UTF8))
            {
                string responseText = reader.ReadToEnd();
                Dictionary<string, object> result = serializer.Deserialize<Dictionary<string, object>>(responseText);

                object dataRaw;
                if (result.TryGetValue("data", out dataRaw) && dataRaw is Dictionary<string, object>)
                {
                    Dictionary<string, object> dataObj = (Dictionary<string, object>)dataRaw;
                    if (dataObj.ContainsKey("code") && Convert.ToInt32(dataObj["code"]) == 100)
                    {
                        authority = dataObj["authority"].ToString();
                        return true;
                    }
                }

                message = "خطا در ایجاد تراکنش. لطفاً دوباره تلاش کنید.";
                return false;
            }
        }
        catch (Exception ex)
        {
            message = "خطا در ارتباط با درگاه پرداخت: " + ex.Message;
            return false;
        }
    }

    public static bool VerifyPayment(decimal amountToman, string authority, out string refId, out string message)
    {
        refId = "";
        message = "";

        long amountRial = (long)(amountToman * 10);

        var payload = new
        {
            merchant_id = MerchantId,
            amount = amountRial,
            authority = authority
        };

        JavaScriptSerializer serializer = new JavaScriptSerializer();
        string json = serializer.Serialize(payload);

        try
        {
            byte[] data = Encoding.UTF8.GetBytes(json);

            HttpWebRequest request = (HttpWebRequest)WebRequest.Create(VerifyUrl);
            request.Method = "POST";
            request.ContentType = "application/json";
            request.Accept = "application/json";
            request.ContentLength = data.Length;

            using (Stream stream = request.GetRequestStream())
            {
                stream.Write(data, 0, data.Length);
            }

            using (HttpWebResponse response = (HttpWebResponse)request.GetResponse())
            using (StreamReader reader = new StreamReader(response.GetResponseStream(), Encoding.UTF8))
            {
                string responseText = reader.ReadToEnd();
                Dictionary<string, object> result = serializer.Deserialize<Dictionary<string, object>>(responseText);

                object dataRaw;
                if (result.TryGetValue("data", out dataRaw) && dataRaw is Dictionary<string, object>)
                {
                    Dictionary<string, object> dataObj = (Dictionary<string, object>)dataRaw;
                    if (dataObj.ContainsKey("code") &&
                        (Convert.ToInt32(dataObj["code"]) == 100 || Convert.ToInt32(dataObj["code"]) == 101))
                    {
                        refId = dataObj.ContainsKey("ref_id") ? dataObj["ref_id"].ToString() : "";
                        return true;
                    }
                }

                message = "تراکنش تایید نشد.";
                return false;
            }
        }
        catch (Exception ex)
        {
            message = "خطا در تایید تراکنش: " + ex.Message;
            return false;
        }
    }
}