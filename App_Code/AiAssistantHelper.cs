using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

public class AiCatalogProduct
{
    public int Id;
    public string Name;
    public string Brand;
    public decimal FinalPrice;
    public int Stock;
}

public class AiAssistantResult
{
    public bool Success;
    public string ErrorMessage;
    public string Reply;
    public List<int> ProductIds = new List<int>();
}

public static class AiAssistantHelper
{
    private static string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    // اگه کاتالوگ خیلی بزرگ بشه، برای این‌که پرامپت بیش‌ازحد سنگین نشه، سقف می‌ذاریم
    private const int MaxCatalogProducts = 400;

    private static List<AiCatalogProduct> GetActiveCatalog()
    {
        List<AiCatalogProduct> list = new List<AiCatalogProduct>();
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            string sql = @"
                SELECT TOP (@top) m.id, m.kalaName, m.kalaFee, m.tikTakhfif, m.takhfifFee, m.kalaMojoodi, b.barndName
                FROM mahsoolat m
                LEFT JOIN brands b ON b.id = m.brandID
                WHERE m.tikActive = 1
                ORDER BY m.id DESC";
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@top", MaxCatalogProducts);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        decimal fee = r["kalaFee"] == DBNull.Value ? 0 : Convert.ToDecimal(r["kalaFee"]);
                        bool hasDiscount = r["tikTakhfif"] != DBNull.Value && Convert.ToBoolean(r["tikTakhfif"]);
                        decimal finalPrice = fee;
                        if (hasDiscount && r["takhfifFee"] != DBNull.Value)
                        {
                            decimal percent = Convert.ToDecimal(r["takhfifFee"]);
                            finalPrice = fee - (fee * percent / 100);
                        }
                        list.Add(new AiCatalogProduct
                        {
                            Id = Convert.ToInt32(r["id"]),
                            Name = r["kalaName"].ToString(),
                            Brand = r["barndName"] == DBNull.Value ? "" : r["barndName"].ToString(),
                            FinalPrice = finalPrice,
                            Stock = r["kalaMojoodi"] == DBNull.Value ? 0 : Convert.ToInt32(r["kalaMojoodi"])
                        });
                    }
                }
            }
        }
        return list;
    }

    private static string BuildCatalogText(List<AiCatalogProduct> catalog)
    {
        StringBuilder sb = new StringBuilder();
        foreach (AiCatalogProduct p in catalog)
        {
            sb.Append("[").Append(p.Id).Append("] ")
              .Append(p.Name);
            if (!string.IsNullOrEmpty(p.Brand)) sb.Append(" - برند: ").Append(p.Brand);
            sb.Append(" - قیمت: ").Append(p.FinalPrice.ToString("N0", CultureInfo.InvariantCulture)).Append(" تومان");
            sb.Append(p.Stock > 0 ? " - موجود" : " - ناموجود");
            sb.Append("\n");
        }
        return sb.ToString();
    }

    public static AiAssistantResult Ask(string userMessage, List<Tuple<string, string>> history)
    {
        AiAssistantResult result = new AiAssistantResult();

        string apiKey = ConfigurationManager.AppSettings["GroqApiKey"];
        if (string.IsNullOrWhiteSpace(apiKey) || apiKey.IndexOf("REPLACE_ME", StringComparison.OrdinalIgnoreCase) >= 0)
        {
            result.Success = false;
            result.ErrorMessage = "کلید API هوش مصنوعی در Web.config تنظیم نشده.";
            return result;
        }

        List<AiCatalogProduct> catalog = GetActiveCatalog();
        string catalogText = BuildCatalogText(catalog);

        string systemPrompt =
            "تو یک دستیار فروش برای یک فروشگاه اینترنتی ایرانی هستی. فقط و فقط از لیست محصولات زیر که واقعاً توی فروشگاه موجودن استفاده کن؛ " +
            "هیچ‌وقت محصولی که توی این لیست نیست رو پیشنهاد نده یا اسمش رو نیار. اگه چیزی که مشتری می‌خواد توی لیست نبود، صادقانه بگو که فعلاً همچین کالایی نداریم. " +
            "همیشه به فارسی و خودمونی و کوتاه جواب بده.\n\n" +
            "لیست محصولات (فرمت: [شناسه] نام - برند - قیمت - وضعیت موجودی):\n" + catalogText +
            "\nمهم: پاسخت باید *فقط* یک JSON معتبر با همین ساختار باشه، بدون هیچ توضیح اضافه یا Markdown:\n" +
            "{\"reply\": \"متن پاسخت به فارسی\", \"productIds\": [شناسه‌ی محصولاتی که پیشنهاد می‌کنی، حداکثر ۵ تا]}\n" +
            "اگه پیشنهاد خاصی نداری، productIds رو آرایه‌ی خالی بذار.";

        // Groq یک API سازگار با OpenAI هست: پیام‌ها با role های "system"/"user"/"assistant"
        List<object> messages = new List<object>();
        messages.Add(new { role = "system", content = systemPrompt });
        if (history != null)
        {
            foreach (Tuple<string, string> h in history)
            {
                messages.Add(new { role = h.Item1, content = h.Item2 });
            }
        }
        messages.Add(new { role = "user", content = userMessage });

        var payload = new
        {
            model = "llama-3.3-70b-versatile",
            messages = messages,
            max_tokens = 700
        };

        JavaScriptSerializer serializer = new JavaScriptSerializer();
        string jsonPayload = serializer.Serialize(payload);

        try
        {
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            HttpWebRequest req = (HttpWebRequest)WebRequest.Create("https://api.groq.com/openai/v1/chat/completions");
            req.Method = "POST";
            req.ContentType = "application/json";
            req.Headers["Authorization"] = "Bearer " + apiKey;
            req.Timeout = 30000;

            byte[] bodyBytes = Encoding.UTF8.GetBytes(jsonPayload);
            req.ContentLength = bodyBytes.Length;
            using (Stream reqStream = req.GetRequestStream())
            {
                reqStream.Write(bodyBytes, 0, bodyBytes.Length);
            }

            string responseText;
            using (HttpWebResponse resp = (HttpWebResponse)req.GetResponse())
            using (StreamReader sr = new StreamReader(resp.GetResponseStream(), Encoding.UTF8))
            {
                responseText = sr.ReadToEnd();
            }

            Dictionary<string, object> responseObj = serializer.Deserialize<Dictionary<string, object>>(responseText);
            if (!responseObj.ContainsKey("choices"))
            {
                result.Success = false;
                result.ErrorMessage = "پاسخ نامعتبر از سرویس هوش مصنوعی.";
                return result;
            }

            object[] choicesArr = ((System.Collections.ArrayList)responseObj["choices"]).ToArray();
            if (choicesArr.Length == 0)
            {
                result.Success = false;
                result.ErrorMessage = "پاسخی از هوش مصنوعی دریافت نشد.";
                return result;
            }

            Dictionary<string, object> firstChoice = (Dictionary<string, object>)choicesArr[0];
            Dictionary<string, object> messageDict = (Dictionary<string, object>)firstChoice["message"];
            string assistantText = messageDict.ContainsKey("content") ? Convert.ToString(messageDict["content"]) : "";

            ParseModelJson(assistantText, result, catalog);
            result.Success = true;
            return result;
        }
        catch (WebException wex)
        {
            string details = "";
            if (wex.Response != null)
            {
                using (StreamReader sr = new StreamReader(wex.Response.GetResponseStream()))
                {
                    details = sr.ReadToEnd();
                }
            }
            result.Success = false;
            result.ErrorMessage = "خطا در ارتباط با سرویس هوش مصنوعی: " + wex.Message + " " + details;
            return result;
        }
        catch (Exception ex)
        {
            result.Success = false;
            result.ErrorMessage = "خطای غیرمنتظره: " + ex.Message;
            return result;
        }
    }

    private static void ParseModelJson(string assistantText, AiAssistantResult result, List<AiCatalogProduct> catalog)
    {
        // مدل معمولاً فقط JSON برمی‌گردونه، ولی برای اطمینان، فقط بخش { ... } رو استخراج می‌کنیم
        Match m = Regex.Match(assistantText, "\\{[\\s\\S]*\\}");
        if (!m.Success)
        {
            result.Reply = assistantText.Trim();
            return;
        }

        try
        {
            JavaScriptSerializer serializer = new JavaScriptSerializer();
            Dictionary<string, object> parsed = serializer.Deserialize<Dictionary<string, object>>(m.Value);

            result.Reply = parsed.ContainsKey("reply") ? parsed["reply"].ToString() : assistantText.Trim();

            if (parsed.ContainsKey("productIds"))
            {
                object[] idsArr = ((System.Collections.ArrayList)parsed["productIds"]).ToArray();
                HashSet<int> validIds = new HashSet<int>();
                foreach (AiCatalogProduct p in catalog) validIds.Add(p.Id);

                foreach (object idObj in idsArr)
                {
                    int id;
                    if (int.TryParse(idObj.ToString(), out id) && validIds.Contains(id))
                    {
                        result.ProductIds.Add(id);
                    }
                }
            }
        }
        catch
        {
            result.Reply = assistantText.Trim();
        }
    }

    public static List<Dictionary<string, object>> GetProductCards(List<int> productIds)
    {
        List<Dictionary<string, object>> cards = new List<Dictionary<string, object>>();
        if (productIds == null || productIds.Count == 0) return cards;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            foreach (int id in productIds)
            {
                using (SqlCommand cmd = new SqlCommand(
                    "SELECT id, kalaName, kalaFee, kalaPik, tikTakhfif, takhfifFee FROM mahsoolat WHERE id = @id AND tikActive = 1", conn))
                {
                    cmd.Parameters.AddWithValue("@id", id);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        if (r.Read())
                        {
                            decimal fee = r["kalaFee"] == DBNull.Value ? 0 : Convert.ToDecimal(r["kalaFee"]);
                            bool hasDiscount = r["tikTakhfif"] != DBNull.Value && Convert.ToBoolean(r["tikTakhfif"]);
                            decimal finalPrice = fee;
                            if (hasDiscount && r["takhfifFee"] != DBNull.Value)
                            {
                                decimal percent = Convert.ToDecimal(r["takhfifFee"]);
                                finalPrice = fee - (fee * percent / 100);
                            }

                            Dictionary<string, object> card = new Dictionary<string, object>();
                            card["id"] = Convert.ToInt32(r["id"]);
                            card["name"] = r["kalaName"].ToString();
                            card["price"] = finalPrice.ToString("N0", CultureInfo.InvariantCulture);
                            card["image"] = r["kalaPik"] == DBNull.Value ? "" : r["kalaPik"].ToString();
                            cards.Add(card);
                        }
                    }
                }
            }
        }
        return cards;
    }
}