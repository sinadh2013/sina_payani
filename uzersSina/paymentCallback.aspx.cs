using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

public partial class uzersSina_paymentCallback : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Page.IsPostBack) return;

        int orderId;
        if (!int.TryParse(Request.QueryString["orderId"], out orderId))
        {
            ShowFail("سفارش نامعتبر است.");
            return;
        }

        string status = Request.QueryString["Status"];
        string authorityFromGateway = Request.QueryString["Authority"];

        decimal totalAmount = 0;
        string savedAuthority = "";
        string currentStatus = "";

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT TotalAmount, Authority, PaymentStatus FROM Orders WHERE OrderId = @OrderId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@OrderId", orderId);
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        totalAmount = Convert.ToDecimal(reader["TotalAmount"]);
                        savedAuthority = reader["Authority"].ToString();
                        currentStatus = reader["PaymentStatus"].ToString();
                    }
                    else
                    {
                        ShowFail("سفارش پیدا نشد.");
                        return;
                    }
                }
            }
        }

        if (currentStatus == "Paid")
        {
            ShowSuccess("قبلاً ثبت شده", orderId);
            return;
        }

        if (string.IsNullOrEmpty(authorityFromGateway) || authorityFromGateway != savedAuthority)
        {
            MarkOrderFailed(orderId);
            ShowFail("تراکنش معتبر نیست.");
            return;
        }

        if (status != "OK")
        {
            MarkOrderFailed(orderId);
            ShowFail("پرداخت توسط شما لغو شد یا ناموفق بود.");
            return;
        }

        string refId, message;
        bool verified = ZarinpalHelper.VerifyPayment(totalAmount, savedAuthority, out refId, out message);

        if (verified)
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            {
                conn.Open();
                using (SqlTransaction tran = conn.BeginTransaction())
                {
                    try
                    {
                        // ثبت وضعیت پرداخت‌شده
                        string upd = @"UPDATE Orders SET PaymentStatus = 'Paid', RefId = @RefId, PaymentTime = GETDATE()
                                       WHERE OrderId = @OrderId";
                        using (SqlCommand cmd = new SqlCommand(upd, conn, tran))
                        {
                            cmd.Parameters.AddWithValue("@RefId", refId);
                            cmd.Parameters.AddWithValue("@OrderId", orderId);
                            cmd.ExecuteNonQuery();
                        }

                        // --- کم کردن موجودی برای هر کالای این سفارش ---
                        string itemsQuery = "SELECT ProductId, Quantity FROM OrderItems WHERE OrderId = @OrderId";
                        DataTable itemsTable = new DataTable();
                        using (SqlCommand cmd = new SqlCommand(itemsQuery, conn, tran))
                        {
                            cmd.Parameters.AddWithValue("@OrderId", orderId);
                            using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                            {
                                da.Fill(itemsTable);
                            }
                        }

                        foreach (DataRow row in itemsTable.Rows)
                        {
                            int productId = Convert.ToInt32(row["ProductId"]);
                            int quantity = Convert.ToInt32(row["Quantity"]);

                            // موجودی فقط تا صفر کم می‌شود، هیچ‌وقت منفی نمی‌شود
                            string decreaseStock = @"UPDATE mahsoolat
                                                      SET kalaMojoodi = CASE
                                                          WHEN kalaMojoodi >= @Qty THEN kalaMojoodi - @Qty
                                                          ELSE 0
                                                      END
                                                      WHERE id = @ProductId";
                            using (SqlCommand cmd = new SqlCommand(decreaseStock, conn, tran))
                            {
                                cmd.Parameters.AddWithValue("@Qty", quantity);
                                cmd.Parameters.AddWithValue("@ProductId", productId);
                                cmd.ExecuteNonQuery();
                            }
                        }

                        tran.Commit();
                    }
                    catch
                    {
                        tran.Rollback();
                        ShowFail("خطایی در ثبت سفارش رخ داد.");
                        return;
                    }
                }
            }

            Session["CartItems"] = null;
            ClearPersistedCartSafe();
            ShowSuccess(refId, orderId);
        }
        else
        {
            MarkOrderFailed(orderId);
            ShowFail(message);
        }
    }

    private void MarkOrderFailed(int orderId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string upd = "UPDATE Orders SET PaymentStatus = 'Failed' WHERE OrderId = @OrderId";
            using (SqlCommand cmd = new SqlCommand(upd, conn))
            {
                cmd.Parameters.AddWithValue("@OrderId", orderId);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }
    }

    private void ShowSuccess(string refId, int orderId)
    {
        PanelSuccess.Visible = true;
        PanelFail.Visible = false;
        LiteralRefId.Text = Server.HtmlEncode(refId);
        HyperLinkInvoice.NavigateUrl = "~/uzersSina/invoice.aspx?orderId=" + orderId;
    }

    private void ShowFail(string msg)
    {
        PanelFail.Visible = true;
        PanelSuccess.Visible = false;
        LiteralFailMsg.Text = msg;
    }

    private void ClearPersistedCartSafe()
    {
        if (!Request.IsAuthenticated) return;
        try
        {
            Guid userId = (Guid)System.Web.Security.Membership.GetUser().ProviderUserKey;
            StatsHelper.ClearCartInDb(userId);
        }
        catch
        {
            // ثبت آمار نباید مانع نمایش موفقیت پرداخت بشه
        }
    }
}