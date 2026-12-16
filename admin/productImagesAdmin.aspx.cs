using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_productImagesAdmin : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    public int ProductId { get; private set; }

    protected void Page_Load(object sender, EventArgs e)
    {
        int productId;
        if (!int.TryParse(Request.QueryString["productId"], out productId))
        {
            Response.Redirect("mahsoolat.aspx");
            return;
        }
        ProductId = productId;

        if (!Page.IsPostBack)
        {
            LoadProductName();
            BindGallery();
        }
    }

    private void LoadProductName()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT kalaName FROM mahsoolat WHERE id = @id";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@id", ProductId);
                conn.Open();
                object result = cmd.ExecuteScalar();
                LiteralProductName.Text = (result != null) ? result.ToString() : ("#" + ProductId);
            }
        }
    }

    private void BindGallery()
    {
        DataTable dt = new DataTable();
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT ImageId, ImageFileName, IsMain, DisplayOrder
                         FROM ProductImages
                         WHERE ProductId = @ProductId
                         ORDER BY IsMain DESC, DisplayOrder ASC, ImageId ASC";
            using (SqlDataAdapter da = new SqlDataAdapter(q, conn))
            {
                da.SelectCommand.Parameters.AddWithValue("@ProductId", ProductId);
                da.Fill(dt);
            }
        }

        RepeaterGallery.DataSource = dt;
        RepeaterGallery.DataBind();
        LabelEmptyGallery.Visible = dt.Rows.Count == 0;
    }

    protected void ButtonUpload_Click(object sender, EventArgs e)
    {
        if (!FileUploadImages.HasFiles)
        {
            ShowMsg("هیچ فایلی انتخاب نشده.", false);
            return;
        }

        string folderPath = Server.MapPath("~/images/products/");
        if (!Directory.Exists(folderPath))
        {
            Directory.CreateDirectory(folderPath);
        }

        bool galleryWasEmpty = GetImageCount() == 0;
        int nextOrder = GetNextDisplayOrder();
        int addedCount = 0;
        string firstNewFileName = null;

        foreach (HttpPostedFile file in FileUploadImages.PostedFiles)
        {
            if (file == null || file.ContentLength <= 0) continue;

            string ext = Path.GetExtension(file.FileName);
            if (string.IsNullOrEmpty(ext)) continue;

            string allowedExts = ".jpg,.jpeg,.png,.webp,.gif";
            if (allowedExts.IndexOf(ext.ToLower()) < 0)
            {
                ShowMsg("فقط فایل‌های تصویری (jpg, png, webp, gif) مجاز هستند.", false);
                continue;
            }

            string newFileName = Guid.NewGuid().ToString() + ext;
            string savePath = folderPath + newFileName;
            file.SaveAs(savePath);

            bool isMain = galleryWasEmpty && addedCount == 0;
            if (isMain) firstNewFileName = newFileName;

            InsertImageRow(newFileName, isMain, nextOrder + addedCount);
            addedCount++;
        }

        if (addedCount == 0)
        {
            ShowMsg("هیچ تصویر معتبری اضافه نشد.", false);
            return;
        }

        // اگه گالری خالی بود، اولین عکس آپلودشده به‌عنوان عکس اصلی محصول هم ثبت می‌شه
        if (galleryWasEmpty && firstNewFileName != null)
        {
            UpdateProductMainImage(firstNewFileName);
        }

        ShowMsg(addedCount + " تصویر با موفقیت اضافه شد.", true);
        BindGallery();
    }

    protected void RepeaterGallery_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        int imageId = Convert.ToInt32(e.CommandArgument);

        if (e.CommandName == "SetMain")
        {
            SetMainImage(imageId);
            ShowMsg("عکس اصلی محصول به‌روزرسانی شد.", true);
            BindGallery();
        }
        else if (e.CommandName == "DeleteImage")
        {
            DeleteImage(imageId);
            ShowMsg("تصویر حذف شد.", true);
            BindGallery();
        }
    }

    private int GetImageCount()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT COUNT(*) FROM ProductImages WHERE ProductId = @ProductId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@ProductId", ProductId);
                conn.Open();
                return (int)cmd.ExecuteScalar();
            }
        }
    }

    private int GetNextDisplayOrder()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT ISNULL(MAX(DisplayOrder), -1) + 1 FROM ProductImages WHERE ProductId = @ProductId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@ProductId", ProductId);
                conn.Open();
                return (int)cmd.ExecuteScalar();
            }
        }
    }

    private void InsertImageRow(string fileName, bool isMain, int displayOrder)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"INSERT INTO ProductImages (ProductId, ImageFileName, IsMain, DisplayOrder)
                         VALUES (@ProductId, @FileName, @IsMain, @DisplayOrder)";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@ProductId", ProductId);
                cmd.Parameters.AddWithValue("@FileName", fileName);
                cmd.Parameters.AddWithValue("@IsMain", isMain);
                cmd.Parameters.AddWithValue("@DisplayOrder", displayOrder);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }
    }

    private void UpdateProductMainImage(string fileName)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "UPDATE mahsoolat SET kalaPik = @FileName WHERE id = @ProductId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@FileName", fileName);
                cmd.Parameters.AddWithValue("@ProductId", ProductId);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }
    }

    private void SetMainImage(int imageId)
    {
        string fileName = null;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlTransaction tran = conn.BeginTransaction())
            {
                using (SqlCommand cmdClear = new SqlCommand(
                    "UPDATE ProductImages SET IsMain = 0 WHERE ProductId = @ProductId", conn, tran))
                {
                    cmdClear.Parameters.AddWithValue("@ProductId", ProductId);
                    cmdClear.ExecuteNonQuery();
                }

                using (SqlCommand cmdSet = new SqlCommand(
                    "UPDATE ProductImages SET IsMain = 1 WHERE ImageId = @ImageId AND ProductId = @ProductId", conn, tran))
                {
                    cmdSet.Parameters.AddWithValue("@ImageId", imageId);
                    cmdSet.Parameters.AddWithValue("@ProductId", ProductId);
                    cmdSet.ExecuteNonQuery();
                }

                using (SqlCommand cmdGet = new SqlCommand(
                    "SELECT ImageFileName FROM ProductImages WHERE ImageId = @ImageId", conn, tran))
                {
                    cmdGet.Parameters.AddWithValue("@ImageId", imageId);
                    object result = cmdGet.ExecuteScalar();
                    fileName = (result != null) ? result.ToString() : null;
                }

                tran.Commit();
            }
        }

        if (fileName != null)
        {
            UpdateProductMainImage(fileName);
        }
    }

    private void DeleteImage(int imageId)
    {
        string fileName = null;
        bool wasMain = false;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();

            using (SqlCommand cmdGet = new SqlCommand(
                "SELECT ImageFileName, IsMain FROM ProductImages WHERE ImageId = @ImageId AND ProductId = @ProductId", conn))
            {
                cmdGet.Parameters.AddWithValue("@ImageId", imageId);
                cmdGet.Parameters.AddWithValue("@ProductId", ProductId);
                using (SqlDataReader reader = cmdGet.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        fileName = reader["ImageFileName"].ToString();
                        wasMain = Convert.ToBoolean(reader["IsMain"]);
                    }
                }
            }

            if (fileName == null) return;

            using (SqlCommand cmdDel = new SqlCommand(
                "DELETE FROM ProductImages WHERE ImageId = @ImageId", conn))
            {
                cmdDel.Parameters.AddWithValue("@ImageId", imageId);
                cmdDel.ExecuteNonQuery();
            }
        }

        // فایل فیزیکی رو هم پاک می‌کنیم
        string path = Server.MapPath("~/images/products/") + fileName;
        if (File.Exists(path))
        {
            try { File.Delete(path); } catch { /* اگه قفل بود، مهم نیست، فقط رکورد دیتابیس مهمه */ }
        }

        if (wasMain)
        {
            // اگه عکسی که پاک شد، عکس اصلی بود، یکی دیگه رو به‌جاش انتخاب کن
            using (SqlConnection conn = new SqlConnection(ConnStr))
            {
                string q = @"SELECT TOP 1 ImageId, ImageFileName FROM ProductImages
                             WHERE ProductId = @ProductId ORDER BY DisplayOrder ASC, ImageId ASC";
                using (SqlCommand cmd = new SqlCommand(q, conn))
                {
                    cmd.Parameters.AddWithValue("@ProductId", ProductId);
                    conn.Open();
                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            int newMainId = Convert.ToInt32(reader["ImageId"]);
                            reader.Close();
                            SetMainImage(newMainId);
                        }
                        else
                        {
                            // دیگه هیچ عکسی توی گالری نمونده
                            reader.Close();
                            UpdateProductMainImage("");
                        }
                    }
                }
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
