using System;

public partial class admin_profileFields : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void Button1_Click(object sender, EventArgs e)
    {
        string label = TextBox_Label.Text.Trim();

        if (string.IsNullOrEmpty(label))
        {
            Label_Alert.Text = "عنوان فیلد نمی‌تواند خالی باشد.";
            Label_Alert.Visible = true;
            return;
        }

        int order = 0;
        int.TryParse(TextBox_Order.Text.Trim(), out order);

        SqlDataSource1.InsertParameters["FieldLabel"].DefaultValue = label;
        SqlDataSource1.InsertParameters["FieldType"].DefaultValue = DropDownList_Type.SelectedValue;
        SqlDataSource1.InsertParameters["IsRequired"].DefaultValue = CheckBox_Required.Checked.ToString();
        SqlDataSource1.InsertParameters["DisplayOrder"].DefaultValue = order.ToString();
        SqlDataSource1.InsertParameters["IsActive"].DefaultValue = "True";
        SqlDataSource1.Insert();

        GridView1.DataBind();

        Label_Alert.Text = "فیلد با موفقیت اضافه شد.";
        Label_Alert.Visible = true;
        TextBox_Label.Text = "";
        TextBox_Order.Text = "";
        CheckBox_Required.Checked = false;
    }
}