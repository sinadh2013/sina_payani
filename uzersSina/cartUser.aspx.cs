using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class uzersSina_cartUser : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Page.IsPostBack)
        {
            BindCart();
        }
    }

    private List<CartLineItem> GetCart()
    {
        List<CartLineItem> cart = Session["CartItems"] as List<CartLineItem>;
        if (cart == null)
        {
            cart = new List<CartLineItem>();
            Session["CartItems"] = cart;
        }
        return cart;
    }

    private void BindCart()
    {
        List<CartLineItem> cart = GetCart();

        RepeaterCart.DataSource = cart;
        RepeaterCart.DataBind();

        if (cart.Count == 0)
        {
            LabelEmptyCart.Visible = true;
            PanelSummary.Visible = false;
        }
        else
        {
            LabelEmptyCart.Visible = false;
            PanelSummary.Visible = true;
            decimal grandTotal = cart.Sum(c => c.LineTotal);
            LiteralGrandTotal.Text = grandTotal.ToString("N0");
        }
    }

    protected void RepeaterCart_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        List<CartLineItem> cart = GetCart();
        int productId = Convert.ToInt32(e.CommandArgument);

        if (e.CommandName == "Remove")
        {
            CartLineItem itemToRemove = cart.FirstOrDefault(c => c.ProductId == productId);
            if (itemToRemove != null)
            {
                cart.Remove(itemToRemove);
            }
        }
        else if (e.CommandName == "UpdateQty")
        {
            TextBox txtQty = (TextBox)e.Item.FindControl("TextBoxQty");
            int newQty;
            if (txtQty != null && int.TryParse(txtQty.Text, out newQty) && newQty > 0)
            {
                CartLineItem itemToUpdate = cart.FirstOrDefault(c => c.ProductId == productId);
                if (itemToUpdate != null)
                {
                    itemToUpdate.Quantity = newQty;
                }
            }
        }

        Session["CartItems"] = cart;
        SyncCartToDbSafe(cart);
        BindCart();
    }

    private void SyncCartToDbSafe(List<CartLineItem> cart)
    {
        if (!Request.IsAuthenticated) return;
        try
        {
            Guid userId = (Guid)Membership.GetUser().ProviderUserKey;
            StatsHelper.SyncCartToDb(userId, cart);
        }
        catch
        {
            // ثبت آمار نباید باعث خرابیِ عملیات اصلی سبد خرید بشه
        }
    }

    protected void ButtonCheckout_Click(object sender, EventArgs e)
    {
        if (!Request.IsAuthenticated)
        {
            Response.Redirect("~/uzersSina/loginUser.aspx");
            return;
        }

        Guid userId = (Guid)Membership.GetUser().ProviderUserKey;

        if (!IsProfileComplete(userId))
        {
            Response.Redirect("~/uzersSina/profile.aspx?returnUrl=checkout");
        }
        else
        {
            // به‌جای پیام ساکن قبلی، حالا واقعاً به درگاه پرداخت هدایت می‌شویم
            Response.Redirect("~/uzersSina/payment.aspx");
        }
    }

    private bool IsProfileComplete(Guid userId)
    {
        string connStr = ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString;
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string query = "SELECT IsComplete FROM UserProfile WHERE UserId = @UserId";
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);
                conn.Open();
                object result = cmd.ExecuteScalar();
                return result != null && Convert.ToBoolean(result);
            }
        }
    }
}