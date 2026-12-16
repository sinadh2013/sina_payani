//<%--شروع سی اس برند--%>
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.HtmlControls;
using System.Globalization;

public partial class admin_Default : System.Web.UI.Page
{
    private const int BrandRequiredSize = 500;

    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void Button1_Click(object sender, EventArgs e)
    {
        SqlDataSource1.Insert();
        GridView1.DataBind();
    }

    protected string GetBrandImageUrl(object imageFileName)
    {
        if (imageFileName == null || imageFileName == DBNull.Value || string.IsNullOrEmpty(imageFileName.ToString()))
        {
            return ResolveUrl("~/images/no-image.png");
        }
        return ResolveUrl("~/images/brands/" + imageFileName);
    }

    protected void GridView1_RowDataBound(object sender, GridViewRowEventArgs e)
    {
        if ((e.Row.RowState & DataControlRowState.Edit) > 0)
        {
            string profilename;
            if (User.Identity.IsAuthenticated)
            {
                profilename = User.Identity.Name;
            }
            else
            {
                profilename = "ناشناس";
            }

            TextBox tb_updator = (TextBox)e.Row.FindControl("TextBox_updator");
            if (tb_updator != null)
                tb_updator.Text = profilename;

            TextBox tb_miladi = (TextBox)e.Row.FindControl("TextBox_updateTime_miladi");
            if (tb_miladi != null)
                tb_miladi.Text = DateTime.Now.ToString();

            TextBox tb_shamsi = (TextBox)e.Row.FindControl("TextBox_updateTime_shamsi");
            if (tb_shamsi != null)
            {
                PersianCalendar pc = new PersianCalendar();
                DateTime now = DateTime.Now;
                tb_shamsi.Text = string.Format("{0:0000}/{1:00}/{2:00}",
                    pc.GetYear(now), pc.GetMonth(now), pc.GetDayOfMonth(now));
            }
        }
    }

    protected void GridView1_RowUpdating(object sender, GridViewUpdateEventArgs e)
    {
        GridViewRow row = GridView1.Rows[e.RowIndex];
        FileUpload fileUpload = (FileUpload)row.FindControl("FileUploadBrandImage");
        HtmlInputHidden hiddenCropped = (HtmlInputHidden)row.FindControl("HiddenFieldCroppedBrandImage");
        Label lblCurrent = (Label)row.FindControl("Label_CurrentBrandImage");

        // حالت ۱: عکس توی مرورگر برش خورده (base64 توی HiddenField هست)
        if (hiddenCropped != null && !string.IsNullOrEmpty(hiddenCropped.Value))
        {
            byte[] imageBytes;
            try
            {
                string dataUrl = hiddenCropped.Value;
                int commaIndex = dataUrl.IndexOf(',');
                string base64Data = (commaIndex >= 0) ? dataUrl.Substring(commaIndex + 1) : dataUrl;
                imageBytes = Convert.FromBase64String(base64Data);
            }
            catch (FormatException)
            {
                ShowMsg("خطا در پردازش تصویر برش‌خورده. دوباره تلاش کنید.", false);
                e.Cancel = true;
                return;
            }

            using (MemoryStream ms = new MemoryStream(imageBytes))
            using (System.Drawing.Image img = System.Drawing.Image.FromStream(ms))
            {
                if (img.Width != BrandRequiredSize || img.Height != BrandRequiredSize)
                {
                    ShowMsg("تصویر برش‌خورده سایز درستی ندارد. دوباره تلاش کنید.", false);
                    e.Cancel = true;
                    return;
                }
            }

            string folderPath = Server.MapPath("~/images/brands/");
            if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);

            string newFileName = Guid.NewGuid().ToString() + ".png";
            File.WriteAllBytes(Path.Combine(folderPath, newFileName), imageBytes);

            e.NewValues["BrandImage"] = newFileName;
            return;
        }

        // حالت ۲: عکس مستقیم و از قبل با سایز درست آپلود شده (بدون نیاز به برش)
        if (fileUpload != null && fileUpload.HasFile)
        {
            int imgWidth, imgHeight;
            try
            {
                using (System.Drawing.Image img = System.Drawing.Image.FromStream(fileUpload.PostedFile.InputStream))
                {
                    imgWidth = img.Width;
                    imgHeight = img.Height;
                }
            }
            catch
            {
                ShowMsg("فایل انتخاب‌شده یک تصویر معتبر نیست.", false);
                e.Cancel = true;
                return;
            }

            if (imgWidth != BrandRequiredSize || imgHeight != BrandRequiredSize)
            {
                ShowMsg(string.Format("سایز درست نیست ({0}×{1}). از دکمه‌ی انتخاب فایل دوباره استفاده کن تا پنجره‌ی برش باز شود.", imgWidth, imgHeight), false);
                e.Cancel = true;
                return;
            }

            string folderPath = Server.MapPath("~/images/brands/");
            if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);

            string ext = Path.GetExtension(fileUpload.FileName);
            string newFileName = Guid.NewGuid().ToString() + ext;

            fileUpload.PostedFile.InputStream.Position = 0;
            fileUpload.SaveAs(Path.Combine(folderPath, newFileName));

            e.NewValues["BrandImage"] = newFileName;
            return;
        }

        // حالت ۳: عکس جدیدی انتخاب نشده، عکس قبلی رو نگه دار
        e.NewValues["BrandImage"] = (lblCurrent != null) ? lblCurrent.Text : e.OldValues["BrandImage"];
    }

    private void ShowMsg(string text, bool success)
    {
        LabelMsg.Text = text;
        LabelMsg.CssClass = "msg-box " + (success ? "msg-success" : "msg-error");
        LabelMsg.Visible = true;
    }
}
//<%--پایان سی اس برند--%>