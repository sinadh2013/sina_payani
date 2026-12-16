using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;

public class PricePoint
{
    public DateTime Date;
    public decimal? Price; // null یعنی برای این روز هیچ داده‌ای نداریم (نه این‌که قیمتی صفر بوده)
}

public static class PriceHistoryHelper
{
    private static readonly PersianCalendar Pc = new PersianCalendar();

    private static readonly string[] PersianMonthNamesShort = {
        "فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور",
        "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند"
    };

    private static string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    /// <summary>هر بار قیمت یک محصول عوض می‌شه (دستی یا خودکار)، این رو صدا بزن تا توی تاریخچه ثبت بشه.</summary>
    public static void LogPriceChange(int productId, decimal newPrice)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand(
                "INSERT INTO PriceHistory (ProductId, Price) VALUES (@pid, @price)", conn))
            {
                cmd.Parameters.AddWithValue("@pid", productId);
                cmd.Parameters.AddWithValue("@price", newPrice);
                cmd.ExecuteNonQuery();
            }
        }
    }

    /// <summary>
    /// یک نقطه به‌ازای هر روزِ بازه‌ی خواسته‌شده برمی‌گردونه (حتی روزهایی که قیمت عوض نشده -
    /// آخرین قیمتِ شناخته‌شده تا اون روز رو نگه می‌داره) تا نمودار خط پیوسته باشه.
    /// </summary>
    public static List<PricePoint> GetPriceHistoryDaily(int productId, int days)
    {
        DateTime today = DateTime.Now.Date;
        DateTime rangeStart = today.AddDays(-(days - 1));

        List<Tuple<DateTime, decimal>> history = new List<Tuple<DateTime, decimal>>();
        decimal currentPrice = 0;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand("SELECT kalaFee FROM mahsoolat WHERE id = @id", conn))
            {
                cmd.Parameters.AddWithValue("@id", productId);
                object r = cmd.ExecuteScalar();
                currentPrice = (r == null || r == DBNull.Value) ? 0 : Convert.ToDecimal(r);
            }

            using (SqlCommand cmd = new SqlCommand(
                "SELECT RecordedAt, Price FROM PriceHistory WHERE ProductId = @id ORDER BY RecordedAt ASC", conn))
            {
                cmd.Parameters.AddWithValue("@id", productId);
                using (SqlDataReader rd = cmd.ExecuteReader())
                {
                    while (rd.Read())
                    {
                        history.Add(Tuple.Create(Convert.ToDateTime(rd["RecordedAt"]), Convert.ToDecimal(rd["Price"])));
                    }
                }
            }
        }

        // پیدا کردن قیمتی که "درست قبل از شروع بازه" برقرار بوده، تا خط از همون‌جا شروع بشه.
        // اگه هیچ رکوردی قبل از شروع بازه نداریم، یعنی برای روزهای اول بازه هیچ داده‌ای نداریم؛
        // به‌جای حدس زدن، اون روزها رو خالی (null) می‌ذاریم تا گمراه‌کننده نباشه.
        int lastBeforeOrAt = -1;
        for (int i = 0; i < history.Count; i++)
        {
            if (history[i].Item1.Date <= rangeStart) lastBeforeOrAt = i;
            else break;
        }

        decimal? priceBeforeRange;
        int startIdx;
        if (lastBeforeOrAt >= 0)
        {
            priceBeforeRange = history[lastBeforeOrAt].Item2;
            startIdx = lastBeforeOrAt + 1;
        }
        else if (history.Count > 0)
        {
            // تاریخچه هست ولی همه‌ش داخل خودِ بازه‌ست؛ قبل از اولین رکورد چیزی نمی‌دونیم
            priceBeforeRange = null;
            startIdx = 0;
        }
        else
        {
            // اصلاً تاریخچه‌ای وجود نداره؛ قیمت فعلی رو برای کل بازه ثابت نشون می‌دیم
            // (چون این محصول از اول همین قیمت رو داشته و هیچ‌وقت عوض نشده)
            priceBeforeRange = currentPrice;
            startIdx = 0;
        }

        List<PricePoint> result = new List<PricePoint>();
        decimal? runningPrice = priceBeforeRange;
        int histPos = startIdx;

        for (DateTime d = rangeStart; d <= today; d = d.AddDays(1))
        {
            while (histPos < history.Count && history[histPos].Item1.Date <= d)
            {
                runningPrice = history[histPos].Item2;
                histPos++;
            }
            result.Add(new PricePoint { Date = d, Price = runningPrice });
        }

        return result;
    }

    public static string FormatPersianShort(DateTime d)
    {
        int day = Pc.GetDayOfMonth(d);
        int month = Pc.GetMonth(d);
        return day + " " + PersianMonthNamesShort[month - 1];
    }

    /// <summary>یک JSON شامل هر سه بازه (۳۰/۹۰/۳۶۵ روز) می‌سازه تا سمت کلاینت بدون نیاز به پست‌بک جابه‌جا بشن.</summary>
    public static string BuildChartJson(int productId)
    {
        StringBuilder sb = new StringBuilder();
        sb.Append("{");
        int[] ranges = { 30, 90, 365 };
        for (int i = 0; i < ranges.Length; i++)
        {
            if (i > 0) sb.Append(",");
            List<PricePoint> points = GetPriceHistoryDaily(productId, ranges[i]);
            sb.Append("\"").Append(ranges[i]).Append("\":{\"labels\":[");
            for (int j = 0; j < points.Count; j++)
            {
                if (j > 0) sb.Append(",");
                sb.Append("\"").Append(FormatPersianShort(points[j].Date)).Append("\"");
            }
            sb.Append("],\"prices\":[");
            for (int j = 0; j < points.Count; j++)
            {
                if (j > 0) sb.Append(",");
                sb.Append(points[j].Price.HasValue ? points[j].Price.Value.ToString(CultureInfo.InvariantCulture) : "null");
            }
            sb.Append("]}");
        }
        sb.Append("}");
        return sb.ToString();
    }
}