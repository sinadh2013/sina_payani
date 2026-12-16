<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="Alluzers.aspx.cs" Inherits="admin_Alluzers" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .page-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.07);
            padding: 25px;
            margin: 25px 15px;
        }
        .page-card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }
        .page-card-header h3 {
            margin: 0;
            color: #222;
            font-weight: 700;
        }

        .table-responsive {
            border-radius: 10px;
            overflow-x: auto;
            border: 1px solid #f0f0f0;
        }
        .grid-cool {
            margin-bottom: 0;
            white-space: nowrap;
        }
        .grid-cool th {
            background-color: #222 !important;
            color: #D4AF37 !important;
            font-weight: 600 !important;
            border: none !important;
            padding: 14px 15px !important;
            text-transform: uppercase;
            font-size: 12px;
            letter-spacing: 0.5px;
        }
        .grid-cool td {
            padding: 12px 15px !important;
            vertical-align: middle !important;
            border-color: #f5f5f5 !important;
        }
        .grid-cool tr {
            transition: background-color 0.2s ease;
        }
        .grid-cool tbody tr:hover {
            background-color: #fffbea !important;
        }
        .grid-cool .alt-row {
            background-color: #fafafa;
        }
        .grid-cool input[type="checkbox"] {
            transform: scale(1.3);
            accent-color: #D4AF37;
        }

        .grid-cool .pagination-row {
            background-color: #fafafa !important;
        }
        .grid-cool .pagination-row a,
        .grid-cool .pagination-row span {
            color: #222 !important;
            font-weight: 600;
            padding: 4px 10px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <div class="page-card-header">
                <h3>لیست کاربران</h3>
            </div>

            <asp:SqlDataSource ID="SqlDataSource1" runat="server" ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>" SelectCommand="SELECT * FROM [vw_aspnet_MembershipUsers]"></asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridView1" CssClass="table table-hover grid-cool" runat="server"
                    AutoGenerateColumns="False" DataSourceID="SqlDataSource1"
                    AlternateRowStyle-CssClass="alt-row"
                    PagerStyle-CssClass="pagination-row"
                    AllowPaging="True"
                    GridLines="None">
                    <Columns>
                        <asp:BoundField DataField="UserId" HeaderText="UserId" SortExpression="UserId" />
                        <asp:BoundField DataField="PasswordFormat" HeaderText="PasswordFormat" SortExpression="PasswordFormat" />
                        <asp:BoundField DataField="MobilePIN" HeaderText="MobilePIN" SortExpression="MobilePIN" />
                        <asp:BoundField DataField="Email" HeaderText="Email" SortExpression="Email" />
                        <asp:BoundField DataField="LoweredEmail" HeaderText="LoweredEmail" SortExpression="LoweredEmail" />
                        <asp:BoundField DataField="PasswordQuestion" HeaderText="PasswordQuestion" SortExpression="PasswordQuestion" />
                        <asp:BoundField DataField="PasswordAnswer" HeaderText="PasswordAnswer" SortExpression="PasswordAnswer" />
                        <asp:CheckBoxField DataField="IsApproved" HeaderText="IsApproved" SortExpression="IsApproved" />
                        <asp:CheckBoxField DataField="IsLockedOut" HeaderText="IsLockedOut" SortExpression="IsLockedOut" />
                        <asp:BoundField DataField="CreateDate" HeaderText="CreateDate" SortExpression="CreateDate" />
                        <asp:BoundField DataField="LastLoginDate" HeaderText="LastLoginDate" SortExpression="LastLoginDate" />
                        <asp:BoundField DataField="LastPasswordChangedDate" HeaderText="LastPasswordChangedDate" SortExpression="LastPasswordChangedDate" />
                        <asp:BoundField DataField="LastLockoutDate" HeaderText="LastLockoutDate" SortExpression="LastLockoutDate" />
                        <asp:BoundField DataField="FailedPasswordAttemptCount" HeaderText="FailedPasswordAttemptCount" SortExpression="FailedPasswordAttemptCount" />
                        <asp:BoundField DataField="FailedPasswordAttemptWindowStart" HeaderText="FailedPasswordAttemptWindowStart" SortExpression="FailedPasswordAttemptWindowStart" />
                        <asp:BoundField DataField="FailedPasswordAnswerAttemptCount" HeaderText="FailedPasswordAnswerAttemptCount" SortExpression="FailedPasswordAnswerAttemptCount" />
                        <asp:BoundField DataField="FailedPasswordAnswerAttemptWindowStart" HeaderText="FailedPasswordAnswerAttemptWindowStart" SortExpression="FailedPasswordAnswerAttemptWindowStart" />
                        <asp:BoundField DataField="Comment" HeaderText="Comment" SortExpression="Comment" />
                        <asp:BoundField DataField="ApplicationId" HeaderText="ApplicationId" SortExpression="ApplicationId" />
                        <asp:BoundField DataField="UserName" HeaderText="UserName" SortExpression="UserName" />
                        <asp:BoundField DataField="MobileAlias" HeaderText="MobileAlias" SortExpression="MobileAlias" />
                        <asp:CheckBoxField DataField="IsAnonymous" HeaderText="IsAnonymous" SortExpression="IsAnonymous" />
                        <asp:BoundField DataField="LastActivityDate" HeaderText="LastActivityDate" SortExpression="LastActivityDate" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>