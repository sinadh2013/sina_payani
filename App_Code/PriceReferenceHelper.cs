using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;

public class PriceSourceInfo
{
    public int SourceId { get; set; }
    public string Name { get; set; }
    public decimal? CurrentValue { get; set; }
    public DateTime? LastFetchTime { get; set; }
    public string LastFetchError { get; set; }
    public bool IsActive { get; set; }
}

public static class PriceReferenceHelper
{
    private static string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    /// <summary>مقدار فعلی یک منبع رو برمی‌گردونه (برای وصل‌کردن محصول به یک منبع، در لحظه‌ی ذخیره)</summary>
    public static decimal GetCurrentValue(int sourceId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand("SELECT CurrentValue FROM PriceReferenceSources WHERE SourceId = @id", conn))
            {
                cmd.Parameters.AddWithValue("@id", sourceId);
                object result = cmd.ExecuteScalar();
                return (result == null || result == DBNull.Value) ? 0 : Convert.ToDecimal(result);
            }
        }
    }

    public static string GetSourceNameById(int sourceId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand("SELECT Name FROM PriceReferenceSources WHERE SourceId = @id", conn))
            {
                cmd.Parameters.AddWithValue("@id", sourceId);
                object result = cmd.ExecuteScalar();
                return result == null ? null : result.ToString();
            }
        }
    }

    public static List<PriceSourceInfo> GetActiveSources()
    {
        List<PriceSourceInfo> list = new List<PriceSourceInfo>();
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand(
                "SELECT SourceId, Name, CurrentValue, LastFetchTime, LastFetchError, IsActive FROM PriceReferenceSources WHERE IsActive = 1 ORDER BY Name", conn))
            using (SqlDataReader r = cmd.ExecuteReader())
            {
                while (r.Read())
                {
                    list.Add(new PriceSourceInfo
                    {
                        SourceId = Convert.ToInt32(r["SourceId"]),
                        Name = r["Name"].ToString(),
                        CurrentValue = r["CurrentValue"] == DBNull.Value ? (decimal?)null : Convert.ToDecimal(r["CurrentValue"]),
                        LastFetchTime = r["LastFetchTime"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(r["LastFetchTime"]),
                        LastFetchError = r["LastFetchError"] == DBNull.Value ? null : r["LastFetchError"].ToString(),
                        IsActive = Convert.ToBoolean(r["IsActive"])
                    });
                }
            }
        }
        return list;
    }

    /// <summary>
    /// صفحه‌ی وب یک منبع رو می‌خونه، طبق Regex ذخیره‌شده عدد رو استخراج می‌کنه،
    /// مقدار منبع رو بروز می‌کنه و به‌صورت زنجیره‌ای قیمت همه‌ی محصولات وصل‌شده به این منبع رو دوباره محاسبه می‌کنه.
    /// </summary>
    public static bool FetchSource(int sourceId, out string errorMessage)
    {
        errorMessage = "";
        string url, pattern;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand("SELECT SourceUrl, ExtractPattern FROM PriceReferenceSources WHERE SourceId = @id", conn))
            {
                cmd.Parameters.AddWithValue("@id", sourceId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        errorMessage = "منبع قیمت پیدا نشد.";
                        return false;
                    }
                    url = r["SourceUrl"].ToString();
                    pattern = r["ExtractPattern"].ToString();
                }
            }
        }

        string html;
        try
        {
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            HttpWebRequest req = (HttpWebRequest)WebRequest.Create(url);
            req.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)";
            req.Timeout = 15000;
            using (HttpWebResponse resp = (HttpWebResponse)req.GetResponse())
            using (StreamReader sr = new StreamReader(resp.GetResponseStream(), Encoding.UTF8))
            {
                html = sr.ReadToEnd();
            }
        }
        catch (Exception ex)
        {
            errorMessage = "خطا در دریافت صفحه: " + ex.Message;
            SaveFetchResult(sourceId, null, errorMessage);
            return false;
        }

        Match m;
        try
        {
            m = Regex.Match(html, pattern);
        }
        catch (Exception ex)
        {
            errorMessage = "الگوی Regex نامعتبر است: " + ex.Message;
            SaveFetchResult(sourceId, null, errorMessage);
            return false;
        }

        if (!m.Success || m.Groups.Count < 2)
        {
            errorMessage = "با این الگو عددی توی صفحه پیدا نشد. ساختار سایت رو چک کن یا الگو رو تصحیح کن.";
            SaveFetchResult(sourceId, null, errorMessage);
            return false;
        }

        string numText = m.Groups[1].Value.Replace(",", "").Trim();
        decimal newValue;
        if (!decimal.TryParse(numText, NumberStyles.Any, CultureInfo.InvariantCulture, out newValue))
        {
            errorMessage = "مقدار استخراج‌شده («" + numText + "») عدد معتبر نبود.";
            SaveFetchResult(sourceId, null, errorMessage);
            return false;
        }

        SaveFetchResult(sourceId, newValue, null);
        RecalculateLinkedProducts(sourceId, newValue);
        return true;
    }

    /// <summary>همه‌ی منابعِ فعال رو یکی‌یکی بروز می‌کنه. برای فراخوانی خودکار (مثلاً هر چند ساعت) استفاده می‌شه.</summary>
    public static void FetchAllActiveSources()
    {
        List<int> ids = new List<int>();
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand("SELECT SourceId FROM PriceReferenceSources WHERE IsActive = 1", conn))
            using (SqlDataReader r = cmd.ExecuteReader())
            {
                while (r.Read()) ids.Add(Convert.ToInt32(r["SourceId"]));
            }
        }

        foreach (int id in ids)
        {
            string err;
            FetchSource(id, out err); // خطای هر منبع توی خودش (LastFetchError) ذخیره می‌شه؛ یکی خراب بشه بقیه ادامه پیدا می‌کنن
        }
    }

    private static void SaveFetchResult(int sourceId, decimal? newValue, string error)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand(
                @"UPDATE PriceReferenceSources
                  SET CurrentValue = COALESCE(@val, CurrentValue),
                      LastFetchTime = GETDATE(),
                      LastFetchError = @err
                  WHERE SourceId = @id", conn))
            {
                cmd.Parameters.AddWithValue("@val", (object)newValue ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@err", (object)error ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@id", sourceId);
                cmd.ExecuteNonQuery();
            }
        }
    }

    /// <summary>قیمت همه‌ی محصولات وصل‌شده به این منبع رو، متناسب با تغییر مقدار منبع، دوباره محاسبه می‌کنه.</summary>
    private static void RecalculateLinkedProducts(int sourceId, decimal newValue)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            // OUTPUT ... INTO PriceHistory: همزمان با آپدیت قیمت، توی همون عملیات، تاریخچه هم ثبت می‌شه
            string sql = @"UPDATE mahsoolat
                           SET kalaFee = ROUND(PriceRefBasePrice * @newValue / PriceRefBaseValue, 0)
                           OUTPUT inserted.id, inserted.kalaFee INTO PriceHistory(ProductId, Price)
                           WHERE PriceRefSourceId = @sourceId
                             AND PriceRefBaseValue IS NOT NULL AND PriceRefBaseValue <> 0
                             AND PriceRefBasePrice IS NOT NULL";
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@newValue", newValue);
                cmd.Parameters.AddWithValue("@sourceId", sourceId);
                cmd.ExecuteNonQuery();
            }
        }
    }
}