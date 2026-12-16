using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Text.RegularExpressions;
using System.Web.Security;
using System.Web.UI;

public partial class uzersSina_loginWithMobile : System.Web.UI.Page
{
    private const int CodeExpiryMinutes = 2;
    private const int ResendCooldownSeconds = 60;

    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void ButtonSendCode_Click(object sender, EventArgs e)
    {
        string mobile = TextBoxMobile.Text.Trim();

        if (!Regex.IsMatch(mobile, @"^09\d{9}$"))
        {
            ShowMsg("شماره موبایل معتبر نیست. باید با 09 شروع شود و 11 رقم باشد.", false);
            return;
        }

        // چک محدودیت ارسال مجدد - جلوی سواستفاده و اسپم رو می‌گیره
        if (HasRecentActiveCode(mobile))
        {
            ShowMsg("کد قبلی هنوز معتبره. کمی صبر کن یا از دکمه‌ی ارسال مجدد استفاده کن.", false);
            return;
        }

        SendNewCode(mobile);
    }

    protected void LinkButtonResend_Click(object sender, EventArgs e)
    {
        string mobile = HiddenFieldMobile.Value;
        if (HasRecentActiveCode(mobile))
        {
            ShowMsg("لطفاً کمی صبر کن، هنوز کد قبلی معتبره.", false);
            return;
        }
        SendNewCode(mobile);
    }

    private bool HasRecentActiveCode(string mobile)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT COUNT(*) FROM MobileOtpCodes
                         WHERE MobilePhone = @Mobile AND IsUsed = 0
                         AND CreateTime > DATEADD(SECOND, -@Cooldown, GETDATE())";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@Mobile", mobile);
                cmd.Parameters.AddWithValue("@Cooldown", ResendCooldownSeconds);
                conn.Open();
                return (int)cmd.ExecuteScalar() > 0;
            }
        }
    }

    private void SendNewCode(string mobile)
    {
        string code = new Random().Next(10000, 99999).ToString();

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"INSERT INTO MobileOtpCodes (MobilePhone, Code, ExpiryTime)
                         VALUES (@Mobile, @Code, @Expiry)";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@Mobile", mobile);
                cmd.Parameters.AddWithValue("@Code", code);
                cmd.Parameters.AddWithValue("@Expiry", DateTime.Now.AddMinutes(CodeExpiryMinutes));
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        string errorMsg;
        bool sent = KavenegarHelper.SendOtp(mobile, code, out errorMsg);

        if (!sent)
        {
            ShowMsg("ارسال پیامک ناموفق بود: " + errorMsg, false);
            return;
        }

        HiddenFieldMobile.Value = mobile;
        PanelStep1.Visible = false;
        PanelStep2.Visible = true;
        ShowMsg("کد تایید برای شماره‌ی شما پیامک شد.", true);
    }

    protected void ButtonVerifyCode_Click(object sender, EventArgs e)
    {
        string mobile = HiddenFieldMobile.Value;
        string enteredCode = TextBoxCode.Text.Trim();

        int otpId;
        bool valid = VerifyCode(mobile, enteredCode, out otpId);

        if (!valid)
        {
            ShowMsg("کد وارد شده اشتباه یا منقضی شده است.", false);
            return;
        }

        MarkCodeUsed(otpId);
        LoginOrRegisterByMobile(mobile);
    }

    private bool VerifyCode(string mobile, string code, out int otpId)
    {
        otpId = 0;
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT TOP 1 Id FROM MobileOtpCodes
                         WHERE MobilePhone = @Mobile AND Code = @Code AND IsUsed = 0 AND ExpiryTime > GETDATE()
                         ORDER BY Id DESC";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@Mobile", mobile);
                cmd.Parameters.AddWithValue("@Code", code);
                conn.Open();
                object result = cmd.ExecuteScalar();
                if (result != null)
                {
                    otpId = Convert.ToInt32(result);
                    return true;
                }
                return false;
            }
        }
    }

    private void MarkCodeUsed(int otpId)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = "UPDATE MobileOtpCodes SET IsUsed = 1 WHERE Id = @Id";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@Id", otpId);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }
    }

    // هسته‌ی اصلی: اگه کاربری با این شماره از قبل پروفایل داره، همون رو لاگین می‌کنیم
    // اگه نه، یه حساب کاربری جدید خودکار می‌سازیم (چون شماره‌ی تایید شده کافیه، نیازی به رمز عبور نیست)
    private void LoginOrRegisterByMobile(string mobile)
    {
        string existingUsername = FindUsernameByMobile(mobile);

        if (!string.IsNullOrEmpty(existingUsername))
        {
            FormsAuthentication.SetAuthCookie(existingUsername, false);
            Response.Redirect("~/uzersSina/Default.aspx");
            return;
        }

        // کاربر جدید - یه حساب با نام کاربری = شماره موبایل می‌سازیم
        string randomPassword = Guid.NewGuid().ToString("N").Substring(0, 12) + "Aa1!";
        MembershipCreateStatus status;
        MembershipUser newUser = Membership.CreateUser(mobile, randomPassword, mobile + "@placeholder.local", null, null, true, out status);

        if (status != MembershipCreateStatus.Success)
        {
            ShowMsg("ساخت حساب کاربری با خطا مواجه شد: " + status.ToString(), false);
            PanelStep1.Visible = true;
            PanelStep2.Visible = false;
            return;
        }

        Guid newUserId = (Guid)newUser.ProviderUserKey;

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"INSERT INTO UserProfile (UserId, MobilePhone, IsComplete, UpdateTime)
                         VALUES (@UserId, @Mobile, 0, GETDATE())";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@UserId", newUserId);
                cmd.Parameters.AddWithValue("@Mobile", mobile);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        FormsAuthentication.SetAuthCookie(mobile, false);
        Response.Redirect("~/uzersSina/profile.aspx");
    }

    private string FindUsernameByMobile(string mobile)
    {
        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"SELECT u.UserName FROM UserProfile p
                         INNER JOIN aspnet_Users u ON p.UserId = u.UserId
                         WHERE p.MobilePhone = @Mobile";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@Mobile", mobile);
                conn.Open();
                object result = cmd.ExecuteScalar();
                return result != null ? result.ToString() : null;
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