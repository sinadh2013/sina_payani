using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;

public partial class admin_siteSettingsAdmin : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Page.IsPostBack)
        {
            LoadSettings();
        }
    }

    private void LoadSettings()
    {
        Dictionary<string, string> values = new Dictionary<string, string>();

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "SELECT SettingKey, SettingValue FROM SiteSettings";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        values[reader["SettingKey"].ToString()] = reader["SettingValue"].ToString();
                    }
                }
            }
        }

        TextBoxTopBarText.Text = GetVal(values, "TopBarText");
        TextBoxBrandText.Text = GetVal(values, "BrandText");
        TextBoxFooterCol1Title.Text = GetVal(values, "FooterCol1Title");
        TextBoxFooterCol1Text.Text = GetVal(values, "FooterCol1Text");
        TextBoxFooterCol2Title.Text = GetVal(values, "FooterCol2Title");
        TextBoxFooterCol2Links.Text = GetVal(values, "FooterCol2Links");
        TextBoxFooterCol3Title.Text = GetVal(values, "FooterCol3Title");
        TextBoxFooterCol3Phone.Text = GetVal(values, "FooterCol3Phone");
        TextBoxFooterBottomText.Text = GetVal(values, "FooterBottomText");
    }

    private string GetVal(Dictionary<string, string> dict, string key)
    {
        return dict.ContainsKey(key) ? dict[key] : "";
    }

    protected void ButtonSave_Click(object sender, EventArgs e)
    {
        Dictionary<string, string> toSave = new Dictionary<string, string>
        {
            { "TopBarText", TextBoxTopBarText.Text.Trim() },
            { "BrandText", TextBoxBrandText.Text.Trim() },
            { "FooterCol1Title", TextBoxFooterCol1Title.Text.Trim() },
            { "FooterCol1Text", TextBoxFooterCol1Text.Text.Trim() },
            { "FooterCol2Title", TextBoxFooterCol2Title.Text.Trim() },
            { "FooterCol2Links", TextBoxFooterCol2Links.Text.Trim() },
            { "FooterCol3Title", TextBoxFooterCol3Title.Text.Trim() },
            { "FooterCol3Phone", TextBoxFooterCol3Phone.Text.Trim() },
            { "FooterBottomText", TextBoxFooterBottomText.Text.Trim() }
        };

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            foreach (var kv in toSave)
            {
                // MERGE: اگه کلید هست آپدیت کن، اگه نیست بساز
                string q = @"MERGE SiteSettings AS target
                             USING (SELECT @Key AS SettingKey) AS source
                             ON target.SettingKey = source.SettingKey
                             WHEN MATCHED THEN UPDATE SET SettingValue = @Value
                             WHEN NOT MATCHED THEN INSERT (SettingKey, SettingValue) VALUES (@Key, @Value);";
                using (SqlCommand cmd = new SqlCommand(q, conn))
                {
                    cmd.Parameters.AddWithValue("@Key", kv.Key);
                    cmd.Parameters.AddWithValue("@Value", kv.Value);
                    cmd.ExecuteNonQuery();
                }
            }
        }

        LabelMsg.Text = "تغییرات با موفقیت ذخیره شد.";
        LabelMsg.CssClass = "msg-box msg-success";
        LabelMsg.Visible = true;
    }
}