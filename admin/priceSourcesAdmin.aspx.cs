using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_priceSourcesAdmin : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Page.IsPostBack)
        {
            BindSources();
        }
    }

    private void BindSources()
    {
        RepeaterSources.DataSource = GetAllSources();
        RepeaterSources.DataBind();
    }

    private System.Collections.Generic.List<PriceSourceInfo> GetAllSources()
    {
        System.Collections.Generic.List<PriceSourceInfo> list = new System.Collections.Generic.List<PriceSourceInfo>();
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand(
                "SELECT SourceId, Name, CurrentValue, LastFetchTime, LastFetchError, IsActive FROM PriceReferenceSources ORDER BY Name", conn))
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

    private void ShowMsg(string text, bool success)
    {
        LabelMsg.Text = text;
        LabelMsg.CssClass = "msg-box " + (success ? "msg-success" : "msg-error");
        LabelMsg.Visible = true;
    }

    protected void ButtonAdd_Click(object sender, EventArgs e)
    {
        string name = TextBoxName.Text.Trim();
        string url = TextBoxUrl.Text.Trim();
        string pattern = TextBoxPattern.Text.Trim();

        if (string.IsNullOrEmpty(name) || string.IsNullOrEmpty(url) || string.IsNullOrEmpty(pattern))
        {
            ShowMsg("همه‌ی فیلدها الزامی هستن.", false);
            BindSources();
            return;
        }

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlCommand cmd = new SqlCommand(
                "INSERT INTO PriceReferenceSources (Name, SourceUrl, ExtractPattern, IsActive) VALUES (@name, @url, @pattern, 1)", conn))
            {
                cmd.Parameters.AddWithValue("@name", name);
                cmd.Parameters.AddWithValue("@url", url);
                cmd.Parameters.AddWithValue("@pattern", pattern);
                cmd.ExecuteNonQuery();
            }
        }

        TextBoxName.Text = "";
        TextBoxUrl.Text = "";
        TextBoxPattern.Text = "";
        ShowMsg("منبع قیمت اضافه شد. حالا با «بروزرسانی الان» تستش کن.", true);
        BindSources();
    }

    protected void ButtonFetchAll_Click(object sender, EventArgs e)
    {
        PriceReferenceHelper.FetchAllActiveSources();
        ShowMsg("همه‌ی منابع فعال بروزرسانی شدن. نتیجه‌ی هرکدوم رو زیرش ببین.", true);
        BindSources();
    }

    protected void RepeaterSources_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        int sourceId = Convert.ToInt32(e.CommandArgument);

        if (e.CommandName == "FetchNow")
        {
            string err;
            bool ok = PriceReferenceHelper.FetchSource(sourceId, out err);
            ShowMsg(ok ? "با موفقیت بروز شد." : ("خطا: " + err), ok);
        }
        else if (e.CommandName == "ToggleActive")
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            {
                conn.Open();
                using (SqlCommand cmd = new SqlCommand(
                    "UPDATE PriceReferenceSources SET IsActive = ~IsActive WHERE SourceId = @id", conn))
                {
                    cmd.Parameters.AddWithValue("@id", sourceId);
                    cmd.ExecuteNonQuery();
                }
            }
        }
        else if (e.CommandName == "DeleteSource")
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            {
                conn.Open();
                using (SqlCommand unlink = new SqlCommand(
                    "UPDATE mahsoolat SET PriceRefSourceId = NULL, PriceRefBaseValue = NULL, PriceRefBasePrice = NULL WHERE PriceRefSourceId = @id", conn))
                {
                    unlink.Parameters.AddWithValue("@id", sourceId);
                    unlink.ExecuteNonQuery();
                }
                using (SqlCommand del = new SqlCommand("DELETE FROM PriceReferenceSources WHERE SourceId = @id", conn))
                {
                    del.Parameters.AddWithValue("@id", sourceId);
                    del.ExecuteNonQuery();
                }
            }
            ShowMsg("منبع حذف شد.", true);
        }

        BindSources();
    }
}