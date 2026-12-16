using System;
using System.Collections.Generic;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;

public partial class admin_homeSectionBanners : System.Web.UI.Page
{
    public int SectionId { get; private set; }
    public int SectionWidth { get; private set; }
    public int SectionHeight { get; private set; }
    public int BannersPerRow { get; private set; }
    public int EffectiveWidth { get; private set; }
    public int EffectiveHeight { get; private set; }

    protected void Page_Load(object sender, EventArgs e)
    {
        int sectionId;
        int.TryParse(Request.QueryString["sectionId"], out sectionId);
        SectionId = sectionId;

        LoadSectionSize();
        if (!Page.IsPostBack)
        {
            SetSlotVisibility();
        }
    }

    private void LoadSectionSize()
    {
        SectionWidth = 1200;
        SectionHeight = 400;
        BannersPerRow = 1;

        using (System.Data.SqlClient.SqlConnection conn = new System.Data.SqlClient.SqlConnection(
            System.Configuration.ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString))
        {
            string q = "SELECT BannerWidth, BannerHeight, BannersPerRow FROM HomeSections WHERE SectionId = @id";
            using (System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@id", SectionId);
                conn.Open();
                using (System.Data.SqlClient.SqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        if (r["BannerWidth"] != DBNull.Value) SectionWidth = Convert.ToInt32(r["BannerWidth"]);
                        if (r["BannerHeight"] != DBNull.Value) SectionHeight = Convert.ToInt32(r["BannerHeight"]);
                        if (HasColumn(r, "BannersPerRow") && r["BannersPerRow"] != DBNull.Value)
                        {
                            BannersPerRow = Convert.ToInt32(r["BannersPerRow"]);
                        }
                    }
                }
            }
        }

        if (BannersPerRow < 1) BannersPerRow = 1;
        if (BannersPerRow > 4) BannersPerRow = 4;

        EffectiveWidth = SectionWidth / BannersPerRow;
        EffectiveHeight = SectionHeight;
    }

    private bool HasColumn(System.Data.SqlClient.SqlDataReader reader, string columnName)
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

    // فقط به تعداد BannersPerRow، جای آپلود (اسلات) نشون داده می‌شه؛ بقیه مخفی می‌مونن
    private void SetSlotVisibility()
    {
        slot1.Attributes["style"] = (BannersPerRow >= 1) ? "" : "display:none;";
        slot2.Attributes["style"] = (BannersPerRow >= 2) ? "" : "display:none;";
        slot3.Attributes["style"] = (BannersPerRow >= 3) ? "" : "display:none;";
        slot4.Attributes["style"] = (BannersPerRow >= 4) ? "" : "display:none;";
    }

    protected void ButtonAddBanner_Click(object sender, EventArgs e)
    {
        SetSlotVisibility();

        // برای هر اسلات فعال، عکس (برش‌خورده یا خام با سایز درست) رو استخراج می‌کنیم
        // اگه حتی یکیشون کم باشه، اصلاً چیزی ذخیره نمی‌شه - چون این گروه باید دقیقاً
        // به تعداد BannersPerRow عکس داشته باشه تا کامل و درست نمایش داده بشه
        List<byte[]> imagesToSave = new List<byte[]>();
        List<string> imagesRawExt = new List<string>(); // اگه مسیر خام (بدون برش) بود، پسوندش رو نگه می‌داریم

        for (int slotIndex = 1; slotIndex <= BannersPerRow; slotIndex++)
        {
            HtmlInputHidden hf = GetSlotHiddenField(slotIndex);
            FileUpload fu = GetSlotFileUpload(slotIndex);

            if (hf != null && !string.IsNullOrEmpty(hf.Value))
            {
                byte[] bytes;
                if (!TryDecodeCropped(hf.Value, EffectiveWidth, EffectiveHeight, out bytes))
                {
                    ShowMsg(string.Format("تصویر برش‌خورده‌ی اسلات {0} سایز درستی نداره. دوباره تلاش کن.", slotIndex), false);
                    return;
                }
                imagesToSave.Add(bytes);
                imagesRawExt.Add(null); // یعنی از برش اومده، همیشه PNG ذخیره می‌شه
            }
            else if (fu != null && fu.HasFile)
            {
                int w, h;
                try
                {
                    using (System.Drawing.Image img = System.Drawing.Image.FromStream(fu.PostedFile.InputStream))
                    {
                        w = img.Width;
                        h = img.Height;
                    }
                }
                catch
                {
                    ShowMsg(string.Format("فایل اسلات {0} یک تصویر معتبر نیست.", slotIndex), false);
                    return;
                }

                if (w != EffectiveWidth || h != EffectiveHeight)
                {
                    ShowMsg(string.Format("سایز عکس اسلات {0} درست نیست ({1}×{2})، باید دقیقاً {3}×{4} باشه.",
                        slotIndex, w, h, EffectiveWidth, EffectiveHeight), false);
                    return;
                }

                fu.PostedFile.InputStream.Position = 0;
                using (MemoryStream ms = new MemoryStream())
                {
                    fu.PostedFile.InputStream.CopyTo(ms);
                    imagesToSave.Add(ms.ToArray());
                }
                imagesRawExt.Add(Path.GetExtension(fu.FileName));
            }
            else
            {
                ShowMsg(string.Format("عکس اسلات {0} از {1} رو انتخاب نکردی. برای این بخش، تعداد عکس‌ها باید دقیقاً {1} تا باشه.", slotIndex, BannersPerRow), false);
                return;
            }
        }

        // همه‌ی اسلات‌ها معتبر بودن -> حالا واقعاً ذخیره می‌کنیم
        string folderPath = Server.MapPath("~/images/banners/");
        if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);

        int nextOrder = GetNextDisplayOrder();

        for (int i = 0; i < imagesToSave.Count; i++)
        {
            string ext = imagesRawExt[i] ?? ".png";
            string fileName = Guid.NewGuid().ToString() + ext;
            File.WriteAllBytes(Path.Combine(folderPath, fileName), imagesToSave[i]);
            InsertBannerRecord(fileName, nextOrder + i);
        }

        ClearAllSlots();
        GridViewBanners.DataBind();
        ShowMsg(string.Format("{0} بنر با موفقیت اضافه شد.", imagesToSave.Count), true);
    }

    private bool TryDecodeCropped(string dataUrl, int requiredW, int requiredH, out byte[] bytes)
    {
        bytes = null;
        try
        {
            int commaIndex = dataUrl.IndexOf(',');
            string base64Data = (commaIndex >= 0) ? dataUrl.Substring(commaIndex + 1) : dataUrl;
            bytes = Convert.FromBase64String(base64Data);
        }
        catch (FormatException)
        {
            return false;
        }

        using (MemoryStream ms = new MemoryStream(bytes))
        using (System.Drawing.Image img = System.Drawing.Image.FromStream(ms))
        {
            if (img.Width != requiredW || img.Height != requiredH)
            {
                return false;
            }
        }
        return true;
    }

    private HtmlInputHidden GetSlotHiddenField(int slotIndex)
    {
        switch (slotIndex)
        {
            case 1: return HiddenFieldCroppedSlot1;
            case 2: return HiddenFieldCroppedSlot2;
            case 3: return HiddenFieldCroppedSlot3;
            case 4: return HiddenFieldCroppedSlot4;
        }
        return null;
    }

    private FileUpload GetSlotFileUpload(int slotIndex)
    {
        switch (slotIndex)
        {
            case 1: return FileUploadSlot1;
            case 2: return FileUploadSlot2;
            case 3: return FileUploadSlot3;
            case 4: return FileUploadSlot4;
        }
        return null;
    }

    private void ClearAllSlots()
    {
        HiddenFieldCroppedSlot1.Value = "";
        HiddenFieldCroppedSlot2.Value = "";
        HiddenFieldCroppedSlot3.Value = "";
        HiddenFieldCroppedSlot4.Value = "";
        TextBoxLinkUrl.Text = "";
        TextBoxOrder.Text = "";
    }

    private int GetNextDisplayOrder()
    {
        using (System.Data.SqlClient.SqlConnection conn = new System.Data.SqlClient.SqlConnection(
            System.Configuration.ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString))
        {
            string q = "SELECT ISNULL(MAX(DisplayOrder), 0) + 1 FROM Banners WHERE HomeSectionId = @SectionId";
            using (System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@SectionId", SectionId);
                conn.Open();
                object result = cmd.ExecuteScalar();
                if (!string.IsNullOrEmpty(TextBoxOrder.Text.Trim()))
                {
                    int manual;
                    if (int.TryParse(TextBoxOrder.Text.Trim(), out manual)) return manual;
                }
                return Convert.ToInt32(result);
            }
        }
    }

    private void InsertBannerRecord(string fileName, int displayOrder)
    {
        using (System.Data.SqlClient.SqlConnection conn = new System.Data.SqlClient.SqlConnection(
            System.Configuration.ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString))
        {
            string q = "INSERT INTO Banners (ImageFileName, LinkUrl, DisplayOrder, HomeSectionId) VALUES (@Img, @Link, @Order, @SectionId)";
            using (System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@Img", fileName);
                cmd.Parameters.AddWithValue("@Link", TextBoxLinkUrl.Text.Trim());
                cmd.Parameters.AddWithValue("@Order", displayOrder);
                cmd.Parameters.AddWithValue("@SectionId", SectionId);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }
    }

    protected void GridViewBanners_RowDeleting(object sender, GridViewDeleteEventArgs e)
    {
        GridViewRow row = GridViewBanners.Rows[e.RowIndex];
        Label lblImg = (Label)row.FindControl("LabelImageFileNameHidden");
        if (lblImg != null && !string.IsNullOrEmpty(lblImg.Text))
        {
            string path = Server.MapPath("~/images/banners/" + lblImg.Text);
            if (File.Exists(path)) File.Delete(path);
        }
    }

    private void ShowMsg(string text, bool success)
    {
        LabelMsg.Text = text;
        LabelMsg.CssClass = "msg-box " + (success ? "msg-success" : "msg-error");
        LabelMsg.Visible = true;
    }
}