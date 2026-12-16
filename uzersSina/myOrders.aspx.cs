using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class uzersSina_myOrders : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Request.IsAuthenticated)
        {
            Response.Redirect("~/uzersSina/loginUser.aspx");
            return;
        }

        string tab = Request.QueryString["tab"];
        if (string.IsNullOrEmpty(tab)) tab = "completed";

        PanelCompleted.Visible = (tab == "completed");
        PanelCart.Visible = (tab == "cart");
        PanelFailed.Visible = (tab == "failed");

        TabCompleted.Attributes["class"] = (tab == "completed") ? "active-tab" : "";
        TabCart.Attributes["class"] = (tab == "cart") ? "active-tab" : "";
        TabFailed.Attributes["class"] = (tab == "failed") ? "active-tab" : "";

        Guid userId = (Guid)Membership.GetUser().ProviderUserKey;

        if (tab == "completed")
        {
            BindOrders(userId, "Paid", RepeaterCompleted, LabelNoCompleted);
        }
        else if (tab == "failed")
        {
            BindOrders(userId, "Failed", RepeaterFailed, LabelNoFailed);
        }
        else if (tab == "cart")
        {
            BindCart();
        }
    }

    private void BindOrders(Guid userId, string status, Repeater repeater, Label emptyLabel)
    {
        DataTable dt = new DataTable();
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT OrderId, TotalAmount, PaymentTime, CreateTime
                         FROM Orders
                         WHERE UserId = @UserId AND PaymentStatus = @Status
                         ORDER BY CreateTime DESC";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);
                cmd.Parameters.AddWithValue("@Status", status);
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(dt);
                }
            }
        }

        repeater.DataSource = dt;
        repeater.DataBind();
        emptyLabel.Visible = dt.Rows.Count == 0;
    }

    // این متد فقط وقتی صدا زده می‌شود که RepeaterCompleted در حال بایند شدن است
    // اینجا item.DataItem هنوز معتبر است، برخلاف حلقه‌ی بعد از DataBind()
    protected void RepeaterCompleted_ItemDataBound(object sender, RepeaterItemEventArgs e)
    {
        BindInnerOrderItems(e, "RepeaterCompletedItems");
    }

    protected void RepeaterFailed_ItemDataBound(object sender, RepeaterItemEventArgs e)
    {
        BindInnerOrderItems(e, "RepeaterFailedItems");
    }

    private void BindInnerOrderItems(RepeaterItemEventArgs e, string innerRepeaterId)
    {
        if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem)
            return;

        Repeater innerRep = (Repeater)e.Item.FindControl(innerRepeaterId);
        if (innerRep == null) return;

        DataRowView rowView = (DataRowView)e.Item.DataItem;
        int orderId = Convert.ToInt32(rowView["OrderId"]);

        DataTable itemsDt = new DataTable();
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT ProductName, UnitPrice, Quantity FROM OrderItems WHERE OrderId = @OrderId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@OrderId", orderId);
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(itemsDt);
                }
            }
        }

        innerRep.DataSource = itemsDt;
        innerRep.DataBind();
    }

    private void BindCart()
    {
        List<CartLineItem> cart = Session["CartItems"] as List<CartLineItem>;
        if (cart == null) cart = new List<CartLineItem>();

        RepeaterCart.DataSource = cart;
        RepeaterCart.DataBind();

        bool isEmpty = cart.Count == 0;
        LabelEmptyCart.Visible = isEmpty;
        HyperLinkGoToCart.Visible = !isEmpty;
    }
}