using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class uzersSina_Default : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void RepeaterHomeSections_ItemDataBound(object sender, RepeaterItemEventArgs e)
    {
        if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem)
            return;

        DataRowView row = (DataRowView)e.Item.DataItem;
        string sectionType = row["SectionType"].ToString();
        int sectionId = Convert.ToInt32(row["SectionId"]);

        if (sectionType == "Banner")
        {
            int bannersPerRow = 1;
            if (row.Row.Table.Columns.Contains("BannersPerRow") && row["BannersPerRow"] != DBNull.Value)
            {
                bannersPerRow = Convert.ToInt32(row["BannersPerRow"]);
            }

            if (bannersPerRow <= 1)
            {
                // حالت اسلایدر: همه‌ی بنرهای فعال این بخش رو می‌گیریم تا بچرخن
                DataTable dt = RunQuery(
                    "SELECT [BannerId], [ImageFileName], [LinkUrl] FROM [Banners] WHERE [IsActive] = 1 AND [HomeSectionId] = @SectionId ORDER BY [DisplayOrder]",
                    new Dictionary<string, object> { { "@SectionId", sectionId } });

                Repeater repIndicators = (Repeater)e.Item.FindControl("RepeaterBannerIndicators");
                Repeater repItems = (Repeater)e.Item.FindControl("RepeaterBannerItems");
                if (repIndicators != null) { repIndicators.DataSource = dt; repIndicators.DataBind(); }
                if (repItems != null) { repItems.DataSource = dt; repItems.DataBind(); }
            }
            else
            {
                // حالت چند بنر ثابت: فقط به تعداد BannersPerRow بنر می‌گیریم (بدون چرخش)
                DataTable dt = RunQuery(
                    "SELECT TOP (@Top) [BannerId], [ImageFileName], [LinkUrl] FROM [Banners] WHERE [IsActive] = 1 AND [HomeSectionId] = @SectionId ORDER BY [DisplayOrder]",
                    new Dictionary<string, object> { { "@SectionId", sectionId }, { "@Top", bannersPerRow } });

                Repeater repGrid = (Repeater)e.Item.FindControl("RepeaterBannerGridItems");
                if (repGrid != null) { repGrid.DataSource = dt; repGrid.DataBind(); }
            }
        }
        else if (sectionType == "ProductRow")
        {
            string sourceFilter = (row["SourceFilter"] != DBNull.Value) ? row["SourceFilter"].ToString() : "";
            DataTable dt = GetProductRowData(sourceFilter);

            Repeater repItems = (Repeater)e.Item.FindControl("RepeaterProductRowItems");
            Label lblEmpty = (Label)e.Item.FindControl("LabelEmptyProductRow");
            if (repItems != null) { repItems.DataSource = dt; repItems.DataBind(); }
            if (lblEmpty != null) lblEmpty.Visible = (dt == null || dt.Rows.Count == 0);
        }
        else if (sectionType == "BrandsRow")
        {
            DataTable dt = RunQuery("SELECT [id], [barndName], [BrandImage] FROM [brands] WHERE [tikActive] = 1 ORDER BY [barndName]", null);
            Repeater repItems = (Repeater)e.Item.FindControl("RepeaterBrandsRowItems");
            if (repItems != null) { repItems.DataSource = dt; repItems.DataBind(); }
        }
        else if (sectionType == "TextBlock")
        {
            Literal litBody = (Literal)e.Item.FindControl("LiteralTextBlockBody");
            if (litBody != null)
            {
                string raw = (row["CustomHtmlContent"] != DBNull.Value) ? row["CustomHtmlContent"].ToString() : "";
                litBody.Text = Server.HtmlEncode(raw).Replace("\n", "<br/>");
            }
        }
    }

    private DataTable GetProductRowData(string sourceFilter)
    {
        string query;
        switch (sourceFilter)
        {
            case "Featured":
                query = "SELECT TOP 12 [id], [kalaName], [kalaFee], [kalaPik], [tikTakhfif], [takhfifFee] FROM [mahsoolat] WHERE [IsFeatured] = 1 AND [tikActive] = 1 ORDER BY [id] DESC";
                break;

            case "TopDiscount":
                query = "SELECT TOP 12 [id], [kalaName], [kalaFee], [kalaPik], [tikTakhfif], [takhfifFee] FROM [mahsoolat] WHERE [tikTakhfif] = 1 AND [tikActive] = 1 ORDER BY [takhfifFee] DESC";
                break;

            case "Newest":
                query = "SELECT TOP 12 [id], [kalaName], [kalaFee], [kalaPik], [tikTakhfif], [takhfifFee] FROM [mahsoolat] WHERE [tikActive] = 1 ORDER BY [id] DESC";
                break;

            case "BestSellers":
                query = @"SELECT TOP 12 m.[id], m.[kalaName], m.[kalaFee], m.[kalaPik], m.[tikTakhfif], m.[takhfifFee]
                          FROM [mahsoolat] m
                          INNER JOIN (
                              SELECT oi.ProductId, SUM(oi.Quantity) AS TotalSold
                              FROM [OrderItems] oi
                              INNER JOIN [Orders] o ON oi.OrderId = o.OrderId
                              WHERE o.PaymentStatus = 'Paid'
                              GROUP BY oi.ProductId
                          ) s ON s.ProductId = m.[id]
                          WHERE m.[tikActive] = 1
                          ORDER BY s.TotalSold DESC";
                break;

            case "Discounted":
            default:
                query = "SELECT TOP 12 [id], [kalaName], [kalaFee], [kalaPik], [tikTakhfif], [takhfifFee] FROM [mahsoolat] WHERE [tikTakhfif] = 1 AND [tikActive] = 1 ORDER BY [id] DESC";
                break;
        }

        return RunQuery(query, null);
    }

    private DataTable RunQuery(string query, Dictionary<string, object> parameters)
    {
        DataTable dt = new DataTable();
        try
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                if (parameters != null)
                    foreach (var kv in parameters) cmd.Parameters.AddWithValue(kv.Key, kv.Value);

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(dt);
                }
            }
        }
        catch
        {
        }
        return dt;
    }
}