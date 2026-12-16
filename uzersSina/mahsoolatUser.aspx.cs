using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class uzersSina_mahsoolatUser : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string search = Request.QueryString["search"];
        string discounted = Request.QueryString["discounted"];
        string brandId = Request.QueryString["brandId"];

        if (!string.IsNullOrEmpty(search))
        {
            SqlDataSourceProducts.SelectParameters.Clear();
            SqlDataSourceProducts.SelectCommand =
                "SELECT [id], [kalaName], [kalaFee], [kalaPik], [tikTakhfif], [takhfifFee] " +
                "FROM [mahsoolat] WHERE [tikActive] = 1 AND [kalaName] LIKE @SearchTerm";
            SqlDataSourceProducts.SelectParameters.Add("SearchTerm", TypeCode.String, "%" + search + "%");

            FormViewBrandName.Visible = false;
            h2SearchTitle.Visible = true;
            h2SearchTitle.InnerText = "نتایج جستجو برای: «" + search + "»";
            LabelNoProducts.Text = "نتیجه‌ای برای این عبارت پیدا نشد.";
        }
        else if (discounted == "1")
        {
            SqlDataSourceProducts.SelectParameters.Clear();
            SqlDataSourceProducts.SelectCommand =
                "SELECT [id], [kalaName], [kalaFee], [kalaPik], [tikTakhfif], [takhfifFee] " +
                "FROM [mahsoolat] WHERE [tikActive] = 1 AND [tikTakhfif] = 1 ORDER BY [takhfifFee] DESC";

            FormViewBrandName.Visible = false;
            h2SearchTitle.Visible = true;
            h2SearchTitle.InnerText = "همه‌ی محصولات تخفیف‌دار";
            LabelNoProducts.Text = "فعلاً محصول تخفیف‌داری وجود ندارد.";
        }
        else if (string.IsNullOrEmpty(brandId))
        {
            SqlDataSourceProducts.SelectParameters.Clear();
            SqlDataSourceProducts.SelectCommand =
                "SELECT [id], [kalaName], [kalaFee], [kalaPik], [tikTakhfif], [takhfifFee] " +
                "FROM [mahsoolat] WHERE [tikActive] = 1";

            FormViewBrandName.Visible = false;
            h2SearchTitle.Visible = true;
            h2SearchTitle.InnerText = "همه‌ی محصولات";
            LabelNoProducts.Text = "محصولی ثبت نشده است.";
        }

        if (!Page.IsPostBack)
        {
            CheckIfProductsExist();
        }
    }

    private void CheckIfProductsExist()
    {
        System.Data.DataView dv = (System.Data.DataView)SqlDataSourceProducts.Select(DataSourceSelectArguments.Empty);
        if (dv == null || dv.Count == 0)
        {
            LabelNoProducts.Visible = true;
        }
    }

    protected bool IsDiscounted(object val)
    {
        if (val == null || val == DBNull.Value) return false;
        return Convert.ToBoolean(val);
    }

    protected string GetFinalPrice(object price, object hasDiscount, object discountPercent)
    {
        if (price == null || price == DBNull.Value)
        {
            return "0";
        }

        decimal originalPrice = Convert.ToDecimal(price);
        bool isDiscounted = IsDiscounted(hasDiscount);

        if (isDiscounted && discountPercent != null && discountPercent != DBNull.Value)
        {
            decimal percent = Convert.ToDecimal(discountPercent);
            decimal finalPrice = originalPrice - (originalPrice * percent / 100);
            return finalPrice.ToString("N0");
        }

        return originalPrice.ToString("N0");
    }
}