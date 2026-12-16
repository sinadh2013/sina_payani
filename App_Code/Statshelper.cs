using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Globalization;

public class MonthlyPoint
{
    public int Month;
    public decimal Total;
}

public class DailyPoint
{
    public int Day;
    public decimal Total;
}

public class ProductOption
{
    public int Id;
    public string Name;
}

public static class StatsHelper
{
    private static readonly PersianCalendar Pc = new PersianCalendar();

    private static string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    public static readonly string[] PersianMonthNames = {
        "فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور",
        "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند"
    };

    public static void GetCurrentPersianYearMonth(out int year, out int month)
    {
        DateTime now = DateTime.Now;
        year = Pc.GetYear(now);
        month = Pc.GetMonth(now);
    }

    private static void GetPersianYearGregorianRange(int persianYear, out DateTime start, out DateTime end)
    {
        start = Pc.ToDateTime(persianYear, 1, 1, 0, 0, 0, 0);
        end = Pc.ToDateTime(persianYear + 1, 1, 1, 0, 0, 0, 0);
    }

    private static void GetPersianMonthGregorianRange(int persianYear, int persianMonth, out DateTime start, out DateTime end)
    {
        start = Pc.ToDateTime(persianYear, persianMonth, 1, 0, 0, 0, 0);
        int daysInMonth = Pc.GetDaysInMonth(persianYear, persianMonth);
        end = start.AddDays(daysInMonth);
    }

    public static int GetDaysInPersianMonth(int persianYear, int persianMonth)
    {
        return Pc.GetDaysInMonth(persianYear, persianMonth);
    }

    // ==================== ثبت رویدادها ====================

    public static void LogSiteVisit(Guid? userId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand(
                "INSERT INTO SiteVisits (UserId) VALUES (@userId)", conn))
            {
                cmd.Parameters.AddWithValue("@userId", (object)userId ?? DBNull.Value);
                cmd.ExecuteNonQuery();
            }
        }
    }

    public static void LogProductView(int productId, Guid? userId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand(
                "INSERT INTO ProductViews (ProductId, UserId) VALUES (@pid, @userId)", conn))
            {
                cmd.Parameters.AddWithValue("@pid", productId);
                cmd.Parameters.AddWithValue("@userId", (object)userId ?? DBNull.Value);
                cmd.ExecuteNonQuery();
            }
        }
    }

    public static void SyncCartToDb(Guid userId, List<CartLineItem> cart)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand del = new SqlCommand("DELETE FROM CartItemsPersisted WHERE UserId = @uid", conn))
            {
                del.Parameters.AddWithValue("@uid", userId);
                del.ExecuteNonQuery();
            }

            if (cart == null) return;

            foreach (CartLineItem item in cart)
            {
                using (SqlCommand ins = new SqlCommand(
                    "INSERT INTO CartItemsPersisted (UserId, ProductId, Quantity) VALUES (@uid, @pid, @qty)", conn))
                {
                    ins.Parameters.AddWithValue("@uid", userId);
                    ins.Parameters.AddWithValue("@pid", item.ProductId);
                    ins.Parameters.AddWithValue("@qty", item.Quantity);
                    ins.ExecuteNonQuery();
                }
            }
        }
    }

    public static void ClearCartInDb(Guid userId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand del = new SqlCommand("DELETE FROM CartItemsPersisted WHERE UserId = @uid", conn))
            {
                del.Parameters.AddWithValue("@uid", userId);
                del.ExecuteNonQuery();
            }
        }
    }

    // ==================== فروش (بر اساس تقویم شمسی) ====================

    public static void GetSalesNumbers(int productId, out decimal today, out decimal thisMonth, out decimal thisYear)
    {
        today = thisMonth = thisYear = 0;

        int py, pm;
        GetCurrentPersianYearMonth(out py, out pm);
        DateTime monthStart, monthEnd, yearStart, yearEnd;
        GetPersianMonthGregorianRange(py, pm, out monthStart, out monthEnd);
        GetPersianYearGregorianRange(py, out yearStart, out yearEnd);

        string productFilter = productId > 0 ? " AND oi.ProductId = @pid " : "";

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            string sql = @"
                SELECT
                  SUM(CASE WHEN CAST(o.PaymentTime AS DATE) = CAST(GETDATE() AS DATE) THEN oi.UnitPrice * oi.Quantity ELSE 0 END) AS TodayTotal,
                  SUM(CASE WHEN o.PaymentTime >= @monthStart AND o.PaymentTime < @monthEnd THEN oi.UnitPrice * oi.Quantity ELSE 0 END) AS MonthTotal,
                  SUM(CASE WHEN o.PaymentTime >= @yearStart AND o.PaymentTime < @yearEnd THEN oi.UnitPrice * oi.Quantity ELSE 0 END) AS YearTotal
                FROM Orders o
                JOIN OrderItems oi ON oi.OrderId = o.OrderId
                WHERE o.PaymentStatus = 'Paid' " + productFilter;

            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@monthStart", monthStart);
                cmd.Parameters.AddWithValue("@monthEnd", monthEnd);
                cmd.Parameters.AddWithValue("@yearStart", yearStart);
                cmd.Parameters.AddWithValue("@yearEnd", yearEnd);
                if (productId > 0) cmd.Parameters.AddWithValue("@pid", productId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        today = r["TodayTotal"] == DBNull.Value ? 0 : Convert.ToDecimal(r["TodayTotal"]);
                        thisMonth = r["MonthTotal"] == DBNull.Value ? 0 : Convert.ToDecimal(r["MonthTotal"]);
                        thisYear = r["YearTotal"] == DBNull.Value ? 0 : Convert.ToDecimal(r["YearTotal"]);
                    }
                }
            }
        }
    }

    /// <summary>فروش هرماهِ یک سال شمسیِ خاص (۱۲ نقطه، برای نمودار سالانه).</summary>
    public static List<MonthlyPoint> GetYearlyChart(int persianYear, int productId)
    {
        List<MonthlyPoint> result = new List<MonthlyPoint>();
        for (int m = 1; m <= 12; m++) result.Add(new MonthlyPoint { Month = m, Total = 0 });

        DateTime start, end;
        GetPersianYearGregorianRange(persianYear, out start, out end);

        string productFilter = productId > 0 ? " AND oi.ProductId = @pid " : "";

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            string sql = @"
                SELECT o.PaymentTime, oi.UnitPrice, oi.Quantity
                FROM Orders o
                JOIN OrderItems oi ON oi.OrderId = o.OrderId
                WHERE o.PaymentStatus = 'Paid' AND o.PaymentTime >= @start AND o.PaymentTime < @end " + productFilter;

            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@start", start);
                cmd.Parameters.AddWithValue("@end", end);
                if (productId > 0) cmd.Parameters.AddWithValue("@pid", productId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        DateTime pt = Convert.ToDateTime(r["PaymentTime"]);
                        int mo = Pc.GetMonth(pt);
                        decimal amt = Convert.ToDecimal(r["UnitPrice"]) * Convert.ToInt32(r["Quantity"]);
                        result[mo - 1].Total += amt;
                    }
                }
            }
        }
        return result;
    }

    /// <summary>فروش هر روزِ یک ماهِ شمسیِ خاص.</summary>
    public static List<DailyPoint> GetDailyChart(int persianYear, int persianMonth, int productId)
    {
        int daysInMonth = Pc.GetDaysInMonth(persianYear, persianMonth);
        List<DailyPoint> result = new List<DailyPoint>();
        for (int d = 1; d <= daysInMonth; d++) result.Add(new DailyPoint { Day = d, Total = 0 });

        DateTime start, end;
        GetPersianMonthGregorianRange(persianYear, persianMonth, out start, out end);

        string productFilter = productId > 0 ? " AND oi.ProductId = @pid " : "";

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            string sql = @"
                SELECT o.PaymentTime, oi.UnitPrice, oi.Quantity
                FROM Orders o
                JOIN OrderItems oi ON oi.OrderId = o.OrderId
                WHERE o.PaymentStatus = 'Paid' AND o.PaymentTime >= @start AND o.PaymentTime < @end " + productFilter;

            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@start", start);
                cmd.Parameters.AddWithValue("@end", end);
                if (productId > 0) cmd.Parameters.AddWithValue("@pid", productId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        DateTime pt = Convert.ToDateTime(r["PaymentTime"]);
                        int da = Pc.GetDayOfMonth(pt);
                        decimal amt = Convert.ToDecimal(r["UnitPrice"]) * Convert.ToInt32(r["Quantity"]);
                        result[da - 1].Total += amt;
                    }
                }
            }
        }
        return result;
    }

    // ==================== سبد خرید ====================

    public static void GetCartStats(out int totalItemsInCarts, out string mostAddedProductName, out int mostAddedQty)
    {
        totalItemsInCarts = 0;
        mostAddedProductName = null;
        mostAddedQty = 0;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand("SELECT ISNULL(SUM(Quantity),0) FROM CartItemsPersisted", conn))
            {
                totalItemsInCarts = Convert.ToInt32(cmd.ExecuteScalar());
            }

            using (SqlCommand cmd = new SqlCommand(@"
                SELECT TOP 1 m.kalaName, SUM(c.Quantity) AS Qty
                FROM CartItemsPersisted c
                JOIN mahsoolat m ON m.id = c.ProductId
                GROUP BY m.kalaName
                ORDER BY Qty DESC", conn))
            {
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        mostAddedProductName = r["kalaName"].ToString();
                        mostAddedQty = Convert.ToInt32(r["Qty"]);
                    }
                }
            }
        }
    }

    public static int GetCartCountForProduct(int productId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand(
                "SELECT ISNULL(SUM(Quantity),0) FROM CartItemsPersisted WHERE ProductId = @pid", conn))
            {
                cmd.Parameters.AddWithValue("@pid", productId);
                return Convert.ToInt32(cmd.ExecuteScalar());
            }
        }
    }

    // ==================== بازدید سایت و محصول (بر اساس تقویم شمسی) ====================

    public static void GetVisitStats(out int today, out int thisMonth, out int thisYear)
    {
        int py, pm;
        GetCurrentPersianYearMonth(out py, out pm);
        DateTime monthStart, monthEnd, yearStart, yearEnd;
        GetPersianMonthGregorianRange(py, pm, out monthStart, out monthEnd);
        GetPersianYearGregorianRange(py, out yearStart, out yearEnd);

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            string sql = @"
                SELECT
                  SUM(CASE WHEN CAST(VisitTime AS DATE) = CAST(GETDATE() AS DATE) THEN 1 ELSE 0 END) AS T,
                  SUM(CASE WHEN VisitTime >= @monthStart AND VisitTime < @monthEnd THEN 1 ELSE 0 END) AS M,
                  SUM(CASE WHEN VisitTime >= @yearStart AND VisitTime < @yearEnd THEN 1 ELSE 0 END) AS Y
                FROM SiteVisits";
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@monthStart", monthStart);
                cmd.Parameters.AddWithValue("@monthEnd", monthEnd);
                cmd.Parameters.AddWithValue("@yearStart", yearStart);
                cmd.Parameters.AddWithValue("@yearEnd", yearEnd);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    today = thisMonth = thisYear = 0;
                    if (r.Read())
                    {
                        today = r["T"] == DBNull.Value ? 0 : Convert.ToInt32(r["T"]);
                        thisMonth = r["M"] == DBNull.Value ? 0 : Convert.ToInt32(r["M"]);
                        thisYear = r["Y"] == DBNull.Value ? 0 : Convert.ToInt32(r["Y"]);
                    }
                }
            }
        }
    }

    public static void GetProductViewStats(int productId, out int today, out int thisMonth, out int thisYear)
    {
        int py, pm;
        GetCurrentPersianYearMonth(out py, out pm);
        DateTime monthStart, monthEnd, yearStart, yearEnd;
        GetPersianMonthGregorianRange(py, pm, out monthStart, out monthEnd);
        GetPersianYearGregorianRange(py, out yearStart, out yearEnd);

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            string sql = @"
                SELECT
                  SUM(CASE WHEN CAST(ViewTime AS DATE) = CAST(GETDATE() AS DATE) THEN 1 ELSE 0 END) AS T,
                  SUM(CASE WHEN ViewTime >= @monthStart AND ViewTime < @monthEnd THEN 1 ELSE 0 END) AS M,
                  SUM(CASE WHEN ViewTime >= @yearStart AND ViewTime < @yearEnd THEN 1 ELSE 0 END) AS Y
                FROM ProductViews WHERE ProductId = @pid";
            using (SqlCommand cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@pid", productId);
                cmd.Parameters.AddWithValue("@monthStart", monthStart);
                cmd.Parameters.AddWithValue("@monthEnd", monthEnd);
                cmd.Parameters.AddWithValue("@yearStart", yearStart);
                cmd.Parameters.AddWithValue("@yearEnd", yearEnd);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    today = thisMonth = thisYear = 0;
                    if (r.Read())
                    {
                        today = r["T"] == DBNull.Value ? 0 : Convert.ToInt32(r["T"]);
                        thisMonth = r["M"] == DBNull.Value ? 0 : Convert.ToInt32(r["M"]);
                        thisYear = r["Y"] == DBNull.Value ? 0 : Convert.ToInt32(r["Y"]);
                    }
                }
            }
        }
    }

    // ==================== لیست محصولات (برای دراپ‌داون‌ها) ====================

    public static List<ProductOption> GetAllProducts()
    {
        List<ProductOption> list = new List<ProductOption>();
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand("SELECT id, kalaName FROM mahsoolat ORDER BY kalaName", conn))
            using (SqlDataReader r = cmd.ExecuteReader())
            {
                while (r.Read())
                {
                    list.Add(new ProductOption { Id = Convert.ToInt32(r["id"]), Name = r["kalaName"].ToString() });
                }
            }
        }
        return list;
    }
}