<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="payment.aspx.cs" Inherits="uzersSina_payment" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .checkout-card {
            max-width: 650px;
            margin: 40px auto;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 6px 24px rgba(0,0,0,0.08);
            padding: 35px;
        }

            .checkout-card h2 {
                color: var(--text-dark);
                font-weight: 800;
                font-size: 22px;
                margin-bottom: 20px;
            }

        .checkout-section-title {
            font-weight: 700;
            font-size: 14.5px;
            color: var(--main-color);
            margin: 22px 0 12px;
        }

        .addr-choice-list {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 10px;
            padding: 0;
            margin: 0;
        }

            .addr-choice-list li {
                border: 1px solid #eee;
                border-radius: 12px;
                padding: 12px 14px;
                cursor: pointer;
                font-size: 13.5px;
                color: var(--text-dark);
            }

                .addr-choice-list li input[type="radio"] {
                    margin-left: 8px;
                }

        .checkout-total-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-top: 2px solid #f5f5f5;
            margin-top: 24px;
            padding-top: 18px;
            font-weight: 800;
            font-size: 17px;
            color: var(--text-dark);
        }

        .no-address-box {
            text-align: center;
            padding: 22px;
            background-color: #fff8f0;
            border: 1px dashed #e0c090;
            border-radius: 12px;
            font-size: 13.5px;
            color: var(--text-dark);
        }

        .btn-checkout-pay {
            width: 100%;
            margin-top: 22px;
            border: none;
            border-radius: 999px;
            padding: 13px;
            font-size: 15px;
            font-weight: 800;
            color: #fff;
            cursor: pointer;
            background: linear-gradient(135deg, var(--main-color), var(--secondary-color));
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">

        <asp:Panel ID="PanelCheckoutForm" runat="server">
            <div class="checkout-card">
                <h2>تکمیل خرید</h2>

                <div class="checkout-section-title">آدرس ارسال</div>

                <asp:Panel ID="PanelHasAddresses" runat="server">
                    <asp:RadioButtonList ID="RadioListAddresses" runat="server" RepeatLayout="UnorderedList" CssClass="addr-choice-list"></asp:RadioButtonList>
                    <div style="margin-top:10px;">
                        <a href="~/uzersSina/addresses.aspx" runat="server" style="font-size:12.5px; color:var(--main-color);">+ افزودن مکان جدید</a>
                    </div>
                </asp:Panel>

                <asp:Panel ID="PanelNoAddresses" runat="server" CssClass="no-address-box" Visible="false">
                    هنوز هیچ آدرسی ثبت نکردی. برای ادامه‌ی خرید، اول یک مکان اضافه کن.
                    <div style="margin-top:12px;">
                        <a href="~/uzersSina/addresses.aspx" runat="server" class="btn-user-outline">افزودن مکان</a>
                    </div>
                </asp:Panel>

                <div class="checkout-total-row">
                    <span>مبلغ قابل پرداخت</span>
                    <asp:Literal ID="LiteralTotalAmount" runat="server" />
                </div>

                <asp:Button ID="ButtonPayNow" runat="server" Text="پرداخت نهایی" CssClass="btn-checkout-pay" OnClick="ButtonPayNow_Click" CausesValidation="false" />

                <asp:Panel ID="PanelError" runat="server" Visible="false" style="margin-top:16px; text-align:center;">
                    <p style="color:#c0392b; font-size:13.5px;"><asp:Literal ID="LiteralErrorMsg" runat="server" /></p>
                </asp:Panel>
            </div>
        </asp:Panel>

    </div>
</asp:Content>
