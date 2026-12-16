<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="ordersAdmin.aspx.cs" Inherits="admin_ordersAdmin" %>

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
            -webkit-overflow-scrolling: touch;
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
        .grid-cool tbody tr:hover {
            background-color: #fffbea !important;
        }
        .grid-cool .alt-row {
            background-color: #fafafa;
        }
        .status-badge {
            display: inline-block;
            padding: 3px 12px;
            border-radius: 15px;
            font-size: 11px;
            font-weight: 700;
        }
        .status-paid { background-color: #e6f7ec; color: #28a745; }
        .status-pending { background-color: #fff8dc; color: #a67c00; }
        .status-failed { background-color: #fdecea; color: #d9534f; }
        .items-box {
            font-size: 12px;
            color: #555;
            white-space: normal;
            max-width: 260px;
        }
        .items-box div {
            padding: 2px 0;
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

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <div class="page-card-header">
                <h3>سفارش‌های ثبت‌شده</h3>
            </div>

            <asp:SqlDataSource ID="SqlDataSourceOrders" runat="server"
                ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
                SelectCommand="SELECT o.OrderId, o.TotalAmount, o.PaymentStatus, o.PaymentTime, o.CreateTime, o.RefId,
                                      o.RecipientFirstName, o.RecipientLastName, o.RecipientMobile,
                                      o.RecipientAddress, o.RecipientAddressDescription, u.UserName
                               FROM Orders o
                               INNER JOIN aspnet_Users u ON o.UserId = u.UserId
                               ORDER BY o.CreateTime DESC">
            </asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridViewOrders" CssClass="table table-hover grid-cool" runat="server"
                    AutoGenerateColumns="False" DataKeyNames="OrderId"
                    DataSourceID="SqlDataSourceOrders"
                    AlternateRowStyle-CssClass="alt-row"
                    PagerStyle-CssClass="pagination-row"
                    AllowPaging="True"
                    GridLines="None" OnRowDataBound="GridViewOrders_RowDataBound">
                    <Columns>
                        <asp:BoundField DataField="OrderId" HeaderText="شماره سفارش" />
                        <asp:BoundField DataField="UserName" HeaderText="کاربر" />

                        <asp:TemplateField HeaderText="وضعیت">
                            <ItemTemplate>
                                <span class='<%# "status-badge " + GetStatusCssClass(Eval("PaymentStatus")) %>'>
                                    <%# GetStatusText(Eval("PaymentStatus")) %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="TotalAmount" HeaderText="مبلغ (تومان)" DataFormatString="{0:N0}" />
                        <asp:BoundField DataField="RefId" HeaderText="کد پیگیری" />
                        <asp:BoundField DataField="PaymentTime" HeaderText="زمان پرداخت" DataFormatString="{0:yyyy/MM/dd HH:mm}" />
                        <asp:BoundField DataField="CreateTime" HeaderText="زمان ثبت سفارش" DataFormatString="{0:yyyy/MM/dd HH:mm}" />

                        <asp:TemplateField HeaderText="مشخصات گیرنده">
                            <ItemTemplate>
                                <div class="items-box">
                                    <div><%# Eval("RecipientFirstName") %> <%# Eval("RecipientLastName") %></div>
                                    <div><%# Eval("RecipientMobile") %></div>
                                    <div><%# Eval("RecipientAddress") %></div>
                                    <div><%# Eval("RecipientAddressDescription") %></div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="اقلام سفارش">
                            <ItemTemplate>
                                <asp:Repeater ID="RepeaterOrderItems" runat="server">
                                    <ItemTemplate>
                                        <div class="items-box">
                                            <%# Eval("ProductName") %> × <%# Eval("Quantity") %> (<%# Eval("UnitPrice", "{0:N0}") %> تومان)
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>