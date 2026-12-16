using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;

public partial class admin_homeSectionsAdmin : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Page.IsPostBack)
        {
            BindSections();
            SyncFieldVisibility(); // نمایش اولیه‌ی درست فیلدها، سمت سرور (مطمئن‌تر از فقط جاوااسکریپت)
        }
    }

    // این متد نمایش/مخفی‌بودن هر بلوک از فرم رو بر اساس نوع انتخاب‌شده، سمت سرور تعیین می‌کنه
    // تا مستقل از جاوااسکریپت هم درست کار کنه (رفع باگ "سایز رو نمی‌گیره")
    private void SyncFieldVisibility()
    {
        string type = DropDownSectionType.SelectedValue;

        fieldsProductRow.Attributes["style"] = (type == "ProductRow") ? "display:flex;" : "display:none;";
        fieldLinkUrl.Attributes["style"] = (type == "ProductRow") ? "display:block;" : "display:none;";
        fieldsBannerSize.Attributes["style"] = (type == "Banner") ? "display:flex;" : "display:none;";
        fieldTextBlockBody.Attributes["style"] = (type == "TextBlock") ? "display:block;" : "display:none;";
        fieldCustomHtml.Attributes["style"] = (type == "CustomHtml") ? "display:block;" : "display:none;";
    }

    private void BindSections()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT * FROM HomeSections ORDER BY DisplayOrder";
            using (SqlDataAdapter da = new SqlDataAdapter(q, conn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                RepeaterSections.DataSource = dt;
                RepeaterSections.DataBind();
            }
        }
    }

    protected string GetTypeLabel(string type)
    {
        switch (type)
        {
            case "Banner": return "بنر";
            case "ProductRow": return "ردیف محصولات";
            case "BrandsRow": return "ردیف برندها";
            case "TextBlock": return "متن ساده";
            case "CustomHtml": return "بلوک سفارشی";
            default: return type;
        }
    }

    protected string GetDetailsText(string type, object sourceFilter, object bw, object bh, object bpr)
    {
        if (type == "ProductRow")
        {
            string sf = (sourceFilter != null && sourceFilter != DBNull.Value) ? sourceFilter.ToString() : "";
            switch (sf)
            {
                case "Discounted": return "منبع: تخفیف‌دارها";
                case "TopDiscount": return "منبع: بیشترین تخفیف";
                case "Featured": return "منبع: منتخب ادمین";
                case "BestSellers": return "منبع: پرفروش‌ترین‌ها";
                case "Newest": return "منبع: جدیدترین‌ها";
            }
        }
        if (type == "Banner")
        {
            string w = (bw != null && bw != DBNull.Value) ? bw.ToString() : "?";
            string h = (bh != null && bh != DBNull.Value) ? bh.ToString() : "?";
            int perRow = (bpr != null && bpr != DBNull.Value) ? Convert.ToInt32(bpr) : 1;
            string modeText = (perRow <= 1) ? "اسلایدر متحرک" : perRow + " بنر کنار هم (ثابت)";
            return "سایز هر بنر: " + w + "×" + h + " | " + modeText;
        }
        if (type == "BrandsRow") return "همه‌ی برندهای فعال";
        if (type == "TextBlock") return "متن دلخواه";
        if (type == "CustomHtml") return "محتوای دستی";
        return "";
    }

    protected void ButtonAddSection_Click(object sender, EventArgs e)
    {
        string type = DropDownSectionType.SelectedValue;
        string title = TextBoxTitle.Text.Trim();
        string icon = TextBoxIcon.Text.Trim();
        string sourceFilter = DropDownSourceFilter.SelectedValue;
        string linkUrl = TextBoxLinkUrl.Text.Trim();
        string customHtml = TextBoxCustomHtml.Text;
        string textBlockBody = TextBoxTextBlockBody.Text;
        int editingId = Convert.ToInt32(HiddenFieldEditingId.Value);

        if (type == "ProductRow" && string.IsNullOrEmpty(title))
        {
            ShowMsg("برای ردیف محصولات، عنوان الزامیه.", false);
            BindSections();
            SyncFieldVisibility();
            return;
        }
        if (type == "CustomHtml" && string.IsNullOrEmpty(customHtml))
        {
            ShowMsg("برای بلوک سفارشی، محتوای HTML رو وارد کن.", false);
            BindSections();
            SyncFieldVisibility();
            return;
        }
        if (type == "TextBlock" && string.IsNullOrEmpty(title) && string.IsNullOrEmpty(textBlockBody))
        {
            ShowMsg("برای متن ساده، حداقل تیتر یا متن رو پر کن.", false);
            BindSections();
            SyncFieldVisibility();
            return;
        }

        int? bannerWidth = null, bannerHeight = null;
        int bannersPerRow = 1;
        if (type == "Banner")
        {
            int w, h;
            // اعتبارسنجی قطعی سمت سرور - هیچ‌وقت فقط به چک جاوااسکریپت اعتماد نکن
            if (!int.TryParse(TextBoxBannerWidth.Text.Trim(), out w) || !int.TryParse(TextBoxBannerHeight.Text.Trim(), out h) || w <= 0 || h <= 0)
            {
                ShowMsg("برای بنر، عرض و ارتفاع (سایز) رو با عدد درست وارد کن. این فیلد اجباریه.", false);
                BindSections();
                SyncFieldVisibility();
                return;
            }
            bannerWidth = w;
            bannerHeight = h;
            int.TryParse(DropDownBannersPerRow.SelectedValue, out bannersPerRow);
            if (bannersPerRow < 1 || bannersPerRow > 4) bannersPerRow = 1;
        }

        string contentToStore = (type == "TextBlock") ? textBlockBody : customHtml;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();

            if (editingId > 0)
            {
                string q = @"UPDATE HomeSections SET
                                SectionType = @Type, Title = @Title, Icon = @Icon, SourceFilter = @SourceFilter,
                                LinkUrl = @LinkUrl, CustomHtmlContent = @Content, BannerWidth = @BW, BannerHeight = @BH,
                                BannersPerRow = @BPR
                             WHERE SectionId = @Id";
                using (SqlCommand cmd = new SqlCommand(q, conn))
                {
                    cmd.Parameters.AddWithValue("@Type", type);
                    cmd.Parameters.AddWithValue("@Title", string.IsNullOrEmpty(title) ? (object)DBNull.Value : title);
                    cmd.Parameters.AddWithValue("@Icon", string.IsNullOrEmpty(icon) ? (object)DBNull.Value : icon);
                    cmd.Parameters.AddWithValue("@SourceFilter", (type == "ProductRow") ? (object)sourceFilter : DBNull.Value);
                    cmd.Parameters.AddWithValue("@LinkUrl", string.IsNullOrEmpty(linkUrl) ? (object)DBNull.Value : linkUrl);
                    cmd.Parameters.AddWithValue("@Content", string.IsNullOrEmpty(contentToStore) ? (object)DBNull.Value : contentToStore);
                    cmd.Parameters.AddWithValue("@BW", (object)bannerWidth ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@BH", (object)bannerHeight ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@BPR", bannersPerRow);
                    cmd.Parameters.AddWithValue("@Id", editingId);
                    cmd.ExecuteNonQuery();
                }
                ShowMsg("بخش با موفقیت به‌روزرسانی شد.", true);
            }
            else
            {
                int nextOrder;
                using (SqlCommand cmdOrder = new SqlCommand("SELECT ISNULL(MAX(DisplayOrder), 0) + 1 FROM HomeSections", conn))
                {
                    nextOrder = (int)cmdOrder.ExecuteScalar();
                }

                string q = @"INSERT INTO HomeSections
                    (SectionType, Title, Icon, SourceFilter, LinkUrl, CustomHtmlContent, DisplayOrder, IsActive, BannerWidth, BannerHeight, BannersPerRow)
                    VALUES (@Type, @Title, @Icon, @SourceFilter, @LinkUrl, @Content, @Order, 1, @BW, @BH, @BPR)";
                using (SqlCommand cmd = new SqlCommand(q, conn))
                {
                    cmd.Parameters.AddWithValue("@Type", type);
                    cmd.Parameters.AddWithValue("@Title", string.IsNullOrEmpty(title) ? (object)DBNull.Value : title);
                    cmd.Parameters.AddWithValue("@Icon", string.IsNullOrEmpty(icon) ? (object)DBNull.Value : icon);
                    cmd.Parameters.AddWithValue("@SourceFilter", (type == "ProductRow") ? (object)sourceFilter : DBNull.Value);
                    cmd.Parameters.AddWithValue("@LinkUrl", string.IsNullOrEmpty(linkUrl) ? (object)DBNull.Value : linkUrl);
                    cmd.Parameters.AddWithValue("@Content", string.IsNullOrEmpty(contentToStore) ? (object)DBNull.Value : contentToStore);
                    cmd.Parameters.AddWithValue("@Order", nextOrder);
                    cmd.Parameters.AddWithValue("@BW", (object)bannerWidth ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@BH", (object)bannerHeight ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@BPR", bannersPerRow);
                    cmd.ExecuteNonQuery();
                }
                ShowMsg("بخش جدید با موفقیت اضافه شد.", true);
            }
        }

        ResetForm();
        BindSections();
        SyncFieldVisibility();
    }

    protected void RepeaterSections_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        int sectionId = Convert.ToInt32(e.CommandArgument);

        if (e.CommandName == "DeleteSection")
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("DELETE FROM HomeSections WHERE SectionId = @id", conn))
            {
                cmd.Parameters.AddWithValue("@id", sectionId);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
            ShowMsg("بخش حذف شد.", true);
        }
        else if (e.CommandName == "ToggleActive")
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            using (SqlCommand cmd = new SqlCommand("UPDATE HomeSections SET IsActive = ~IsActive WHERE SectionId = @id", conn))
            {
                cmd.Parameters.AddWithValue("@id", sectionId);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }
        else if (e.CommandName == "EditSection")
        {
            LoadSectionIntoForm(sectionId);
            SyncFieldVisibility();
            BindSections();
            return;
        }

        BindSections();
        SyncFieldVisibility();
    }

    private void LoadSectionIntoForm(int sectionId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT * FROM HomeSections WHERE SectionId = @id";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@id", sectionId);
                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        string type = r["SectionType"].ToString();
                        DropDownSectionType.SelectedValue = type;
                        TextBoxTitle.Text = (r["Title"] != DBNull.Value) ? r["Title"].ToString() : "";
                        TextBoxIcon.Text = (r["Icon"] != DBNull.Value) ? r["Icon"].ToString() : "";
                        DropDownSourceFilter.SelectedValue = (r["SourceFilter"] != DBNull.Value) ? r["SourceFilter"].ToString() : "Discounted";
                        TextBoxLinkUrl.Text = (r["LinkUrl"] != DBNull.Value) ? r["LinkUrl"].ToString() : "";

                        string content = (r["CustomHtmlContent"] != DBNull.Value) ? r["CustomHtmlContent"].ToString() : "";
                        TextBoxCustomHtml.Text = (type == "CustomHtml") ? content : "";
                        TextBoxTextBlockBody.Text = (type == "TextBlock") ? content : "";

                        TextBoxBannerWidth.Text = (r["BannerWidth"] != DBNull.Value) ? r["BannerWidth"].ToString() : "";
                        TextBoxBannerHeight.Text = (r["BannerHeight"] != DBNull.Value) ? r["BannerHeight"].ToString() : "";

                        string bpr = "1";
                        // SqlDataReader پراپرتی .Table نداره (اون فقط برای DataRow/DataTable معتبره)
                        // برای چک کردن وجود یه ستون، باید بین اسم فیلدهای واقعی reader بگردیم
                        if (HasColumn(r, "BannersPerRow") && r["BannersPerRow"] != DBNull.Value)
                        {
                            bpr = r["BannersPerRow"].ToString();
                        }
                        DropDownBannersPerRow.SelectedValue = bpr;

                        HiddenFieldEditingId.Value = sectionId.ToString();
                    }
                }
            }
        }

        ButtonAddSection.Text = "💾 ذخیره تغییرات";
        ButtonCancelEdit.Visible = true;
        LabelEditingBadge.Visible = true;
        addSectionFormBox.Attributes["class"] = "add-section-form editing-mode";
    }

    // بررسی می‌کنه آیا ستونی با این اسم توی نتیجه‌ی کوئری SqlDataReader وجود داره یا نه
    private bool HasColumn(SqlDataReader reader, string columnName)
    {
        for (int i = 0; i < reader.FieldCount; i++)
        {
            if (string.Equals(reader.GetName(i), columnName, StringComparison.OrdinalIgnoreCase))
            {
                return true;
            }
        }
        return false;
    }

    protected void ButtonCancelEdit_Click(object sender, EventArgs e)
    {
        ResetForm();
        BindSections();
        SyncFieldVisibility();
    }

    private void ResetForm()
    {
        HiddenFieldEditingId.Value = "0";
        TextBoxTitle.Text = "";
        TextBoxIcon.Text = "";
        TextBoxLinkUrl.Text = "";
        TextBoxCustomHtml.Text = "";
        TextBoxTextBlockBody.Text = "";
        TextBoxBannerWidth.Text = "";
        TextBoxBannerHeight.Text = "";
        DropDownSectionType.SelectedIndex = 0;
        DropDownSourceFilter.SelectedIndex = 0;
        DropDownBannersPerRow.SelectedValue = "1";

        ButtonAddSection.Text = "+ افزودن بخش";
        ButtonCancelEdit.Visible = false;
        LabelEditingBadge.Visible = false;
        addSectionFormBox.Attributes["class"] = "add-section-form";
    }

    protected void ButtonSaveOrder_Click(object sender, EventArgs e)
    {
        string orderCsv = HiddenFieldOrder.Value;
        if (!string.IsNullOrEmpty(orderCsv))
        {
            string[] ids = orderCsv.Split(',');
            using (SqlConnection conn = new SqlConnection(ConnStr))
            {
                conn.Open();
                for (int i = 0; i < ids.Length; i++)
                {
                    int sectionId;
                    if (!int.TryParse(ids[i], out sectionId)) continue;

                    using (SqlCommand cmd = new SqlCommand("UPDATE HomeSections SET DisplayOrder = @o WHERE SectionId = @id", conn))
                    {
                        cmd.Parameters.AddWithValue("@o", i + 1);
                        cmd.Parameters.AddWithValue("@id", sectionId);
                        cmd.ExecuteNonQuery();
                    }
                }
            }
            ShowMsg("ترتیب بخش‌ها با موفقیت ذخیره شد.", true);
        }

        BindSections();
        SyncFieldVisibility();
    }

    private void ShowMsg(string text, bool success)
    {
        LabelMsg.Text = text;
        LabelMsg.CssClass = "msg-box " + (success ? "msg-success" : "msg-error");
        LabelMsg.Visible = true;
    }
}