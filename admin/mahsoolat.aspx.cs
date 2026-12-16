//<%--شروع سی اس محصولات--%>
using System;
using System.IO;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Globalization;

public partial class admin_mahsoolat : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void Button1_Click(object sender, EventArgs e)
    {
        int brandId = 0;
        int.TryParse(Request.QueryString["brandId"], out brandId);

        SqlDataSource1.InsertParameters["brandID"].DefaultValue = brandId.ToString();
        SqlDataSource1.Insert();
        GridView1.DataBind();
    }

    protected void GridView1_RowDataBound(object sender, GridViewRowEventArgs e)
    {
        if (e.Row.RowType != DataControlRowType.DataRow) return;

        System.Data.DataRowView drv = e.Row.DataItem as System.Data.DataRowView;
        object priceRefSourceIdRaw = drv != null ? drv["PriceRefSourceId"] : null;
        int? currentLinkedSourceId = (priceRefSourceIdRaw == null || priceRefSourceIdRaw == DBNull.Value)
            ? (int?)null : Convert.ToInt32(priceRefSourceIdRaw);

        if ((e.Row.RowState & DataControlRowState.Edit) > 0)
        {
            string profilename;
            if (User.Identity.IsAuthenticated)
            {
                // اصلاح‌شده: به‌جای Profile.Name از User.Identity.Name استفاده می‌کنیم
                // چون Profile.Name نیاز به تنظیمات Profile Provider توی Web.config داره
                // که در این پروژه تنظیم نشده و همیشه رشته‌ی خالی برمی‌گردوند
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

            DropDownList ddlSource = (DropDownList)e.Row.FindControl("DropDownPriceSource");
            if (ddlSource != null)
            {
                foreach (PriceSourceInfo src in PriceReferenceHelper.GetActiveSources())
                {
                    ddlSource.Items.Add(new ListItem(src.Name, src.SourceId.ToString()));
                }
                if (currentLinkedSourceId.HasValue)
                {
                    ListItem item = ddlSource.Items.FindByValue(currentLinkedSourceId.Value.ToString());
                    if (item != null) ddlSource.SelectedValue = item.Value;
                }
            }
        }
        else
        {
            Label lbl = (Label)e.Row.FindControl("LabelLinkedSource");
            if (lbl != null)
            {
                if (currentLinkedSourceId.HasValue)
                {
                    string name = GetSourceName(currentLinkedSourceId.Value);
                    lbl.Text = "🔗 " + (name ?? "منبع حذف‌شده");
                    lbl.Visible = true;
                }
                else
                {
                    lbl.Text = "قیمت دستی";
                    lbl.Visible = true;
                }
            }
        }
    }

    private string GetSourceName(int sourceId)
    {
        return PriceReferenceHelper.GetSourceNameById(sourceId);
    }

    protected void GridView1_RowUpdating(object sender, GridViewUpdateEventArgs e)
    {
        GridViewRow row = GridView1.Rows[e.RowIndex];
        FileUpload fileUpload1 = (FileUpload)row.FindControl("FileUpload1");

        if (fileUpload1 != null && fileUpload1.HasFile)
        {
            string folderPath = Server.MapPath("~/images/products/");

            if (!Directory.Exists(folderPath))
            {
                Directory.CreateDirectory(folderPath);
            }

            string fileExtension = Path.GetExtension(fileUpload1.FileName);
            string newFileName = Guid.NewGuid().ToString() + fileExtension;
            string savePath = folderPath + newFileName;

            fileUpload1.SaveAs(savePath);
            e.NewValues["kalaPik"] = newFileName;
        }
        else
        {
            Label lbl = (Label)row.FindControl("Label_CurrentImg");
            e.NewValues["kalaPik"] = (lbl != null) ? lbl.Text : e.OldValues["kalaPik"];
        }

        // --- وصل‌کردن قیمت این محصول به یک منبع قیمت خارجی (اختیاری) ---
        DropDownList ddlSource = (DropDownList)row.FindControl("DropDownPriceSource");
        int selectedSourceId = 0;
        if (ddlSource != null)
        {
            int.TryParse(ddlSource.SelectedValue, out selectedSourceId);
        }

        decimal newKalaFee = 0;
        decimal.TryParse(Convert.ToString(e.NewValues["kalaFee"]), out newKalaFee);

        if (selectedSourceId > 0)
        {
            // هر بار که این ردیف با منبع انتخاب‌شده ذخیره بشه، قیمت الان به‌عنوان مبنای جدید ثبت می‌شه
            decimal currentRefValue = PriceReferenceHelper.GetCurrentValue(selectedSourceId);
            e.NewValues["PriceRefSourceId"] = selectedSourceId;
            e.NewValues["PriceRefBaseValue"] = currentRefValue;
            e.NewValues["PriceRefBasePrice"] = newKalaFee;
        }
        else
        {
            e.NewValues["PriceRefSourceId"] = DBNull.Value;
            e.NewValues["PriceRefBaseValue"] = DBNull.Value;
            e.NewValues["PriceRefBasePrice"] = DBNull.Value;
        }

        // --- ثبت توی تاریخچه‌ی قیمت، فقط اگه قیمت واقعاً عوض شده باشه ---
        decimal oldKalaFee = 0;
        decimal.TryParse(Convert.ToString(e.OldValues["kalaFee"]), out oldKalaFee);
        if (oldKalaFee != newKalaFee)
        {
            int productId = Convert.ToInt32(GridView1.DataKeys[e.RowIndex].Value);
            PriceHistoryHelper.LogPriceChange(productId, newKalaFee);
        }
    }
}
//<%--پایان سی اس محصولات--%>