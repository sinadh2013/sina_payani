<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="cartUser.aspx.cs" Inherits="uzersSina_cartUser" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .cart-page-card {
            max-width: 950px;
            margin: 0 auto;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 6px 24px rgba(0,0,0,0.08);
            padding: 30px;
        }
        .cart-page-card h2 {
            color: var(--text-dark);
            font-weight: 800;
            font-size: 24px;
            margin-bottom: 25px;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }
        .cart-row {
            display: flex;
            align-items: center;
            gap: 18px;
            padding: 18px 0;
            border-bottom: 1px solid #f0f0f0;
        }
        .cart-row img {
            width: 80px;
            height: 80px;
            object-fit: cover;
            border-radius: 10px;
            border: 1px solid #eee;
        }
        .cart-row-info {
            flex: 1;
        }
        .cart-row-name {
            font-weight: 700;
            font-size: 15px;
            color: var(--text-dark);
            margin-bottom: 6px;
        }
        .cart-row-price {
            font-size: 13.5px;
            color: var(--text-muted);
        }
        .cart-qty-box {
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .cart-qty-box input[type="text"] {
            width: 50px;
            text-align: center;
            padding: 6px;
            border: 1px solid #ddd;
            border-radius: 6px;
        }
        .btn-qty-update {
            background-color: var(--main-color) !important;
            color: #fff !important;
            border: none !important;
            border-radius: 6px !important;
            padding: 6px 12px !important;
            font-size: 12px !important;
        }
        .btn-qty-update:hover {
            background-color: var(--secondary-color) !important;
        }
        .cart-row-total {
            font-weight: 800;
            font-size: 15px;
            color: var(--main-color);
            min-width: 110px;
            text-align: center;
        }
        .btn-remove-item {
            background-color: #fff !important;
            color: #d9534f !important;
            border: 1px solid #d9534f !important;
            border-radius: 20px !important;
            padding: 6px 16px !important;
            font-size: 12px !important;
            font-weight: 600 !important;
        }
        .btn-remove-item:hover {
            background-color: #d9534f !important;
            color: #fff !important;
        }
        .cart-summary-box {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 25px;
            padding-top: 20px;
        }
        .cart-grand-total {
            font-size: 20px;
            font-weight: 800;
            color: var(--text-dark);
        }
        .cart-grand-total span {
            color: var(--main-color);
        }
        .empty-cart-msg {
            text-align: center;
            padding: 50px 0;
            color: var(--text-muted);
            font-size: 15px;
        }
        @media (max-width: 600px) {
            .cart-row {
                flex-wrap: wrap;
            }
            .cart-row-total {
                width: 100%;
                text-align: right;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="cart-page-card">
            <h2>سبد خرید شما</h2>

            <asp:Repeater ID="RepeaterCart" runat="server" OnItemCommand="RepeaterCart_ItemCommand">
                <ItemTemplate>
                    <div class="cart-row">
                        <asp:Image ID="ImageProduct" runat="server"
                            ImageUrl='<%# "~/images/products/" + Eval("ImageFileName") %>' />

                        <div class="cart-row-info">
                            <div class="cart-row-name"><%# Eval("ProductName") %></div>
                            <div class="cart-row-price"><%# Eval("Price", "{0:N0}") %> تومان</div>
                        </div>

                        <div class="cart-qty-box">
                            <asp:TextBox ID="TextBoxQty" runat="server" Text='<%# Eval("Quantity") %>'></asp:TextBox>
                            <asp:Button ID="ButtonUpdateQty" runat="server" CssClass="btn-qty-update" Text="بروزرسانی"
                                CommandName="UpdateQty" CommandArgument='<%# Eval("ProductId") %>' />
                        </div>

                        <div class="cart-row-total"><%# Eval("LineTotal", "{0:N0}") %> تومان</div>

                        <asp:Button ID="ButtonRemove" runat="server" CssClass="btn-remove-item" Text="حذف"
                            CommandName="Remove" CommandArgument='<%# Eval("ProductId") %>' />
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Label ID="LabelEmptyCart" runat="server" CssClass="empty-cart-msg" Text="سبد خرید شما خالی است." Visible="false"></asp:Label>

            <asp:Panel ID="PanelSummary" runat="server">
                <asp:Label ID="LabelCheckoutMsg" runat="server" CssClass="alert-style" Visible="false" Style="display:block; margin-bottom:15px; padding:12px 16px; border-radius:8px; background-color:#e6f7ec; color:#28a745; font-size:13.5px; font-weight:600;"></asp:Label>
                <div class="cart-summary-box">
                    <asp:Button ID="ButtonCheckout" runat="server" CssClass="btn-user-primary" Text="ادامه فرآیند خرید" OnClick="ButtonCheckout_Click" />
                    <div class="cart-grand-total">
                        جمع کل: <span><asp:Literal ID="LiteralGrandTotal" runat="server" /> تومان</span>
                    </div>
                </div>
            </asp:Panel>
        </div>
    </div>
</asp:Content>