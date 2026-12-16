using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_pinnedProductsAdmin : System.Web.UI.Page
{
    private const int MaxPinnedCount = 12;

    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Page.IsPostBack)
        {
            UpdateCounter();
        }
    }

    private int GetPinnedCount()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT COUNT(*) FROM mahsoolat WHERE IsFeatured = 1";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                conn.Open();
                return (int)cmd.ExecuteScalar();
            }
        }
    }

    private void UpdateCounter()
    {
        int count = GetPinnedCount();
        LabelCounter.Text = count + " از " + MaxPinnedCount + " محصول پین‌شده";
        LabelCounter.CssClass = (count >= MaxPinnedCount) ? "pin-counter full" : "pin-counter";
    }

    protected void ButtonSearch_Click(object sender, EventArgs e)
    {
        GridViewProducts.PageIndex = 0;
        GridViewProducts.DataBind();
        UpdateCounter();
    }

    protected void GridViewProducts_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName != "TogglePin") return;

        int productId = Convert.ToInt32(e.CommandArgument);

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();

            // اول وضعیت فعلی همین محصول رو می‌خونیم
            bool isCurrentlyPinned;
            using (SqlCommand cmd = new SqlCommand("SELECT IsFeatured FROM mahsoolat WHERE id = @Id", conn))
            {
                cmd.Parameters.AddWithValue("@Id", productId);
                isCurrentlyPinned = Convert.ToBoolean(cmd.ExecuteScalar());
            }

            if (isCurrentlyPinned)
            {
                // آنپین کردن همیشه مجازه، محدودیتی نداره
                using (SqlCommand cmd = new SqlCommand("UPDATE mahsoolat SET IsFeatured = 0 WHERE id = @Id", conn))
                {
                    cmd.Parameters.AddWithValue("@Id", productId);
                    cmd.ExecuteNonQuery();
                }
                ShowMsg("محصول از لیست پین‌شده‌ها حذف شد.", true);
            }
            else
            {
                // قبل از پین کردن، چک می‌کنیم که از سقف ۱۲ تا رد نشده باشیم
                int currentCount = GetPinnedCount();
                if (currentCount >= MaxPinnedCount)
                {
                    ShowMsg("حداکثر " + MaxPinnedCount + " محصول را می‌توانید پین کنید. ابتدا یکی از موارد فعلی را از پین خارج کنید.", false);
                }
                else
                {
                    using (SqlCommand cmd = new SqlCommand("UPDATE mahsoolat SET IsFeatured = 1 WHERE id = @Id", conn))
                    {
                        cmd.Parameters.AddWithValue("@Id", productId);
                        cmd.ExecuteNonQuery();
                    }
                    ShowMsg("محصول به لیست پین‌شده‌ها اضافه شد.", true);
                }
            }
        }

        GridViewProducts.DataBind();
        UpdateCounter();
    }

    private void ShowMsg(string text, bool success)
    {
        LabelMsg.Text = text;
        LabelMsg.CssClass = "msg-box " + (success ? "msg-success" : "msg-error");
        LabelMsg.Visible = true;
    }
}