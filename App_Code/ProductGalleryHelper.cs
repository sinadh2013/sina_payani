using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Web;
using System.Web.Script.Serialization;

/// <summary>
/// این کلاس کمکی، لیست عکس‌های گالری یک محصول رو از جدول ProductImages می‌خونه
/// و به شکل JSON برمی‌گردونه تا مستقیم توی صفحات (Default.aspx، mahsoolatUser.aspx،
/// mahsoolDetails.aspx) به‌عنوان attribute روی عکس‌ها استفاده بشه.
/// ترتیب: همیشه عکس اصلی (IsMain) اول لیست میاد.
/// </summary>
public static class ProductGalleryHelper
{
    private static string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    public static string GetGalleryJson(object productIdObj)
    {
        List<string> urls = GetGalleryUrls(productIdObj);
        JavaScriptSerializer serializer = new JavaScriptSerializer();
        return serializer.Serialize(urls);
    }

    public static List<string> GetGalleryUrls(object productIdObj)
    {
        List<string> urls = new List<string>();

        int productId;
        if (productIdObj == null || !int.TryParse(productIdObj.ToString(), out productId))
            return urls;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT ImageFileName FROM ProductImages
                         WHERE ProductId = @ProductId
                         ORDER BY IsMain DESC, DisplayOrder ASC, ImageId ASC";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@ProductId", productId);
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        string fileName = reader["ImageFileName"].ToString();
                        urls.Add(VirtualPathUtility.ToAbsolute("~/images/products/") + fileName);
                    }
                }
            }
        }

        return urls;
    }
}
