<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="addressesAdmin.aspx.cs" Inherits="admin_addressesAdmin" %>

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

            .btn-search:hover {
                background-color: #D4AF37 !important;
                color: #222 !important;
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
            }

            .grid-cool td {
                padding: 12px 15px !important;
                vertical-align: middle !important;
                border-color: #f5f5f5 !important;
                white-space: normal !important;
            }

            .grid-cool tbody tr:hover {
                background-color: #fffbea !important;
            }

            .grid-cool .alt-row {
                background-color: #fafafa;
            }

        .default-badge {
            display: inline-block;
            padding: 3px 12px;
            border-radius: 15px;
            font-size: 11px;
            font-weight: 700;
            background-color: #e6f7ec;
            color: #28a745;
        }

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
                <h3>مکان‌های کاربران</h3>
                <div class="search-box">
                    <asp:TextBox ID="TextBoxSearch" runat="server" placeholder="جستجو با آیدی یا نام کاربری..."></asp:TextBox>
                    <asp:Button ID="ButtonSearch" runat="server" CssClass="btn btn-search" Text="جستجو" OnClick="ButtonSearch_Click" />
                </div>
            </div>

            <asp:SqlDataSource ID="SqlDataSourceAddresses" runat="server"
                ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
                SelectCommand="SELECT a.AddressId, u.UserId, u.UserName, a.Title, a.AddressDetail,
                                      a.AddressDescription, a.PostalCode, a.Province, a.City, a.IsDefault, a.CreateTime
                               FROM UserAddresses a
                               INNER JOIN aspnet_Users u ON a.UserId = u.UserId
                               WHERE (@Search = '' OR u.UserName LIKE '%' + @Search + '%'
                                      OR CAST(u.UserId AS NVARCHAR(50)) LIKE '%' + @Search + '%')
                               ORDER BY u.UserName, a.IsDefault DESC, a.CreateTime DESC">
                <SelectParameters>
                    <asp:ControlParameter Name="Search" ControlID="TextBoxSearch" PropertyName="Text" Type="String" DefaultValue="" />
                </SelectParameters>
            </asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridViewAddresses" CssClass="table table-hover grid-cool" runat="server"
                    AutoGenerateColumns="False" DataKeyNames="AddressId"
                    DataSourceID="SqlDataSourceAddresses"
                    AlternateRowStyle-CssClass="alt-row"
                    AllowPaging="True"
                    PageSize="20"
                    GridLines="None"
                    OnDataBound="GridViewAddresses_DataBound">
                    <Columns>
                        <asp:BoundField DataField="UserId" HeaderText="آیدی کاربر" />
                        <asp:BoundField DataField="UserName" HeaderText="نام کاربری" />
                        <asp:BoundField DataField="Title" HeaderText="عنوان مکان" />
                        <asp:BoundField DataField="Province" HeaderText="استان" />
                        <asp:BoundField DataField="City" HeaderText="شهر" />
                        <asp:BoundField DataField="AddressDetail" HeaderText="آدرس کامل" />
                        <asp:BoundField DataField="AddressDescription" HeaderText="توضیحات" />
                        <asp:BoundField DataField="PostalCode" HeaderText="کد پستی" />

                        <asp:TemplateField HeaderText="پیش‌فرض">
                            <ItemTemplate>
                                <asp:Panel runat="server" CssClass="default-badge" Visible='<%# Convert.ToBoolean(Eval("IsDefault")) %>'>پیش‌فرض</asp:Panel>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="CreateTime" HeaderText="تاریخ ثبت" DataFormatString="{0:yyyy/MM/dd HH:mm}" />
                    </Columns>
                </asp:GridView>

                <asp:Label ID="LabelNoResults" runat="server" CssClass="no-results-msg" Text="هیچ مکانی پیدا نشد." Visible="false"></asp:Label>
            </div>
        </div>
    </div>
</asp:Content>
