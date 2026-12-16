using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_userProfilesAdmin : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void ButtonSearch_Click(object sender, EventArgs e)
    {
        GridViewProfiles.PageIndex = 0;
        GridViewProfiles.DataBind();
    }

    protected void GridViewProfiles_RowDataBound(object sender, GridViewRowEventArgs e)
    {
        if (e.Row.RowType != DataControlRowType.DataRow) return;

        object userIdObj = DataBinder.Eval(e.Row.DataItem, "UserId");
        Guid userId = (Guid)userIdObj;

        Repeater rep = (Repeater)e.Row.FindControl("RepeaterCustomValues");
        if (rep == null) return;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT f.FieldLabel, v.FieldValue
                         FROM UserProfileCustomValues v
                         INNER JOIN ProfileCustomFields f ON v.FieldId = f.FieldId
                         WHERE v.UserId = @UserId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);
                conn.Open();
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    rep.DataSource = dt;
                    rep.DataBind();
                }
            }
        }
    }

    protected void GridViewProfiles_DataBound(object sender, EventArgs e)
    {
        LabelNoResults.Visible = GridViewProfiles.Rows.Count == 0;
    }
}