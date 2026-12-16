using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.Security;

public partial class admin_addRole : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        GridView1.DataSource = Roles.GetAllRoles();
        GridView1.DataBind();
    }

    protected void Button1_Click(object sender, EventArgs e)
    {
        string newRoleName = TextBox_Role.Text.Trim();
        if (!Roles.RoleExists(newRoleName))
        {
            // Create the role
            Roles.CreateRole(newRoleName);
            Label_Alert.Text = "رول با موفقیت ثبت شد";
            //GridView1.Style.Add("display", "block");
            GridView1.DataSource = Roles.GetAllRoles();
            GridView1.DataBind();
        }
        else
        {
            Label_Alert.Text = "نام رول تکراری می باشد";
            //this.LabelSabtRole.Visible = true;
        }
    }
}