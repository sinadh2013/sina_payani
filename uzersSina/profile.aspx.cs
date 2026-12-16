using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class uzersSina_profile : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    // مقادیر قبلی فیلدهای دلخواه کاربر (برای پر کردن Repeater قبل از بایند)
    private Dictionary<int, string> _existingCustomValues = new Dictionary<int, string>();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Request.IsAuthenticated)
        {
            Response.Redirect("~/uzersSina/loginUser.aspx");
            return;
        }

        if (!Page.IsPostBack)
        {
            TextBoxUsername.Text = User.Identity.Name;
            LoadExistingCustomValues();
            LoadCustomFieldDefinitions();
            LoadExistingProfile();
        }
    }

    private Guid CurrentUserId
    {
        get { return (Guid)Membership.GetUser().ProviderUserKey; }
    }

    private void LoadExistingProfile()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string query = @"SELECT FirstName, LastName, FatherName, NationalCode, MobilePhone, HomePhone
                              FROM UserProfile WHERE UserId = @UserId";
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", CurrentUserId);
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        TextBoxFirstName.Text = reader["FirstName"].ToString();
                        TextBoxLastName.Text = reader["LastName"].ToString();
                        TextBoxFatherName.Text = reader["FatherName"].ToString();
                        TextBoxNationalCode.Text = reader["NationalCode"].ToString();
                        TextBoxMobilePhone.Text = reader["MobilePhone"].ToString();
                        TextBoxHomePhone.Text = reader["HomePhone"].ToString();
                    }
                }
            }
        }
    }

    private void LoadExistingCustomValues()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string query = "SELECT FieldId, FieldValue FROM UserProfileCustomValues WHERE UserId = @UserId";
            using (SqlCommand cmd = new SqlCommand(query, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", CurrentUserId);
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        _existingCustomValues[Convert.ToInt32(reader["FieldId"])] = reader["FieldValue"].ToString();
                    }
                }
            }
        }
    }

    private void LoadCustomFieldDefinitions()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string query = @"SELECT FieldId, FieldLabel, FieldType, IsRequired
                              FROM ProfileCustomFields
                              WHERE IsActive = 1
                              ORDER BY DisplayOrder, FieldId";
            using (SqlDataAdapter da = new SqlDataAdapter(query, conn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                RepeaterCustomFields.DataSource = dt;
                RepeaterCustomFields.DataBind();
                PlaceHolderCustomTitle.Visible = dt.Rows.Count > 0;
            }
        }
    }

    protected void RepeaterCustomFields_ItemDataBound(object sender, RepeaterItemEventArgs e)
    {
        if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem)
            return;

        DataRowView row = (DataRowView)e.Item.DataItem;
        int fieldId = Convert.ToInt32(row["FieldId"]);
        string fieldType = row["FieldType"].ToString();

        TextBox tb = (TextBox)e.Item.FindControl("TextBoxCustomValue");

        if (fieldType == "textarea")
        {
            tb.TextMode = TextBoxMode.MultiLine;
            tb.Rows = 3;
        }

        if (_existingCustomValues.ContainsKey(fieldId))
        {
            tb.Text = _existingCustomValues[fieldId];
        }
    }

    protected void ButtonSaveProfile_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        // اعتبارسنجی فیلدهای دلخواه اجباری (چون کنترل داینامیک، ولیدیتور دستی می‌زنیم)
        List<Tuple<int, string>> customFieldValues = new List<Tuple<int, string>>();
        foreach (RepeaterItem item in RepeaterCustomFields.Items)
        {
            HiddenField hfId = (HiddenField)item.FindControl("HiddenFieldId");
            HiddenField hfRequired = (HiddenField)item.FindControl("HiddenFieldRequired");
            HiddenField hfLabel = (HiddenField)item.FindControl("HiddenFieldLabel");
            TextBox tb = (TextBox)item.FindControl("TextBoxCustomValue");

            int fieldId = Convert.ToInt32(hfId.Value);
            bool isRequired = Convert.ToBoolean(hfRequired.Value);
            string value = tb.Text.Trim();

            if (isRequired && string.IsNullOrEmpty(value))
            {
                ShowAlert("لطفاً فیلد «" + hfLabel.Value + "» را پر کنید.", false);
                return;
            }

            customFieldValues.Add(Tuple.Create(fieldId, value));
        }

        Guid userId = CurrentUserId;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlTransaction tran = conn.BeginTransaction())
            {
                try
                {
                    // آپدیت یا اینسرت پروفایل اصلی
                    string checkQuery = "SELECT COUNT(*) FROM UserProfile WHERE UserId = @UserId";
                    using (SqlCommand checkCmd = new SqlCommand(checkQuery, conn, tran))
                    {
                        checkCmd.Parameters.AddWithValue("@UserId", userId);
                        int exists = (int)checkCmd.ExecuteScalar();

                        string query = exists > 0
                            ? @"UPDATE UserProfile SET
                                    FirstName=@FirstName, LastName=@LastName, FatherName=@FatherName,
                                    NationalCode=@NationalCode, MobilePhone=@MobilePhone, HomePhone=@HomePhone,
                                    IsComplete=1, UpdateTime=GETDATE()
                                WHERE UserId=@UserId"
                            : @"INSERT INTO UserProfile
                                    (UserId, FirstName, LastName, FatherName, NationalCode, MobilePhone,
                                     HomePhone, AddressDetail, AddressDescription, IsComplete, UpdateTime)
                                VALUES
                                    (@UserId, @FirstName, @LastName, @FatherName, @NationalCode, @MobilePhone,
                                     @HomePhone, '', '', 1, GETDATE())";

                        using (SqlCommand cmd = new SqlCommand(query, conn, tran))
                        {
                            cmd.Parameters.AddWithValue("@UserId", userId);
                            cmd.Parameters.AddWithValue("@FirstName", TextBoxFirstName.Text.Trim());
                            cmd.Parameters.AddWithValue("@LastName", TextBoxLastName.Text.Trim());
                            cmd.Parameters.AddWithValue("@FatherName", TextBoxFatherName.Text.Trim());
                            cmd.Parameters.AddWithValue("@NationalCode", TextBoxNationalCode.Text.Trim());
                            cmd.Parameters.AddWithValue("@MobilePhone", TextBoxMobilePhone.Text.Trim());
                            cmd.Parameters.AddWithValue("@HomePhone", (object)TextBoxHomePhone.Text.Trim() ?? "");
                            cmd.ExecuteNonQuery();
                        }
                    }

                    // پاک کردن مقادیر قبلی فیلدهای دلخواه و درج مقادیر جدید
                    using (SqlCommand delCmd = new SqlCommand(
                        "DELETE FROM UserProfileCustomValues WHERE UserId = @UserId", conn, tran))
                    {
                        delCmd.Parameters.AddWithValue("@UserId", userId);
                        delCmd.ExecuteNonQuery();
                    }

                    foreach (var kv in customFieldValues)
                    {
                        using (SqlCommand insCmd = new SqlCommand(
                            @"INSERT INTO UserProfileCustomValues (UserId, FieldId, FieldValue)
                              VALUES (@UserId, @FieldId, @FieldValue)", conn, tran))
                        {
                            insCmd.Parameters.AddWithValue("@UserId", userId);
                            insCmd.Parameters.AddWithValue("@FieldId", kv.Item1);
                            insCmd.Parameters.AddWithValue("@FieldValue", kv.Item2 ?? "");
                            insCmd.ExecuteNonQuery();
                        }
                    }

                    tran.Commit();
                }
                catch
                {
                    tran.Rollback();
                    ShowAlert("خطایی در ذخیره‌سازی رخ داد. دوباره تلاش کنید.", false);
                    return;
                }
            }
        }

        // اگه از صفحه‌ی سبد خرید اومده بود، برگردون به همون‌جا تا فرآیند خرید ادامه پیدا کنه
        if (Request.QueryString["returnUrl"] == "checkout")
        {
            Response.Redirect("~/uzersSina/cartUser.aspx");
        }
        else
        {
            ShowAlert("اطلاعات با موفقیت ذخیره شد.", true);
        }
    }

    private void ShowAlert(string message, bool success)
    {
        LabelAlert.Text = message;
        LabelAlert.CssClass = "alert-style " + (success ? "alert-success" : "alert-error");
        LabelAlert.Visible = true;
    }
}