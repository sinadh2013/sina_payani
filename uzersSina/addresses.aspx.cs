using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class uzersSina_addresses : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    private Guid CurrentUserId
    {
        get { return (Guid)Membership.GetUser().ProviderUserKey; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Request.IsAuthenticated)
        {
            Response.Redirect("~/uzersSina/loginUser.aspx");
            return;
        }

        if (!Page.IsPostBack)
        {
            BindAddresses();
        }
    }

    private void BindAddresses()
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            // همیشه فقط آدرس‌های خودِ کاربرِ لاگین‌کرده - هیچ پارامتری از کلاینت برای فیلتر گرفته نمی‌شه
            string q = @"SELECT AddressId, Title, AddressDetail, AddressDescription, PostalCode, Province, City, IsDefault
                         FROM UserAddresses WHERE UserId = @UserId ORDER BY IsDefault DESC, CreateTime DESC";
            using (SqlDataAdapter da = new SqlDataAdapter(q, conn))
            {
                da.SelectCommand.Parameters.AddWithValue("@UserId", CurrentUserId);
                DataTable dt = new DataTable();
                da.Fill(dt);
                RepeaterAddresses.DataSource = dt;
                RepeaterAddresses.DataBind();
                LabelNoAddresses.Visible = dt.Rows.Count == 0;
            }
        }
    }

    protected void RepeaterAddresses_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        int addressId;
        if (!int.TryParse(Convert.ToString(e.CommandArgument), out addressId)) return;

        switch (e.CommandName)
        {
            case "Edit":
                LoadAddressIntoForm(addressId);
                break;

            case "SetDefault":
                SetDefaultAddress(addressId);
                BindAddresses();
                ShowSuccess("مکان پیش‌فرض به‌روزرسانی شد.");
                break;

            case "Delete":
                DeleteAddress(addressId);
                BindAddresses();
                ShowSuccess("مکان حذف شد.");
                break;
        }
    }

    // فرم رو با اطلاعات یک آدرس موجود پر می‌کنه (فقط اگه واقعاً متعلق به همین کاربر باشه)
    private void LoadAddressIntoForm(int addressId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT AddressId, Title, AddressDetail, AddressDescription, PostalCode, Province, City, IsDefault
                         FROM UserAddresses WHERE AddressId = @AddressId AND UserId = @UserId";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@AddressId", addressId);
                cmd.Parameters.AddWithValue("@UserId", CurrentUserId);
                conn.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read()) return; // متعلق به این کاربر نیست یا وجود نداره - بی‌صدا نادیده گرفته می‌شه

                    HiddenAddressId.Value = r["AddressId"].ToString();
                    TextBoxTitle.Text = r["Title"].ToString();
                    TextBoxAddressDetail.Text = r["AddressDetail"].ToString();
                    TextBoxAddressDescription.Text = r["AddressDescription"].ToString();
                    TextBoxPostalCode.Text = r["PostalCode"].ToString();
                    TextBoxProvince.Text = r["Province"].ToString();
                    TextBoxCity.Text = r["City"].ToString();
                    CheckBoxIsDefault.Checked = Convert.ToBoolean(r["IsDefault"]);
                }
            }
        }

        LiteralFormTitle.Text = "ویرایش مکان";
        ButtonSaveAddress.Text = "ذخیره‌ی تغییرات";
        ButtonCancelEdit.Visible = true;
    }

    private void SetDefaultAddress(int addressId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlTransaction tran = conn.BeginTransaction())
            {
                using (SqlCommand cmdClear = new SqlCommand(
                    "UPDATE UserAddresses SET IsDefault = 0 WHERE UserId = @UserId", conn, tran))
                {
                    cmdClear.Parameters.AddWithValue("@UserId", CurrentUserId);
                    cmdClear.ExecuteNonQuery();
                }

                using (SqlCommand cmdSet = new SqlCommand(
                    "UPDATE UserAddresses SET IsDefault = 1 WHERE AddressId = @AddressId AND UserId = @UserId", conn, tran))
                {
                    cmdSet.Parameters.AddWithValue("@AddressId", addressId);
                    cmdSet.Parameters.AddWithValue("@UserId", CurrentUserId);
                    cmdSet.ExecuteNonQuery();
                }

                tran.Commit();
            }
        }
    }

    private void DeleteAddress(int addressId)
    {
        bool wasDefault = false;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();

            using (SqlCommand cmdCheck = new SqlCommand(
                "SELECT IsDefault FROM UserAddresses WHERE AddressId = @AddressId AND UserId = @UserId", conn))
            {
                cmdCheck.Parameters.AddWithValue("@AddressId", addressId);
                cmdCheck.Parameters.AddWithValue("@UserId", CurrentUserId);
                object result = cmdCheck.ExecuteScalar();
                if (result == null) return; // متعلق به این کاربر نیست
                wasDefault = Convert.ToBoolean(result);
            }

            using (SqlCommand cmdDel = new SqlCommand(
                "DELETE FROM UserAddresses WHERE AddressId = @AddressId AND UserId = @UserId", conn))
            {
                cmdDel.Parameters.AddWithValue("@AddressId", addressId);
                cmdDel.Parameters.AddWithValue("@UserId", CurrentUserId);
                cmdDel.ExecuteNonQuery();
            }

            // اگه آدرس پیش‌فرض حذف شد، یکی دیگه (در صورت وجود) رو پیش‌فرض کن
            if (wasDefault)
            {
                using (SqlCommand cmdPickNew = new SqlCommand(
                    @"UPDATE TOP (1) UserAddresses SET IsDefault = 1
                      WHERE UserId = @UserId AND AddressId = (
                          SELECT TOP (1) AddressId FROM UserAddresses WHERE UserId = @UserId ORDER BY CreateTime DESC
                      )", conn))
                {
                    cmdPickNew.Parameters.AddWithValue("@UserId", CurrentUserId);
                    cmdPickNew.ExecuteNonQuery();
                }
            }
        }
    }

    protected void ButtonSaveAddress_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        int addressId;
        bool isEdit = int.TryParse(HiddenAddressId.Value, out addressId) && addressId > 0;

        string title = TextBoxTitle.Text.Trim();
        string detail = TextBoxAddressDetail.Text.Trim();
        string desc = TextBoxAddressDescription.Text.Trim();
        string postalCode = TextBoxPostalCode.Text.Trim();
        string province = TextBoxProvince.Text.Trim();
        string city = TextBoxCity.Text.Trim();
        bool isDefault = CheckBoxIsDefault.Checked;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            conn.Open();
            using (SqlTransaction tran = conn.BeginTransaction())
            {
                // اگه این آدرس قراره پیش‌فرض باشه، بقیه رو غیرپیش‌فرض کن
                if (isDefault)
                {
                    using (SqlCommand cmdClear = new SqlCommand(
                        "UPDATE UserAddresses SET IsDefault = 0 WHERE UserId = @UserId", conn, tran))
                    {
                        cmdClear.Parameters.AddWithValue("@UserId", CurrentUserId);
                        cmdClear.ExecuteNonQuery();
                    }
                }

                if (isEdit)
                {
                    string upd = @"UPDATE UserAddresses SET Title = @Title, AddressDetail = @Detail,
                                   AddressDescription = @Desc, PostalCode = @PostalCode, Province = @Province,
                                   City = @City, IsDefault = @IsDefault
                                   WHERE AddressId = @AddressId AND UserId = @UserId";
                    using (SqlCommand cmd = new SqlCommand(upd, conn, tran))
                    {
                        cmd.Parameters.AddWithValue("@Title", title);
                        cmd.Parameters.AddWithValue("@Detail", detail);
                        cmd.Parameters.AddWithValue("@Desc", (object)desc ?? "");
                        cmd.Parameters.AddWithValue("@PostalCode", postalCode);
                        cmd.Parameters.AddWithValue("@Province", province);
                        cmd.Parameters.AddWithValue("@City", (object)city ?? "");
                        cmd.Parameters.AddWithValue("@IsDefault", isDefault);
                        cmd.Parameters.AddWithValue("@AddressId", addressId);
                        cmd.Parameters.AddWithValue("@UserId", CurrentUserId);
                        cmd.ExecuteNonQuery();
                    }
                }
                else
                {
                    // اولین آدرس کاربر همیشه پیش‌فرض می‌شه، حتی اگه چک‌باکس رو نزده باشه
                    bool hasAnyAddress;
                    using (SqlCommand cmdCount = new SqlCommand(
                        "SELECT COUNT(*) FROM UserAddresses WHERE UserId = @UserId", conn, tran))
                    {
                        cmdCount.Parameters.AddWithValue("@UserId", CurrentUserId);
                        hasAnyAddress = (int)cmdCount.ExecuteScalar() > 0;
                    }
                    bool finalIsDefault = isDefault || !hasAnyAddress;

                    if (finalIsDefault && !isDefault)
                    {
                        using (SqlCommand cmdClear = new SqlCommand(
                            "UPDATE UserAddresses SET IsDefault = 0 WHERE UserId = @UserId", conn, tran))
                        {
                            cmdClear.Parameters.AddWithValue("@UserId", CurrentUserId);
                            cmdClear.ExecuteNonQuery();
                        }
                    }

                    string ins = @"INSERT INTO UserAddresses
                                   (UserId, Title, AddressDetail, AddressDescription, PostalCode, Province, City, IsDefault, CreateTime)
                                   VALUES (@UserId, @Title, @Detail, @Desc, @PostalCode, @Province, @City, @IsDefault, GETDATE())";
                    using (SqlCommand cmd = new SqlCommand(ins, conn, tran))
                    {
                        cmd.Parameters.AddWithValue("@UserId", CurrentUserId);
                        cmd.Parameters.AddWithValue("@Title", title);
                        cmd.Parameters.AddWithValue("@Detail", detail);
                        cmd.Parameters.AddWithValue("@Desc", (object)desc ?? "");
                        cmd.Parameters.AddWithValue("@PostalCode", postalCode);
                        cmd.Parameters.AddWithValue("@Province", province);
                        cmd.Parameters.AddWithValue("@City", (object)city ?? "");
                        cmd.Parameters.AddWithValue("@IsDefault", finalIsDefault);
                        cmd.ExecuteNonQuery();
                    }
                }

                tran.Commit();
            }
        }

        ResetForm();
        BindAddresses();
        ShowSuccess(isEdit ? "مکان با موفقیت ویرایش شد." : "مکان جدید با موفقیت اضافه شد.");
    }

    protected void ButtonCancelEdit_Click(object sender, EventArgs e)
    {
        ResetForm();
    }

    private void ResetForm()
    {
        HiddenAddressId.Value = "0";
        TextBoxTitle.Text = "";
        TextBoxAddressDetail.Text = "";
        TextBoxAddressDescription.Text = "";
        TextBoxPostalCode.Text = "";
        TextBoxProvince.Text = "";
        TextBoxCity.Text = "";
        CheckBoxIsDefault.Checked = false;
        LiteralFormTitle.Text = "افزودن مکان جدید";
        ButtonSaveAddress.Text = "ذخیره‌ی مکان";
        ButtonCancelEdit.Visible = false;
    }

    private void ShowSuccess(string msg)
    {
        PanelSuccessMsg.Visible = true;
        LiteralSuccessMsg.Text = msg;
    }
}
