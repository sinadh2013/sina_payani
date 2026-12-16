<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="userProfilesAdmin.aspx.cs" Inherits="admin_userProfilesAdmin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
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
            flex-wrap: wrap;
            gap: 12px;
        }
        .page-card-header h3 {
            margin: 0;
            color: #222;
            font-weight: 700;
        }
        .search-box {
            display: flex;
            gap: 8px;
        }
        .search-box input[type="text"] {
            padding: 8px 14px;
            border: 1px solid #ddd;
            border-radius: 20px;
            min-width: 260px;
        }
        .btn-search {
            background-color: #222 !important;
            color: #D4AF37 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 8px 20px !important;
            border-radius: 20px !important;
        }
        .btn-search:hover { background-color: #D4AF37 !important; color: #222 !important; }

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
        }
        .grid-cool td {
            padding: 12px 15px !important;
            vertical-align: middle !important;
            border-color: #f5f5f5 !important;
        }
        .grid-cool tbody tr:hover {
            background-color: #fffbea !important;
        }
        .grid-cool .alt-row { background-color: #fafafa; }

        .status-badge {
            display: inline-block;
            padding: 3px 12px;
            border-radius: 15px;
            font-size: 11px;
            font-weight: 700;
        }
        .status-active { background-color: #e6f7ec; color: #28a745; }
        .status-inactive { background-color: #fdecea; color: #d9534f; }

        .custom-fields-box {
            font-size: 12px;
            color: #555;
            white-space: normal;
            max-width: 240px;
        }
        .custom-fields-box div { padding: 2px 0; }
        .custom-fields-box b { color: #222; }

        .no-results-msg {
            text-align: center;
            padding: 40px 0;
            color: #888;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <div class="page-card-header">
                <h3>پروفایل کاربران</h3>
                <div class="search-box">
                    <asp:TextBox ID="TextBoxSearch" runat="server" placeholder="جستجو با آیدی یا نام کاربری..."></asp:TextBox>
                    <asp:Button ID="ButtonSearch" runat="server" CssClass="btn btn-search" Text="جستجو" OnClick="ButtonSearch_Click" />
                </div>
            </div>

            <asp:SqlDataSource ID="SqlDataSourceProfiles" runat="server"
                ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
                SelectCommand="SELECT u.UserId, u.UserName, p.FirstName, p.LastName, p.FatherName, p.NationalCode,
                                      p.MobilePhone, p.HomePhone,
                                      p.IsComplete, p.UpdateTime
                               FROM aspnet_Users u
                               LEFT JOIN UserProfile p ON u.UserId = p.UserId
                               WHERE (@Search = '' OR u.UserName LIKE '%' + @Search + '%'
                                      OR CAST(u.UserId AS NVARCHAR(50)) LIKE '%' + @Search + '%')
                               ORDER BY u.UserName">
                <SelectParameters>
                    <asp:ControlParameter Name="Search" ControlID="TextBoxSearch" PropertyName="Text" Type="String" DefaultValue="" />
                </SelectParameters>
            </asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridViewProfiles" CssClass="table table-hover grid-cool" runat="server"
                    AutoGenerateColumns="False" DataKeyNames="UserId"
                    DataSourceID="SqlDataSourceProfiles"
                    AlternateRowStyle-CssClass="alt-row"
                    AllowPaging="True"
                    GridLines="None"
                    OnRowDataBound="GridViewProfiles_RowDataBound"
                    OnDataBound="GridViewProfiles_DataBound">
                    <Columns>
                        <asp:BoundField DataField="UserId" HeaderText="آیدی کاربر" />
                        <asp:BoundField DataField="UserName" HeaderText="نام کاربری" />
                        <asp:BoundField DataField="FirstName" HeaderText="نام" />
                        <asp:BoundField DataField="LastName" HeaderText="نام خانوادگی" />
                        <asp:BoundField DataField="FatherName" HeaderText="نام پدر" />
                        <asp:BoundField DataField="NationalCode" HeaderText="کد ملی" />
                        <asp:BoundField DataField="MobilePhone" HeaderText="موبایل" />
                        <asp:BoundField DataField="HomePhone" HeaderText="تلفن ثابت" />

                        <asp:TemplateField HeaderText="وضعیت پروفایل">
                            <ItemTemplate>
                                <span class='<%# (Eval("IsComplete") != DBNull.Value && (bool)Eval("IsComplete")) ? "status-badge status-active" : "status-badge status-inactive" %>'>
                                    <%# (Eval("IsComplete") != DBNull.Value && (bool)Eval("IsComplete")) ? "تکمیل‌شده" : "تکمیل‌نشده" %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="UpdateTime" HeaderText="آخرین بروزرسانی" DataFormatString="{0:yyyy/MM/dd HH:mm}" />

                        <asp:TemplateField HeaderText="فیلدهای دلخواه">
                            <ItemTemplate>
                                <asp:Repeater ID="RepeaterCustomValues" runat="server">
                                    <ItemTemplate>
                                        <div class="custom-fields-box">
                                            <b><%# Eval("FieldLabel") %>:</b> <%# Eval("FieldValue") %>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>

                <asp:Label ID="LabelNoResults" runat="server" CssClass="no-results-msg" Text="کاربری با این مشخصات پیدا نشد." Visible="false"></asp:Label>
            </div>
        </div>
    </div>
</asp:Content>