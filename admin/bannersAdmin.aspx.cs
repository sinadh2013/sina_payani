using System;
using System.IO;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_bannersAdmin : System.Web.UI.Page
{
    private const int RequiredWidth = 1200;
    private const int RequiredHeight = 400;
    private static readonly string[] AllowedExtensions = { ".jpg", ".jpeg", ".png", ".webp" };

    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void ButtonAddBanner_Click(object sender, EventArgs e)
    {
        // حالت ۱: کاربر توی مرورگر عکس رو برش زده و base64 توی HiddenField هست
        if (!string.IsNullOrEmpty(HiddenFieldCroppedImageData.Value))
        {
            SaveCroppedImage();
            return;
        }

        // حالت ۲: عکس همون سایز اصلی رو مستقیم آپلود کرده (بدون نیاز به برش)
        if (!FileUploadBanner.HasFile)
        {
            ShowMsg("لطفاً یک تصویر انتخاب کنید.", false);
            return;
        }

        // چک پسوند - دفاع سمت سرور
        string extension = Path.GetExtension(FileUploadBanner.FileName).ToLowerInvariant();
        if (!AllowedExtensions.Contains(extension))
        {
            ShowMsg("پسوند فایل مجاز نیست. فقط JPG، JPEG، PNG و WEBP قابل قبول است.", false);
            return;
        }

        int imgWidth, imgHeight;
        try
        {
            using (System.Drawing.Image img = System.Drawing.Image.FromStream(FileUploadBanner.PostedFile.InputStream))
            {
                imgWidth = img.Width;
                imgHeight = img.Height;
            }
        }
        catch
        {
            ShowMsg("فایل انتخاب‌شده یک تصویر معتبر نیست یا آسیب دیده است.", false);
            return;
        }

        if (imgWidth != RequiredWidth || imgHeight != RequiredHeight)
        {
            string msg = string.Format(
                "سایز درست نیست! سایز تصویر شما {0}×{1} است، باید دقیقاً {2}×{3} باشد. از دکمه‌ی انتخاب فایل دوباره استفاده کن تا پنجره‌ی برش باز شود.",
                imgWidth, imgHeight, RequiredWidth, RequiredHeight);
            ShowMsg(msg, false);
            return;
        }

        SaveRawUploadedFile();
    }

    private void SaveRawUploadedFile()
    {
        string folderPath = Server.MapPath("~/images/banners/");
        if (!Directory.Exists(folderPath))
        {
            Directory.CreateDirectory(folderPath);
        }

        string ext = Path.GetExtension(FileUploadBanner.FileName);
        string newFileName = Guid.NewGuid().ToString() + ext;
        string savePath = Path.Combine(folderPath, newFileName);

        FileUploadBanner.PostedFile.InputStream.Position = 0;
        FileUploadBanner.SaveAs(savePath);

        InsertBannerRecord(newFileName);
    }

    private void SaveCroppedImage()
    {
        string dataUrl = HiddenFieldCroppedImageData.Value;
        byte[] imageBytes;

        try
        {
            int commaIndex = dataUrl.IndexOf(',');
            string base64Data = (commaIndex >= 0) ? dataUrl.Substring(commaIndex + 1) : dataUrl;
            imageBytes = Convert.FromBase64String(base64Data);
        }
        catch (FormatException)
        {
            ShowMsg("خطا در پردازش تصویر برش‌خورده. دوباره تلاش کنید.", false);
            return;
        }

        using (MemoryStream ms = new MemoryStream(imageBytes))
        using (System.Drawing.Image img = System.Drawing.Image.FromStream(ms))
        {
            if (img.Width != RequiredWidth || img.Height != RequiredHeight)
            {
                ShowMsg("تصویر برش‌خورده سایز درستی ندارد. دوباره تلاش کنید.", false);
                return;
            }
        }

        string folderPath2 = Server.MapPath("~/images/banners/");
        if (!Directory.Exists(folderPath2))
        {
            Directory.CreateDirectory(folderPath2);
        }

        string newFileName2 = Guid.NewGuid().ToString() + ".png";
        string savePath2 = Path.Combine(folderPath2, newFileName2);
        File.WriteAllBytes(savePath2, imageBytes);

        InsertBannerRecord(newFileName2);
    }

    private void InsertBannerRecord(string fileName)
    {
        SqlDataSourceBanners.InsertParameters["ImageFileName"].DefaultValue = fileName;
        SqlDataSourceBanners.InsertParameters["LinkUrl"].DefaultValue = TextBoxLinkUrl.Text.Trim();
        SqlDataSourceBanners.InsertParameters["DisplayOrder"].DefaultValue =
            string.IsNullOrEmpty(TextBoxOrder.Text.Trim()) ? "0" : TextBoxOrder.Text.Trim();
        SqlDataSourceBanners.Insert();

        GridViewBanners.DataBind();
        TextBoxLinkUrl.Text = "";
        TextBoxOrder.Text = "";
        HiddenFieldCroppedImageData.Value = "";
        ShowMsg("بنر با موفقیت اضافه شد.", true);
    }

    protected void GridViewBanners_RowDeleting(object sender, GridViewDeleteEventArgs e)
    {
        GridViewRow row = GridViewBanners.Rows[e.RowIndex];
        Label lblImg = (Label)row.FindControl("LabelImageFileNameHidden");
        if (lblImg != null && !string.IsNullOrEmpty(lblImg.Text))
        {
            string path = Server.MapPath("~/images/banners/" + lblImg.Text);
            if (File.Exists(path))
            {
                File.Delete(path);
            }
        }
    }

    private void ShowMsg(string text, bool success)
    {
        LabelMsg.Text = text;
        LabelMsg.CssClass = "msg-box " + (success ? "msg-success" : "msg-error");
        LabelMsg.Visible = true;
    }
}