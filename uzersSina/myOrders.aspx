<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="myOrders.aspx.cs" Inherits="uzersSina_myOrders" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .orders-page-card {
            max-width: 950px;
            margin: 0 auto;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 6px 24px rgba(0,0,0,0.08);
            padding: 30px;
        }
        .orders-tabs {
            display: flex;
            gap: 8px;
            border-bottom: 2px solid #f5f5f5;
            margin-bottom: 25px;
            flex-wrap: wrap;
        }
        .orders-tabs a {
            padding: 10px 20px;
            border-radius: 10px 10px 0 0;
            font-weight: 600;
            font-size: 14px;
            color: var(--text-muted);
            text-decoration: none;
            transition: all 0.2s ease;
        }
        .orders-tabs a:hover {
            color: var(--main-color);
        }
        .orders-tabs a.active-tab {
            background-color: var(--main-color);
            color: #fff;
        }

        .order-block {
            border: 1px solid #f0f0f0;
            border-radius: 12px;
            padding: 18px;
            margin-bottom: 18px;
        }
        .order-block-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 12px;
            padding-bottom: 12px;
            border-bottom: 1px solid #f5f5f5;
        }
        .order-block-header .order-id {
            font-weight: 700;
            color: var(--text-dark);
        }
        .order-block-header .order-date {
            font-size: 12.5px;
            color: var(--text-muted);
        }
        .status-badge {
            display: inline-block;
            padding: 3px 12px;
            border-radius: 15px;
            font-size: 11px;
            font-weight: 700;
        }
        .status-paid { background-color: #e6f7ec; color: #28a745; }
        .status-failed { background-color: #fdecea; color: #d9534f; }

        .order-item-row {
            display: flex;
            justify-content: space-between;
            font-size: 13.5px;
            color: #444;
            padding: 4px 0;
        }
        .order-total-row {
            display: flex;
            justify-content: space-between;
            font-weight: 700;
            color: var(--main-color);
            margin-top: 10px;
            padding-top: 10px;
            border-top: 1px dashed #eee;
        }

        .cart-row {
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 14px 0;
            border-bottom: 1px solid #f0f0f0;
        }
        .cart-row img {
            width: 60px;
            height: 60px;
            object-fit: cover;
            border-radius: 8px;
            border: 1px solid #eee;
        }
        .cart-row-info { flex: 1; }
        .cart-row-name { font-weight: 700; font-size: 14px; }
        .cart-row-qty { font-size: 12.5px; color: var(--text-muted); }
        .cart-row-total { font-weight: 700; color: var(--main-color); }

        .empty-msg {
            text-align: center;
            padding: 40px 0;
            color: var(--text-muted);
            font-size: 14px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="orders-page-card">

            <div class="orders-tabs">
                <a href="myOrders.aspx?tab=completed" runat="server" id="TabCompleted">سفارش‌های تکمیل‌شده</a>
                <a href="myOrders.aspx?tab=cart" runat="server" id="TabCart">سبد خرید</a>
                <a href="myOrders.aspx?tab=failed" runat="server" id="TabFailed">انصرافی‌ها / مردود شده</a>
            </div>

            <!-- بخش سفارش‌های تکمیل‌شده -->
            <asp:Panel ID="PanelCompleted" runat="server">
                <asp:Repeater ID="RepeaterCompleted" runat="server" OnItemDataBound="RepeaterCompleted_ItemDataBound">
                    <ItemTemplate>
                        <div class="order-block">
                            <div class="order-block-header">
                                <span class="order-id">سفارش #<%# Eval("OrderId") %></span>
                                <span class="status-badge status-paid">پرداخت‌شده</span>
                                <a href='<%# ResolveUrl("~/uzersSina/invoice.aspx?orderId=" + Eval("OrderId")) %>' class="btn-user-outline" style="padding:3px 14px; font-size:12px;">فاکتور</a>
                                <span class="order-date"><%# Eval("PaymentTime", "{0:yyyy/MM/dd HH:mm}") %></span>
                            </div>
                            <asp:Repeater ID="RepeaterCompletedItems" runat="server">
                                <ItemTemplate>
                                    <div class="order-item-row">
                                        <span><%# Eval("ProductName") %> × <%# Eval("Quantity") %></span>
                                        <span><%# Eval("UnitPrice", "{0:N0}") %> تومان</span>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                            <div class="order-total-row">
                                <span>جمع کل</span>
                                <span><%# Eval("TotalAmount", "{0:N0}") %> تومان</span>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Label ID="LabelNoCompleted" runat="server" CssClass="empty-msg" Text="هنوز سفارش تکمیل‌شده‌ای ندارید." Visible="false"></asp:Label>
            </asp:Panel>

            <!-- بخش سبد خرید فعلی -->
            <asp:Panel ID="PanelCart" runat="server" Visible="false">
                <asp:Repeater ID="RepeaterCart" runat="server">
                    <ItemTemplate>
                        <div class="cart-row">
                            <asp:Image ID="Image1" runat="server" ImageUrl='<%# "~/images/products/" + Eval("ImageFileName") %>' />
                            <div class="cart-row-info">
                                <div class="cart-row-name"><%# Eval("ProductName") %></div>
                                <div class="cart-row-qty">تعداد: <%# Eval("Quantity") %></div>
                            </div>
                            <div class="cart-row-total"><%# Eval("LineTotal", "{0:N0}") %> تومان</div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Label ID="LabelEmptyCart" runat="server" CssClass="empty-msg" Text="سبد خرید شما خالی است." Visible="false"></asp:Label>
                <asp:HyperLink ID="HyperLinkGoToCart" runat="server" NavigateUrl="~/uzersSina/cartUser.aspx" CssClass="btn-user-primary" Text="رفتن به سبد خرید" Visible="false" style="margin-top:15px; display:inline-block;"></asp:HyperLink>
            </asp:Panel>

            <!-- بخش انصرافی‌ها / مردود شده -->
            <asp:Panel ID="PanelFailed" runat="server" Visible="false">
                <asp:Repeater ID="RepeaterFailed" runat="server" OnItemDataBound="RepeaterFailed_ItemDataBound">
                    <ItemTemplate>
                        <div class="order-block">
                            <div class="order-block-header">
                                <span class="order-id">سفارش #<%# Eval("OrderId") %></span>
                                <span class="status-badge status-failed">ناموفق / منصرف‌شده</span>
                                <span class="order-date"><%# Eval("CreateTime", "{0:yyyy/MM/dd HH:mm}") %></span>
                            </div>
                            <asp:Repeater ID="RepeaterFailedItems" runat="server">
                                <ItemTemplate>
                                    <div class="order-item-row">
                                        <span><%# Eval("ProductName") %> × <%# Eval("Quantity") %></span>
                                        <span><%# Eval("UnitPrice", "{0:N0}") %> تومان</span>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                            <div class="order-total-row">
                                <span>جمع کل</span>
                                <span><%# Eval("TotalAmount", "{0:N0}") %> تومان</span>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Label ID="LabelNoFailed" runat="server" CssClass="empty-msg" Text="موردی برای نمایش وجود ندارد." Visible="false"></asp:Label>
            </asp:Panel>

        </div>
    </div>
</asp:Content>