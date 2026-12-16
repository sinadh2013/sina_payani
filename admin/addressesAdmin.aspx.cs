using System;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_addressesAdmin : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void ButtonSearch_Click(object sender, EventArgs e)
    {
        GridViewAddresses.PageIndex = 0;
        GridViewAddresses.DataBind();
    }

    protected void GridViewAddresses_DataBound(object sender, EventArgs e)
    {
        LabelNoResults.Visible = GridViewAddresses.Rows.Count == 0;
    }
}
