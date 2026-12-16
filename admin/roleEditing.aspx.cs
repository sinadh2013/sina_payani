using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.Security;

public partial class admin_roleEditing : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void Button1_Click(object sender, EventArgs e)
    {
        string selectedUserName = DropDownList1.SelectedItem.Text;
        string selectedRoleName = DropDownList2.SelectedItem.Text;

        if (Roles.IsUserInRole(selectedUserName, selectedRoleName))
        {
            Label_Alert.Text = "این کاربر از قبل این رول را دارد.";
        }
        else
        {
            Roles.AddUserToRole(selectedUserName, selectedRoleName);
            Label_Alert.Text = "رول با موفقیت به کاربر تخصیص داده شد.";
        }
    }
}