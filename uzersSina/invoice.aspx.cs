using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.Security;
using System.Web.UI;

public partial class uzersSina_invoice : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected string OrderIdText = "";
    protected string PaymentDateText = "";
    protected string RefIdText = "";
    protected string BuyerName = "";
    protected string NationalCodeText = "";
    protected string MobileText = "";
    protected string AddressText = "";
    protected string TotalText = "";
    protected string ShopName = "sina.dh";
    protected string ShopPhone = "";

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Request.IsAuthenticated)
        {
            Response.Redirect("~/uzersSina/loginUser.aspx");
            return;
        }

        int orderId;
        if (!int.TryParse(Request.QueryString["orderId"], out orderId))
        {
            Response.Redirect("~/uzersSina/myOrders.aspx");
            return;
        }

        Guid userId = (Guid)Membership.GetUser().ProviderUserKey;

        // فقط سفارش پرداخت‌شده‌ی خودِ کاربر قابل نمایشه
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();

            string q = @"SELECT OrderId, TotalAmount, RecipientFirstName, RecipientLastName, RecipientMobile,
                                RecipientAddress, RecipientAddressDescription, RefId, PaymentTime
                         FROM Orders
                         WHERE OrderId = @OrderId AND UserId = @UserId AND PaymentStatus = 'Paid'";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@OrderId", orderId);
                cmd.Parameters.AddWithValue("@UserId", userId);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        Response.Redirect("~/uzersSina/myOrders.aspx");
                        return;
                    }

                    OrderIdText = r["OrderId"].ToString();
                    TotalText = Convert.ToDecimal(r["TotalAmount"]).ToString("N0");
                    BuyerName = (r["RecipientFirstName"].ToString() + " " + r["RecipientLastName"].ToString()).Trim();
                    MobileText = r["RecipientMobile"].ToString();
                    RefIdText = r["RefId"].ToString();

                    string addr = r["RecipientAddress"].ToString();
                    string desc = r["RecipientAddressDescription"].ToString();
                    AddressText = string.IsNullOrEmpty(desc) ? addr : addr + " - " + desc;

                    if (r["PaymentTime"] != DBNull.Value)
                        PaymentDateText = ToPersianDate(Convert.ToDateTime(r["PaymentTime"]));
                }
            }

            string qi = @"SELECT ProductName, UnitPrice, Quantity, UnitPrice * Quantity AS LineTotal
                          FROM OrderItems WHERE OrderId = @OrderId";
            DataTable items = new DataTable();
            using (SqlCommand cmd = new SqlCommand(qi, conn))
            {
                cmd.Parameters.AddWithValue("@OrderId", orderId);
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(items);
                }
            }
            RepeaterInvoiceItems.DataSource = items;
            RepeaterInvoiceItems.DataBind();

            using (SqlCommand cmd = new SqlCommand("SELECT NationalCode FROM UserProfile WHERE UserId = @UserId", conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);
                object nc = cmd.ExecuteScalar();
                if (nc != null && nc != DBNull.Value) NationalCodeText = nc.ToString();
            }

            try
            {
                using (SqlCommand cmd = new SqlCommand(
                    "SELECT SettingKey, SettingValue FROM SiteSettings WHERE SettingKey IN ('BrandText','FooterCol3Phone')", conn))
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        string key = r["SettingKey"].ToString();
                        string val = r["SettingValue"].ToString();
                        if (key == "BrandText" && !string.IsNullOrEmpty(val)) ShopName = val;
                        if (key == "FooterCol3Phone") ShopPhone = val;
                    }
                }
            }
            catch
            {
                // اگه تنظیمات سایت در دسترس نبود، مقادیر پیش‌فرض استفاده می‌شن
            }
        }
    }

    private static string ToPersianDate(DateTime dt)
    {
        PersianCalendar pc = new PersianCalendar();
        return string.Format("{0:0000}/{1:00}/{2:00} {3:00}:{4:00}",
            pc.GetYear(dt), pc.GetMonth(dt), pc.GetDayOfMonth(dt), dt.Hour, dt.Minute);
    }
}
