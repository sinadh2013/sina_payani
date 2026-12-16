<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="paymentCallback.aspx.cs" Inherits="uzersSina_paymentCallback" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .result-card {
            max-width: 500px;
            margin: 60px auto;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 6px 24px rgba(0,0,0,0.08);
            padding: 45px;
            text-align: center;
        }
        .result-icon {
            font-size: 50px;
            margin-bottom: 15px;
        }
        .result-icon.success { color: #28a745; }
        .result-icon.fail { color: #d9534f; }
        .result-card h3 {
            font-weight: 800;
            margin-bottom: 12px;
        }
        .result-card p {
            color: var(--text-muted);
            font-size: 14px;
            margin-bottom: 25px;
        }
        .result-refid {
            font-weight: 700;
            color: var(--main-color);
            font-size: 15px;
            margin-bottom: 20px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="result-card">
            <asp:Panel ID="PanelSuccess" runat="server" Visible="false">
                <div class="result-icon success">&#10004;</div>
                <h3>پرداخت با موفقیت انجام شد</h3>
                <div class="result-refid">کد پیگیری: <asp:Literal ID="LiteralRefId" runat="server" /></div>
                <p>سفارش شما ثبت شد و به‌زودی پردازش می‌شود.</p>
                <asp:HyperLink ID="HyperLinkInvoice" runat="server" CssClass="btn-user-primary" Text="مشاهده و دریافت فاکتور"></asp:HyperLink>
                <div style="margin-top:12px;"><a href="~/uzersSina/Default.aspx" runat="server" class="btn-user-outline">بازگشت به فروشگاه</a></div>
            </asp:Panel>
            <asp:Panel ID="PanelFail" runat="server" Visible="false">
                <div class="result-icon fail">&#10008;</div>
                <h3>پرداخت ناموفق بود</h3>
                <p><asp:Literal ID="LiteralFailMsg" runat="server" /></p>
                <a href="~/uzersSina/cartUser.aspx" runat="server" class="btn-user-outline">بازگشت به سبد خرید</a>
            </asp:Panel>
        </div>
    </div>
</asp:Content>