using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_customFieldsAdmin : System.Web.UI.Page
{
    private string ConnStr
    {
        get { return ConfigurationManager.ConnectionStrings["sian_payaniConnectionString2"].ConnectionString; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void ButtonAddField_Click(object sender, EventArgs e)
    {
        string label = TextBoxNewLabel.Text.Trim();
        if (string.IsNullOrEmpty(label))
        {
            ShowMsg("لطفاً عنوان فیلد را وارد کنید.", false);
            return;
        }

        using (SqlConnection conn = new SqlConnection(ConnStr))
        {
            string q = @"INSERT INTO ProfileCustomFields (FieldLabel, FieldType, IsRequired, IsActive, DisplayOrder)
                         VALUES (@Label, @Type, @Required, 1,
                                 (SELECT ISNULL(MAX(DisplayOrder), 0) + 1 FROM ProfileCustomFields))";
            using (SqlCommand cmd = new SqlCommand(q, conn))
            {
                cmd.Parameters.AddWithValue("@Label", label);
                cmd.Parameters.AddWithValue("@Type", DropDownListNewType.SelectedValue);
                cmd.Parameters.AddWithValue("@Required", CheckBoxNewRequired.Checked);
                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        TextBoxNewLabel.Text = "";
        CheckBoxNewRequired.Checked = false;
        GridViewFields.DataBind();
        ShowMsg("فیلد جدید با موفقیت اضافه شد.", true);
    }

    protected void GridViewFields_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        int fieldId = Convert.ToInt32(e.CommandArgument);

        if (e.CommandName == "ToggleActive")
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            {
                string q = "UPDATE ProfileCustomFields SET IsActive = ~IsActive WHERE FieldId = @FieldId";
                using (SqlCommand cmd = new SqlCommand(q, conn))
                {
                    cmd.Parameters.AddWithValue("@FieldId", fieldId);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
            }

            GridViewFields.DataBind();
            ShowMsg("وضعیت فیلد بروزرسانی شد.", true);
        }
        else if (e.CommandName == "HardDelete")
        {
            using (SqlConnection conn = new SqlConnection(ConnStr))
            {
                conn.Open();
                using (SqlTransaction tran = conn.BeginTransaction())
                {
                    try
                    {
                        // اول جواب‌هایی که کاربران برای این فیلد ثبت کرده‌اند حذف می‌شود
                        // (چون UserProfileCustomValues با Foreign Key به این فیلد وصل است)
                        string delValues = "DELETE FROM UserProfileCustomValues WHERE FieldId = @FieldId";
                        using (SqlCommand cmd = new SqlCommand(delValues, conn, tran))
                        {
                            cmd.Parameters.AddWithValue("@FieldId", fieldId);
                            cmd.ExecuteNonQuery();
                        }

                        // بعد خود تعریف فیلد حذف می‌شود
                        string delField = "DELETE FROM ProfileCustomFields WHERE FieldId = @FieldId";
                        using (SqlCommand cmd = new SqlCommand(delField, conn, tran))
                        {
                            cmd.Parameters.AddWithValue("@FieldId", fieldId);
                            cmd.ExecuteNonQuery();
                        }

                        tran.Commit();
                    }
                    catch
                    {
                        tran.Rollback();
                        ShowMsg("خطایی هنگام حذف رخ داد. دوباره تلاش کنید.", false);
                        return;
                    }
                }
            }

            GridViewFields.DataBind();
            ShowMsg("فیلد و تمام جواب‌های مرتبط با آن برای همیشه حذف شد.", true);
        }
    }

    private void ShowMsg(string text, bool success)
    {
        LabelMsg.Text = text;
        LabelMsg.CssClass = "msg-box " + (success ? "msg-success" : "msg-error");
        LabelMsg.Visible = true;
    }
}