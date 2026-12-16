using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class uzersSina_payment : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    private Guid CurrentUserId
    {
        get { return (Guid)Membership.GetUser().ProviderUserKey; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Request.IsAuthenticated)
        {
            Response.Redirect("~/uzersSina/loginUser.aspx");
            return;
        }

        if (Page.IsPostBack) return;

        List<CartLineItem> cart = Session["CartItems"] as List<CartLineItem>;
        if (cart == null || cart.Count == 0)
        {
            Response.Redirect("~/uzersSina/cartUser.aspx");
            return;
        }

        // مبلغ همیشه اینجا، سمت سرور، از روی سبد خرید واقعی محاسبه می‌شود
        decimal totalAmount = Math.Round(cart.Sum(c => c.LineTotal), 0, MidpointRounding.AwayFromZero);
        LiteralTotalAmount.Text = totalAmount.ToString("N0") + " تومان";

        BindAddresses();
    }

    private void BindAddresses()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT AddressId, Title, AddressDetail, AddressDescription, Province, City, IsDefault
                         FROM UserAddresses WHERE UserId = @UserId ORDER BY IsDefault DESC, CreateTime DESC";
            using (SqlDataAdapter da = new SqlDataAdapter(q, conn))
            {
                da.SelectCommand.Parameters.AddWithValue("@UserId", CurrentUserId);
                DataTable dt = new DataTable();
                da.Fill(dt);

                if (dt.Rows.Count == 0)
                {
                    PanelHasAddresses.Visible = false;
                    PanelNoAddresses.Visible = true;
                    ButtonPayNow.Visible = false;
                    return;
                }

                RadioListAddresses.DataSource = dt;
                RadioListAddresses.DataTextField = "Title";
                RadioListAddresses.DataValueField = "AddressId";
                RadioListAddresses.DataBind();

                // متن هر گزینه رو با آدرس کامل هم غنی می‌کنیم
                for (int i = 0; i < RadioListAddresses.Items.Count; i++)
                {
                    DataRow row = dt.Rows[i];
                    string title = row["Title"].ToString();
                    string detail = row["AddressDetail"].ToString();
                    string province = row["Province"].ToString();
                    string city = row["City"].ToString();
                    string location = province + (string.IsNullOrEmpty(city) ? "" : "، " + city);
                    RadioListAddresses.Items[i].Text = Server.HtmlEncode(title) + " (" + Server.HtmlEncode(location) + ") — " + Server.HtmlEncode(detail);
                }

                // پیش‌فرض رو انتخاب کن (چون کوئری با IsDefault DESC مرتب شده، ردیف اول پیش‌فرضه)
                RadioListAddresses.SelectedIndex = 0;
            }
        }
    }

    protected void ButtonPayNow_Click(object sender, EventArgs e)
    {
        List<CartLineItem> cart = Session["CartItems"] as List<CartLineItem>;
        if (cart == null || cart.Count == 0)
        {
            Response.Redirect("~/uzersSina/cartUser.aspx");
            return;
        }

        int addressId;
        if (RadioListAddresses.SelectedItem == null || !int.TryParse(RadioListAddresses.SelectedValue, out addressId))
        {
            ShowError("لطفاً یک آدرس رو انتخاب کن.");
            return;
        }

        // آدرس رو دوباره از دیتابیس می‌خونیم و مالکیتش رو تایید می‌کنیم - هیچ‌وقت فقط به مقدار پست‌شده از فرم اعتماد نمی‌کنیم
        string addressTitle = "", addressDetail = "", addressDesc = "", postalCode = "", province = "", city = "";
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT Title, AddressDetail, AddressDescription, PostalCode, Province, City
                         FROM UserAddresses WHERE AddressId = @AddressId AND UserId = @UserId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@AddressId", addressId);
                cmd.Parameters.AddWithValue("@UserId", CurrentUserId);
                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read())
                    {
                        ShowError("آدرس انتخاب‌شده معتبر نیست.");
                        return;
                    }
                    addressTitle = r["Title"].ToString();
                    addressDetail = r["AddressDetail"].ToString();
                    addressDesc = r["AddressDescription"].ToString();
                    postalCode = r["PostalCode"].ToString();
                    province = r["Province"].ToString();
                    city = r["City"].ToString();
                }
            }
        }

        decimal totalAmount = Math.Round(cart.Sum(c => c.LineTotal), 0, MidpointRounding.AwayFromZero);
        Guid userId = CurrentUserId;

        string firstName = "", lastName = "", mobile = "";
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT FirstName, LastName, MobilePhone FROM UserProfile WHERE UserId = @UserId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", userId);
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        firstName = reader["FirstName"].ToString();
                        lastName = reader["LastName"].ToString();
                        mobile = reader["MobilePhone"].ToString();
                    }
                }
            }
        }

        string cityPart = string.IsNullOrEmpty(city) ? "" : "، " + city;
        string fullAddress = addressTitle + " — " + province + cityPart + " — " + addressDetail + " (کد پستی: " + postalCode + ")";

        int orderId;
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlTransaction tran = conn.BeginTransaction())
            {
                string insertOrder = @"INSERT INTO Orders
                    (UserId, TotalAmount, PaymentStatus, RecipientFirstName, RecipientLastName,
                     RecipientMobile, RecipientAddress, RecipientAddressDescription, CreateTime)
                    OUTPUT INSERTED.OrderId
                    VALUES (@UserId, @TotalAmount, 'Pending', @FirstName, @LastName,
                            @Mobile, @Address, @AddressDesc, GETDATE())";

                using (SqlCommand cmd = new SqlCommand(insertOrder, conn, tran))
                {
                    cmd.Parameters.AddWithValue("@UserId", userId);
                    cmd.Parameters.AddWithValue("@TotalAmount", totalAmount);
                    cmd.Parameters.AddWithValue("@FirstName", firstName);
                    cmd.Parameters.AddWithValue("@LastName", lastName);
                    cmd.Parameters.AddWithValue("@Mobile", mobile);
                    cmd.Parameters.AddWithValue("@Address", fullAddress);
                    cmd.Parameters.AddWithValue("@AddressDesc", addressDesc ?? "");
                    orderId = (int)cmd.ExecuteScalar();
                }

                foreach (CartLineItem item in cart)
                {
                    string insertItem = @"INSERT INTO OrderItems (OrderId, ProductId, ProductName, UnitPrice, Quantity)
                                           VALUES (@OrderId, @ProductId, @ProductName, @UnitPrice, @Quantity)";
                    using (SqlCommand cmd = new SqlCommand(insertItem, conn, tran))
                    {
                        cmd.Parameters.AddWithValue("@OrderId", orderId);
                        cmd.Parameters.AddWithValue("@ProductId", item.ProductId);
                        cmd.Parameters.AddWithValue("@ProductName", item.ProductName);
                        cmd.Parameters.AddWithValue("@UnitPrice", item.Price);
                        cmd.Parameters.AddWithValue("@Quantity", item.Quantity);
                        cmd.ExecuteNonQuery();
                    }
                }

                tran.Commit();
            }
        }

        string callbackUrl = "http://" + Request.Url.Authority + "/uzersSina/paymentCallback.aspx?orderId=" + orderId;

        string authority, message;
        bool ok = ZarinpalHelper.RequestPayment(totalAmount, "پرداخت سفارش شماره " + orderId, callbackUrl, mobile, out authority, out message);

        if (ok)
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            {
                string upd = "UPDATE Orders SET Authority = @Authority WHERE OrderId = @OrderId";
                using (SqlCommand cmd = new SqlCommand(upd, conn))
                {
                    cmd.Parameters.AddWithValue("@Authority", authority);
                    cmd.Parameters.AddWithValue("@OrderId", orderId);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
            }

            Response.Redirect(ZarinpalHelper.GetStartPayUrl(authority));
        }
        else
        {
            ShowError("اتصال به درگاه پرداخت با مشکل مواجه شد. " + message);
        }
    }

    private void ShowError(string msg)
    {
        PanelError.Visible = true;
        LiteralErrorMsg.Text = msg;
    }
}
