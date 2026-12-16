using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_ordersAdmin : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected string GetStatusCssClass(object status)
    {
        string s = status.ToString();
        if (s == "Paid") return "status-paid";
        if (s == "Failed") return "status-failed";
        return "status-pending";
    }

    protected string GetStatusText(object status)
    {
        string s = status.ToString();
        if (s == "Paid") return "پرداخت‌شده";
        if (s == "Failed") return "ناموفق";
        return "در انتظار پرداخت";
    }

    protected void GridViewOrders_RowDataBound(object sender, GridViewRowEventArgs e)
    {
        if (e.Row.RowType != DataControlRowType.DataRow) return;

        int orderId = Convert.ToInt32(DataBinder.Eval(e.Row.DataItem, "OrderId"));

        Repeater rep = (Repeater)e.Row.FindControl("RepeaterOrderItems");
        if (rep == null) return;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT ProductName, UnitPrice, Quantity FROM OrderItems WHERE OrderId = @OrderId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@OrderId", orderId);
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
}