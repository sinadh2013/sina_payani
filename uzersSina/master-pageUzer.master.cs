using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class uzersSina_master_pageUzer : System.Web.UI.MasterPage
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        List<CartLineItem> cart = Session["CartItems"] as List<CartLineItem>;
        int totalCount = (cart != null) ? cart.Sum(c => c.Quantity) : 0;

        LabelCartCount.Text = totalCount.ToString();
        LabelCartCount.Visible = totalCount > 0;

        LoadSiteSettings();
        LogVisitOncePerSession();
    }

    private void LogVisitOncePerSession()
    {
        if (Session["SiteVisitLogged"] != null) return;
        Session["SiteVisitLogged"] = true;

        try
        {
            Guid? userId = null;
            if (Request.IsAuthenticated)
            {
                userId = (Guid)System.Web.Security.Membership.GetUser().ProviderUserKey;
            }
            StatsHelper.LogSiteVisit(userId);
        }
        catch
        {
            // ثبت آمار نباید هیچ‌وقت باعث خرابیِ خودِ سایت بشه
        }
    }

    private void LoadSiteSettings()
    {
        Dictionary<string, string> values = new Dictionary<string, string>();

        try
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            {
                string q = "SELECT SettingKey, SettingValue FROM SiteSettings";
                using (SqlCommand cmd = new SqlCommand(q, conn))
                {
                    conn.Open();
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            values[reader["SettingKey"].ToString()] = reader["SettingValue"].ToString();
                        }
                    }
                }
            }
        }
        catch
        {
            // اگه هر مشکلی توی کوئری پیش اومد (مثلاً جدول هنوز ساخته نشده)،
            // به‌جای این‌که کل هدر/فوتر خالی بمونه، متن‌های پیش‌فرض نشون داده می‌شن
            values = new Dictionary<string, string>();
        }

        LiteralTopBarText.Text = Server.HtmlEncode(GetVal(values, "TopBarText", "خوش آمدید | sinadhShop"));
        LiteralBrandText.Text = Server.HtmlEncode(GetVal(values, "BrandText", "sina.dh"));

        LiteralFooterCol1Title.Text = Server.HtmlEncode(GetVal(values, "FooterCol1Title", "sina.dh"));
        LiteralFooterCol1Text.Text = Server.HtmlEncode(GetVal(values, "FooterCol1Text", "فروشگاه آنلاین با بهترین کیفیت و قیمت مناسب."));

        LiteralFooterCol2Title.Text = Server.HtmlEncode(GetVal(values, "FooterCol2Title", "دسترسی سریع"));
        LiteralFooterCol2Links.Text = BuildFooterLinksHtml(GetVal(values, "FooterCol2Links", "درباره ما | تماس با ما | قوانین"));

        LiteralFooterCol3Title.Text = Server.HtmlEncode(GetVal(values, "FooterCol3Title", "تماس با ما"));
        LiteralFooterCol3Phone.Text = Server.HtmlEncode(GetVal(values, "FooterCol3Phone", ""));

        LiteralFooterBottomText.Text = Server.HtmlEncode(GetVal(values, "FooterBottomText", "sina.dh ساخته شده توسط"));
    }

    private string GetVal(Dictionary<string, string> dict, string key, string fallback)
    {
        return (dict.ContainsKey(key) && !string.IsNullOrEmpty(dict[key])) ? dict[key] : fallback;
    }

    private string BuildFooterLinksHtml(string raw)
    {
        if (string.IsNullOrEmpty(raw)) return "";

        string[] parts = raw.Split(new[] { " | " }, StringSplitOptions.RemoveEmptyEntries);
        string[] htmlParts = new string[parts.Length];
        for (int i = 0; i < parts.Length; i++)
        {
            htmlParts[i] = "<a href=\"#\">" + Server.HtmlEncode(parts[i].Trim()) + "</a>";
        }
        return string.Join(" | ", htmlParts);
    }
}