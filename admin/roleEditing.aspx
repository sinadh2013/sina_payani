<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="roleEditing.aspx.cs" Inherits="admin_roleEditing" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .page-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.07);
            padding: 25px;
            margin: 25px 15px;
            max-width: 600px;
        }
        .page-card h3 {
            margin: 0 0 20px 0;
            color: #222;
            font-weight: 700;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }
        .form-group-style {
            margin-bottom: 18px;
        }
        .form-group-style label {
            display: block;
            margin-bottom: 6px;
            font-size: 13px;
            font-weight: 600;
            color: #555;
        }
        .role-select {
            padding: 8px 12px !important;
            border: 1px solid #ddd !important;
            border-radius: 6px !important;
        }
        .role-select:focus {
            border-color: #D4AF37 !important;
            outline: none !important;
            box-shadow: none !important;
        }
        .btn-assign-role {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 10px 25px !important;
            border-radius: 25px !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.15);
            transition: all 0.25s ease !important;
        }
        .btn-assign-role:hover {
            background-color: #222 !important;
            color: #D4AF37 !important;
            transform: translateY(-2px);
        }
        .alert-style {
            display: block;
            margin-top: 15px;
            padding: 10px 15px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            background-color: #fff8dc;
            color: #7a6100;
            border: 1px solid #ffe58a;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <h3>تخصیص رول به کاربر</h3>

            <asp:SqlDataSource ID="SqlDataSource1" runat="server" ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>" SelectCommand="SELECT * FROM [vw_aspnet_MembershipUsers]"></asp:SqlDataSource>

            <div class="form-group-style">
                <label>انتخاب کاربر:</label>
                <asp:DropDownList ID="DropDownList1" CssClass="form-control role-select" runat="server" DataSourceID="SqlDataSource1" DataTextField="UserName" DataValueField="UserId"></asp:DropDownList>
            </div>

            <asp:SqlDataSource ID="SqlDataSource2" runat="server" ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>" SelectCommand="SELECT * FROM [vw_aspnet_Roles]"></asp:SqlDataSource>

            <div class="form-group-style">
                <label>انتخاب رول:</label>
                <asp:DropDownList ID="DropDownList2" CssClass="form-control role-select" runat="server" DataSourceID="SqlDataSource2" DataTextField="RoleName" DataValueField="ApplicationId"></asp:DropDownList>
            </div>

            <asp:Button ID="Button1" runat="server" CssClass="btn btn-assign-role" Text="تخصیص رول" OnClick="Button1_Click" />

            <asp:Label ID="Label_Alert" runat="server" CssClass="alert-style" Text=""></asp:Label>
        </div>
    </div>
</asp:Content>