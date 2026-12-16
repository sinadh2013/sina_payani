using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class uzersSina_mahsoolDetails : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Page.IsPostBack)
        {
            LogProductViewSafe();
        }
    }

    private void LogProductViewSafe()
    {
        int productId;
        if (!int.TryParse(Request.QueryString["productId"], out productId)) return;

        try
        {
            Guid? userId = null;
            if (Request.IsAuthenticated)
            {
                userId = (Guid)System.Web.Security.Membership.GetUser().ProviderUserKey;
            }
            StatsHelper.LogProductView(productId, userId);
        }
        catch
        {
            // ثبت آمار نباید باعث خرابیِ صفحه بشه
        }
    }

    // چک می‌کنه آیا محصول بیش از یک عکس توی گالریش داره یا نه (برای مخفی کردن ردیف بندانگشتی‌ها وقتی فقط یک عکس هست)
    protected bool GalleryHasMultipleImages(object productIdObj)
    {
        return ProductGalleryHelper.GetGalleryUrls(productIdObj).Count > 1;
    }

    protected void FormViewProduct_DataBound(object sender, EventArgs e)
    {
        DataRowView row = FormViewProduct.DataItem as DataRowView;
        if (row == null) return;

        Repeater rep = FormViewProduct.FindControl("RepeaterGalleryThumbs") as Repeater;
        if (rep != null)
        {
            List<string> urls = ProductGalleryHelper.GetGalleryUrls(row["id"]);
            rep.DataSource = urls;
            rep.DataBind();
            rep.Visible = urls.Count > 1;
        }
    }

    protected string GetFinalPrice(object price, object hasDiscount, object discountPercent)
    {
        // اگه قیمت NULL باشه، به‌جای کرش کردن، صفر برمی‌گردونیم
        if (price == null || price == DBNull.Value)
        {
            return "0";
        }

        decimal originalPrice = Convert.ToDecimal(price);

        bool isDiscounted = (hasDiscount != null && hasDiscount != DBNull.Value) && Convert.ToBoolean(hasDiscount);

        if (isDiscounted && discountPercent != null && discountPercent != DBNull.Value)
        {
            decimal percent = Convert.ToDecimal(discountPercent);
            decimal finalPrice = originalPrice - (originalPrice * percent / 100);
            return finalPrice.ToString("N0");
        }

        return originalPrice.ToString("N0");
    }

    // متد جدید: چک می‌کنه آیا محصول موجوده یا نه (برای بایند کردن به Enabled دکمه توی aspx)
    protected string GetPriceChartJson(object productIdObj)
    {
        int productId;
        if (!int.TryParse(Convert.ToString(productIdObj), out productId)) return "{}";
        try
        {
            return PriceHistoryHelper.BuildChartJson(productId);
        }
        catch
        {
            return "{}";
        }
    }

    protected bool IsInStock(object stockQty)
    {
        if (stockQty == null || stockQty == DBNull.Value) return false;
        return Convert.ToInt32(stockQty) > 0;
    }

    private void SyncCartToDbSafe(List<CartLineItem> cart)
    {
        if (!Request.IsAuthenticated) return;
        try
        {
            Guid userId = (Guid)System.Web.Security.Membership.GetUser().ProviderUserKey;
            StatsHelper.SyncCartToDb(userId, cart);
        }
        catch
        {
            // ثبت آمار نباید باعث خرابیِ عملیات اصلی (افزودن به سبد) بشه
        }
    }

    protected void ButtonAddToCart_Click(object sender, EventArgs e)
    {
        DataView dv = (DataView)SqlDataSourceProductDetail.Select(DataSourceSelectArguments.Empty);

        if (dv.Count > 0)
        {
            DataRowView row = dv[0];

            // --- بررسی موجودی سمت سرور، قبل از هر کاری ---
            // این چک ضروریه چون کاربر می‌تونه با دستکاری مرورگر (DevTools) دکمه‌ی غیرفعال رو فعال کنه
            int stockQty = (row["kalaMojoodi"] != DBNull.Value) ? Convert.ToInt32(row["kalaMojoodi"]) : 0;

            Button btn = (Button)sender;
            Label lbl = (Label)btn.Parent.FindControl("LabelAddedMsg");

            if (stockQty <= 0)
            {
                if (lbl != null)
                {
                    lbl.Text = "✘ این کالا ناموجود است و قابل افزودن به سبد نیست";
                    lbl.CssClass = "added-to-cart-msg out-stock-msg";
                    lbl.Visible = true;
                }
                return; // خروج - اجازه‌ی افزودن به سبد داده نمی‌شه
            }

            int productId = Convert.ToInt32(row["id"]);
            string productName = row["kalaName"].ToString();

            decimal originalPrice = (row["kalaFee"] != DBNull.Value) ? Convert.ToDecimal(row["kalaFee"]) : 0;
            string imageFile = row["kalaPik"].ToString();

            bool hasDiscount = (row["tikTakhfif"] != DBNull.Value) && Convert.ToBoolean(row["tikTakhfif"]);
            decimal finalPrice = originalPrice;

            if (hasDiscount && row["takhfifFee"] != DBNull.Value)
            {
                decimal percent = Convert.ToDecimal(row["takhfifFee"]);
                finalPrice = originalPrice - (originalPrice * percent / 100);
            }

            List<CartLineItem> cart = Session["CartItems"] as List<CartLineItem>;
            if (cart == null)
            {
                cart = new List<CartLineItem>();
            }

            CartLineItem existingItem = cart.FirstOrDefault(c => c.ProductId == productId);
            if (existingItem != null)
            {
                // اگه قبلاً توی سبد بوده، مطمئن شو تعداد جدید از موجودی بیشتر نشه
                if (existingItem.Quantity + 1 > stockQty)
                {
                    if (lbl != null)
                    {
                        lbl.Text = "✘ به‌اندازه‌ی کافی از این کالا موجود نیست";
                        lbl.CssClass = "added-to-cart-msg out-stock-msg";
                        lbl.Visible = true;
                    }
                    return;
                }
                existingItem.Quantity += 1;
            }
            else
            {
                cart.Add(new CartLineItem
                {
                    ProductId = productId,
                    ProductName = productName,
                    Price = finalPrice,
                    ImageFileName = imageFile,
                    Quantity = 1
                });
            }

            Session["CartItems"] = cart;
            SyncCartToDbSafe(cart);

            if (lbl != null)
            {
                lbl.Text = "✔ به سبد خرید اضافه شد";
                lbl.CssClass = "added-to-cart-msg";
                lbl.Visible = true;
            }
        }
    }
}